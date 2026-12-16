---
name: hs2-upstream-review
description: Use to check a new Hammerspoon 2 build in ~/code/Hammerspoon2 against home/hammerspoon/upstream-issues.md — review the commit range, install and live-test the build, update the notes and drafts, and fix the config in home/hammerspoon/ when the API changed or a workaround became obsolete.
---

# Reviewing a new Hammerspoon 2 build

Inputs and outputs:

- `~/code/Hammerspoon2` — upstream checkout (`origin` = `Hammerspoon/Hammerspoon2`; moved from `cmsj/` on 2026‑11‑22: `gh -R cmsj/…` and repo/PR URLs redirect, `cmsj/…/issues/N` URLs don't, so always pass `-R Hammerspoon/Hammerspoon2`). Untracked local files belong to the user and stay: `scripts/build-install.sh`, `Hammerspoon 2/Hammerspoon 2.entitlements`. Never commit, push, reset or delete branches there.
- `home/hammerspoon/upstream-issues.md` — the running list (gitignored). The `Baseline:` paragraph names the last reviewed commit; §1–§3 rows carry a status tag and an Evidence column naming upstream files; §4 holds config decisions; §5 re-check recipes; `## Log` one entry per review.
- `home/hammerspoon/upstream-issue-drafts.md` — issue write-ups for unreported items (gitignored).
- `home/hammerspoon/*.js`, `.agents/AGENTS.md` — the only tracked files this review may change.

Everything below `H=~/code/Hammerspoon2`; `HS2="/Applications/Hammerspoon 2.app/Contents/MacOS/hs2"` (the CLI ships in the app bundle; `/opt/homebrew/bin/hs2` exists only if `hs.ipc` installed it); `SKILL=.claude/skills/hs2-upstream-review`.

## 1. Range

```sh
git -C $H fetch --tags --prune origin
git -C $H status --short                       # only the two untracked files above
git -C $H merge --ff-only origin/main          # on main; stop and ask if it can't fast-forward
BASE=<hash from the Baseline: line>            # e.g. 66dadbaa
git -C $H log --format='%h %ad %s' --date=short $BASE..HEAD
git -C $H describe --tags                      # version string for the notes, e.g. 0.0.18-3-g… → 0.0.18+3
git -C $H tag --contains $BASE --merged HEAD   # tags inside the range
gh release view <tag> -R Hammerspoon/Hammerspoon2   # Added/Changed/Fixed notes, per tag
```

`BASE == HEAD`: still do step 3's installed check; if that matches too, report "no new commits" and stop.

## 2. What changed for the config

1. **API surface diff** — `$SKILL/api-diff.sh $BASE` (NEW defaults to HEAD). It generates `docs/hammerspoon.d.ts` per commit in a throwaway worktree, caches it in `~/.cache/hs2-review/<sha8>.d.ts`, and diffs declarations only (doc-comment churn stripped). A removed or retyped member of a module or class the config touches is a **breaking change** → step 5. Precedent: `HSApplication.title` → `name` (0.0.16) silently broke Hyper+O and all of `watchers/mqtt.js`. What the config touches:
   ```sh
   git grep -ohE 'hs\.[a-z0-9_]+(\.[a-zA-Z0-9_]+)?' -- 'home/hammerspoon/*.js' ':!home/hammerspoon/bundle.js' | sort -u
   ```
   plus member reads on returned objects (`app.name`, `win.title`, `el.setAttributeValue`, …) — grep for the member when its class shows up in the diff.
2. **Per-item source diff** — for every §1–§3 row not already `fixed upstream`, and every "HS2 API notes" bullet, diff the files its Evidence names:
   ```sh
   git -C $H diff --stat $BASE..HEAD -- 'Hammerspoon 2/Engine/JSCallback.swift' 'Hammerspoon 2/Modules/hs.task' …
   ```
   Layout: `Hammerspoon 2/{Engine,Utilities,Modules/hs.<m>}/`, `HammerspoonIPCBroker/`, `hs2/`, `HammerspoonOSAScriptHelper/`. Untouched → the item "stands as recorded". Touched → read the hunks and classify: mechanical (lint, renames, moved lines; past ranges were often mostly SwiftLint churn) vs behaviour. Re-check the exact guard/line the Evidence cites, not just the file.
3. **Gaps closed by new API** — match new `function`/`class` lines from the API diff and `Add …` commit subjects against §3 (P‑1…P‑6 and P‑6's not-ported list) and every "no X" / "there is no" claim in §1–§2 (e.g. HS2‑5's "no JS API to read the console buffer").
4. **Reported upstream** — collect the `#N` references in `home/hammerspoon/upstream-issue*.md` (gitignored: in omp use the `grep` tool with `gitignore: false`; `rg`/`grep` in a bash call are intercepted), then `gh issue view N -R Hammerspoon/Hammerspoon2 --json state,closedAt,title` (or `gh pr view`). Also `gh search issues --repo Hammerspoon/Hammerspoon2 --author @me` for items filed since the last review.

## 3. Install and confirm the running build

Local builds always report `1.2 (build 3)` (`hs2 --version`, `CFBundleVersion`), so version strings can't tell builds apart. The app bundles the generated API file; compare it with HEAD's:

```sh
cmp ~/.cache/hs2-review/$(git -C $H rev-parse --short=8 HEAD).d.ts \
    "/Applications/Hammerspoon 2.app/Contents/Resources/hammerspoon.d.ts" && echo installed
```

If the range changed no API declarations this can't discriminate; fall back to the app binary's mtime (`stat -f %Sm "/Applications/Hammerspoon 2.app/Contents/MacOS/Hammerspoon 2"`) against `git -C $H reflog --date=iso`.

Not installed → run `~/code/Hammerspoon2/scripts/build-install.sh` (minutes; bash timeout ≥1800 s). It quits HS2, unloads/reloads the `com.user.hammerspoon2` launch agent (which starts the new copy) and already passes `-skipPackagePluginValidation`. On failure, grep its output for `error:` / `BUILD FAILED` and report; don't patch upstream sources.

Then, every time:

```sh
pgrep -fl 'Hammerspoon 2.app/Contents/MacOS'            # exactly one process (HS2‑4)
printf '1+1\n' | "$HS2" --no-prompt                       # 2
printf 'typeof hs.<api added in this range>\n' | "$HS2" --no-prompt   # proves the new build is the one running
printf 'hs.activeObjects().map(o => o.toString()).join(" | ")\nString(hs.ax)\n' | "$HS2" --no-prompt
/usr/bin/log show --last 10m --style compact \
  --predicate 'subsystem == "net.tenshu.Hammerspoon-2" && (messageType == error || messageType == fault)'
```

`activeObjects` should list the camera, the `karabiner_cli` task, the MQTT client (`connected` once it has published), the F20 hotkey (`keyCode 90, modifiers 0`) and the `send_user_command` socket (`<HSUnixDatagramSocket: bound, …/user_command_receiver.sock>`, from `karabiner-commands.js`; Hyper+O depends on it). AX watchers are module-owned and don't appear there; `String(hs.ax)` counts them (`vim-lists.js` holds 5 per running app in its `APPS` table — currently just Mail — `watchers/mqtt.js` 1 per watched Ghostty) — record the count before installing and compare after. Restart with `launchctl kickstart -k gui/$(id -u)/com.user.hammerspoon2`, never `hs.reload()` (double instance, §5 of the notes). Two processes → `kill` the one not owned by the agent, then kickstart.

## 4. Live-verify

Mark an item `fixed upstream` only after re-running its repro from the Evidence column (or §5) on the installed build, or when the fixing commit adds a test for exactly that behaviour; source reading alone → keep `open` and add a note, or tag `verify`.

`hs2` takes JS on stdin, **one statement per line**, exits 65 if a line threw and 1 if the app is unreachable. Put multi-step probes on one line in an IIFE; for async results write to `/tmp/hs2-probe.log` and read it after a `sleep`, or `console.log` them and read `hs.consoleHistory({search: "<tag>"})` back (≥0.0.18; plain text, unlike the unified log, where interpolated text is `<private>`, HS2‑5). `hs.collectGarbage()` forces a full GC for lifetime tests. Clean up any probe objects (`hs.hotkey.deleteAll` only for hotkeys you bound) or kickstart afterwards.

## 5. Update the config (only when needed)

Act on:

- **Breaking change** in something the config uses → fix every call site (`git grep -n '<member>' -- home/hammerspoon`).
- **Workaround made obsolete** by a verified fix → `git grep -n 'upstream-issues.md <ID>' -- home/hammerspoon` with the ID's **ASCII** hyphen (`HS2-2`; the notes print `HS2‑2` with U+2011) finds the sites; the row's "Workaround in place" cell names them. Remove the workaround and its comment.

Don't act on, only report: §4 decisions that became unblocked, and new APIs the config could adopt.

Conventions (see `.agents/AGENTS.md` → Hammerspoon 2): comments keep only the *why* plus the notes ID; omit optional callback slots instead of passing `null` (HS2‑2); no `globalThis`/`module.exports` pins — since 0.0.14 running objects keep their callbacks alive, so older "pin it on `globalThis`" advice is obsolete; `== null` for missing objects; `hs.ax.on()` takes raw names via `hs.ax.notificationTypes` (AX‑1); no `off()` from `didTerminate` (AX‑2).

Verify each edited file: `node --check <file>`, kickstart, re-run step 3's checks (one process, IPC answers, no error/fault lines, expected `activeObjects`), then exercise the changed path. Paths with side effects (Hyper+O files into OmniFocus, `minimon` MQTT publishes, Mail scripts) — ask the user to trigger them rather than invoking them yourself.

## 6. Update the notes

`upstream-issues.md`, keeping its existing shape:

- **Baseline paragraph**: new version (`0.0.18+3` style), 8-char hash, commit date, `== origin/main`, install/relaunch date and time; move the old hash with its date to the front of "Earlier baselines".
- **Rows**: a fix becomes `` `fixed upstream` in <tag> (`<sha>`, #PR) and **installed** ``, old behaviour rewritten as "Through <version> …", live evidence added, row kept (see HS2‑1, TIMER‑1). Partially addressed → stays `open` with what changed. Fix stale file/line citations the diff moved.
- **HS2 API notes**: add behaviour changes that touch the config; correct anything the API diff contradicts.
- **§3**: drop newly ported modules from P‑6 / rewrite the gap. **§4**: `~~item~~ — done <date>` for settled decisions; note newly unblocked ones.
- **Log**: append one entry — ``- <date> — reviewed `BASE..NEW` (N commits; tags) and installed it …``, then: fixed items (or **Nothing on the open list is fixed.**); changed-but-not-fixed items and why; unchanged paths ⇒ which IDs "stand as recorded"; new behaviour that touches the config; unused new features in one sentence; live result after relaunch (process count, error/fault lines).
- Typography: dates and IDs in the notes use U+2011 non-breaking hyphens (`2026‑11‑22`, `HS2‑2`) — copy one from the file; hashes are 8 chars in backticks. Code comments use ASCII (`upstream-issues.md HS2-2`), so `git grep` the ASCII form.

`upstream-issue-drafts.md`: delete drafts for fixed items, refresh changed evidence, move items now covered by an upstream issue/PR to "Not listed", and update the "Checked … against" header line if you re-searched issues.

`.agents/AGENTS.md` (tracked): the Hammerspoon 2 paragraph records the installed build ("installed <date> from a local build of `<sha>`, <version>"); update it. Raise the stated minimum only when the config starts depending on newer API, and say why.

## 7. Report

Table `ID | before | after | evidence` for every item whose status changed or whose source was touched; then config edits (files, why), decisions for the user (§4, adoptable APIs), and anything not verified live. Leave committing to the user unless asked; tracked changes are limited to `home/hammerspoon/*.js` and `.agents/AGENTS.md`.
