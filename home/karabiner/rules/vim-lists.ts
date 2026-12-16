import { ifVar, map, rule, toSetVar } from "karabiner.ts";

import { inApp } from "../apps.ts";

import { repeat } from "../keys.ts";

// Bare letters as list navigation. inApp() is also true in compose windows, search fields and
// dialogs, so every manipulator also requires the app's variable, which hammerspoon/vim-lists.js
// sets from AX focus (1 = list window, focus outside text inputs).
const inMail = [inApp("mail"), ifVar("mail_viewer", 1)];

// gg: the first g arms mail_vim_g and a delayed action disarms it (500ms default). The armed
// manipulator must come first; the first match wins.
const mailVimGgRule = rule("|mail| gg to top of message list", ...inMail).manipulators([
  map("g").condition(ifVar("mail_vim_g", 1)).to("home").toVar("mail_vim_g", 0),
  map("g")
    .toVar("mail_vim_g", 1)
    .toDelayedAction(toSetVar("mail_vim_g", 0), toSetVar("mail_vim_g", 0)),
]);

// j/k/h/l are arrows; / is Mail's search (⌥⌘F).
const mailVimRule = rule("|mail| vim keys in the message list", ...inMail).manipulators([
  map("j").to("down_arrow"),
  map("k").to("up_arrow"),
  map("h").to("left_arrow"),
  map("l").to("right_arrow"),
  map("slash").to("f", ["left_command", "left_option"]),
  map("d").to("a", ["left_command", "left_control"]),
  map("x").to("j", ["left_command", "left_control"]),
  map("g", "shift").to("end"),
  map("]", "shift").to(repeat("down_arrow", 10)),
  map("[", "shift").to(repeat("up_arrow", 10)),
]);

// Escape also sends F20, which hammerspoon/vim-lists.js uses to refocus the list — Mail has no key
// that leaves its search field.
const vimListEscapeRule = rule("|mail| escape returns focus to the list").manipulators([
  map("escape").condition(inApp("mail")).to("escape").to("f20"),
]);

export default [mailVimGgRule, mailVimRule, vimListEscapeRule];
