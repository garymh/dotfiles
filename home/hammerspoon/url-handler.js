// Routes the http(s) links HS2 receives as the default browser: Zoom meeting
// and Slack links open in their apps, everything else goes on to BROWSER.
// Fires only while HS2 is the default handler for http and https:
//   hs.urlevent.setDefaultHandler("https", "net.tenshu.Hammerspoon-2") (and "http")
const BROWSER = "app.loshadki.OpenIn.v4";
const ZOOM = "us.zoom.xos";
const SLACK = "com.tinyspeck.slackmacgap";

// slack:// links need the team ID, which <workspace>.slack.com links don't
// carry. IDs: .workspaces in ~/Library/Application Support/Slack/storage/root-state.json
const SLACK_TEAMS = { fleetdm: "T019PP37ALW" };

// Returns [url, bundleID] for links an app should open, else null.
// HS2's JavaScriptCore has no URL global, hence the regexes.
function rewrite(host, params, fullURL) {
  const path = fullURL.match(/^\w+:\/\/[^/?#]*([^?#]*)/)[1];
  let m;

  if (/(^|\.)zoom\.us$/.test(host) && (m = path.match(/^\/j\/(\d+)/))) {
    let url = `zoommtg://${host}/join?action=join&confno=${m[1]}`;
    if (params.pwd) url += `&pwd=${encodeURIComponent(params.pwd)}`;
    return [url, ZOOM];
  }

  if (!host.endsWith(".slack.com")) return null;
  let team, channel, ts;
  if (host === "app.slack.com" && (m = path.match(/^\/client\/(\w+)\/([CDG]\w+)/))) {
    [, team, channel] = m;
  } else if ((m = path.match(/^\/archives\/(\w+)(?:\/p(\d{10})(\d+))?/))) {
    team = SLACK_TEAMS[host.slice(0, -".slack.com".length)];
    if (!team) return null;
    channel = m[1];
    if (m[2]) ts = `${m[2]}.${m[3]}`;
  } else {
    return null;
  }
  let url = `slack://channel?team=${team}&id=${channel}`;
  if (ts) url += `&message=${ts}`;
  if (params.thread_ts) url += `&thread_ts=${params.thread_ts}`;
  return [url, SLACK];
}

hs.urlevent.httpCallback = (scheme, host, params, fullURL) => {
  const [url, bundle] = rewrite(host.toLowerCase(), params, fullURL) ?? [fullURL, BROWSER];
  if (!hs.urlevent.openURLWithBundle(url, bundle)) {
    console.error(`[url-handler] ${bundle} did not take ${url}`);
  }
};

module.exports = { rewrite };
