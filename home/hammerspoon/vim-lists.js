// vim-lists.js — publishes one Karabiner variable per app in APPS for karabiner/rules/vim-lists.ts:
// 1 while the app is frontmost, its focused window's AXIdentifier starts with `window` and keyboard
// focus is outside any text input; 0 otherwise. Karabiner alone only knows the frontmost app, which
// is also the app in compose windows, search fields and dialogs. This module is the only writer of
// these variables.
const APPS = [
  // Viewer windows are Mail.messageViewer.window.<n>; compose windows get generic AppKit ids.
  { bundleID: "com.apple.mail", variable: "mail_viewer", window: "Mail.messageViewer.window" },
  // Settings and dialogs are other windows; the sidebar rename editor is a text field.
  { bundleID: "com.ranchero.NetNewsWire-Evergreen", variable: "netnewswire_viewer", window: "mainWindow" },
];
const TEXT_ROLES = new Set(["AXTextField", "AXTextArea", "AXComboBox"]);
// Karabiner-Elements 17 moved the CLI into the app bundle (was .../org.pqrs/Karabiner-Elements/bin).
const KARABINER_CLI = "/Applications/Karabiner-Elements.app/Contents/Helpers/karabiner_cli";
// Window close has no AX notification, hence the noisy uIElementDestroyed; every event is
// coalesced through one short timer.
const AX_EVENTS = [
  hs.ax.notificationTypes.focusedWindowChanged,
  hs.ax.notificationTypes.mainWindowChanged,
  hs.ax.notificationTypes.focusedUIElementChanged,
  hs.ax.notificationTypes.windowCreated,
  hs.ax.notificationTypes.uIElementDestroyed,
];
const COALESCE = 0.05;
const DEBUG = false;

// console.log text is <private> in the unified log (upstream-issues.md HS2-5); read it back with
// hs.consoleHistory({search: "[vim-lists]"}) over hs2.
let lastDebug = null;
function debug(line) {
  if (!DEBUG || line === lastDebug) return;
  lastDebug = line;
  console.log("[vim-lists] " + line);
}

function configFor(app) {
  return app && APPS.find((c) => c.bundleID === app.bundleID);
}

let published = {};
let cliTask = null;
let focusTimer = null;
let coalesceTimer = null;
const watched = new Set();
// Between willLaunch and didLaunch: an app activates before it has finished launching, and
// hs.ax.on() on it then fails (upstream-issues.md AX-3), so didActivate leaves it to didLaunch.
const launching = new Set();

// One long-lived `karabiner_cli --set-variables-from-stdin` reads a JSON object per line; if it
// exits, the next publish() respawns it. The optional create() slots are omitted, not null
// (upstream-issues.md HS2-2).
function onCliExit(exitCode, reason) {
  cliTask = null;
  published = {};
  console.error("[vim-lists] karabiner_cli exited: " + exitCode + " " + reason);
}

function cli() {
  if (cliTask && cliTask.isRunning) return cliTask;
  cliTask = hs.task.create(KARABINER_CLI, ["--set-variables-from-stdin"], onCliExit);
  cliTask.start();
  return cliTask;
}

function publish(variable, value) {
  if (published[variable] === value) return;
  published[variable] = value;
  debug(variable + "=" + value);
  cli().sendInput(JSON.stringify({ [variable]: value }) + "\n");
}

function inListWindow(config) {
  const win = hs.window.focusedWindow();
  if (!win) return false;
  const element = win.axElement();
  const identifier = element && element.attributeValue("AXIdentifier");
  debug("window id=" + identifier);
  return typeof identifier === "string" && identifier.startsWith(config.window);
}

function textInputFocused(app) {
  const element = app.axElement();
  const focused = element && element.attributeValue("AXFocusedUIElement");
  if (!focused) return false;
  const role = focused.role;
  debug("focused role=" + role);
  return TEXT_ROLES.has(role) || focused.attributeValue("AXSubrole") === "AXSearchField";
}

function evaluate() {
  const front = hs.application.frontmost();
  const active = configFor(front);
  const on = active && inListWindow(active) && !textInputFocused(front);
  for (const config of APPS) publish(config.variable, config === active && on ? 1 : 0);
}

// Mail has no key that leaves its search field, so the Karabiner escape rule also sends F20 and
// this focuses the window's first AXTable (Mail's message list, NetNewsWire's timeline). The walk
// skips the roles with expensive subtrees; it reaches Mail's list in ~30 elements.
const LEAF_ROLES = new Set([
  "AXTable",
  "AXOutline",
  "AXRow",
  "AXCell",
  "AXWebArea",
]);

function findList(root, maxDepth) {
  const queue = [[root, 0]];
  while (queue.length) {
    const [node, depth] = queue.shift();
    const role = node.role;
    if (role === "AXTable") return node;
    if (depth >= maxDepth || LEAF_ROLES.has(role)) continue;
    let kids = [];
    try {
      kids = node.children() || [];
    } catch (e) {
      continue;
    }
    for (const kid of kids) queue.push([kid, depth + 1]);
  }
  return null;
}

function focusList(config) {
  if (!inListWindow(config)) return;
  const win = hs.window.focusedWindow();
  const root = win && win.axElement();
  if (!root) return;
  const list = findList(root, 8);
  if (!list) {
    debug("list not found");
    return;
  }
  list.setAttributeValue("AXFocused", true);
  debug("focused list");
}

function focusListHotkey() {
  const front = hs.application.frontmost();
  debug("focus hotkey, front=" + (front && front.bundleID));
  const config = configFor(front);
  if (!config) return;
  // Let the app handle the escape that came with this F20 first.
  if (focusTimer) focusTimer.stop();
  focusTimer = hs.timer.doAfter(0.1, () => {
    focusTimer = null;
    focusList(config);
  });
}

// F20 rather than F19: upstream-issues.md HK-1.
if (!hs.hotkey.bind([], "f20", focusListHotkey)) {
  console.error("[vim-lists] could not bind the F20 focus-list hotkey");
}

function onAxEvent() {
  if (coalesceTimer) return;
  coalesceTimer = hs.timer.doAfter(COALESCE, () => {
    coalesceTimer = null;
    evaluate();
  });
}

function watch(app) {
  const config = configFor(app);
  if (!config || watched.has(config.bundleID)) return;
  const element = app.axElement();
  if (!element) return;
  try {
    hs.ax.on(element, AX_EVENTS, onAxEvent);
    watched.add(config.bundleID);
    debug("watching " + config.bundleID);
  } catch (e) {
    console.error("[vim-lists] hs.ax.on failed for " + config.bundleID + ": " + e);
  }
}

hs.application.on("willLaunch", (app) => {
  if (configFor(app)) launching.add(app.bundleID);
});
hs.application.on("didActivate", (app) => {
  if (configFor(app) && !launching.has(app.bundleID)) watch(app);
  evaluate();
});
hs.application.on("didLaunch", (app) => {
  if (!configFor(app)) return;
  launching.delete(app.bundleID);
  watch(app);
});
// No hs.ax.off(): hs.ax drops the watchers of a quit app itself, and an off() from here runs
// before it does and fails against the dead process (upstream-issues.md AX-2).
hs.application.on("didTerminate", (app) => {
  const config = configFor(app);
  if (!config) return;
  launching.delete(config.bundleID);
  watched.delete(config.bundleID);
  publish(config.variable, 0);
});

// The apps are usually already running when the config loads.
for (const config of APPS) watch(hs.application.matchingBundleID(config.bundleID));
evaluate();
