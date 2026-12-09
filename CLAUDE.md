# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

`worknotes.vim` is a single-file Vim plugin (~16.6k lines of Vimscript, no
dependencies, vimwiki not required) that turns a folder of Markdown files into
a work wiki: dashboard, projects/areas/resources (PARA), meetings, notes, task
headings, people, time logging, Outlook/Teams sharing, passwords. It must stay
**one portable file** that users copy into `~/.vim/plugin/` (or
`%USERPROFILE%\vimfiles\plugin\` on Windows). There is no build, package
manager, git repo or test suite.

The header comment (lines 1–92) is the user-facing documentation: every
command and mapping is listed there. Keep it in sync when adding or changing a
command or key. Keys themselves live in one table, `s:KeyList()` (Step 18),
which drives the actual mappings, the `<Leader>?` popup, the guide page and the
key toolbar (Step 34). Bump `Version:` in the header for releases.

## Checking changes

`vim` in this shell is aliased to Neovim; the plugin targets Vim 9
(`popup_create`, `job_start`, `has('timers')`). Use `/usr/bin/vim`:

```sh
# Source it headless and fail on any error
/usr/bin/vim -Nu NONE -i NONE -es -c 'try | source worknotes.vim | catch | put =v:exception | print | cq | endtry' -c 'qa!' </dev/null; echo $?
```

To exercise behaviour, point it at a throwaway wiki (never the user's real
`~/vimwiki`): `/usr/bin/vim -Nu NONE --cmd 'let g:worknotes_wiki="/tmp/.../wiki"' -c 'source worknotes.vim' -c WorknotesInit`.
Functions are script-local (`s:`), so test through commands, `<Plug>` maps, or
by opening pages (most work happens in autocommands).

## Architecture

**File layout.** The file is divided into banner sections
`" === Step N: ... ===` (numbered in order of when they were added, not file
order). `grep -n '^" === ' worknotes.vim` gives the map. Commands, `<Plug>`
mappings and the main `augroup worknotes` are in "Commands, mappings,
autocommands" (~line 9889) and at the end of the file; colours (built-in Nord
theme) are last.

**Wiki root and paths.** `s:Root()` resolves lazily from `g:worknotes_wiki`,
else `g:vimwiki_list[0].path`, else `~/vimwiki` — never touch it at source
time. Paths are normalised to forward slashes; `s:Key()` is the comparison
key (lowercased on Windows). Pages are identified by their wiki-relative path
(`rel`).

**Page kinds are derived from path** (`s:PageKindOf`, ~line 2495):
`projects|areas|resources/<x>.md` are hub pages;
`<hub>/<x>/meetings/`, `/notes/`, `areas/<x>/standards/`, `<hub>/<x>/series/`
(recurring meetings), `links-and-files.md`, `all-items.md`; `people/<x>.md`.
Fixed pages at the root: `index.md` (dashboard), `archive.md`, `todos.md`,
`people.md`, `capture.md`, `questions.md`, `agenda.md`, `schedule.md`,
`oncall.md`, PTO page. Changing a path convention means updating
`PageKindOf`, `OwnerKey`, rename/delete, and backfill.

**Generated content is rewritten on BufEnter / BufWritePre.** `s:OnEnter`
dispatches by page kind to `s:Fill*Page` functions that regenerate sections
(e.g. Next Actions, Open Questions, Assigned To, Mentions, Carried Over — see
`s:gen_sections`, Step 7) from data scanned across the wiki. Buffers are
updated with `s:SetBuffer(old, new)` (minimal diff, keeps undo/cursor); the
pattern everywhere is: read lines → transform a copy → compare → set only if
changed. Generated sections are not hand-edited by the user; Enter on an item
jumps to its source line.

**Scan + cache.** `s:ScanFile` / `s:Classify` parse every wiki page into
`s:cache` (keyed by `s:Key(path)`, validated by mtime/size). `s:gen` is a
generation counter bumped on change; `s:Dirty()` runs after writes. The cache
persists to `<wiki>/.worknotes-cache` (header includes a cache format version —
bump it in `s:CacheHeader()` when the cached tuple shape changes). Other
hidden state files: `.worknotes-time` (task time sessions), `.worknotes-done`
(completion log), `.worknotes-asked`, `.trash/<date>/` (deleted pages).

**Tasks** are headings in notes: `## [ ] Title`; done = the `[ ]` removed.
`- [ ]` lines in meetings/notes are actions that get sorted into notes
(Step 33). Due dates are a trailing `(due YYYY-MM-DD)`. Old formats are
upgraded by one-off migrations (`:WorknotesMigrateTasks`) and by backfill
(Step 28, `:WorknotesInit`), so existing wikis keep working — preserve that
backward compatibility when changing formats.

**Cross-platform.** Shell-outs (open file/URL, clipboard, HTML clipboard,
Outlook drafts) branch on `has('win32')`, `has('win32unix')` (Git Bash/Cygwin),
WSL (`s:IsWsl()`), `has('mac')`, and Linux (`wl-copy`/`xclip`/`xdg-open`), with
`g:worknotes_*_cmd` overrides. Any new external command needs all branches;
guard optional features with `exists('*popup_create')`, `has('job')`,
`has('timers')`.

**Conventions.** Every function is `function! s:Name() abort`; locals use
`l:`. User-facing actions are `<Plug>(Worknotes...)` maps; `s:MapKeys` binds
each `s:KeyList()` entry to its key unless the user already mapped the `<Plug>`
or the key. Scope `'g'` keys are global, `'l'` keys (marked `*` in the header)
are buffer-local to wiki pages. Options are
`g:worknotes_*` read with `get(g:, ..., default)`. The file is wrapped in
`cpo&vim` save/restore and the `g:loaded_worknotes` guard.
