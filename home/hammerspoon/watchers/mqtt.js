const { isDocked } = require("../utils.js");

const TOPIC = "minimon";

// Created once the keychain lookup returns; publish() before then only records the value.
let client = null;

// Latest payload per topic. On (re)connect only `minimon` is resent from here: the broker may have
// restarted without its retained messages, and other topics republish fresh data through their
// onConnect() handlers (shortcuts.js re-reads its folder) rather than a cached copy.
const retained = new Map();
const connectHandlers = [];

function send(topic, payload) {
  client.publish(topic, payload, { retain: true }).catch((e) => console.log("[mqtt] " + e));
}

function onConnected() {
  if (retained.has(TOPIC)) send(TOPIC, retained.get(TOPIC));
  connectHandlers.forEach((fn) => fn());
}

// Run `fn` on every (re)connect, including the first.
function onConnect(fn) {
  connectHandlers.push(fn);
}

// Sends now if connected. Otherwise the next connect resends `minimon` and runs the onConnect()
// handlers, which republish everything else.
function publish(topic, payload) {
  retained.set(topic, payload);
  if (!client) return;
  if (client.isConnected) send(topic, payload);
  else if (client.state === "disconnected") {
    // reconnectInterval doesn't retry a failed first connect(); the next publish() does.
    client.connect().catch((e) => console.log("[mqtt] " + e));
  }
}

// Rejects with a plain object on a non-zero exit, e.g. a missing item (upstream-issues.md TASK-1).
hs.task
  .shell("security find-generic-password -a hammerspoon -s homeassistant -w")
  .then((r) => {
    client = hs.mqtt.create("mqtt://homeassistant.local", {
      username: "gary",
      password: r.stdout.trim(),
      reconnectInterval: 5,
    });
    client.on("connected", onConnected);
    client.on("disconnected", (reason) => {
      if (reason) console.log("[mqtt] connection lost: " + reason);
    });
    client.connect().catch((e) => console.log("[mqtt] " + e));
  })
  .catch((e) => console.warn("[mqtt] keychain lookup failed: " + JSON.stringify(e)));

// Resolve what to mirror for `app`, or null when there is nothing to publish.
function minimonValue(app, override) {
  if (override != null) return override;

  const win = app.focusedWindow;
  if (!win) return null;

  if (app.name === "Ghostty") {
    // `title` is null when the AX title read fails (window without AXTitle, app busy).
    const parts = (win.title || "").split(" ");
    if (parts[0] === "vim") return "vim";
    if (parts[0] === "irb" || (parts[0] === "rails" && parts[1] === "c")) {
      return "IRB";
    }
    return "Terminal";
  }
  if (
    app.name === "Neovide" ||
    app.name === "VimR" ||
    app.name === "Nvmm"
  ) {
    return "vim";
  }
  return app.name;
}

// `force` republishes an unchanged value (app switches). Title changes don't: a spinner can retitle
// a window several times a second.
function dostuff(app, override, force) {
  const value = minimonValue(app, override);
  if (value == null) return;
  if (!force && value === retained.get(TOPIC)) return;
  publish(TOPIC, value);
}

// AXTitleChanged is the only way to see a title change while the app stays frontmost (Ghostty tab
// switch, vim renaming itself). Watching the application element also delivers descendant title
// changes (Ghostty's tab buttons), hence the AXWindow filter.
const TITLE_DEBOUNCE = 0.3;

// Only apps whose window title carries the payload need a title watcher; for the rest,
// didActivate is enough.
const TITLE_WATCH_APPS = ["Ghostty"];

const watchedApps = new Map();

let titleDebounce = null;

function onTitleChanged(notification, element) {
  if (element.role !== "AXWindow") return;

  const app = hs.application.fromPID(element.pid);
  if (!app || !app.isActive || !isDocked()) return;

  if (titleDebounce) titleDebounce.stop();
  titleDebounce = hs.timer.doAfter(TITLE_DEBOUNCE, () => {
    titleDebounce = null;
    dostuff(app);
  });
}

// Apps between willLaunch and didLaunch: they activate before their AX answers, so didActivate
// leaves the first attach to didLaunch (upstream-issues.md AX-3) and only retries after that.
const launchingApps = new Set();

function watchAppTitles(app) {
  const name = app && app.name;
  if (!name || !TITLE_WATCH_APPS.includes(name) || watchedApps.has(name)) return;

  const element = app.axElement();
  if (!element) return;

  try {
    hs.ax.on(element, hs.ax.notificationTypes.titleChanged, onTitleChanged);
    watchedApps.set(name, app);
  } catch (e) {
    console.error("[mqtt] hs.ax.on failed for " + name + ": " + e);
  }
}

// No hs.ax.off(): hs.ax drops the watchers of a quit app itself, and an off() from didTerminate
// runs before it does and fails against the dead process (upstream-issues.md AX-2).
function unwatchAppTitles(app) {
  const name = app && app.name;
  if (name) watchedApps.delete(name);
}

const MAIL_JUNK_SCRIPT = `
  use AppleScript version "2.4"
  use scripting additions
  use framework "Foundation"
  use framework "ScriptingBridge"

  tell application "Mail"
  tell mailbox "Junk" of account "iCloud"
  set read status of messages whose read status is false to true
  end tell
  end tell
`;

function onAppWillLaunch(app) {
  if (app && app.name) launchingApps.add(app.name);
}

function onAppDidLaunch(app) {
  if (!app) return;
  launchingApps.delete(app.name);
  watchAppTitles(app);
}

function onAppDidTerminate(app) {
  if (!app) return;
  launchingApps.delete(app.name);
  unwatchAppTitles(app);
}

function onAppDidActivate(app) {
  if (!app) return;
  const name = app.name;
  if (!launchingApps.has(name)) watchAppTitles(app);

  if (name === "Mail") {
    hs.osascript
      .applescript(MAIL_JUNK_SCRIPT)
      .then((r) => {
        if (!r.success) console.log("[mqtt] mail script failed: " + r.raw);
      })
      .catch((e) => console.log("[mqtt] mail script error: " + e));
  }

  if (!isDocked()) return;
  dostuff(app, name === "Firefox Developer Edition" ? "Work" : null, true);
}

hs.application.on("willLaunch", onAppWillLaunch);
hs.application.on("didLaunch", onAppDidLaunch);
hs.application.on("didTerminate", onAppDidTerminate);
hs.application.on("didActivate", onAppDidActivate);

// Apps already running when the config loads never fire didLaunch.
hs.application.runningApplications().forEach(watchAppTitles);

hs.permissions.requestAccessibility();

module.exports = { publish, onConnect };
