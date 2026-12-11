const { publish, onConnect } = require("./mqtt.js");

// Shortcut lists for the office mini monitor: one <App>.json per app, synced between Macs by iCloud.
// Every Mac running this config mirrors the folder to the retained `minimon/shortcuts` topic, which
// HA turns into sensor.minimon_shortcuts (one attribute per app, keyed by lowercased file name).
const DIR = hs.fs.pathToAbsolute("~/iCloud/Documents/Shortcuts");
const TOPIC = "minimon/shortcuts";

// shortcut: HA stops recording attributes over 16 KB (the dashboard still works); split into one
// sensor per app if the lists grow that big.
function publishShortcuts() {
  const apps = {};
  for (const name of hs.fs.list(DIR) || []) {
    // Every publish replaces the whole set in HA, so skip it unless every file can be read here:
    // an iCloud-evicted file (.App.json.icloud) or a half-saved one would drop that app. The
    // download or the next save fires the watcher again.
    if (name.endsWith(".json.icloud")) {
      console.warn("[shortcuts] not publishing, " + name + " isn't downloaded");
      return;
    }
    if (!name.endsWith(".json")) continue;
    const text = hs.fs.read(DIR + "/" + name);
    let rows = null;
    try {
      rows = JSON.parse(text);
    } catch (e) {}
    if (!Array.isArray(rows)) {
      console.warn("[shortcuts] not publishing, " + name + " isn't a JSON list");
      return;
    }
    apps[name.slice(0, -5).toLowerCase()] = rows;
  }
  publish(TOPIC, JSON.stringify(apps));
}

if (DIR) {
  // On every (re)connect, from disk: the broker can come back from a restart without its retained
  // messages, which leaves sensor.minimon_shortcuts unavailable until the next publish.
  onConnect(() => {
    publish(
      "homeassistant/sensor/minimon_shortcuts/config",
      JSON.stringify({
        name: "Minimon shortcuts",
        unique_id: "minimon_shortcuts",
        default_entity_id: "sensor.minimon_shortcuts",
        icon: "mdi:keyboard",
        state_topic: TOPIC,
        value_template: "{{ value_json | count }}",
        json_attributes_topic: TOPIC,
      })
    );
    publishShortcuts();
  });

  // Saves and iCloud syncs arrive as bursts of events; publish once they settle.
  let debounce = null;
  hs.fs
    .createPathWatcher(DIR)
    .setCallback((paths) => {
      if (!paths.some((p) => p.endsWith(".json"))) return;
      if (debounce) debounce.stop();
      debounce = hs.timer.doAfter(1, () => {
        debounce = null;
        publishShortcuts();
      });
    })
    .start();
} else {
  console.warn("[shortcuts] ~/iCloud/Documents/Shortcuts not found");
}
