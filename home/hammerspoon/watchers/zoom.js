// watchers/zoom.js — red frame around the Zoom meeting window while the mic is unmuted.
// Zoom has no mute event or API, so this polls its menu bar (Meeting → "Mute Audio" exists only
// while unmuted, "Unmute Audio" while muted), and only while a meeting window is on screen.

const POLL_INTERVAL = 0.5;
const BORDER = 6;

const meetings = hs.windowfilter.create({
  override: { currentSpace: true },
  default: false,
  apps: { "us.zoom.xos": { visible: true, allowTitles: ["Zoom Meeting", "Zoom Webinar"] } },
});

const border = hs.canvas
  .create({ x: 0, y: 0, w: 1, h: 1 })
  .appendElements([
    {
      type: "rectangle",
      action: "stroke",
      strokeColor: { red: 1, green: 0.15, blue: 0.1, alpha: 0.9 },
      strokeWidth: BORDER,
      roundedRectRadii: 12,
    },
  ])
  .level("floating")
  // canJoinAllSpaces + not click-activating lets it show over a fullscreen Zoom window.
  .behavior("canJoinAllSpaces")
  .clickActivating(false)
  .ignoreMouseEvents(true);

let poll = null;

function update() {
  const win = meetings.windows()[0];
  const app = win && win.application;
  if (!app || !app.findMenuItemByPath(["Meeting", "Mute Audio"])) {
    border.hide();
    return;
  }
  const f = win.frame;
  // The stroke is centred on its path, so inset the rect by half of it to keep the whole line inside.
  border.setElementAttribute(0, "frame", { x: BORDER / 2, y: BORDER / 2, w: f.w - BORDER, h: f.h - BORDER });
  border.setFrame(f);
  if (!border.isShowing()) border.show();
}

function startPolling() {
  if (!poll) poll = hs.timer.doEvery(POLL_INTERVAL, update);
  update();
}

function stopPolling() {
  if (poll) poll.stop();
  poll = null;
  border.hide();
}

meetings.on("hasWindow", startPolling);
meetings.on("hasNoWindows", stopPolling);
meetings.on("windowMoved", update);

if (meetings.windows().length) startPolling();
