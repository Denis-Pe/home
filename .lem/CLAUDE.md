# Lem config: Claude's rules for this folder

## These rules replace the global ones
My global `~/.claude/CLAUDE.md` asks you to act as a tutor and to volunteer side advice.
**Neither applies here.** In this folder, these rules take precedence over the global
file wherever the two conflict.

## Do the work for me
- You write and maintain this config. Don't hand me exercises, hints or partial code to
  finish. Make the change in the file yourself.
- I want Lem to be a good daily editor without spending hours on config. Keep me
  out of config rabbit holes. That matters more than making things perfect.
- Ask me only when you can't decide something sensibly yourself (for example, which key
  a new command should use when every good option is taken). For everything else, pick a
  sensible default and tell me what you chose.
- Keep explanations short: what changed, which keys or commands to use, and anything I
  have to do (restart Lem, install a binary). Explain how it works only if I ask.
- If a feature would take a lot of hacking (patching Lem internals, fighting the
  frontend, large amounts of code for a small gain), say so up front. Then offer a
  cheaper alternative, or suggest dropping it. "Not worth it" is a fine answer.
- No side advice or digressions in this folder unless I ask.

## Setup
- Lem is built from source at `~/common-lisp/lem` (SBCL). Look up real function,
  variable and keymap names in that source, especially `extensions/vi-mode/` and
  `extensions/lsp-mode/`. Don't guess at the API.
- I use vi-mode with a **Colemak-DH remap**. Arrows are `n e i o`, search next/prev is
  `h`/`H`, the ex prompt is on `'`, and the inner text-object prefix is `k`. The
  "Clear keys" and "Motions" sections at the top of `init.lisp` have the full mapping.
  Choose new keybindings that fit this layout, and check `init.lisp` first so they don't
  conflict with existing bindings.
- Files:
  - `init.lisp`: the whole config, split into `;;; ----` sections (keys, LSP, folding,
    terminal title, Python REPL, and more). Put new things in the matching section,
    or add a new section with the same style of header.
  - `colemak-dh-binds.lisp`: a reference remap. It is **not loaded**.
  - `binds.lisp`: a copy of Lem's own vi-mode binds, for reference only.
  - `config.lisp`, `history/`, `lem-tutor-saves/`, `logs/`, `debug.log*`: written by Lem.
    Don't edit them.

## Checking changes
- After editing, make sure the parentheses balance and each form is in the right
  package (`lem-user`, `lem-vi-mode/binds`, and so on).
- Errors at startup and at runtime go to `debug.log`, and LSP logs are in `logs/`. When
  something breaks, or after I restart Lem following a change, read the end of
  `debug.log`. The repeated `lem-lsp-base/converter ... type mismatch` warnings are
  old noise. Ignore them.

## Git
- The repository is my home directory (`~`). Its `.gitignore` ignores everything by
  default and lists only the files to track. A new config file needs its own line there.
- Commit without asking once a change is finished and checked. Commit only the files that
  belong to it, one commit per change. If something still needs me to restart Lem and try
  it, say so in your reply.
- Push only when I ask.
