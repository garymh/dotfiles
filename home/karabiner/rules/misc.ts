import {
  ifVar,
  map,
  mapSimultaneous,
  rule,
  simlayer,
  toApp,
  toSetVar,
} from "karabiner.ts";
import { execFileSync } from "node:child_process";

import { inApp } from "../apps.ts";
import { onDevice } from "../devices.ts";
import { hyperMods } from "../hyper.ts";
import { toRunAction } from "../applescripts.ts";

const clearNotificationsRule = rule("clear notifications").manipulators([
  map("delete_or_backspace", [...hyperMods]).to$(
    'osascript -e \'tell application id "com.runningwithcrayons.Alfred" to run trigger "clearnots" in workflow "com.garys.stuff"\'',
  ),
]);

const copySafariURL = rule("emojis").manipulators([
  map("c", [...hyperMods]).to$(
    'osascript -e \'tell application id "com.runningwithcrayons.Alfred" to run trigger "copysafari" in workflow "com.garys.stuff"\'',
  ),
]);

const emojiRule = rule("emojis").manipulators([
  map("t", [...hyperMods]).to$(
    'osascript -e \'tell application id "com.runningwithcrayons.Alfred" to run trigger "emojis" in workflow "com.garys.stuff"\'',
  ),
]);

const githubIssuesRule = rule("my fleet issues").manipulators([
  map("i", [...hyperMods]).to$(
    'osascript -e \'tell application id "com.runningwithcrayons.Alfred" to run trigger "ghissues" in workflow "com.garys.stuff"\'',
  ),
]);

const githubPRsRule = rule("my fleet PRs").manipulators([
  map("p", [...hyperMods]).to$(
    'osascript -e \'tell application id "com.runningwithcrayons.Alfred" to run trigger "ghprs" in workflow "com.garys.stuff"\'',
  ),
]);

const mouseTestRule = rule("mousetest?").manipulators([
  map("keypad_1").to("f15").condition(onDevice("mouse")),
]);

const mouseTest2Rule = rule("mousetest?2").manipulators([
  map("keypad_2").to("f15", "left_shift").condition(onDevice("mouse")),
]);

// Each Mac builds its own karabiner.json, so pick per-machine apps at build time.
// Mac17,8 = the 16" MacBook Pro (the 14" has a different model identifier).
const on16Inch = execFileSync("sysctl", ["-n", "hw.model"], { encoding: "utf8" }).trim() === "Mac17,8";

// Hold both shifts, then tap a letter to open an app. duoLayer() rejects modifier keys, so the
// layer variable is set by hand.
const launchAppLayer = rule("double shift → launch apps").manipulators([
  mapSimultaneous(
    ["left_shift", "right_shift"],
    {
      key_down_order: "insensitive",
      key_up_order: "insensitive",
      to_after_key_up: [toSetVar("launch-app", 0)],
    },
    500,
  ).to(toSetVar("launch-app", 1)),

  map("b").to(toApp("Brave Browser"))
    .condition(ifVar("launch-app", 1)),

  map("c").to(toApp("Discord"))
    .condition(ifVar("launch-app", 1)),

  map("d").to(toApp(on16Inch ? "Google Chrome" : "Firefox Developer Edition"))
    .condition(ifVar("launch-app", 1)),

  map("e").to(toApp("Mail"))
    .condition(ifVar("launch-app", 1)),

  map("f").to(toApp("Firefox"))
    .condition(ifVar("launch-app", 1)),

  map("k").to(toApp("Ghostty"))
    .condition(ifVar("launch-app", 1)),

  map("m").to(toApp("Messages"))
    .condition(ifVar("launch-app", 1)),

  map("o").to(toApp("Omnifocus"))
    .condition(ifVar("launch-app", 1)),

  map("p").to(toApp("Spotify"))
    .condition(ifVar("launch-app", 1)),

  map("r").to(toApp("Reeder"))
    .condition(ifVar("launch-app", 1)),

  map("s").to(toApp(on16Inch ? "Firefox" : "Safari"))
    .condition(ifVar("launch-app", 1)),

  map("v").to(toApp("Neovide"))
    .condition(ifVar("launch-app", 1)),
]);

// Unwired (not exported): hold space + h/j/k/l/s for Moom actions.
const spaceLayer = simlayer("spacebar", "space-mode", 800).manipulators([
  map("h").to(toRunAction("Moom", "Move Left")),
  map("j").to(toRunAction("Moom", "Move Down")),
  map("k").to(toRunAction("Moom", "Move Up")),
  map("l").to(toRunAction("Moom", "Move Right")),
  map("s").to(toRunAction("Moom", "Embiggen")),
]);

const kvmSwitchRule = rule("KVM?").manipulators([
  map("f24", "left_shift").to$(
    "/opt/homebrew/bin/m1ddc display 1 set input 15",
  ),
]);

// const functionKeyDiscordRule = rule("F13/F14/F17 -> Discord").manipulators([
//   // map("f13").to(toApp("Discord")),
//   // map("f14").to(toApp("Discord")),
//   // map("f17").to(toApp("Discord")),
// ]);

const f16HyperFRule = rule("F16").manipulators([
  map("f16").to("f", [...hyperMods]),
]);

const dorionCmdWHideRule = rule("|dorion| ⌘w → ⌘h", inApp("dorion")).manipulators([
  map("w", "command").to("h", "left_command"),
]);

export default [
  clearNotificationsRule,
  copySafariURL,
  emojiRule,
  githubIssuesRule,
  githubPRsRule,
  mouseTestRule,
  mouseTest2Rule,
  launchAppLayer,
  kvmSwitchRule,
  // functionKeyDiscordRule,
  f16HyperFRule,
  dorionCmdWHideRule,
];
