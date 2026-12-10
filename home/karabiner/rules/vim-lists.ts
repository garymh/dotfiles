import { ifVar, map, rule, toSetVar } from "karabiner.ts";

import { inApp } from "../apps.ts";

import { repeat } from "../keys.ts";

// Bare letters as list navigation. inApp() is also true in compose windows, search fields and
// dialogs, so every manipulator also requires the app's variable, which hammerspoon/vim-lists.js
// sets from AX focus (1 = list window, focus outside text inputs).
const inMail = [inApp("mail"), ifVar("mail_viewer", 1)];
const inNetNewsWire = [inApp("netnewswire"), ifVar("netnewswire_viewer", 1)];

// j/k/h/l are arrows; / is each app's search (⌥⌘F in both).
const vimKeys = [
  map("j").to("down_arrow"),
  map("k").to("up_arrow"),
  map("h").to("left_arrow"),
  map("l").to("right_arrow"),
  map("slash").to("f", ["left_command", "left_option"]),
];

// gg: the first g arms mail_vim_g and a delayed action disarms it (500ms default). The armed
// manipulator must come first; the first match wins.
const mailVimGgRule = rule("|mail| gg to top of message list", ...inMail).manipulators([
  map("g").condition(ifVar("mail_vim_g", 1)).to("home").toVar("mail_vim_g", 0),
  map("g")
    .toVar("mail_vim_g", 1)
    .toDelayedAction(toSetVar("mail_vim_g", 0), toSetVar("mail_vim_g", 0)),
]);

const mailVimRule = rule("|mail| vim keys in the message list", ...inMail).manipulators([
  ...vimKeys,
  map("d").to("a", ["left_command", "left_control"]),
  map("x").to("j", ["left_command", "left_control"]),
  map("g", "shift").to("end"),
  map("]", "shift").to(repeat("down_arrow", 10)),
  map("[", "shift").to(repeat("up_arrow", 10)),
]);

// No gg/G/{/}: selecting an article marks it read, so a 10-row jump would mark the 9 it passes,
// and the timeline's home/end only scroll.
// This takes over NetNewsWire's own k (mark all as read) and l (mark all as read, next unread).
const netNewsWireVimRule = rule(
  "|netnewswire| vim keys outside text inputs",
  ...inNetNewsWire,
).manipulators(vimKeys);

// Escape also sends F20, which hammerspoon/vim-lists.js uses to refocus the list — Mail has no key
// that leaves its search field.
const vimListEscapeRule = rule(
  "|mail/netnewswire| escape returns focus to the list",
).manipulators([
  map("escape").condition(inApp("mail")).to("escape").to("f20"),
  map("escape").condition(inApp("netnewswire")).to("escape").to("f20"),
]);

export default [mailVimGgRule, mailVimRule, netNewsWireVimRule, vimListEscapeRule];
