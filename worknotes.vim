" worknotes.vim - a Markdown work wiki in Vim: dashboard, projects, meetings, people
" Needs nothing else (vimwiki not required). Wiki folder: g:worknotes_wiki
" (default ~/vimwiki; an old g:vimwiki_list setting is still read).
" Single portable file. Copy to ~/.vim/plugin/ or %USERPROFILE%\vimfiles\plugin\
" Version: 0.72.0
"
" Commands
"   :WorknotesInit      create <wiki>/index.md (the dashboard) if missing; give
"                       older pages the fields newer versions add
"   :WorknotesArchive   in index.md: move the P/A/R line under the cursor to archive.md
"   :WorknotesRestore   in archive.md: move the line under the cursor back to index.md
"   :WorknotesNew [kind [name]]  create a Project/Area/Resource (prompts if omitted)
"   :WorknotesMeeting [title [when]]  create a meeting (off a project page: asks which)
"   :WorknotesNote [title]       create a topic note page (off a project page: asks which)
"   :WorknotesPTO       open pto.md: holidays, time off, sick time and their codes
"   :WorknotesOnCall    open oncall.md, the on-call schedule (paste the Excel sheet there)
"   :WorknotesMigrateTasks  turn old task pages into task headings in notes, and sort
"                       every meeting's open actions into its Quick Capture note
"   :WorknotesDuplicateTasks  list open tasks that are twice in one project or
"                       area (left by an older migration), to delete the extra copy
"   :WorknotesTimeLog   open .worknotes-time, every task session (to fix one)
"   :WorknotesToolbar   the key toolbar (a wiki page's status line) off / on;
"                       let g:worknotes_toolbar = 0 keeps it off
" Tasks are headings of notes: '## [ ] Title'; done = the '[ ]' taken out.
" Mappings (Vim's grammar: n new, g go, y copy out, p bring in; * = on wiki
" pages only, the rest work anywhere; <Leader>? lists them all)
"   <Leader>np          new Project/Area/Resource
"   <Leader>nm          new Meeting, now (a date / time after the title plans one); off a
"                       project or area page it asks which one
"   <Leader>nM          new recurring Meeting series: title and schedule
"   <Leader>na          new task: on a note a task heading (a '- [ ]' line becomes one);
"                       in a meeting: sort the action into a note; else Quick Capture
"   <Leader>nn          new Note (in a meeting/note: linked from the line or selection)
"   <Leader>ns *        new Standard (on an area page)
"   <Leader>ng          new group (@ITTeam) of people
"   <Leader>nc          new capture: a task (or question?) into capture.md, to file later
"   <Leader>nr *        new reply: answer the question under the cursor
"   <Leader>nd *        new due date for the task under the cursor (thu, +3, 11-19, a
"                       date); it shows as (due 2026-11-19) at the end of the task
"   <Leader>nt *        new time log today on the task under the cursor: a popup asks
"                       the start (back to the end of the last thing today; Enter =
"                       now; a digit types 14:30 45m), then how long; ticking the task
"                       done ends it. Sessions are kept in <wiki>/.worknotes-time
"   <Leader>nT *        new table (Tab / Shift-Tab / Enter move between cells); Visual:
"                       the lines become a table. Cells pasted from Excel, Word or a
"                       web page become a table by themselves
"   <Leader>nf *        new ``` code block (Visual: around the lines); code or a log
"                       pasted in gets one by itself
"   <Leader>nS *        new ### subsection at the end of the section the cursor is in
"   <Leader>gh/gt/gp    go to the dashboard / All Todos / People (also <Leader>ww: home)
"   <Leader>gc          go to Capture: what you captured, to file with <Leader>m
"   <Leader>gr          go to this week's time report (:WorknotesTimeReport [date])
"   <Leader>gs          go to a work summary: standup day / week / month / year (:WorknotesSummary)
"   <Leader>gq          go to all open questions, oldest first (:WorknotesQuestions)
"   <Leader>ga          go to the agenda: the workdays ahead, to prepare (:WorknotesAgenda)
"   <Leader>gA/gS       go to the Archive / the Schedule (each day's Today, kept)
"   <Leader>gO/gT       go to On Call / PTO (:WorknotesOnCall, :WorknotesPTO)
"   <Leader>gn          go to the meeting or task on now; nothing on: pick task(s) to start
"   <Leader>gP          go to Passwords: logins in an encrypted file (g:worknotes_passwords,
"                       default ~/.pass); o opens the URL, u / p copy username / password,
"                       n / e a new / edited login in a form (Ctrl-G generates a password),
"                       c changes a password: the old one is kept (O copies it) until c
"                       again confirms the new one worked (or puts the old one back)
"   <Leader>gu *        go up: meeting/note -> project/area -> dashboard
"   <Leader>gf *        go to the page's files folder (g:worknotes_files_dir)
"   <Leader>e           edit any page by name
"   <Leader>f *         follow: label everything Enter can open; type a label to open it
"   <Leader>i *         insert in a section: label them, type one to write at its end
"   <Leader>= *         re-wrap the page (or selection) at 80 columns (:WorknotesRewrap)
"   <Leader>yA *        yank a section (or selection) for AI - people hidden
"   <Leader>yT *        yank a section (or selection) for Teams / Word / email (formatted)
"   <Leader>yt *        yank the table under the cursor for Word, Outlook or Excel
"   <Leader>ts *        sort the table by the column under the cursor; again: the other
"                       way (:WorknotesSortTable[!] [column number or header])
"   <Leader>tl/tc/tr *  align the table column under the cursor left / center / right
"                       (:WorknotesAlignColumn left|center|right)
"   <Leader>yO *        share the page (or the selection): an Outlook email draft in the letterhead
"   <Leader>pA *        put the real names back for the aliases of today's AI copies
"   <Leader>pO          import Outlook calendar files from <files>/uploads/
"   <Leader>pl *        put a link to a note or file of the project under ## Links
"   <Leader>pS *        put a project's shared (synced SharePoint) folder in: a note per folder
"   <Leader>m *         move / link: projects, areas, resources; a meeting; a capture;
"                       in a task of a note: the task to another note; on a '- [ ]'
"                       line in a meeting or note: that action, to another project
"   <Leader>a *         archive (in index.md) / restore (in archive.md)
"   <Leader>cc / dd *   rename / delete the page (delete keeps it in <wiki>/.trash/<date>/);
"                       dd on a dashboard Today row cancels that meeting or task session
"   <Leader>ct *        change the time of today's session of the task under the cursor
"                       (or its row in the dashboard's Today): the same popup as nt
"   <Leader>/           search the wiki (results in the quickfix list)
"   <Leader>?           popup listing all worknotes keys
"   ]m  [m              next / previous meeting (on a meeting page)
"   Remap any of them through <Plug>(Worknotes...), e.g. <Plug>(WorknotesCopyAI)

if exists('g:loaded_worknotes') || &compatible
  finish
endif
let g:loaded_worknotes = 1

let s:save_cpo = &cpo
set cpo&vim

" ============================================================================
" === Shared helpers ===
" ============================================================================

" Wiki root, resolved lazily (never touch vimwiki at source time).
" No trailing separator, forward slashes.
function! s:Root() abort
  if !exists('s:root')
    let l:p = '~/vimwiki/'
    if get(g:, 'worknotes_wiki', '') !=# ''
      let l:p = g:worknotes_wiki
    elseif exists('g:vimwiki_list') && type(g:vimwiki_list) == type([])
          \ && !empty(g:vimwiki_list) && has_key(g:vimwiki_list[0], 'path')
      let l:p = g:vimwiki_list[0].path
    endif
    let s:root = substitute(s:Slash(fnamemodify(expand(l:p), ':p')), '/\+$', '', '')
  endif
  return s:root
endfunction

function! s:Slash(path) abort
  return substitute(a:path, '\\', '/', 'g')
endfunction

" Comparison key for a path: absolute, forward slashes, lowercase on Windows.
function! s:Key(path) abort
  let l:k = s:Slash(fnamemodify(a:path, ':p'))
  return (has('win32') || has('win64')) ? tolower(l:k) : l:k
endfunction

function! s:Path(name) abort
  return s:Root() . '/' . a:name
endfunction

" Read a file as lines, remembering whether it uses CRLF endings.
function! s:ReadLines(path) abort
  if !filereadable(a:path)
    return [[], 0]
  endif
  let l:raw = readfile(a:path, 'b')
  if !empty(l:raw) && l:raw[-1] ==# ''
    call remove(l:raw, -1)
  endif
  let l:crlf = !empty(l:raw) && l:raw[0] =~# '\r$'
  return [map(l:raw, 'substitute(v:val, ''\r$'', "", "")'), l:crlf]
endfunction

function! s:WriteLines(path, lines, crlf) abort
  let l:out = a:crlf ? map(copy(a:lines), 'v:val . "\r"') : a:lines
  call s:WriteFile(l:out, a:path)
endfunction

" Replace the current buffer's lines (a:old) with a:new, touching only what changed.
function! s:SetBuffer(old, new) abort
  if len(a:old) == len(a:new)
    for l:i in range(len(a:new))
      if a:new[l:i] !=# a:old[l:i]
        call setline(l:i + 1, a:new[l:i])
      endif
    endfor
  else
    call setline(1, a:new)
    if line('$') > len(a:new)
      " 'report' high: no 'N fewer lines' message
      let l:report = &report
      set report=99999
      silent execute 'keepjumps ' . (len(a:new) + 1) . ',$delete _'
      let &report = l:report
    endif
  endif
endfunction

"Buffer number of a loaded buffer for a:path, or 0.
function! s:BufFor(path) abort
  let l:k = s:Key(a:path)
  for l:b in getbufinfo({'bufloaded': 1})
    if l:b.name !=# '' && s:Key(l:b.name) ==# l:k
      return l:b.bufnr
    endif
  endfor
  return 0
endfunction

" Leaving a modified wiki page (another buffer or window, or Vim loses
" focus): save it, so nothing is left unsaved (g:worknotes_autosave = 0:
" off). Not scratch, read-only or unmodifiable buffers. Leaving saves a
" moment later (a timer), so :q! / :bd! / :bw!, which leave before they
" throw the changes away, find nothing left to save.
function! s:AutoSaveable(buf) abort
  return get(g:, 'worknotes_autosave', 1) && bufloaded(a:buf) && getbufvar(a:buf, '&modified')
        \ && getbufvar(a:buf, '&buftype') ==# '' && !getbufvar(a:buf, '&readonly')
        \ && getbufvar(a:buf, '&modifiable') && s:InWiki(fnamemodify(bufname(a:buf), ':p'))
endfunction

function! s:AutoSave(leaving) abort
  let l:buf = bufnr('%')
  if get(s:, 'autosaving', 0) || !s:AutoSaveable(l:buf)
    return
  endif
  if !a:leaving
    call s:AutoSaveBuf(l:buf)
  elseif has('timers')
    let s:autosave_bufs = add(get(s:, 'autosave_bufs', []), l:buf)
    call timer_start(0, {-> s:AutoSaveLater()})
  endif
endfunction

function! s:AutoSaveLater() abort
  let l:bufs = uniq(sort(get(s:, 'autosave_bufs', []), 'n'))
  let s:autosave_bufs = []
  for l:b in l:bufs
    if s:AutoSaveable(l:b)
      call s:AutoSaveBuf(l:b)
    endif
  endfor
endfunction

" Save buffer a:buf as :update would (BufWritePre syncs it): in a window
" showing it, else briefly in this one (no other autocommands).
function! s:AutoSaveBuf(buf) abort
  let s:autosaving = 1
  try
    let l:wins = win_findbuf(a:buf)
    if a:buf == bufnr('%')
      silent! update
    elseif !empty(l:wins)
      call win_execute(l:wins[0], 'silent! update')
    else
      let l:view = winsaveview()
      let l:here = bufnr('%')
      execute 'noautocmd silent keepalt keepjumps hide buffer ' . a:buf
      try
        silent! update
      finally
        execute 'noautocmd silent keepalt keepjumps hide buffer ' . l:here
        call winrestview(l:view)
      endtry
    endif
  catch
    " e.g. in the command-line window: left for the next time.
  finally
    let s:autosaving = 0
  endtry
endfunction

"Open a page. From a vimwiki buffer, go through vimwiki so the current spot
" is pushed on its back-link list and <BS> returns here.
" Before jumping away from a modified page: save it like vimwiki would
" ('autowriteall', which also syncs its ticks via BufWritePre), or at least
" push its ticks to their sources so the next page shows them.
function! s:BeforeLeave() abort
  if !&modified || !s:InWiki(expand('%:p'))
    return
  endif
  if &autowriteall || &autowrite || get(g:, 'worknotes_autosave', 1)
    silent update
    return
  endif
  let l:rel = s:RelOf(expand('%:p'))
  let l:kind = s:PageKind(l:rel)
  if l:kind =~# '\C^\%(project\|area\|resource\)$'
    call s:SyncProject()
  elseif l:kind ==# 'person'
    call s:SyncPerson()
  elseif l:kind ==# 'series'
    call s:SyncSections('\C^## \%(Open Actions\|Open Items\)\s*$')
  elseif l:kind ==# 'meeting'
    call s:SyncSections('\C^## Carried Over\s*$')
  elseif l:rel ==# 'todos.md'
    call s:SyncTodos()
  endif
endfunction

" Open a page, remembering where we were (Backspace comes back).
function! s:OpenPage(path) abort
  call s:BeforeLeave()
  if expand('%:p') !=# ''
    " (list[-99 :] would be empty for a shorter list: trim from the front instead)
    let w:worknotes_back = add(get(w:, 'worknotes_back', []), [expand('%:p'), getpos('.')])
    if len(w:worknotes_back) > 100
      call remove(w:worknotes_back, 0, len(w:worknotes_back) - 101)
    endif
  endif
  call mkdir(fnamemodify(a:path, ':h'), 'p')
  silent execute 'hide edit ' . fnameescape(a:path)
endfunction

" Backspace: back to the page (and spot) before the last one opened.
function! s:GoBack() abort
  let l:stack = get(w:, 'worknotes_back', [])
  while !empty(l:stack)
    let [l:file, l:pos] = remove(l:stack, -1)
    if filereadable(l:file) || bufexists(l:file)
      call s:BeforeLeave()
      silent execute 'hide edit ' . fnameescape(l:file)
      call setpos('.', l:pos)
      return
    endif
  endwhile
  echom 'worknotes: nothing to go back to'
endfunction

" Edit a wiki file's lines through a function, whether or not it is loaded.
" Loaded + modified buffers are refused so we never clobber unsaved work.
" Returns 1 on success.
function! s:EditFile(path, Fn) abort
  let l:bn = s:BufFor(a:path)
  if l:bn > 0 && l:bn == bufnr('%')
    " The current buffer: edit it in place (unsaved edits included) and save.
    let l:old = getline(1, '$')
    let l:new = call(a:Fn, [copy(l:old)])
    if l:new !=# l:old
      let l:view = winsaveview()
      call s:SetBuffer(l:old, l:new)
      call winrestview(l:view)
    endif
    silent update
    return 1
  endif
  if l:bn > 0
    if getbufvar(l:bn, '&modified')
      echohl ErrorMsg | echom 'worknotes: save ' . fnamemodify(a:path, ':t') . ' first' | echohl None
      return 0
    endif
    let l:lines = getbufline(l:bn, 1, '$')
    let l:crlf = getbufvar(l:bn, '&fileformat') ==# 'dos'
  else
    let [l:lines, l:crlf] = s:ReadLines(a:path)
  endif
  let l:new = call(a:Fn, [copy(l:lines)])
  if l:new ==# l:lines && filereadable(a:path)
    return 1
  endif
  if s:InWiki(a:path)
    call s:DoneStamp(s:RelOf(a:path), l:lines, l:new)
  endif
  let l:lines = l:new
  call s:WriteLines(a:path, l:lines, l:crlf)
  " Same size within the same second would fool the mtime+size cache.
  if has_key(s:cache, s:Key(a:path))
    call remove(s:cache, s:Key(a:path))
  endif
  let s:gen += 1
  if l:bn > 0
    " Reload the unmodified buffer silently from disk.
    let l:ar = getbufvar(l:bn, '&autoread')
    call setbufvar(l:bn, '&autoread', 1)
    silent! execute 'checktime ' . l:bn
    call setbufvar(l:bn, '&autoread', l:ar)
  endif
  return 1
endfunction

" Line range [first, last] of the body under '## {name}' (-1s if missing); last is exclusive.
function! s:Section(lines, name) abort
  let l:h = index(a:lines, '## ' . a:name)
  if l:h < 0
    return [-1, -1]
  endif
  let l:e = l:h + 1
  while l:e < len(a:lines) && a:lines[l:e] !~# '\C^#'
    let l:e += 1
  endwhile
  return [l:h, l:e]
endfunction

" ============================================================================
" === Step 1: landing page (dashboard), todo count, archive ===
" ============================================================================

let s:par = ['Projects', 'Areas', 'Resources']
let s:footer = '[[archive|Archive]] | [[people|People]] | [[schedule|Schedule]] | [[agenda|Agenda]] | [[capture|Capture]] | [[pto|PTO]] | [[oncall|On Call]]'
let s:dash_order = map(['On Call', 'Today', 'Open Questions', 'Todos', 'Projects', 'Areas', 'Resources'],
      \ '[v:val, ''\C^## '' . v:val . ''\s*$'']')
let s:item_pat  = '\C^\s*[-*+]\s'
let s:todo_pat  = '\C^\s*\%([-*+]\|\d\+[.)]\)\s\+\[[ .oO]\]'
" A checkbox (any state) whose text starts with a date is a milestone, not a todo.
let s:checkbox_pat  = '\C^\s*\%([-*+]\|\d\+[.)]\)\s\+\[.\]\s*'
let s:milestone_pat = '\C^\s*\%([-*+]\|\d\+[.)]\)\s\+\[.\]\s\+\d\{4}-\d\d-\d\d\>'
let s:question_pat  = '\C^\s*[-*+]\s\+\%(\[.\]\)\@!.*?$'
" A decision: '! Text', or '- ! Text' as it comes out of a list.
let s:decision_pat  = '\C^\s*\%([-*+]\s\+\)\=!\s*\S'
let s:count_pat = '\C^- \d\+ open\>'   " pre-0.6 Todos line, upgraded on refresh
let s:archived_pat = '\C\s*(archived \d\{4}-\d\d-\d\d)$'
let s:itemcount_pat = '\s*(\d\+)$'

" --- init ------------------------------------------------------------------

function! s:Init() abort
  let l:f = s:Path('index.md')
  if !isdirectory(s:Root() . '/resources')
    call mkdir(s:Root() . '/resources', 'p')
  endif
  let l:had = filereadable(l:f)
  if l:had
    echom 'worknotes: ' . l:f . ' already exists'
  else
    call s:WriteFile([
          \ '# Home', '',
          \ '## On Call',
          \ '- Primary:',
          \ '- Secondary:',
          \ '- POD Reporter:', '',
          \ '## Todos',
          \ s:TodosLine(0), '',
          \ '## Resources',
          \ '- [[resources/worknotes-guide|Worknotes Guide]]']
          \ + (s:BarOn() ? [] : ['', s:footer]), l:f)
  endif
  " The guide is plugin-owned: always refreshed so it matches this version.
  call s:WriteFile(s:Guide(), s:Path('resources/worknotes-guide.md'))
  " An existing wiki: older pages get the fields this version adds.
  let l:msg = l:had ? s:BackfillAll() : ''
  execute 'edit ' . fnameescape(l:f)
  if l:msg !=# ''
    echom 'worknotes: ' . l:msg
  endif
endfunction

function! s:TodosLine(n) abort
  return '- [[todos|All Todos]] (' . a:n . ')'
endfunction

" The user guide (resources/worknotes-guide.md). Keep in step with features.
" Note: no line may start with a checkbox, or it would count as a todo.
function! s:Guide() abort
  return [
        \ '# Worknotes Guide', '',
        \ 'How the worknotes plugin works. This page is rewritten by `:WorknotesInit`',
        \ 'to match the installed version, so do not edit it.', '',
        \ 'After an update, run `:WorknotesInit` once: older pages get what newer versions add',
        \ '(`Role:`, `Manager:` and `Email:` on people; an empty `Time Code:` on areas, and on projects',
        \ 'with no code from their area either; the `Project:` / `Area:` line on meetings, notes, series',
        \ 'and tasks; sections from older versions). It never changes a value, skips pages with unsaved',
        \ 'changes, and says how many projects and areas still need a time code.', '',
        \ '## The Dashboard ([[/index|Home]])',
        \ '- **On Call** - this week''s names from [[/oncall|On Call]] (see On Call below); until that',
        \ '  page has a schedule, edit the Primary, Secondary and POD Reporter names by hand.',
        \ '- **Open Questions** - the 5 oldest unanswered questions (`g:worknotes_dash_questions`), each',
        \ '  with its age, and a link to [[/questions|All Questions]] (see Open Questions below).',
        \ '- **Todos** - a link to [[/todos|All Todos]] with the wiki-wide open count.',
        \ '- **Projects / Areas / Resources** - your PARA lists, kept in alphabetical order.',
        \ '- Every link ends with its open todo count, e.g. `(3)`, all lined up in one column.',
        \ '- **Archive** - archived items live on [[/archive|Archive]] (`<Leader>gA`), off the dashboard.',
        \ '- Counts refresh whenever you open or save the dashboard.', '',
        \ '## Key Toolbar',
        \ '- The status line of a wiki page shows keys to learn, with the letter to type underlined:',
        \ '  `Space g  Home  Todos ...` reads `Space g h`, `Space g t`, ... Keys after `Shift` take',
        \ '  Shift on that letter (`Space g Shift-a` = `<Leader>gA`). A key whose letter is not in its',
        \ '  word is shown in front of it (`dd Delete`).',
        \ '- On the dashboard: the pages to go to (Home, Todos, Agenda, People, Questions, Capture, Now,',
        \ '  Report, Summary; Shift: Archive, Schedule, On Call, PTO, Passwords), then the dashboard''s own',
        \ '  keys. On any other page: the keys that work there (as On This Page in `<Leader>?`) and Home.',
        \ '- A narrow window drops keys from the end; other windows show the page title.',
        \ '- `:WorknotesToolbar` turns it off for the session, `let g:worknotes_toolbar = 0` in your',
        \ '  vimrc for good. While it is off the dashboard ends with a line of links to those pages.', '',
        \ '## Todos',
        \ '- Any vimwiki checkbox is open unless it is done or rejected (dated ones are milestones):',
        \ '  `[ ]` `[.]` `[o]` `[O]` are open; `[X]` and `[-]` are not.',
        \ '- Not counted: the dashboard, the todo list, the archive page, and archived pages.', '',
        \ '## All Todos ([[/todos|All Todos]])',
        \ '- Every open todo in the wiki, grouped as Projects, Areas, Resources, then other pages',
        \ '  (diary newest first). Each page heading links to the page.',
        \ '- Generated: rebuilt when you open it or the dashboard. Do not edit it - changes',
        \ '  are overwritten - except ticks, which go back to the todo''s page when you save.',
        \ '- Lists exactly what the dashboard count counts.', '',
        \ '## Creating a Project, Area, or Resource',
        \ '- Press `<Leader>np`, then `1` Project, `2` Area or `3` Resource, then type the name.',
        \ '- The page is created in `projects/`, `areas/` or `resources/` (lowercase, dashes),',
        \ '  linked on the dashboard in alphabetical order, and opened.',
        \ '- `Esc` or an empty name cancels. Names cannot contain `[`, `]` or `|`.',
        \ '- Scriptable: `:WorknotesNew project Budget 2027`.',
        \ '- Time codes: a project or area asks for its `Time Code:` (the code you book time to; it',
        \ '  sits in the page''s header and can be edited there). A project in an area may take the',
        \ '  area''s code (Enter). Until every project and area has one, the dashboard''s Today lists',
        \ '  those without.', '',
        \ '## Project Pages',
        \ '- New projects start with: Description, Open Questions, Next Actions, Milestones,',
        \ '  Decisions, Notes, Meetings, Links.',
        \ '- Open Questions, Next Actions, Milestones and Decisions are generated from the',
        \ '  project''s meetings and notes - do not type in them, edit the source instead.',
        \ '  They refresh when you open or save the project page.',
        \ '- Each generated line ends with a hidden link to its source. Enter on the line opens the',
        \ '  source at that line; Backspace comes back. Enter elsewhere works as usual.',
        \ '- `## Links` is yours to write in. `## Files` (generated) lists the project''s own folder.',
        \ '  Links and files stay on the page they belong to: a meeting''s or note''s are on that',
        \ '  page only, not gathered on the project.',
        \ '- Notes and Meetings list the project''s note pages (A-Z) and meeting pages (newest',
        \ '  first); they follow the folders, so deleted pages drop off.',
        \ '- Generated sections only appear when they have something in them.',
        \ '- Open Questions and Decisions show the newest 10 (`g:worknotes_list_limit`; 0 = all). When',
        \ '  there are more, a `+ N more` link opens the hub''s All Items page.',
        \ '- Meetings shows each series once, then this week''s and last week''s meetings (newest first)',
        \ '  under a heading per week (`### Mon 2026-11-16 -- Sun 2026-11-22`). `All Meetings (N earlier)`',
        \ '  opens All Items, which lists every week.',
        \ '- `## Next Actions (N)` and the dashboard `(N)` = open actions in meetings and notes.',
        \ '  Nothing typed on the project page itself counts: saving a page with a task typed on',
        \ '  it says so.', '',
        \ '## Areas',
        \ '- Ongoing responsibilities. New areas start with `## Description` and `## People`',
        \ '  (yours to write).',
        \ '- `## Standards` lists the area''s standard pages (A-Z). `<Leader>ns` on an area page',
        \ '  creates one (`areas/<area>/standards/<title>.md`), in the same format as a note.',
        \ '- Like projects, areas get meetings (`<Leader>nm`), notes (`<Leader>nn`) with their tasks,',
        \ '  two-way sync, Links, Files and a files folder, and the same generated sections:',
        \ '  Open Questions, Next Actions, Milestones, Decisions, Notes, Meetings.',
        \ '- `## Projects` lists the active projects linked to the area, with their open counts.',
        \ '- Link a project to an area when you create it (Tab completes area names), or with',
        \ '  `<Leader>m`: on a project page pick its area (empty removes the link); on an area page',
        \ '  pick a project to link. Only existing areas and projects can be chosen.', '',
        \ '## Resources',
        \ '- Topics you collect reference material on. New resources start with `## Description`',
        \ '  and `## Key Points` (yours to write).',
        \ '- Notes (`<Leader>nn`) and their tasks, Links, Files and the generated sections work as on',
        \ '  projects and areas (no meetings).',
        \ '- `## Related` lists every page that links to the resource - mention it anywhere.',
        \ '- `<Leader>m` links pages: on a project 1) Area 2) Resource, on an area 1) Project',
        \ '  2) Resource, on a resource 1) Project 2) Area. Resources go on a `Resources:` line;',
        \ '  choosing one that is already linked unlinks it.', '',
        \ '## People',
        \ '- Mention someone as `@Name` (one word: letters, digits, . _ -) anywhere. Typing `@`',
        \ '  and a letter pops up known names; Tab/Shift-Tab pick, Enter accepts, or just keep',
        \ '  typing a new name.',
        \ '- Enter on `@Name` opens their page (`people/<name>.md`, created on first open):',
        \ '  `Role:` and `Email:` lines you fill in (an address becomes a mailto link: Enter',
        \ '  writes them an email), Open Actions (their open tasks), Meetings (those that list them',
        \ '  under `## Attendees`, newest first) and every other Mention, grouped by date, newest first.',
        \ '- `Manager: @Name` (type `@` for names) puts someone under their manager. The manager''s page',
        \ '  lists `## Direct Reports`; further down, `Org Chain: @Top > @Next` shows the line above.',
        \ '- External contacts (vendors, customers): a `Company: Dell` line instead of a manager. Their',
        \ '  `Role:` says what you go to them for.',
        \ '- A person''s company is their `Company:` line, else the domain of their address: `jane@acme-corp.com`',
        \ '  is Acme Corp (gmail, outlook and other free mail give none). `g:worknotes_companies =',
        \ '  {''pseg.com'': ''PSEG''}` names a domain; `g:worknotes_my_domain = ''pseg.com''` says which is yours',
        \ '  (else: the most common one).',
        \ '- [[/people|People]] (also linked from the dashboard) is by company: yours first, as the org',
        \ '  (everyone under their manager, then No Manager Set to fill in), then the other companies A-Z',
        \ '  as plain lists, No Company, and Groups. Each line has the role, open actions and the last',
        \ '  meeting with them (`met 2026-11-12`).',
        \ '- A task that starts with `@Name` is assigned to them: it shows under `## Assigned To`',
        \ '  (one list, by person) on project, area and resource pages and on All Todos.', '',
        \ '## Tasks',
        \ '- A task is a heading in a note that starts with `[ ]`: `## [ ] Draft the Launch Checklist`',
        \ '  (`##` to `####`). Everything under it up to the next heading of the same level is the',
        \ '  task: notes, links, a `- [ ]` checklist (its progress shows, e.g. `(1/3)`), and a',
        \ '  `Blocked: why` line right under the heading when it cannot go on (the standup lists it).',
        \ '- Only task headings are your tasks: they make Next Actions, All Todos, the counts, the',
        \ '  `<Leader>gn` picker. A `- [ ]` line elsewhere is a plain checklist, except one that starts',
        \ '  with `@Name`: that is delegated, and shows under Assigned To and on their page.',
        \ '- Done: take the `[ ]` out (Ctrl-Space on the heading does it). The heading stays, an',
        \ '  ordinary one; worknotes notes the day. Ctrl-Space on any heading of a note makes it a task.',
        \ '- `<Leader>na` on a note: a `- [ ]` line under the cursor becomes a task heading (its',
        \ '  sub-items its body), else it asks for a new task and puts it after the section you are in',
        \ '  (inside a task: as a sub-task, one level down). Elsewhere it asks the task and puts it in',
        \ '  the project''s Quick Capture note. `<Leader>m` in a task moves it to another note.',
        \ '- Enter on a task in Next Actions, All Todos or a person''s Open Actions opens its note at',
        \ '  the heading. Tick it there (and save) and the heading follows.',
        \ '- Meeting actions: a `- [ ]` you write in a meeting (not `@Name`) is sorted into a note.',
        \ '  When you `:w` the meeting a popup asks which note of the project or area each goes in',
        \ '  (letters pick, `n` a new note, `s` skips one, Esc the rest). It becomes a task heading',
        \ '  there with a `From` line, and the meeting keeps a link to it. Skipped ones are listed on',
        \ '  the dashboard''s Today and the project''s Next Actions (`Sort 2 actions`): Enter on that',
        \ '  line brings the popup back, as does Enter on the action itself.',
        \ '- Due dates: `<Leader>nd` on a task (in its body or on its heading, a delegated line, a line',
        \ '  of Next Actions or All Todos) asks when - `thu`, `tomorrow`, `+3`, `11-19` or',
        \ '  `2026-11-19`; `-` removes it - and writes `(due 2026-11-19)` at the end of its heading',
        \ '  (you can type that yourself too). Tasks overdue or due today are listed',
        \ '  on the dashboard''s Today, come first on All Todos and in the `<Leader>gn` picker, and are',
        \ '  in the standup; the Agenda shows each under its day. Milestones are separate: a',
        \ '  checkbox that starts with a date.',
        \ '- Older wikis: `:WorknotesMigrateTasks` turns task pages into task headings (in their',
        \ '  source note, else the project''s Quick Capture note) and sorts every meeting''s open',
        \ '  actions into Quick Capture; it lists what it moved on `reports/task-migration.md`.',
        \ '  `:WorknotesDuplicateTasks` lists any task an older version of it filed twice (a task',
        \ '  linked from two meetings), to delete the extra copy.', '',
        \ '## Writing in Meetings and Notes',
        \ '| Item      | Write it as                         | Shows up in                     |',
        \ '|-----------|-------------------------------------|---------------------------------|',
        \ '| Task      | `## [ ] Book room` (a note)         | Next Actions (open ones)        |',
        \ '| Action    | `- [ ] Book room` (a meeting)       | sorted into a note on :w        |',
        \ '| Delegated | `- [ ] @Sam book room`              | Assigned To, Sam''s page         |',
        \ '| Milestone | `- [ ] 2026-11-20 Budget approved`  | Milestones (all, by date)       |',
        \ '| Question  | `- Do we need a second vendor?`     | Open Questions (unanswered)     |',
        \ '| Decision  | `! Go with Vendor B`                | Decisions (all, newest first)   |',
        \ '',
        \ '- A question is answered once the line below it is indented deeper (your answer).',
        \ '- A checkbox ending in `?` is an action, not a question. In a note, `- [ ]` is a checklist.',
        \ '- A decision may sit in a list too: `- ! Go with Vendor B`.',
        \ '- Code is left alone: nothing in a ``` block is an action, question, decision or',
        \ '  @mention, and an `@Name` in `inline code` is not a person. `<Leader>nf` opens a ``` block',
        \ '  (Visual: around the selected lines), and code or a log you paste (three or more lines)',
        \ '  gets one by itself; `u` gives the plain paste back. Put commands in one: they do not wrap.',
        \ '- Write everything under `## Notes` as it comes up - the markers sort it. Enter after an',
        \ '  action starts another `- [ ] `; Backspace there makes it a plain `- `, and Backspace on',
        \ '  an empty `- ` clears the line.',
        \ '- Milestones are not todos: they are not counted and not on All Todos.',
        \ '- Put links (URLs, wiki pages) as bullets under the page''s `## Links` heading.', '',
        \ '## Files',
        \ '- Set a folder in your vimrc: `let g:worknotes_files_dir = ''~/Documents/WorknotesFiles''`.',
        \ '  (The wiki itself: `let g:worknotes_wiki = ''~/vimwiki''`, the default.)',
        \ '- Every project and note gets a matching folder there (created automatically),',
        \ '  e.g. `projects/budget-2027/notes/vendor-quotes/`. Meetings and tasks get none: they link',
        \ '  to the project''s notes and files instead.',
        \ '- `<Leader>gf` opens the current page''s folder in your file manager (on a meeting or task:',
        \ '  its project''s or area''s).',
        \ '- `<Leader>pl` on a meeting, note or task puts a link under its `## Links`: Tab completes the',
        \ '  project''s notes, the files in its folder and those in its notes'' folders (`Note/file`).',
        \ '  On a task, a note goes under its `## Notes` instead: the notes the task uses, in one list.',
        \ '  Prep material you come back to belongs in a note (`<Leader>nn` in a meeting makes one).',
        \ '- Notes have a generated `## Files` section listing their folder: Folders first, then one',
        \ '  subheading per file type, A-Z. Enter on a file opens it. A meeting or task folder from before',
        \ '  0.48 is still listed while it holds files; empty ones are removed.',
        \ '  In Git Bash''s Vim, worknotes opens file links (and `<Leader>gf`) with Windows Explorer.',
        \ '- Projects, areas and resources list their own folder the same way (not their notes'' files).',
        \ '- Without the setting, there are no folders and no Files sections.', '',
        \ '## Shared Folders',
        \ '- A team''s SharePoint / Teams folder can sit beside a project. Sync it first (Sync, or Add',
        \ '  shortcut to My files) so it is a folder on this computer; a link in the browser is not enough.',
        \ '- `<Leader>pS` on the project, area or resource page asks for that folder the first time (Tab',
        \ '  completes; a pasted `C:\...` path works) and keeps it as `Shared: <path>` in the header.',
        \ '- It makes one note per folder, e.g. `Shared: Design / Specs`, with `Folder:` and `Up:` lines and',
        \ '  a generated `## Shared Files`: its subfolders (links to their notes), then its files by type.',
        \ '  Enter on a file opens it (OneDrive downloads it then; listing never does). `## Notes` and',
        \ '  `## Links` are yours: write about the folder there.',
        \ '- Press `<Leader>pS` again to re-sync: only `## Shared Files` changes. New folders get notes; a',
        \ '  note whose folder is gone says so and keeps your notes. `<Leader>gf` on one opens its folder.',
        \ '- Limits: `g:worknotes_shared_depth` (3 levels below the top; deeper folders are only linked)',
        \ '  and `g:worknotes_shared_files` (2000 files per sync).', '',
        \ '## Meetings',
        \ '- Press `<Leader>nm` and type a title (Esc or empty cancels): the meeting starts now. On a',
        \ '  project or area page it is that one''s; anywhere else it first asks which (filled in with',
        \ '  the project or area of the page you are on: Enter takes it, Ctrl-U clears it).',
        \ '- A meeting started this way gets `Time:` now (30 minutes unless you add an end, e.g.',
        \ '  `Time: 09:40-10:25`), so it is on Today and in the time report.',
        \ '- To plan one, end the title with when: `Design Review 15:30`, `Design Review 2026-11-20`',
        \ '  or `Design Review 2026-11-20 15:30 1h`.',
        \ '- Creates `projects/<project>/meetings/<date>-<title>.md` with Attendees, Agenda,',
        \ '  Notes and Links, and opens it (actions go in Notes; meetings from before 0.54 keep',
        \ '  their Action Items section); the project''s Meetings list shows it',
        \ '  (newest first). Same title on the same day opens the existing one.',
        \ '- Action items count toward the project, and appear on All Todos as',
        \ '  `Project / Meeting`. Archiving a project hides its meetings'' todos too.', '',
        \ '## Recurring Meetings',
        \ '- `<Leader>nM` makes a recurring meeting: a title, then its Schedule; its series page',
        \ '  (`series/<title>.md`) opens for the Attendees and Standing Agenda.',
        \ '- `<Leader>nm` with a series'' title (Tab completes them) starts its meeting for today, or',
        \ '  for the date after the title.',
        \ '- Schedules: Daily, Weekdays, Weekly on Mon, Weekly on Mon, Thu, Every 2 weeks on Tue,',
        \ '  Monthly on 15, Monthly on first Monday - optionally followed by `at 10:00`.',
        \ '- A series page has Attendees and Standing Agenda (yours), and generated Open Questions,',
        \ '  Open Actions, Decisions, Attendance and Meetings. Choosing the series again (or `<Leader>nm` on the series page) starts',
        \ '  today''s meeting, pre-filled with Attendees, Agenda and a link to the previous one.',
        \ '- Each meeting of a series shows `## Carried Over`: open actions and questions from earlier',
        \ '  meetings (live; ticking syncs). The project/area lists a series as one line.',
        \ '- The dashboard''s `## Today` is the day''s schedule: today''s meetings - dated today or due by',
        \ '  schedule - and tasks you scheduled with `<Leader>nt`, one line per half hour, 08:00-16:30 on',
        \ '  weekdays (only what you have on weekends). Several things in one half hour stack; `|` means',
        \ '  the one above is still going; `...` skips unused time outside the day; untimed ones are',
        \ '  `Anytime`. The half hour now is in the heading colour, the ones already over are dimmed,',
        \ '  free lunch time (`g:worknotes_lunch`, [''12:00'', ''13:00'']; [] = none) in yellow.',
        \ '- Durations: `Time: 09:00-09:45` on a meeting, `Schedule: Weekly on Mon at 10:00-11:00` on a',
        \ '  series, `14:30-15:30` or `14:30 45m` for `<Leader>nt`; the Outlook import keeps the end.',
        \ '  No end means 30 minutes. Settings: `g:worknotes_day` ([''08:00'', ''17:00'']),',
        \ '  `g:worknotes_slot` (30), `g:worknotes_workdays` ([1, 2, 3, 4, 5], 0 = Sunday).',
        \ '  Ticking a task there (and saving) ticks it at its source. Each day''s schedule is kept in',
        \ '  `schedule/<date>.md`, listed on [[/schedule|Schedule]] (`<Leader>gS`).',
        \ '  Enter on a meeting not started yet creates it.',
        \ '- `<Leader>dd` on a Today row cancels it (after a y/N): a meeting gets `Status: Cancelled`',
        \ '  (it leaves Today and series attendance, and shows `(cancelled)` in meeting lists; delete',
        \ '  the line to undo); a task''s session leaves the time log.',
        \ '- Time on tasks: each time you work on a task is a line in `.worknotes-time` at the top of',
        \ '  the wiki (`:WorknotesTimeLog` opens it: date, time, note, task), so notes stay short.',
        \ '  Renaming a task heading, moving it (`<Leader>m`, or cut and paste to another note) or',
        \ '  renaming its note keeps its time. `(2h 15m)` on All Todos is the total.',
        \ '- `<Leader>nt` logs a session today in a popup. First the start: every quarter hour from',
        \ '  the end of the last thing today (a meeting or a session; none: the start of the day) up to',
        \ '  now (Enter = now); then how long, in 15-minute steps up to the next thing (Enter = all of',
        \ '  it). A digit types a time instead (`14:30`, `14:30-15:30`, `14:30 45m`); BS goes back a',
        \ '  step, Esc cancels. Tick the task done (and save) while its session runs and the session',
        \ '  ends then; start another task and the one still running ends where the new one starts. A',
        \ '  time that clashes with a meeting is refused (the popup says so and stays open).',
        \ '- `<Leader>ct` changes a session today: on its row in Today, or on the task (its heading or',
        \ '  line). The same popup, at the time it has now. In a bundle only that task moves.',
        \ '  `<Leader>dd` on its Today row removes it; other days: `:WorknotesTimeLog`.',
        \ '- `<Leader>gn` with nothing on now: pick task(s) to work on. Type labels to mark (again to',
        \ '  unmark), Space marks the chosen line, `/` filters, Enter goes on; then the start and how',
        \ '  long, as for `<Leader>nt` (lunch and under 5 minutes a task in yellow; BS back to the tasks).',
        \ '  The time is logged and the task opens.',
        \ '- Several tasks with the same time are a bundle of quick ones: tick each off as you finish',
        \ '  it and its time ends then (the rest go on from there); what is left unticked at the end is',
        \ '  shared. `<Leader>gn` opens the next unticked one.', '',
        \ '## Time Report',
        \ '- `<Leader>gr` (or `:WorknotesTimeReport 2026-11-20` for another week) opens the week''s',
        \ '  report, Monday to Sunday, in `reports/`; it is rebuilt each time it opens. Links at the top',
        \ '  go to the week before and after.',
        \ '- It counts meetings with a `Time:` (not cancelled) and task sessions (the time log), booked to',
        \ '  the `Time Code:` of their project or area (a project without one uses its area''s).',
        \ '  Things on at the same time share each minute evenly.',
        \ '- `## Submit` is what to enter, read off the clock: each weekday is the workday',
        \ '  (`g:worknotes_day`, 08:00-17:00, without lunch: 8.00), in quarter hours. Scheduled time is',
        \ '  on its code, every minute with nothing scheduled on the `Default Code:` set on',
        \ '  [[/pto|PTO]] - drop-ins and one-off talks need no logging. Time before 08:00, after 17:00,',
        \ '  at lunch or at weekends is not counted. `## Not Counted` lists what was left out.',
        \ '  `<Leader>yt` in a table copies it for Excel.',
        \ '- [[/pto|PTO]] (`<Leader>gT` or `:WorknotesPTO`; made with US holidays to edit on first use):',
        \ '  `Holiday Code:`, `Time Off Code:` and `Sick Code:` are the codes each kind books to;',
        \ '  `Default Code:` takes the time of a workday you didn''t log.',
        \ '  `## Holidays` rules like `Jan 1`, `last Mon of May`, `4th Thu of Nov + 1` or',
        \ '  `2026-12-24: Christmas Eve` repeat every year (Saturday dates move to Friday, Sunday to',
        \ '  Monday; `Observed: no` turns that off). `## Time Off` and `## Sick Time` take',
        \ '  `- 2026-12-28`, `- 2026-12-28 to 2026-12-31` or `- 2027-01-15 4h`. `## Dates` lists the',
        \ '  next 12 months. A holiday or a whole day off or sick is 8.00 on its code; time logged on',
        \ '  it goes to the other days. The report lists them under `## PTO`.',
        \ '  The page''s `>` box at the top explains the formats (rewritten on each open).', '',
        \ '## Agenda',
        \ '- `<Leader>ga` (or `:WorknotesAgenda`) opens [[/agenda|Agenda]]:',
        \ '  the next 10 workdays (`g:worknotes_agenda_days`), each with its meetings and task sessions,',
        \ '  like Today, and PTO in the day''s heading. Series meetings show even before their page exists:',
        \ '  Enter makes it, ready to prepare. A ' . nr2char(10003) . ' marks a meeting with notes (or a link to a note).',
        \ '- Import a lookahead from Outlook (see Calendar Import) to see the one-off meetings too.', '',
        \ '## Open Questions',
        \ '- `<Leader>gq` (or `:WorknotesQuestions`) opens [[/questions|All Questions]]: every unanswered',
        \ '  question in meetings, notes and capture, oldest first, each with its age and its page.',
        \ '  Ages of 14 days or more (`g:worknotes_question_days`) are yellow. `<Leader>nr` on a line',
        \ '  answers it in its page; Enter goes there.',
        \ '- A question''s age counts from the first time worknotes saw it (a meeting''s question from the',
        \ '  meeting''s date), kept in the hidden `.worknotes-asked` file; moving its page keeps the age,',
        \ '  rewording it starts again.', '',
        \ '## On Call',
        \ '- [[/oncall|On Call]] (`<Leader>gO` or `:WorknotesOnCall`) holds the on-call schedule, one row per',
        \ '  week. In Excel make a sheet with `Role` in the first cell, then one column per week headed',
        \ '  by its Monday (format the cells as yyyy-mm-dd), and one row per role (Primary, Secondary,',
        \ '  POD Reporter, ...) with names as First Last. Copy it and paste it on the page: it is',
        \ '  turned into one row per week under `## Schedule`; a pasted week replaces that week''s row.',
        \ '  The page''s `>` box at the top shows the sheet''s layout (rewritten on each open).',
        \ '- The dashboard''s `## On Call` shows the row for this week (it changes on Monday), with',
        \ '  names as @handles when a person page matches First Last. No row for this week: a reminder.', '',
        \ '## Work Summary',
        \ '- `<Leader>gs` then `w`, `m` or `y` (or `:WorknotesSummary month 2026-11-01`) opens a summary of',
        \ '  the week, month or year in `reports/`, rebuilt each time it opens, to copy into an AI chat',
        \ '  with `<Leader>yA` (names hidden) for your write-ups.',
        \ '- Per project or area (most activity first; no hours): its Description, tasks done,',
        \ '  milestones, decisions, notes changed and meetings, and the open tasks and questions. A week',
        \ '  has every line of the notes and meeting Notes; a month their top-level points; a year (for a',
        \ '  review) notes'' top-level points, series as one line each and one-off meetings by title.',
        \ '- `d` is the standup for today (`:WorknotesSummary day 2026-11-16` for another day): Yesterday',
        \ '  (the workday before: done, worked on, meetings with their top points and decisions, notes',
        \ '  written), Today (meetings with their start, tasks scheduled, milestones due) and Blocked',
        \ '  (open tasks whose `Blocked:` line says why, then your open questions to someone). No hours.',
        \ '- The page says how many words it has; over 40,000 (`g:worknotes_summary_words`) copy one',
        \ '  project''s section at a time.',
        \ '- A task counts as done on the day worknotes first saw it ticked (kept in `.worknotes-done`',
        \ '  at the top of the wiki): a task heading the day its `[ ]` went.', '',
        \ '## Groups',
        \ '- A group is written like a person (`@ITTeam`). `<Leader>ng` makes one: name, members (Tab',
        \ '  completes), lead and distribution-list email. Its page holds `Lead:`, `Members:` and `Outlook:`.',
        \ '- The group page lists Members (lead first), Open Actions, Meetings and Mentions of the group;',
        \ '  member pages show `Groups: @ITTeam (lead)`. Tasks starting with `@ITTeam` are assigned to it.',
        \ '- Imports tag `@ITTeam` when its distribution list is invited, even in big meetings.', '',
        \ '## Calendar Import (Outlook)',
        \ '- In Outlook: File > Save Calendar, pick the day, More Options > Detail: Full details. Save the',
        \ '  .ics into the `uploads` folder of `g:worknotes_files_dir` (created for you). The dashboard''s',
        \ '  Today shows it is waiting; `<Leader>pO` imports it and deletes the file.',
        \ '- Export again later the same day and re-import: only new meetings are added; meetings already',
        \ '  there keep your notes, with time and location updated if Outlook changed them.',
        \ '- A lookahead works too: Date Range "Next 7 days" (or Specify dates) makes the pages of the days',
        \ '  ahead, ready to prepare. A meeting Outlook moves to another day takes its page (and your',
        \ '  notes) along. Series attendance, the time report and summaries count only meetings up to today;',
        \ '  a hub''s series line shows the next one.',
        \ '- Each new meeting asks which project or area it goes to (Tab completes; a recurring one',
        \ '  asks once for its series). The answer is filled in with where a meeting of the same title',
        \ '  went last, so Enter takes it. Esc leaves the meeting for later: the file stays in uploads',
        \ '  and the next `<Leader>pO` asks again. Tentative, free and all-day items are skipped.',
        \ '- Wikis from before 0.38 have an Inbox area: the dashboard counts what is left in it, and',
        \ '  `<Leader>m` on a meeting line of the Inbox page moves that meeting. The empty Inbox goes.',
        \ '- Attendees become @people (you are left out). More than `g:worknotes_max_attendees` (20)',
        \ '  invitees: none are tagged. Location, the join link and the meeting text (minus Teams/Meet',
        \ '  boilerplate, long lines wrapped at 80 columns) are kept. Importing the same day again adds',
        \ '  nothing. The join link stays on its meeting page.',
        \ '- Cancelled or declined in Outlook, or gone from the calendar (from today on, within the',
        \ '  days the file covers): an imported meeting gets `Status: Cancelled (Outlook)` and keeps',
        \ '  your notes. If Outlook puts it back, the next import takes that line away again.',
        \ '- `<Leader>m` on a meeting moves it (and optionally its whole series, with its tasks and',
        \ '  files) to another project or area, fixing links.',
        \ '- People pages get `Outlook: Name <email>` (how imports recognise them) and `Also: @Handle`',
        \ '  (other handles for the same person, e.g. `@Tyson` and `@TysonMorris`).', '',
        \ '## Notes',
        \ '- On a project page press `<Leader>nn` and type a title (Esc or empty cancels); on the',
        \ '  dashboard or any other page it first asks which project, area or resource.',
        \ '- Creates `projects/<project>/notes/<title>.md` (title, a link back to the project,',
        \ '  `## Notes` to write in and `## Links`) and opens it; the project''s Notes list',
        \ '  shows it (A-Z). An existing note with that title is just opened.',
        \ '- Task headings in notes count toward the project (see Tasks).', '',
        \ '## Archiving',
        \ '- On the dashboard, put the cursor on a Project, Area or Resource and press `<Leader>a`',
        \ '  (or `:WorknotesArchive`). The line moves to the archive page with today''s date.',
        \ '- On the archive page, `<Leader>a` (or `:WorknotesRestore`) moves it back.',
        \ '- Pages themselves never move, so links to them keep working.', '',
        \ '## Commands',
        \ '| Command             | Key          | What It Does                                     |',
        \ '|---------------------|--------------|--------------------------------------------------|',
        \ '| `:WorknotesInit`    |              | Dashboard if missing; guide; add missing fields  |',
        \ '| `:WorknotesNew`     | `<Leader>np` | New Project, Area or Resource                    |',
        \ '| `:WorknotesMeeting` | `<Leader>nm` | New meeting for the project page you are on      |',
        \ '| `:WorknotesNote`    | `<Leader>nn` | New note (a meeting / note: linked from it)     |',
        \ '| `:WorknotesFiles`   | `<Leader>gf` | Open the files folder of the current page        |',
        \ '| `:WorknotesLink`    | `<Leader>m`  | Link projects, areas and resources               |',
        \ '| `:WorknotesStandard`| `<Leader>ns` | New standard for the area page you are on        |',
        \ '| `:WorknotesArchive` | `<Leader>a`  | Archive the item under the cursor (dashboard)    |',
        \ '| `:WorknotesRestore` | `<Leader>a`  | Restore the item under the cursor (archive page) |', '',
        \ '- `<Leader>?` shows all keys in a popup.', '',
        \ '## Getting Around',
        \ '- `<Leader>gu` goes up: meeting, note or task -> its project or area -> the dashboard.',
        \ '- `<Leader>gh` dashboard, `<Leader>gt` All Todos, `<Leader>gp` People, `<Leader>gr` time report,',
        \ '  `<Leader>ga` the agenda of the days ahead, `<Leader>gc` Capture (the dashboard''s Todos',
        \ '  shows how many items wait there).',
        \ '- `<Leader>e` with a project''s, area''s or resource''s name opens that page even though its',
        \ '  meetings and notes carry the name too.',
        \ '- `<Leader>e` jumps to any page: type part of its name (Tab completes; words in any order).',
        \ '- `<Leader>f` labels everything on screen that Enter opens (links, tasks, @names, list',
        \ '  lines); type a label (`a`, `s`, ... or two letters) to open it; Esc cancels.',
        \ '- `<Leader>i` labels the headings of the sections you write in (not generated ones); type a',
        \ '  label to start a new line at the end of that section in insert mode (`- ` / `- [ ] ` in lists).',
        \ '  The letters are the same on every page: `n` Notes, `a` Attendees, `g` Agenda, `l` Links,',
        \ '  `s` Subtasks, `d` Description, `k` Key Points, `p` People, `t` Action Items.',
        \ '- A new note opens ready to type under Notes; `<Leader>gn`, and Enter on a meeting in Today',
        \ '  or the Agenda, put the cursor where the meeting''s notes go on.',
        \ '- `<Leader>nS` asks for a title and adds a `###` subsection at the end of the section you are in.', '',
        \ '## Sharing',
        \ '- `<Leader>yO` (`:WorknotesShare`) turns the page into an email draft and opens it: classic',
        \ '  Outlook shows a new message with the page as its body (in the letterhead), the page''s own',
        \ '  files attached. Add recipients and send. Web links stay clickable; links to other wiki pages',
        \ '  become plain text. Drafts are kept in `<files folder>/shared/`. Select lines first to send',
        \ '  only those (under the page''s title; no header fields or attachments).',
        \ '- On Windows Outlook makes the message itself (through PowerShell), so your default',
        \ '  signature for new messages goes under the page. If that fails, the `.eml` draft opens',
        \ '  instead (no signature). `g:worknotes_letterhead` sets the colours.',
        \ '- `<Leader>gn` opens the meeting or open task on now (or starting within 10 minutes) from Today;',
        \ '  with nothing on, it offers your tasks to start (see Today).',
        \ '- `]m` / `[m` on a meeting: the next / previous meeting of its series (or of its project).',
        \ '- `<Leader>m` on a task''s line in a meeting or note moves that action to another project,',
        \ '  area or resource (into its Quick Capture note, with where it came from); the meeting keeps',
        \ '  `- Moved to <Project>: ...` as the record. Elsewhere on a meeting page `<Leader>m` moves',
        \ '  the meeting.',
        \ '- `<Leader>na` adds an action (a task) straight to the project, area or resource you are',
        \ '  on or in - it lands in that one''s Quick Capture note and counts at once; elsewhere it asks',
        \ '  which (Enter: it goes to Capture instead).',
        \ '- `<Leader>nc` captures one line into [[/capture|Capture]] (`<Leader>gc`): a task, or a',
        \ '  question if it ends with `?`. There, `<Leader>m` on an item files it into a project''s or',
        \ '  area''s own Quick Capture note. Time can only be logged on it once it is filed.',
        \ '- `<Leader>nr` on a question (in a meeting, Carried Over, Open Questions, ...) asks for the',
        \ '  answer and writes it indented under the question in its page; the question closes.',
        \ '- Tab / Shift-Tab next / previous link, `]]` / `[[` next / previous heading, Backspace back,',
        \ '  Ctrl-Space ticks / unticks a task; in insert mode Ctrl-T / Ctrl-D indent / outdent a list line',
        \ '  by 2 spaces (Tab / S-Tab too, on a fresh bullet before its text).',
        \ '- On meeting and note pages text wraps at 80 columns (`g:worknotes_width`; 0 = off) and',
        \ '  re-flows as you type: a paragraph as a whole, a note or question on its own, its wrapped',
        \ '  lines indented under its text (no bullet). Tasks are not wrapped - keep them short. Links',
        \ '  are never split. Only what you edit is re-wrapped; `<Leader>=` (or `:WorknotesRewrap`)',
        \ '  re-wraps the whole page, or the selection - for text written or pasted before.',
        \ '- Enter (insert mode) and `o` / `O` on a list line start the next item (`- `, `- [ ] `, `2.`);',
        \ '  Enter on an empty item ends the list.',
        \ '- A changed page is saved when you leave it (another page or window, or Vim loses focus);',
        \ '  `:q!`, `:bd!` and `:e!` still throw changes away. `let g:worknotes_autosave = 0` turns it off.',
        \ '- On People pages and All Todos each line ends with its source page, dimmed.',
        \ '- Generated pages end with a hidden `<!-- worknotes: generated page -->` line.',
        \ '- Every page gets a `====` line above each `##` heading and a `----` line above each `###`',
        \ '  heading (and one after the last `###` section), as wide as the page''s longest line. They',
        \ '  are real lines, refreshed when the page is saved. Only those lines are touched: a `---` you',
        \ '  type anywhere else stays. `let g:worknotes_rules = 0` removes them on the next save.', '',
        \ '## Rename, Delete, Search, Tables',
        \ '- `<Leader>cc` renames the page you are on (project, area, resource, meeting, note, task,',
        \ '  series or person): its file, its folder and files folder, and every link to it. Renaming a',
        \ '  series renames its meetings too; a renamed person keeps the old name as `Also: @Old`.',
        \ '- `<Leader>dd` deletes the page (a project, area or resource with everything under it; a',
        \ '  series with its meetings; a meeting with its task pages) after asking. Nothing is erased:',
        \ '  it all moves to `.trash/<date>/` in the wiki (and in the files folder) - move it back to',
        \ '  restore. Links to it elsewhere become plain text; its dashboard line goes.',
        \ '- `<Leader>/` (or `:WorknotesSearch words`) finds every line with all the words, any case,',
        \ '  in the quickfix list (`:copen`; Enter jumps, `:cn` / `:cp` step). Generated lists are',
        \ '  skipped, so each line shows once, where it was written.',
        \ '- `<Leader>nT` (or `:WorknotesTable 3 2`: columns, rows with the header) inserts a table.',
        \ '  In insert mode in a table, Tab / Shift-Tab go to the next / previous cell, Enter to the cell',
        \ '  below and Shift-Enter to the cell above; past the end a new row is added. Columns line up as you move and when you',
        \ '  leave insert mode. Write `\|` for a | inside a cell.',
        \ '- `<Leader>ts` sorts the table by the column under the cursor (numbers by value, empty cells',
        \ '  last; the header stays on top); again on the same column sorts it the other way.',
        \ '  `:WorknotesSortTable[!] [column]` takes a number or a header (`!`: descending).',
        \ '- `<Leader>tl` / `<Leader>tc` / `<Leader>tr` align the column under the cursor left / center /',
        \ '  right (`|---|`, `|:---:|`, `|---:|`); copies and shares keep it.',
        \ '- Paste cells copied from Excel, Word or a web page and they become a table: the first row',
        \ '  is the header, columns of numbers are right-aligned (`u` once gives back the pasted text).',
        \ '  Select lines and press `<Leader>nT` to make a table of them (cells split by Tab or 2+ spaces).',
        \ '- `<Leader>yt` with the cursor in a table copies it: Word, Outlook and Teams paste a table with',
        \ '  borders, Excel pastes cells (on Windows it takes about a second; you can go on meanwhile).', '',
        \ '## Copying for AI and Teams',
        \ '- `<Leader>yA` copies a section (type its label; Enter = the whole page) or the selection for an',
        \ '  AI chat with people''s names hidden; `<Leader>pA` puts the real names back into its answer.',
        \ '  `<Leader>yT` copies it formatted for Teams, Word or email.', '',
        \ '## How the Keys Work',
        \ '- The keys follow Vim''s own words: `<Leader>n` makes something New (`np` project, `nm`',
        \ '  meeting, `nn` note, `nc` capture), `<Leader>g` Goes somewhere (`gh` home, `gt` todos, `gp`',
        \ '  people, `gn` now, `gu` up, `gf` files), `<Leader>y` yanks out of the wiki and `<Leader>p`',
        \ '  puts in (upper case names the app: `yA` / `pA` AI, `yT` Teams, `yO` / `pO` Outlook; `yt`',
        \ '  table), `<Leader>cc` / `<Leader>dd` change (rename) / delete the page.',
        \ '- Single keys: `<Leader>e` edit a page by name, `<Leader>f` follow a label, `<Leader>i` insert',
        \ '  in a section, `<Leader>m` move / link, `<Leader>a` archive, `<Leader>/` search, `<Leader>?` help.',
        \ '- Keys for the page you are on only exist on wiki pages; `gh`, `gt`, `gp`, `gn`, `e`, `/`, `?`,',
        \ '  `np`, `ng`, `nc`, `pO` and `<Leader>ww` (home) work from any file.',
        \ '- To use other keys, map the `<Plug>` name in your vimrc, e.g.',
        \ '  `nmap <Leader>xa <Plug>(WorknotesCopyAI)`; worknotes then leaves that key alone.', '',
        \ '## Links',
        \ '- Everything worknotes writes uses wikilinks: `[[path/page|Title]]`.',
        \ '- Enter anywhere on a line with a link opens it (the link under the cursor, else the',
        \ '  first one on the line). Link targets stay hidden in normal mode; insert mode shows them.', '',
        \ '## Speed',
        \ '- worknotes remembers what it read from each page in `.worknotes-cache` at the top of the',
        \ '  wiki, so the dashboard opens quickly after Vim starts. Pages changed since are re-read.',
        \ '  It is safe to delete (it is rebuilt); to turn it off: `let g:worknotes_cache = 0`.'] + s:KeysGuide()
endfunction

" --- todo count --------------------------------------------------------------

let s:cache = {}          " key -> [mtime, size, open-todo lines, rel path, first line, owner key]
let s:owned = {}          " P/A/R page key -> open todos in pages under its folder
let s:gen = 0             " bumped whenever the scan sees any change
let s:archived = [-1, -1, {}] " [mtime, size, set of archived page keys]

let s:done_pat = '\C^\s*\%([-*+]\|\d\+[.)]\)\s\+\[X\]\s'

" Pages whose checkboxes are their own (not copies: hub pages, task page
" headers, person / series pages, the schedule log and reports).
function! s:OwnTodos(rel) abort
  return a:rel !~# '\C^\%(projects\|areas\|resources\)/[^/]\+\.md$' && s:PageKind(a:rel) !~# '\C^\%(task\|person\|series\)$'
        \ && a:rel !~# '\C^\%(people\|index\|todos\|archive\|questions\|oncall\|agenda\)\.md$' && a:rel !~# '\C^\%(schedule\|reports\)\%(/\|\.md$\)'
endfunction

" [ticked, open] item texts of a page's lines (wrapped items joined),
" checkbox dropped.
function! s:BoxTexts(lines) abort
  let l:all = filter(s:Logical(map(copy(a:lines), 'substitute(v:val, ''[ \t\r]\+$'', "", "")'))[0], 'v:val =~# s:checkbox_pat')
  return [map(filter(copy(l:all), 'v:val =~# s:done_pat'), 'substitute(v:val, s:checkbox_pat, "", "")'),
        \ map(filter(l:all, 'v:val !~# s:done_pat'), 'substitute(v:val, s:checkbox_pat, "", "")')]
endfunction

" A page is being written (a:old -> a:new): note the day of each item that
" was open and is ticked now, or (when there are more ticked items than
" before) typed in ticked. Links rewritten in old ticked lines (a rename)
" don't count.
function! s:DoneStamp(rel, old, new) abort
  if s:PageKind(a:rel) ==# 'note'
    call s:HeadChanges(a:rel, a:old, a:new)
  endif
  if !s:OwnTodos(a:rel) || match(a:new, s:done_pat) < 0
    return
  endif
  let [l:was, l:open] = s:BoxTexts(a:old)
  let l:now = s:BoxTexts(a:new)[0]
  let l:fresh = filter(copy(l:now), 'index(l:was, v:val) < 0')
  let l:stamp = filter(copy(l:fresh), 'index(l:open, v:val) >= 0')
  if len(l:now) > len(l:was)
    let l:stamp += filter(copy(l:fresh), 'index(l:open, v:val) < 0')[: len(l:now) - len(l:was) - 1]
  endif
  " Checklists are not tasks: only delegated items (and Capture's) count.
  if a:rel !=# s:capture_rel
    call filter(l:stamp, 's:Assignee(v:val) !=# ""')
  endif
  call s:DoneLog(a:rel, l:stamp)
endfunction

" <wiki>/.worknotes-done: 'date<Tab>page<Tab>item' for each item the day it
" was first seen ticked (appended only).
function! s:DoneFile() abort
  return s:Root() . '/.worknotes-done'
endfunction

function! s:DoneLog(rel, texts) abort
  if !empty(a:texts)
    let l:day = s:Today()
    silent! call writefile(map(copy(a:texts), 'l:day . "\t" . a:rel . "\t" . v:val'), s:DoneFile(), 'a')
  endif
endfunction

" {'page<Tab>item': date} (the latest), read once per change of the file.
let s:donememo = [-2, -2, {}]
function! s:DoneDates() abort
  let l:f = s:DoneFile()
  let [l:t, l:s] = [getftime(l:f), getfsize(l:f)]
  if l:t != s:donememo[0] || l:s != s:donememo[1]
    let l:out = {}
    for l:line in l:t < 0 ? [] : readfile(l:f)
      let l:p = split(l:line, "\t", 1)
      if len(l:p) >= 3
        let l:out[l:p[1] . "\t" . join(l:p[2:], "\t")] = l:p[0]
      endif
    endfor
    let s:donememo = [l:t, l:s, l:out]
  endif
  return s:donememo[2]
endfunction

" One read per changed file. Keeps the open todo lines (milestones excluded;
" none for project pages, whose lines are generated copies), the first line,
" and - for pages that belong to a project etc. - the classified items.
" Bumps s:gen whenever it re-reads, so generated pages know to rebuild.
function! s:ScanFile(path, key, rel, owner) abort
  let l:t = getftime(a:path)
  let l:s = getfsize(a:path)
  let l:c = get(s:cache, a:key, [])
  if empty(l:c) || l:c[0] != l:t || l:c[1] != l:s
    let l:oldq = get(l:c, 25, [])
    let s:gen += 1
    let l:all = map(readfile(a:path), 'substitute(v:val, ''[ \t\r]\+$'', "", "")')
    " Wrapped items count as one line each; code blocks are not notes.
    let l:all = s:NoFences(s:Logical(l:all)[0])
    let l:kind = s:PageKind(a:rel)
    " A meeting's Carried Over section is a copy - it never counts.
    let l:own = l:kind ==# 'meeting' ? s:DropCarried(l:all) : l:all
    " Tasks are '## [ ] Text' headings of notes (s:HeadTasks); a '- [ ]'
    " line counts only when delegated ('- [ ] @Name ...') or in Capture.
    let l:heads = l:kind ==# 'note' ? s:HeadTasks(l:all) : []
    if !s:OwnTodos(a:rel)
      let l:todos = []
    else
      let l:todos = filter(copy(l:own), 'v:val =~# s:todo_pat && v:val !~# s:milestone_pat')
      if a:rel !=# s:capture_rel
        call filter(l:todos, 's:Assignee(substitute(v:val, s:checkbox_pat, "", "")) !=# ""')
      endif
      let l:todos += map(copy(l:heads), '"- [ ] " . v:val[2]')
    endif
    let l:first = empty(l:all) ? '' : l:all[0]
    let l:c = [l:t, l:s, l:todos, a:rel, l:first, a:owner, a:owner ==# '' ? [] : s:Classify(l:own, l:kind),
          \ [0, 0],
          \ s:ParseArea(l:all), s:ResourceLinks(l:own),
          \ s:Mentions(l:own, l:kind =~# '\C^\%(project\|area\|resource\|series\)$' ? 'hub'
          \   : l:kind ==# 'task' ? 'task' : ''),
          \ matchstr(get(filter(l:all[: 5], {_, v -> v =~# '\C^Role:'}), 0, ''), '\C^Role:\s*\zs.*')]
          \ + (l:kind =~# '\C^\%(meeting\|series\)$' ? s:MeetingMeta(l:all)
          \   : [[], '', '', '', l:kind =~# '\C^\%(project\|area\|resource\)$' ? s:PeopleRange(l:all) : [0, 0]])
          \ + (l:kind ==# 'person' ? s:PersonIdentity(l:all) : [[], ['', ''], [], ''])
          \ + [[]]
          \ + [l:kind ==# 'meeting' ? s:CancelState(l:all) : '']
          \ + [l:kind =~# '\C^\%(project\|area\)$' ? s:HeaderValue(l:all, 'Time Code') : '']
          \ + ['']
    " 25: open questions as 'date<Tab>page<Tab>title<Tab>text' (dated the
    " first time seen).
    call add(l:c, a:owner ==# '' || (l:kind !=# 'meeting' && l:kind !=# 'note') ? []
          \ : s:QuestionDates(a:rel, s:PageTitleOf(a:rel, l:first), l:t, l:c[6], l:oldq))
    " 26, 27: a person page's 'Manager:' handle and 'Company:' (external).
    call extend(l:c, l:kind ==# 'person' ? s:PersonOrgLines(l:all) : ['', ''])
    " 28: open todos naming people (a person's Open Actions; milestones and
    " Attendees / People lines aside): [[lower name, line index], ...].
    call add(l:c, s:MentionSkip(a:rel) ? [] : map(filter(copy(l:c[10]), '(v:val[3] =~# s:todo_pat || v:val[3] =~# s:head_pat)'
          \ . ' && v:val[3] !~# s:milestone_pat && (v:val[2] < l:c[16][0] || v:val[2] >= l:c[16][1])'),
          \ '[v:val[0], v:val[2]]'))
    " 29: (was a task page's Blocked:; now in field 30).
    call add(l:c, '')
    " 30: a note's open task headings [[index, level, text, blocked,
    " [done, total]], ...]; 31: a meeting's unsorted actions (open '- [ ]'
    " lines, not delegated, not milestones), as their texts.
    call add(l:c, l:heads)
    call add(l:c, l:kind ==# 'meeting' ? map(filter(copy(l:c[6]), 'v:val[0] ==# "u"'), 'v:val[1]') : [])
  endif
  return l:c
endfunction

" a:lines with the lines of ``` code blocks emptied (same indexes): code is
" never a task, question, decision, heading or @mention. Pages without a
" fence cost one match().
function! s:NoFences(lines) abort
  let l:i = match(a:lines, '^\s*```')
  while l:i >= 0
    let l:e = match(a:lines, '^\s*```', l:i + 1)
    let l:e = l:e < 0 ? len(a:lines) - 1 : l:e
    for l:j in range(l:i, l:e)
      let a:lines[l:j] = ''
    endfor
    let l:i = match(a:lines, '^\s*```', l:e + 1)
  endwhile
  return a:lines
endfunction

" Items in page order: ['a'ction|'m'ilestone|'q'uestion|'d'ecision, text,
" state char (checkboxes) or 1 if answered (questions)].
function! s:Classify(lines, ...) abort
  let l:kind = a:0 ? a:1 : ''
  let l:items = []
  let l:n = len(a:lines)
  let l:sect = ''
  " Candidate lines only: headings, checkboxes, questions, decisions.
  let l:jump = '\C^#\{1,2}\s\|^\s*\%([-*+]\|\d\+[.)]\)\s\+\[.\]\|?$\|^\s*\%([-*+]\s\+\)\=!\s*\S'
        \ . (l:kind ==# 'note' ? '\|' . s:head_pat : '')
  let l:i = match(a:lines, l:jump)
  while l:i >= 0
    let l:line = a:lines[l:i]
    if l:kind ==# 'note' && l:line =~# s:head_pat
      " A task heading: the note's own task (s:HeadTasks).
      call add(l:items, ['a', substitute(l:line, s:head_strip, '', ''), ' '])
      if l:line =~# '\C^##\s'
        let l:sect = ''
      endif
    elseif l:line =~# '\C^#\{1,2}\s'
      let l:sect = matchstr(l:line, '\C^#\{1,2}\s\+\zs.\{-}\ze\s*$')
      if l:sect ==# 'Links'
        " Every bullet of a Links section is a link.
        let l:j = l:i + 1
        while l:j < l:n && a:lines[l:j] !~# '\C^#\{1,2}\s'
          if a:lines[l:j] =~# '\C^[-*+]\s\+\S'
            call add(l:items, ['l', substitute(a:lines[l:j], '\C^[-*+]\s\+', '', ''), ''])
          endif
          let l:j += 1
        endwhile
        let l:i = match(a:lines, l:jump, l:j)
        continue
      endif
    elseif l:sect ==# 'Files'
      " skipped
    elseif l:line =~# s:checkbox_pat
      let l:state = matchstr(l:line, '\C\[\zs.\ze\]')
      let l:text = substitute(l:line, s:checkbox_pat, '', '')
      if l:line =~# s:milestone_pat
        call add(l:items, ['m', l:text, l:state])
      elseif l:state !~# '[ .oO]'
      elseif l:kind ==# '' || s:Assignee(l:text) !=# ''
        " Delegated ('- [ ] @Name ...'): listed as before.
        call add(l:items, ['a', l:text, l:state])
      elseif l:kind ==# 'meeting'
        " A meeting's own action: to be sorted into a note (s:SortActions).
        call add(l:items, ['u', l:text, l:state])
      endif
    elseif l:line =~# s:decision_pat
      call add(l:items, ['d', substitute(l:line, '\C^\s*\%([-*+]\s\+\)\=!\s*', '', ''), ''])
    elseif l:line =~# s:question_pat
      let l:answered = l:i + 1 < l:n && a:lines[l:i + 1] =~# '\S'
            \ && s:Indent(a:lines[l:i + 1]) > s:Indent(l:line)
      call add(l:items, ['q', substitute(l:line, '\C^\s*[-*+]\s\+', '', ''), l:answered])
    endif
    let l:i = match(a:lines, l:jump, l:i + 1)
  endwhile
  return l:items
endfunction

function! s:Indent(line) abort
  return strdisplaywidth(matchstr(a:line, '^\s*'))
endfunction

" Pages linked from archive.md (their todos don't count). Cached by mtime.
function! s:ArchivedPages() abort
  let l:f = s:Path('archive.md')
  let l:t = getftime(l:f)
  let l:s = getfsize(l:f)
  if l:t != s:archived[0] || l:s != s:archived[1]
    let l:set = {}
    for l:line in (l:t < 0 ? [] : readfile(l:f))
      for l:target in s:LinkTargets(l:line)
        let l:set[s:Key(s:Path(l:target))] = 1
      endfor
    endfor
    let s:archived = [l:t, l:s, l:set]
  endif
  return s:archived[2]
endfunction

" Wiki link targets on a line, as root-relative .md paths.
function! s:LinkTargets(line) abort
  let l:out = []
  let l:pos = 0
  while 1
    let l:m = matchlist(a:line, '\C\](\([^)]\+\))\|\[\[\([^]|]\+\)', l:pos)
    if empty(l:m)
      break
    endif
    let l:t = l:m[1] !=# '' ? l:m[1] : l:m[2]
    let l:pos = matchend(a:line, '\C\](\([^)]\+\))\|\[\[\([^]|]\+\)', l:pos)
    if l:t =~# '^\a\+:'   " URL or interwiki
      continue
    endif
    let l:t = substitute(l:t, '#.*$', '', '')
    let l:t = substitute(l:t, '^/', '', '')
    if l:t ==# ''
      continue
    endif
    if fnamemodify(l:t, ':e') ==# ''
      let l:t .= '.md'
    endif
    call add(l:out, l:t)
  endwhile
  return l:out
endfunction

" Pages under projects/<x>/ (or areas/, resources/) belong to projects/<x>.md.
function! s:OwnerKey(rel) abort
  let l:o = matchstr(a:rel, '\C^\%(projects\|areas\|resources\)/[^/]\+\ze/')
  return l:o ==# '' ? '' : s:Key(s:Path(l:o . '.md'))
endfunction

let s:relowner = {}   " key -> [rel path, owner key]; fixed per path

" A full scan is reused for a couple of seconds unless worknotes or Vim wrote
" a file in between (several generated pages refresh at once on one Enter).
let s:scan = [0, 0, 1]   " [time, total, dirty]
function! s:CountTodos() abort
  if !s:scan[2] && localtime() - s:scan[0] < 2 && !empty(s:cache)
    return s:scan[1]
  endif
  let s:scan = [localtime(), s:CountTodosScan(), 0]
  return s:scan[1]
endfunction

function! s:Dirty() abort
  let s:scan[2] = 1
endfunction

function! s:WriteFile(...) abort
  call s:Dirty()
  return call('writefile', a:000)
endfunction

function! s:CountTodosScan() abort
  if !s:cacheload
    call s:CacheLoad()
  endif
  let l:skip = copy(s:ArchivedPages())
  for l:n in ['index.md', 'todos.md', 'archive.md']
    let l:skip[s:Key(s:Path(l:n))] = 1
  endfor
  let l:total = 0
  let l:cache = {}
  let l:owned = {}
  let l:rootlen = len(s:Root()) + 1
  for l:f in globpath(s:Root(), '**/*.md', 0, 1)
    let l:k = s:Key(l:f)
    if has_key(l:skip, l:k)
      continue
    endif
    let l:ro = get(s:relowner, l:k, [])
    if empty(l:ro)
      let l:rel = strpart(s:Slash(l:f), l:rootlen)
      let l:ro = [l:rel, s:OwnerKey(l:rel)]
      let s:relowner[l:k] = l:ro
    endif
    let [l:rel, l:ok] = l:ro
    if l:ok !=# '' && has_key(l:skip, l:ok)
      continue   " belongs to an archived page
    endif
    let l:cache[l:k] = s:ScanFile(l:f, l:k, l:rel, l:ok)
    let l:n = len(l:cache[l:k][2])
    let l:total += l:n
    if l:ok !=# ''
      let l:owned[l:ok] = get(l:owned, l:ok, 0) + l:n
    endif
  endfor
  if len(l:cache) != len(s:cache)
    let s:gen += 1   " files deleted or archived
  endif
  let s:cache = l:cache   " drops entries for deleted (and archived) files
  let s:owned = l:owned
  call s:CacheSave(0)
  return l:total
endfunction

" === Step 20: the scan cache on disk ===
" s:cache is kept in <wiki>/.worknotes-cache so the first scan of a session
" only re-reads pages changed since (each entry is still checked against its
" file's mtime and size). Loaded lazily on the first scan, saved after scans
" that changed something (at most every 30s) and when Vim exits. A file from
" another plugin version or wiki path, or one that fails to load, is ignored
" and rebuilt. Opt out with: let g:worknotes_cache = 0
let s:cacheload = 0          " tried loading this session
let s:cachesaved = [0, -1]   " [time, s:gen] of the last save

function! s:CacheFile() abort
  return s:Root() . '/.worknotes-cache'
endfunction

function! s:CacheHeader() abort
  return 'worknotes-cache 0.68.0 ' . &encoding . ' ' . s:Root()
endfunction

function! s:CacheLoad() abort
  let s:cacheload = 1
  let l:f = s:CacheFile()
  if !get(g:, 'worknotes_cache', 1) || !filereadable(l:f)
    return
  endif
  try
    let l:lines = readfile(l:f)
    if len(l:lines) != 2 || l:lines[0] !=# s:CacheHeader()
      throw 'worknotes: stale cache'
    endif
    let l:c = eval(l:lines[1])
    if type(l:c) != type({})
      throw 'worknotes: bad cache'
    endif
    let l:ro = {}
    for [l:k, l:v] in items(l:c)
      let l:ro[l:k] = [l:v[3], l:v[5]]
    endfor
    let s:cache = l:c
    call extend(s:relowner, l:ro, 'keep')
    let s:gen += 1
    let s:cachesaved = [localtime(), s:gen]
  catch
    call delete(l:f)
  endtry
endfunction

function! s:CacheSave(force) abort
  call s:AskedFlush()
  if !s:cacheload || !get(g:, 'worknotes_cache', 1) || empty(s:cache) || s:cachesaved[1] == s:gen
        \ || (!a:force && localtime() - s:cachesaved[0] < 30)
    return
  endif
  let s:cachesaved = [localtime(), s:gen]
  silent! call writefile([s:CacheHeader(), string(s:cache)], s:CacheFile())
endfunction

" Update the counts in the current (index.md) buffer: the Todos line and
" the aligned ' (N)' after each Project/Area/Resource item.
" a:save: write the buffer if it was unmodified and something changed.
function! s:RefreshIndex(save) abort
  if &readonly || !&modifiable
    return
  endif
  call s:MigrateCapture()
  call s:MigratePTO()
  let l:old = getline(1, '$')
  let l:new = s:IndexCounts(copy(l:old), s:CountTodos())
  if l:new ==# l:old
    return
  endif
  let l:was_modified = &modified
  call s:SetBuffer(l:old, l:new)
  if a:save && !l:was_modified
    silent noautocmd keepalt write
  endif
endfunction

function! s:IndexCounts(lines, total) abort
  " Footer gained a People link in 0.18.
  for l:old in ['[[archive|Archive]]', '[[archive|Archive]] | [[people|People]]',
        \ '[[archive|Archive]] | [[people|People]] | [[schedule|Schedule]]',
        \ '[[archive|Archive]] | [[people|People]] | [[schedule|Schedule]] | [[capture|Capture]]',
        \ '[[archive|Archive]] | [[people|People]] | [[schedule|Schedule]] | [[capture|Capture]] | [[holidays|Holidays]]',
        \ '[[archive|Archive]] | [[people|People]] | [[schedule|Schedule]] | [[capture|Capture]] | [[holidays|Holidays]] | [[oncall|On Call]]',
        \ '[[archive|Archive]] | [[people|People]] | [[schedule|Schedule]] | [[capture|Capture]] | [[pto|PTO]] | [[oncall|On Call]]']
    let l:f = index(a:lines, l:old)
    if l:f >= 0
      let a:lines[l:f] = s:footer
    endif
  endfor
  " The footer links: none while the key toolbar shows them (0.72), back
  " at the end when it is off.
  let l:f = match(a:lines, s:footer_pat)
  if s:BarOn() && l:f >= 0
    call remove(a:lines, l:f)
    if l:f < len(a:lines) && l:f > 0 && a:lines[l:f] ==# '' && a:lines[l:f - 1] ==# ''
      call remove(a:lines, l:f)
    endif
    while len(a:lines) > 1 && a:lines[-1] ==# ''
      call remove(a:lines, -1)
    endwhile
  elseif !s:BarOn() && l:f < 0
    while len(a:lines) > 1 && a:lines[-1] ==# ''
      call remove(a:lines, -1)
    endwhile
    call extend(a:lines, ['', s:footer])
  endif
  " Make sure the Todos section holds the All Todos link (upgrading the old
  " '- N open - ...' line); its count is filled in with the others below.
  let [l:h, l:e] = s:Section(a:lines, 'Todos')
  if l:h >= 0
    let l:todos = s:Key(s:Path('todos.md'))
    let l:i = l:h + 1
    while l:i < l:e && a:lines[l:i] !~# s:count_pat
          \ && s:ParseItem(substitute(a:lines[l:i], s:itemcount_pat, '', ''))[0] !=# l:todos
      let l:i += 1
    endwhile
    if l:i == l:e
      call insert(a:lines, s:TodosLine(a:total), l:h + 1)
      let l:i = l:h + 1
    elseif a:lines[l:i] =~# s:count_pat
      let a:lines[l:i] = s:TodosLine(a:total)
    endif
    " A Capture line under it while capture.md holds something to file.
    let l:cap = s:Key(s:Path(s:capture_rel))
    let l:e = s:Section(a:lines, 'Todos')[1]
    let l:c = l:h + 1
    while l:c < l:e && s:ParseItem(substitute(a:lines[l:c], s:itemcount_pat, '', ''))[0] !=# l:cap
      let l:c += 1
    endwhile
    if s:CaptureCount() > 0 && l:c == l:e
      call insert(a:lines, '- [[capture|Capture]]', l:i + 1)
    elseif s:CaptureCount() == 0 && l:c < l:e
      call remove(a:lines, l:c)
    endif
  endif
  call s:ItemCounts(a:lines, a:total)
  let l:today = s:TodayList()
  call s:SaveSchedule(l:today)
  let l:oncall = s:OnCallLines()
  if !empty(l:oncall)
    call s:SetSection(a:lines, s:dash_order, 'On Call', '## On Call', l:oncall)
  endif
  call s:SetSection(a:lines, s:dash_order, 'Open Questions', '## Open Questions', s:DashQuestions())
  call s:SetSection(a:lines, s:dash_order, 'Today', '## Today', s:UploadsNotice() + s:CodeNotice(a:lines) + s:SortNotice() + s:DueNotice() + l:today)
  return s:SetRules(a:lines, 'index.md')
endfunction

" Text as vimwiki shows it with links concealed (for column alignment).
function! s:Visible(text) abort
  let l:t = substitute(a:text, '\C\[\[[^]|]*|\([^]]*\)\]\]', '\1', 'g')
  let l:t = substitute(l:t, '\C\[\[\([^]]*\)\]\]', '\1', 'g')
  return substitute(l:t, '\C\[\([^]]*\)\]([^)]*)', '\1', 'g')
endfunction

"Parse a dashboard item (count suffix removed): [page key or '', visible
" width, name]. Memoized by text, so unchanged lines cost one lookup.
let s:item_memo = {}
function! s:ParseItem(base) abort
  let l:p = get(s:item_memo, a:base, [])
  if empty(l:p)
    if len(s:item_memo) > 5000
      let s:item_memo = {}
    endif
    let l:t = s:LinkTargets(a:base)
    let l:p = [empty(l:t) ? '' : s:Key(s:Path(l:t[0])),
          \ strdisplaywidth(s:Visible(a:base)), s:ItemName(a:base)]
    let s:item_memo[a:base] = l:p
  endif
  return l:p
endfunction

" Set ' (N)' open todos on every linked Todos/P/A/R item, aligned in one
" column. The All Todos link gets the wiki-wide total.
function! s:ItemCounts(lines, total) abort
  let l:todos = s:Key(s:Path('todos.md'))
  let l:capture = s:Key(s:Path('capture.md'))
  let l:items = []   " [index, base text, count]
  for l:name in ['Todos'] + s:par
    let [l:h, l:e] = s:Section(a:lines, l:name)
    if l:h < 0
      continue
    endif
    for l:i in range(l:h + 1, l:e - 1)
      if a:lines[l:i] !~# '\C^[-*+]\s'
        continue
      endif
      let l:base = substitute(a:lines[l:i], s:itemcount_pat, '', '')
      let l:p = s:ParseItem(l:base)
      if l:p[0] ==# ''
        continue
      endif
      let l:n = l:p[0] ==# l:todos ? a:total : l:p[0] ==# l:capture ? s:CaptureCount()
            \ : len(get(s:cache, l:p[0], [0, 0, []])[2]) + get(s:owned, l:p[0], 0)
      call add(l:items, [l:i, l:base, l:p[1], l:n])
    endfor
  endfor
  let l:w = max(map(copy(l:items), 'v:val[2]'))
  for [l:i, l:base, l:vw, l:n] in l:items
    let a:lines[l:i] = l:base . repeat(' ', l:w - l:vw + 1) . '(' . l:n . ')'
  endfor
endfunction

function! s:IsWikiFile(name, file) abort
  return s:Key(a:file) ==# s:Key(s:Path(a:name))
endfunction

" --- archive / restore -------------------------------------------------------

function! s:Today() abort
  return exists('g:worknotes_today') ? g:worknotes_today : strftime('%Y-%m-%d')
endfunction

"Insert a:items (an item plus its indented lines) at the end of section
" a:name's list, creating the section if needed.
function! s:InsertInSection(lines, name, items) abort
  let [l:h, l:e] = s:Section(a:lines, a:name)
  if l:h < 0
    " New section, in its place in the dashboard order.
    return s:SetSection(a:lines, s:dash_order, a:name, '## ' . a:name, a:items)
  endif
  let l:at = l:h + 1
  for l:i in range(l:h + 1, l:e - 1)
    if a:lines[l:i] =~# s:item_pat || a:lines[l:i] =~# '\C^\s\+\S'
      let l:at = l:i + 1
    endif
  endfor
  call extend(a:lines, a:items, l:at)
  return a:lines
endfunction

" Move the list item under the cursor between index.md and archive.md.
function! s:Move(to_archive) abort
  let l:src = a:to_archive ? 'index.md' : 'archive.md'
  let l:dst = a:to_archive ? 'archive.md' : 'index.md'
  if !s:IsWikiFile(l:src, expand('%:p'))
    echohl ErrorMsg | echom 'worknotes: only works in ' . l:src | echohl None
    return
  endif
  " The item is the top-level line plus its indented lines.
  let l:lnum = line('.')
  while l:lnum > 1 && getline(l:lnum) =~# '\C^\s\+\S'
    let l:lnum -= 1
  endwhile
  let l:last = l:lnum
  while l:last < line('$') && getline(l:last + 1) =~# '\C^\s\+\S'
    let l:last += 1
  endwhile
  let l:line = getline(l:lnum)
  let l:h = search('\C^#', 'bnW')
  if l:h >= l:lnum
    let l:h = 0
  endif
  let l:sect = l:h > 0 ? matchstr(getline(l:h), '\C^## \zs.*') : ''
  if l:line !~# s:item_pat || index(s:par, l:sect) < 0
    echohl ErrorMsg | echom 'worknotes: cursor is not on an item under Projects/Areas/Resources' | echohl None
    return
  endif
  if a:to_archive
    let l:item = substitute(substitute(l:line, s:archived_pat, '', ''), s:itemcount_pat, '', '')
          \ . ' (archived ' . s:Today() . ')'
  else
    let l:item = substitute(substitute(l:line, s:archived_pat, '', ''), s:itemcount_pat, '', '')
  endif
  let s:pending = [l:sect, [l:item] + getline(l:lnum + 1, l:last)]
  if !s:EditFile(s:Path(l:dst), function('s:InsertPending'))
    return
  endif
  execute l:lnum . ',' . l:last . 'delete _'
  " Drop the section if that was its last item.
  let l:lines = getline(1, '$')
  let [l:sh, l:se] = s:Section(l:lines, l:sect)
  if l:sh >= 0 && empty(filter(l:lines[l:sh + 1 : l:se - 1], 'v:val =~# s:item_pat'))
    let l:new = copy(l:lines)
    call s:RemoveSection(l:new, l:sh)
    call s:SetBuffer(l:lines, l:new)
  endif
  silent update   " in index.md, BufWritePre also refreshes the todo count
  echom 'worknotes: ' . (a:to_archive ? 'archived ' : 'restored ') . s:ItemName(l:item)
endfunction

function! s:InsertPending(lines) abort
  let l:lines = a:lines
  if empty(l:lines)
    let l:lines = ['# Archive']
  endif
  return s:SortPar(s:InsertInSection(l:lines, s:pending[0], s:pending[1]))
endfunction

" --- alphabetical P/A/R ------------------------------------------------------

" Display name of a list item: wikilink title, else link target, else text.
function! s:ItemName(line) abort
  let l:t = substitute(a:line, '\C^\s*[-*+]\s\+', '', '')
  for l:pat in ['\C^\[\[[^]|]*|\zs[^]]*', '\C^\[\[\zs[^]]*', '\C^\[\zs[^]]*']
    let l:m = matchstr(l:t, l:pat)
    if l:m !=# ''
      return l:m
    endif
  endfor
  return l:t
endfunction

function! s:CompareGroups(a, b) abort
  return a:a[0] ==# a:b[0] ? 0 : a:a[0] ># a:b[0] ? 1 : -1
endfunction

" Sort the item list in each P/A/R section by name (case-insensitive).
" A top-level item carries its indented lines with it. Only the first
" contiguous run of items is sorted; any other text is left alone.
function! s:SortPar(lines) abort
  for l:name in s:par
    let [l:h, l:e] = s:Section(a:lines, l:name)
    if l:h < 0
      continue
    endif
    let l:i = l:h + 1
    while l:i < l:e && a:lines[l:i] !~# '\C^[-*+]\s'
      let l:i += 1
    endwhile
    let l:groups = []
    let l:j = l:i
    while l:j < l:e
      if a:lines[l:j] =~# '\C^[-*+]\s'
        call add(l:groups, [tolower(s:ItemName(a:lines[l:j])) . "\n" . a:lines[l:j], [a:lines[l:j]]])
      elseif a:lines[l:j] =~# '\C^\s\+\S'
        call add(l:groups[-1][1], a:lines[l:j])
      else
        break
      endif
      let l:j += 1
    endwhile
    if len(l:groups) > 1
      let l:sorted = []
      for l:g in sort(l:groups, function('s:CompareGroups'))
        call extend(l:sorted, l:g[1])
      endfor
      let a:lines[l:i : l:j - 1] = l:sorted
    endif
  endfor
  return a:lines
endfunction

" Sort the current buffer's P/A/R sections, touching only changed lines.
function! s:SortBuffer() abort
  if &readonly || !&modifiable
    return
  endif
  let l:old = getline(1, '$')
  let l:new = s:SortPar(copy(l:old))
  for l:i in range(len(l:new))
    if l:new[l:i] !=# l:old[l:i]
      call setline(l:i + 1, l:new[l:i])
    endif
  endfor
endfunction

" ============================================================================
" === Step 2: create a Project / Area / Resource ===
" ============================================================================

let s:kinds = {'project': ['Project', 'Projects', 'projects'],
      \        'area':    ['Area', 'Areas', 'areas'],
      \        'resource':['Resource', 'Resources', 'resources']}

" Filename part from a title: lowercase, runs of other chars become '-'.
let s:slugmemo = {}
function! s:Slug(name) abort
  let l:s = get(s:slugmemo, a:name, '')
  if l:s ==# ''
    if len(s:slugmemo) > 20000
      let s:slugmemo = {}
    endif
    let l:s = substitute(substitute(tolower(a:name), '[^a-z0-9]\+', '-', 'g'), '^-\+\|-\+$', '', 'g')
    let s:slugmemo[a:name] = l:s
  endif
  return l:s
endfunction

function! s:Err(msg) abort
  echohl ErrorMsg | echom 'worknotes: ' . a:msg | echohl None
endfunction

" :WorknotesNew [project|area|resource [Name...]] - prompts for what's missing.
" Esc should cancel the prompts at once, not after 'ttimeoutlen'.
function! s:New(...) abort
  let l:save = [&ttimeout, &ttimeoutlen]
  set ttimeout ttimeoutlen=10
  try
    call call('s:NewItem', a:000)
  finally
    let [&ttimeout, &ttimeoutlen] = l:save
  endtry
endfunction

function! s:NewItem(...) abort
  let l:kind = a:0 >= 1 ? tolower(a:1) : ''
  let l:name = a:0 >= 2 ? join(a:000[1:], ' ') : ''
  if l:kind ==# ''
    echo 'New: 1) Project  2) Area  3) Resource  '
    let l:c = nr2char(getchar())
    redraw | echo ''
    let l:kind = get({'1': 'project', '2': 'area', '3': 'resource'}, l:c, '')
    if l:kind ==# ''
      return
    endif
  endif
  if !has_key(s:kinds, l:kind)
    return s:Err('kind must be project, area or resource')
  endif
  let [l:label, l:section, l:dir] = s:kinds[l:kind]
  if l:name ==# ''
    call inputsave()
    let l:name = input(l:label . ' name: ')
    call inputrestore()
    redraw
  endif
  let l:name = substitute(l:name, '^\s\+\|\s\+$', '', 'g')
  if l:name ==# ''
    return
  endif
  if l:name =~# '[][|]'
    return s:Err('name cannot contain [ ] or |')
  endif
  let l:slug = s:Slug(l:name)
  if l:slug ==# ''
    return s:Err('name needs at least one letter or digit')
  endif
  let l:target = l:dir . '/' . l:slug
  let l:file = s:Path(l:target . '.md')
  let l:key = s:Key(l:file)
  " Already listed on the dashboard or in the archive?
  for [l:page, l:where] in [['index.md', 'on the dashboard'], ['archive.md', 'archived (restore it with ' . s:KeyText('<Leader>a') . ')']]
    for l:line in s:ReadLines(s:Path(l:page))[0]
      for l:t in s:LinkTargets(l:line)
        if s:Key(s:Path(l:t)) ==# l:key
          return s:Err(l:target . ' is already ' . l:where)
        endif
      endfor
    endfor
  endfor
  if !filereadable(s:Path('index.md'))
    return s:Err('no dashboard yet - run :WorknotesInit')
  endif
  " An existing page (e.g. created by following a link) is kept as is.
  let l:lines = []
  if !filereadable(l:file)
    let l:lines = l:kind ==# 'project' ? s:ProjectTemplate(l:name)
          \ : l:kind ==# 'area' ? s:AreaTemplate(l:name) : s:ResourceTemplate(l:name)
    let l:inherit = ''
    if l:kind ==# 'project' && a:0 < 2   " interactive only; :WorknotesNew project Name does not ask
      let l:area = s:AskPage('Area (Tab completes, Enter for none): ', 'areas')
      if type(l:area) == type([]) && !empty(l:area)
        call s:SetAreaLine(l:lines, l:area)
        call s:CountTodos()
        let l:inherit = s:TimeCode(l:area[1])
      endif
    endif
    " Every project and area is booked to a time code (a project may use
    " its area's).
    if l:kind !=# 'resource' && a:0 < 2
      let l:code = s:AskCode(l:inherit ==# '' ? 'Time code (needed; Esc cancels): '
            \ : 'Time code (Enter = ' . l:inherit . ' from ' . l:area[0] . '): ')
      if l:code ==# '' && l:inherit ==# ''
        return s:Err('no time code - nothing created')
      elseif l:code !=# ''
        call s:SetTimeCode(l:lines, l:code)
      endif
    endif
  endif
  let s:pending = [l:section, ['- [[' . l:target . '|' . l:name . ']]']]
  if !s:EditFile(s:Path('index.md'), function('s:InsertPending'))
    return
  endif
  if !empty(l:lines)
    if !isdirectory(s:Path(l:dir))
      call mkdir(s:Path(l:dir), 'p')
    endif
    call s:WriteFile(l:lines, l:file)
  endif
  call s:OpenPage(l:file)
  echom 'worknotes: created ' . l:label . ' ' . l:name
endfunction

function! s:CompleteNew(lead, line, pos) abort
  return a:line =~# '^\S\+\s\+\S*$' ? filter(sort(keys(s:kinds)), 'v:val =~# "^" . a:lead') : []
endfunction

" ============================================================================
" === Step 3: All todos page (todos.md, generated) ===
" ============================================================================

let s:groups = [['projects/', 'Projects'], ['areas/', 'Areas'], ['resources/', 'Resources']]

" Page titles from dashboard links: key -> title.
function! s:DashboardTitles() abort
  let l:f = s:Path('index.md')
  let l:bn = s:BufFor(l:f)
  let l:lines = l:bn > 0 ? getbufline(l:bn, 1, '$') : s:ReadLines(l:f)[0]
  let l:titles = {}
  let l:par = 0
  for l:line in l:lines
    if l:line =~# '\C^#\{1,2}\s'
      let l:par = l:line =~# '\C^## \%(Projects\|Areas\|Resources\)\s*$'
    endif
    if l:par && l:line =~# '\C^[-*+]\s'
      let l:p = s:ParseItem(substitute(l:line, s:itemcount_pat, '', ''))
      if l:p[0] !=# ''
        let l:titles[l:p[0]] = l:p[2]
      endif
    endif
  endfor
  return l:titles
endfunction

function! s:CompareOther(a, b) abort
  " Diary pages first, newest first; then everything else by path.
  let l:da = a:a.rel =~# '\C^diary/'
  let l:db = a:b.rel =~# '\C^diary/'
  if l:da != l:db
    return l:da ? -1 : 1
  endif
  if a:a.rel ==# a:b.rel
    return 0
  endif
  return (a:a.rel ># a:b.rel) == l:da ? -1 : 1
endfunction

function! s:CompareTitle(a, b) abort
  let [l:x, l:y] = [tolower(a:a.title) . "\n" . a:a.rel, tolower(a:b.title) . "\n" . a:b.rel]
  return l:x ==# l:y ? 0 : l:x ># l:y ? 1 : -1
endfunction

" Remove the indent shared by all of a page's todo lines.
function! s:Dedent(lines) abort
  let l:min = min(map(copy(a:lines), 'len(matchstr(v:val, ''^\s*''))'))
  return l:min ? map(copy(a:lines), 'strpart(v:val, l:min)') : copy(a:lines)
endfunction

"Title for a page: dashboard link title, else its '# ' heading, else its path.
function! s:PageTitle(titles, key, c) abort
  let l:t = get(a:titles, a:key, matchstr(a:c[4], '\C^#\s\+\zs.*'))
  return (l:t ==# '' || l:t =~# '[][|]') ? fnamemodify(a:c[3], ':r') : l:t
endfunction

" Build todos.md from the scan cache (call s:CountTodos() first).
function! s:TodosPage(titles) abort
  let l:titles = a:titles
  let l:buckets = {}
  let l:total = 0
  for [l:k, l:c] in items(s:cache)
    if empty(l:c[2])
      continue
    endif
    let l:total += len(l:c[2])
    let l:group = 'Other Pages'
    for [l:prefix, l:name] in s:groups
      if stridx(l:c[3], l:prefix) == 0
        let l:group = l:name
      endif
    endfor
    let l:ptitle = s:PageTitle(l:titles, l:k, l:c)
    let l:title = l:ptitle
    if l:c[5] !=# ''
      " A meeting etc.: 'Project / Page' for Assigned To; its own todos go
      " under the project, each with its page as a (hidden) source.
      let l:oc = get(s:cache, l:c[5], [0, 0, [], matchstr(l:c[3], '\C^[^/]\+/[^/]\+') . '.md', '', ''])
      let l:htitle = s:PageTitle(l:titles, l:c[5], l:oc)
      let l:title = l:htitle . ' / ' . l:ptitle
    endif
    let l:own = []
    let l:mine = []   " assigned: [who, line] with the page as source
    for l:t in l:c[2]
      let l:text = substitute(l:t, s:checkbox_pat, '', '')
      let l:who = s:Assignee(l:text)
      if l:who ==# ''
        call add(l:own, l:t)
      else
        call add(l:mine, [l:who, '- [' . matchstr(l:t, '\C\[\zs.\ze\]') . '] ' . l:text . (empty(get(l:c, 30, [])) ? '' : s:HeadExtra(l:c[3], l:text, 0))
              \ . ' [[/' . fnamemodify(l:c[3], ':r') . '|' . l:ptitle . ']]', s:PageDate(l:c) . l:c[3]])
      endif
    endfor
    if !has_key(l:buckets, l:group)
      let l:buckets[l:group] = {}
    endif
    " Each project / area (or other page) gets its own todos and, under
    " them, the ones assigned to people.
    if l:c[5] !=# ''
      let l:hrel = l:oc[3]
      let l:src = ' [[/' . fnamemodify(l:c[3], ':r') . '|' . l:ptitle . ']]'
      let l:b = get(l:buckets[l:group], l:hrel, {'rel': l:hrel, 'title': l:htitle, 'todos': [], 'pages': [], 'assigned': []})
      let l:heads = !empty(get(l:c, 30, []))
      if !empty(l:own)
        call add(l:b.pages, [s:PageDate(l:c), l:c[3], map(copy(l:own), 'substitute(v:val, ''^\s\+'', "", "") . (l:heads ? s:HeadExtra(l:c[3], substitute(v:val, s:checkbox_pat, "", ""), 1) : "") . l:src')])
      endif
      call extend(l:b.assigned, l:mine)
      let l:buckets[l:group][l:hrel] = l:b
    else
      let l:buckets[l:group][l:c[3]] = {'rel': l:c[3], 'title': l:title, 'todos': l:own, 'assigned': l:mine}
    endif
  endfor
  let l:out = ['# All Todos']
  for l:group in ['Projects', 'Areas', 'Resources', 'Other Pages']
    if !has_key(l:buckets, l:group)
      continue
    endif
    let l:pages = sort(values(l:buckets[l:group]),
          \ function(l:group ==# 'Other Pages' ? 's:CompareOther' : 's:CompareTitle'))
    call extend(l:out, ['', '## ' . l:group])
    for l:p in l:pages
      call extend(l:out, ['', '### [[' . fnamemodify(l:p.rel, ':r') . '|' . l:p.title . ']]'])
      " #### My Tasks (yours), then #### Assigned To (other people's).
      let l:mine = []
      if has_key(l:p, 'pages')
        " A project's pages, newest first, each line with its source.
        for l:pg in sort(l:p.pages, {a, b -> a[0] !=# b[0] ? (a[0] <# b[0] ? 1 : -1) : a[1] ==# b[1] ? 0 : a[1] ># b[1] ? 1 : -1})
          call extend(l:mine, l:pg[2])
        endfor
      elseif !empty(l:p.todos)
        let l:mine = s:Dedent(l:p.todos)
      endif
      if !empty(l:mine)
        let l:mine = s:DueFirst(l:mine)
        let l:nmine = len(filter(copy(l:mine), 'v:val =~# s:checkbox_pat'))
        call extend(l:out, ['', '#### My Tasks (' . l:nmine . ')'] + l:mine)
      endif
      if !empty(l:p.assigned)
        " By person (A-Z), each person's newest first.
        let l:byd = sort(copy(l:p.assigned), {a, b -> a[2] ==# b[2] ? 0 : a[2] <# b[2] ? 1 : -1})
        call extend(l:out, ['', '#### Assigned To (' . len(l:p.assigned) . ')']
              \ + s:AssignedBody(map(l:byd, '[v:val[0], v:val[1]]'), {}))
      endif
    endfor
  endfor
  " Dividers (= above each group, - above each project / area, - at the end).
  call s:SetRules(l:out, 'todos.md')
  return l:out + s:GenMarker()
endfunction

let s:todos_sig = ['', []]   " [scan gen + titles, [mtime, size] of todos.md]

function! s:ReturnPage(lines) abort
  return s:page
endfunction

" Rewrite todos.md if its content changed. Skips a loaded buffer that has
" unsaved edits unless it is the current buffer (whose edits are discarded).
function! s:RefreshTodos(scan) abort
  if !isdirectory(s:Root()) || !filereadable(s:Path('index.md'))
    return
  endif
  " All Todos is rebuilt when it is opened (or is open in a window); there is
  " no need to rewrite it in the background on every dashboard visit.
  if !a:scan && s:BufFor(s:Path('todos.md')) <= 0
    return
  endif
  if a:scan
    call s:CountTodos()
  endif
  let l:f = s:Path('todos.md')
  let l:bn = s:BufFor(l:f)
  " Fast path: no page, title or todos.md change since the last refresh.
  let l:titles = s:DashboardTitles()
  let l:sig = s:gen . string(l:titles)
  let l:dirty = l:bn > 0 && getbufvar(l:bn, '&modified')
  if !l:dirty && l:sig ==# s:todos_sig[0] && s:todos_sig[1] == [getftime(l:f), getfsize(l:f)]
    return
  endif
  let s:page = s:TodosPage(l:titles)
  if l:bn > 0 && l:bn == bufnr('%')
    let l:old = getline(1, '$')
    if l:old !=# s:page
      call s:SetBuffer(l:old, s:page)
    endif
    if &modified
      silent noautocmd keepalt write
    endif
  elseif l:dirty
    return
  else
    call s:EditFile(l:f, function('s:ReturnPage'))
  endif
  let s:todos_sig = [l:sig, [getftime(l:f), getfsize(l:f)]]
endfunction

" ============================================================================
" === Step 4: Project page template, Next Actions count ===
" ============================================================================

function! s:ProjectTemplate(name) abort
  let l:out = ['# ' . a:name]
  for l:h in ['Description', 'Open Questions', 'Next Actions (0)', 'Milestones',
        \ 'Decisions', 'Notes', 'Meetings', 'Links']
    call extend(l:out, ['', '## ' . l:h])
  endfor
  return l:out
endfunction

let s:next_pat = '\C^## Next Actions\%(\s*(\d\+)\)\=\s*$'
let s:assigned_pat = '\C^## Assigned To\%(\s*(\d\+)\)\=\s*$'

" ============================================================================
" === Step 7: generated project sections, Enter jumps to the source ===
" ============================================================================

" The four generated sections: [heading pattern, item type].
let s:gen_sections = [['\C^## Open Questions\s*$', 'q'], [s:next_pat, 'a'],
      \ ['\C^## Milestones\s*$', 'm'], ['\C^## Decisions\s*$', 'd'],
      \ ['\C^## Assigned To\%(\s*(\d\+)\)\=\s*$', 'g'], ['\C^## Open Actions\s*$', 'o'],
      \ ['\C^## Mentions\s*$', 'w'], ['\C^## Open Items\s*$', 'i'], ['\C^## Carried Over\s*$', 'c']]

" End (exclusive) of the section whose heading is at a:h: the next # or ##
" heading, so ### subheadings (e.g. file types) stay inside.
function! s:SectionEnd(lines, h) abort
  let l:e = a:h + 1
  while l:e < len(a:lines) && a:lines[l:e] !~# '\C^#\{1,2}\s'
    let l:e += 1
  endwhile
  return l:e
endfunction

" Replace the body of the section at a:h with a:body (blank line kept
" before a following heading).
function! s:ReplaceBody(lines, h, body) abort
  let l:e = s:SectionEnd(a:lines, a:h)
  let l:body = a:body + (l:e < len(a:lines) ? [''] : [])
  if l:e > a:h + 1
    call remove(a:lines, a:h + 1, l:e - 1)
  endif
  call extend(a:lines, l:body, a:h + 1)
endfunction

" ----------------------------------------------------------------------------
" Step 10: sections in a fixed order that disappear when empty.
" An order is a list of [name, heading pattern]; s:Ord() builds one.
" ----------------------------------------------------------------------------

function! s:Ord(names) abort
  return map(copy(a:names), '[v:val, v:val ==# "Next Actions" ? s:next_pat'
        \ . ' : v:val ==# "Assigned To" ? s:assigned_pat : ''\C^## '' . v:val . ''\s*$'']')
endfunction

let s:footer_pat = '\C^\[\[archive\>'

let s:proj_order = s:Ord(['Description', 'Open Questions', 'Next Actions', 'Assigned To', 'Milestones',
      \ 'Decisions', 'Notes', 'Meetings', 'Links', 'Files'])

" Set section a:name: removed when a:body is empty, otherwise its heading
" (a:heading) and body are written, inserting the section at its place in
" a:order if missing.
function! s:SetSection(lines, order, name, heading, body) abort
  let l:pat = get(filter(copy(a:order), 'v:val[0] ==# a:name'), 0, ['', '\C^## ' . a:name . '\s*$'])[1]
  let l:h = match(a:lines, l:pat)
  if empty(a:body)
    if l:h >= 0
      call s:RemoveSection(a:lines, l:h)
    endif
  elseif l:h >= 0
    let a:lines[l:h] = a:heading
    call s:ReplaceBody(a:lines, l:h, a:body)
  else
    call s:InsertSection(a:lines, s:InsertPoint(a:lines, a:order, a:name), [a:heading] + a:body)
  endif
  return a:lines
endfunction

" Remove the heading at a:h and its body (keeping a dashboard footer line),
" without leaving doubled or trailing blank lines.
function! s:RemoveSection(lines, h) abort
  let l:e = s:SectionEnd(a:lines, a:h)
  let l:keep = filter(a:lines[a:h + 1 : l:e - 1], 'v:val =~# s:footer_pat')
  call remove(a:lines, a:h, l:e - 1)
  call extend(a:lines, empty(l:keep) ? [] : l:keep + [''], a:h)
  while a:h > 0 && a:h < len(a:lines) && a:lines[a:h - 1] ==# '' && a:lines[a:h] ==# ''
    call remove(a:lines, a:h)
  endwhile
  while len(a:lines) > 1 && a:lines[-1] ==# ''
    call remove(a:lines, -1)
  endwhile
endfunction

" Where section a:name goes: after the content of the nearest earlier
" section present, else before the nearest later one, else before the
" footer, else at the end.
function! s:InsertPoint(lines, order, name) abort
  let l:i = index(map(copy(a:order), 'v:val[0]'), a:name)
  for l:j in range(l:i - 1, 0, -1)
    let l:h = match(a:lines, a:order[l:j][1])
    if l:h >= 0
      let l:e = s:SectionEnd(a:lines, l:h)
      while l:e > l:h + 1 && (a:lines[l:e - 1] ==# '' || a:lines[l:e - 1] =~# s:footer_pat || a:lines[l:e - 1] =~# s:rule_pat)
        let l:e -= 1
      endwhile
      return l:e
    endif
  endfor
  for l:j in range(l:i + 1, len(a:order) - 1)
    let l:h = match(a:lines, a:order[l:j][1])
    if l:h >= 0
      return l:h
    endif
  endfor
  let l:f = match(a:lines, s:footer_pat)
  return l:f >= 0 ? l:f : len(a:lines)
endfunction

" Insert a:block at a:at with one blank line on each side.
function! s:InsertSection(lines, at, block) abort
  let l:block = (a:at > 0 && a:lines[a:at - 1] !=# '' ? [''] : []) + a:block
        \ + (a:at < len(a:lines) && a:lines[a:at] !=# '' ? [''] : [])
  call extend(a:lines, l:block, a:at)
endfunction

" Put a:help (a '>' block) right under the page's '# ' title, replacing the
" '>' block already there; a:title is added first when the page has none.
function! s:SetHelp(lines, title, help) abort
  let l:h = match(a:lines, '\C^# ')
  if l:h < 0
    call insert(a:lines, a:title, 0)
    let l:h = 0
  endif
  let l:j = l:h + 1
  while l:j < len(a:lines) && a:lines[l:j] =~# '^\s*$'
    let l:j += 1
  endwhile
  if l:j < len(a:lines) && a:lines[l:j] =~# '^>'
    let l:e = l:j
    while l:e + 1 < len(a:lines) && a:lines[l:e + 1] =~# '^>'
      let l:e += 1
    endwhile
    if a:lines[l:j : l:e] ==# a:help
      return a:lines
    endif
    call remove(a:lines, l:h + 1, l:e)
    while l:h + 1 < len(a:lines) && a:lines[l:h + 1] =~# '^\s*$'
      call remove(a:lines, l:h + 1)
    endwhile
  endif
  call s:InsertSection(a:lines, l:h + 1, a:help)
  return a:lines
endfunction

" Exactly one blank line before every heading but the first line (not inside
" fenced code blocks). Changes a:lines in place.
function! s:TidySpacing(lines) abort
  let l:i = 1
  let l:fence = get(a:lines, 0, '') =~# '^\s*```'
  while l:i < len(a:lines)
    let l:line = a:lines[l:i]
    if l:line =~# '^\s*```'
      let l:fence = !l:fence
    elseif !l:fence && l:line =~# '\C^#\{1,6}\s'
      if a:lines[l:i - 1] !=# ''
        call insert(a:lines, '', l:i)
        let l:i += 1
      else
        while l:i > 1 && a:lines[l:i - 2] ==# ''
          call remove(a:lines, l:i - 1)
          let l:i -= 1
        endwhile
      endif
    endif
    let l:i += 1
  endwhile
  return a:lines
endfunction

" Put a:new into the current buffer if it differs; a:save: write it when the
" buffer was unmodified before.
function! s:ApplyLines(new, save) abort
  call s:TidySpacing(a:new)
  call s:SetRules(a:new)
  let l:old = getline(1, '$')
  if a:new ==# l:old
    return
  endif
  let l:was_modified = &modified
  let l:view = winsaveview()
  call s:SetBuffer(l:old, a:new)
  call winrestview(l:view)
  if a:save && !l:was_modified
    silent noautocmd keepalt write
  endif
endfunction

" Hub pages (projects and areas) collect their meetings, notes and tasks.
function! s:IsProjectPage(file) abort
  return s:InWiki(a:file) && s:PageKind(s:RelOf(a:file)) =~# '\C^\%(project\|area\|resource\)$'
endfunction

" Source pages of a project, ordered: meetings newest first, then the rest
" alphabetically by title. Each: [rel, title, items].
function! s:ProjectSources(projfile) abort
  let l:dir = fnamemodify(a:projfile, ':r')
  if !isdirectory(l:dir)
    return []
  endif
  let l:owner = s:Key(a:projfile)
  let l:rootlen = len(s:Root()) + 1
  let l:meetings = []
  let l:others = []
  for l:f in globpath(l:dir, 'meetings/*.md', 0, 1) + globpath(l:dir, 'notes/*.md', 0, 1)
        \ + globpath(l:dir, 'standards/*.md', 0, 1)
    let l:k = s:Key(l:f)
    let l:rel = strpart(s:Slash(l:f), l:rootlen)
    let l:c = s:ScanFile(l:f, l:k, l:rel, l:owner)
    let s:cache[l:k] = l:c
    let l:title = matchstr(l:c[4], '\C^#\s\+\zs.*')
    if l:title ==# '' || l:title =~# '[][|]'
      let l:title = fnamemodify(l:rel, ':t:r')
    endif
    call add(l:rel =~# '\C/meetings/' ? l:meetings : l:others, [l:rel, l:title, l:c[6]])
  endfor
  call sort(l:meetings, {a, b -> a[0] ==# b[0] ? 0 : a[0] <# b[0] ? 1 : -1})
  call sort(l:others, {a, b -> tolower(a[1]) ==# tolower(b[1]) ? 0 : tolower(a[1]) ># tolower(b[1]) ? 1 : -1})
  return l:meetings + l:others
endfunction

" Online meeting join links (Teams, Zoom, Meet, Webex, and Outlook Safe
" Links wrapping them). Imports use it to find the link; hubs leave such
" links on their meeting only.
let s:join_pat = '\chttps\=://\%([a-z0-9-]\+\.\)*\%(teams\.microsoft\.\a\+\|teams\.microsoft\.us\)/l/meetup-join/[^ <>"]*'
      \ . '\|https\=://teams\.live\.com/meet/[^ <>"]*'
      \ . '\|https\=://meet\.google\.com/[a-z-]\+'
      \ . '\|https\=://\%([a-z0-9-]\+\.\)*\%(zoom\.us\|zoomgov\.com\)/[jw]/[^ <>"]*'
      \ . '\|https\=://[a-z0-9-]\+\.webex\.com/\%(meet\|join\|wbxmjs\|[a-z0-9-]\+/j\.php\)[^ <>"]*'
      \ . '\|https\=://[^ <>"]*safelinks\.protection\.outlook\.com/[^ <>"]*\%(meetup-join\|teams\.live\.com%2Fmeet\|meet\.google\.com\|zoom\.us%2F[jw]\|zoomgov\.com%2F[jw]\|webex\.com\)[^ <>"]*'

" {'q': [...], 'a': [...], 'm': [...], 'd': [...]} generated lines.
function! s:ProjectLists(sources) abort
  let l:out = {'q': [], 'a': [], 'm': [], 'd': [], 'l': [], 'n': [], 't': [], 's': [], 'g': [], 'mt': [], 'u': []}
  let l:groups = {}  " series target -> [meetings held, last date, next date]
  let l:today = s:Today()
  for [l:rel, l:title, l:items] in a:sources
    let l:link = '[[/' . fnamemodify(l:rel, ':r') . '|' . l:title . ']]'
    let l:task = l:rel =~# '\C/tasks/'
    let l:cc = get(s:cache, s:Key(s:Path(l:rel)), [])
    let l:series = get(l:cc, 13, '')
    if !l:task && l:rel =~# '\C/meetings/'
      " Every meeting, series ones too, by date (s:MeetingWeeks).
      let l:d = matchstr(l:rel, '\C\d\{4}-\d\d-\d\d')
      call add(l:out.mt, [l:d !=# '' || empty(l:cc) ? l:d : s:PageDate(l:cc),
            \ '- ' . l:link . (s:IsCancelled(l:cc) ? ' (cancelled)' : '')])
    endif
    if l:series !=# '' && s:IsCancelled(l:cc)
      " a cancelled occurrence: not counted in its series line
    elseif l:series !=# ''
      " Held up to today count (last); a later one imported ahead is next.
      let l:g = get(l:groups, l:series, [0, '', ''])
      let l:d = matchstr(l:rel, '\C\d\{4}-\d\d-\d\d')
      if l:d ># l:today
        let l:g[2] = l:g[2] ==# '' || l:d <# l:g[2] ? l:d : l:g[2]
      else
        let [l:g[0], l:g[1]] = [l:g[0] + 1, l:g[1] ># l:d ? l:g[1] : l:d]
      endif
      let l:groups[l:series] = l:g
    elseif !l:task
      call add(l:rel =~# '\C/meetings/' ? l:out.t : l:rel =~# '\C/standards/' ? l:out.s : l:out.n,
            \ '- ' . l:link . (s:IsCancelled(l:cc) ? ' (cancelled)' : ''))
    endif
    let l:src = ' ' . l:link
    let l:nu = len(get(l:cc, 31, []))
    if l:nu
      " A meeting with actions not sorted into notes yet (s:SortActions).
      call add(l:out.u, '- Sort ' . l:nu . (l:nu == 1 ? ' action' : ' actions') . ' from ' . l:title . l:src)
    endif
    for [l:type, l:text, l:extra] in l:items
      if l:task
        break   " (old task pages: not listed)
      endif
      if l:type ==# 'q'
        if !l:extra
          call add(l:out.q, '- ' . l:text . l:src)
        endif
      elseif l:type ==# 'd'
        call add(l:out.d, '- ' . l:text . l:src)
      elseif l:type ==# 'l' || l:type ==# 'u'
        " (links stay on their own page; unsorted actions: counted above)
      elseif l:type ==# 'a'
        let l:line = '- [' . l:extra . '] ' . l:text . (empty(get(l:cc, 30, [])) ? '' : s:HeadExtra(l:rel, l:text, 0)) . l:src
        let l:who = s:Assignee(l:text)
        if l:who ==# ''
          call add(l:out.a, l:line)
        else
          call add(l:out.g, [l:who, l:line])
        endif
      else
        call add(l:out[l:type], '- [' . l:extra . '] ' . l:text . l:src)
      endif
    endfor
  endfor
  " Milestones by date (the text starts with it), stable for equal dates.
  call sort(l:out.m, {a, b -> s:MDate(a) ==# s:MDate(b) ? 0 : s:MDate(a) ># s:MDate(b) ? 1 : -1})
  " Series first (A-Z), one line each, then one-off meetings (newest first).
  let l:series = []
  for [l:target, l:g] in items(l:groups)
    let l:st = s:PageHeading(s:Path(l:target . '.md'), fnamemodify(l:target, ':t'))
    let l:parts = (l:g[0] ? [l:g[0] . (l:g[0] == 1 ? ' meeting' : ' meetings') . ', last ' . l:g[1]] : [])
          \ + (l:g[2] !=# '' ? ['next ' . l:g[2]] : [])
    call add(l:series, [tolower(l:st), '- [[/' . l:target . '|' . l:st . ']] (' . join(l:parts, ', ') . ')'])
  endfor
  let l:out.ns = len(l:series)
  let l:out.t = map(sort(l:series, {a, b -> a[0] ==# b[0] ? 0 : a[0] ># b[0] ? 1 : -1}), 'v:val[1]') + l:out.t
  return l:out
endfunction

" A hub's Meetings body: a:series (its series lines), then the meetings
" a:dated ([[date, line], ...]) newest first under a heading per week,
" '### Mon 2026-11-16 -- Sun 2026-11-22'. a:upto: only the weeks up to the
" one starting that Monday (later ones left out); '' = every week.
function! s:MeetingWeeks(series, dated, upto) abort
  let l:out = copy(a:series)
  let l:week = ''
  let l:upto = a:upto ==# '' ? '' : s:DayStr(s:DateNum(a:upto) + 6)
  for [l:d, l:line] in sort(copy(a:dated), {a, b -> a[0] ==# b[0] ? 0 : a[0] <# b[0] ? 1 : -1})
    if l:upto !=# '' && l:d ># l:upto
      continue
    endif
    let l:m = s:Monday(l:d)
    if l:m !=# l:week
      let l:week = l:m
      call extend(l:out, (empty(l:out) ? [] : ['']) + ['### Mon ' . l:m . ' -- Sun ' . s:DayStr(s:DateNum(l:m) + 6)])
    endif
    call add(l:out, l:line)
  endfor
  return l:out
endfunction

function! s:MDate(line) abort
  return matchstr(a:line, '\C\] \zs\d\{4}-\d\d-\d\d')
endfunction

" Refill the generated sections of the current project page (Open Questions,
" Next Actions, Milestones, Decisions, Meetings, ...) and its own Files.
" a:save: write if the buffer was unmodified and something changed.
function! s:FillProjectPage(save) abort
  if &readonly || !&modifiable
    return
  endif
  let l:file = expand('%:p')
  let l:rel = s:RelOf(l:file)
  let l:area = s:PageKind(l:rel) ==# 'area'
  let l:res = s:PageKind(l:rel) ==# 'resource'
  let l:order = l:area ? s:area_order : l:res ? s:res_order : s:proj_order
  let l:new = s:Backfill(l:rel, getline(1, '$'))
  let l:sources = s:ProjectSources(l:file)
  let l:lists = s:ProjectLists(l:sources)
  let l:lists.p = l:area ? s:AreaProjects(l:rel) : []
  let l:lists.r = l:res ? s:Related(l:rel) : []
  let l:ng = len(l:lists.g)
  let l:lists.g = empty(l:lists.g) ? [] : s:AssignedBody(l:lists.g, {})
  " Long lists: the first g:worknotes_list_limit, then a link to All Items.
  let l:all = '[[/' . fnamemodify(l:rel, ':r') . '/all-items|'
  let l:lists.q = s:Capped(l:lists.q, 0, l:all)
  let l:lists.d = s:Capped(l:lists.d, 0, l:all)
  " Meetings: series lines, then this week's and last week's meetings by
  " week; older ones on All Items.
  let l:mon = s:Monday(s:Today())
  let l:last = s:DayStr(s:DateNum(l:mon) - 7)
  let l:older = len(filter(copy(l:lists.mt), 'v:val[0] <# l:last'))
  let l:sun = s:DayStr(s:DateNum(l:mon) + 6)
  let l:recent = filter(copy(l:lists.mt), 'v:val[0] >=# l:last && v:val[0] <=# l:sun')
  let l:lists.t = empty(l:lists.mt) && l:lists.ns == 0 ? []
        \ : s:MeetingWeeks((l:lists.ns ? l:lists.t[: l:lists.ns - 1] : []), l:recent, l:mon)
  if !empty(l:lists.mt) && empty(l:recent)
    call extend(l:lists.t, (l:lists.ns ? [''] : []) + ['- None this week or last'])
  endif
  if l:older
    call extend(l:lists.t, ['', '- ' . l:all . 'All Meetings]] (' . l:older . ' earlier)'])
  endif
  for [l:name, l:type] in [['Standards', 's'], ['Open Questions', 'q'], ['Next Actions', 'a'], ['Assigned To', 'g'],
        \ ['Milestones', 'm'], ['Decisions', 'd'], ['Projects', 'p'], ['Related', 'r'], ['Notes', 'n'],
        \ ['Meetings', 't']]
    if (l:type ==# 'p' || l:type ==# 's') && !l:area || l:type ==# 'r' && !l:res
      continue
    endif
    let l:heading = '## ' . l:name . (l:type ==# 'a' ? ' (' . len(l:lists.a) . ')' : l:type ==# 'g' ? ' (' . l:ng . ')' : '')
    call s:SetSection(l:new, l:order, l:name, l:heading, l:type ==# 'a' ? l:lists.u + l:lists.a : l:lists[l:type])
  endfor
  " Its own files only (its meetings', notes' and tasks' stay on them).
  call s:FillFiles(l:new, l:rel, l:order)
  call s:ApplyLines(l:new, a:save)
endfunction

" Buffer setup for project pages: Enter follows generated lines to their
" source; the trailing source link of generated lines is hidden (conceal),
" also on the cursor line in normal mode.
function! s:ProjectBufSetup() abort
  nmap <buffer> <CR> <Plug>(WorknotesFollow)
  if exists('+conceallevel')
    if &l:conceallevel < 2
      setlocal conceallevel=2
    endif
    setlocal concealcursor=n
  endif
  " Vim wraps by the unconcealed width, which leaves blank screen rows under
  " lines with long hidden links; these pages are generated, so don't wrap.
  setlocal nowrap
  call s:ProjectSyntax()
endfunction

" ' [[/src|Title]]' at the end of an item that has text before it (so the
" plain links in Notes/Meetings stay visible). A lookbehind, not '^...\zs':
" vimwiki's list item claims column 0, so the match must start at the link.
function! s:ProjectSyntax() abort
  if !exists('g:syntax_on')
    return
  endif
  if hlexists('WorknotesSource')
    silent! syntax clear WorknotesSource WorknotesSourceHide
  endif
  let l:rel = s:RelOf(expand('%:p'))
  if l:rel ==# 'todos.md' || l:rel ==# 'questions.md' || s:PageKind(l:rel) ==# 'person'
    " Pages that mix projects: the source's title stays visible (dimmed),
    " only the link markup is hidden.
    syntax match WorknotesSource /\C\%(^\s*[-*+]\s\+\%(\[.\]\s\+\|\%(\[.\]\)\@!\)\S.\{-}\)\@<=\s\+\[\[\/[^]]\+\]\]$/ contains=WorknotesSourceHide containedin=ALL
    syntax match WorknotesSourceHide /\[\[\/[^]|]*|\|\]\]/ contained conceal
    syntax match WorknotesSource /^<!-- outlook:\S\+ -->$/ conceal
    highlight default link WorknotesSource Comment
    return
  endif
  " The checkbox is not 'text before': '- [ ] [[/tasks/x|T]]' alone keeps its link.
  syntax match WorknotesSource /\C\%(^\s*[-*+]\s\+\%(\[.\]\s\+\|\%(\[.\]\)\@!\)\S.\{-}\)\@<=\s\+\[\[\/[^]]\+\]\]$/ conceal containedin=ALL
  syntax match WorknotesSource /^<!-- outlook:\S\+ -->$/ conceal
  highlight default link WorknotesSource Comment
endfunction

" Task links ([[/.../tasks/x|Title]]) read as plain text: the markup is
" hidden and the title is not drawn as a link (no blue underline).
function! s:TaskLinkSyntax() abort
  if !exists('g:syntax_on')
    return
  endif
  if hlexists('WorknotesTaskLink')
    silent! syntax clear WorknotesTaskLink WorknotesTaskLinkHide WorknotesGenerated WorknotesLinkBox
  endif
  " A checkbox right before a link ('[ ] [[/...]]', Today's tasks): not a
  " Markdown reference link, so the link still conceals.
  syntax match WorknotesLinkBox /\[.\]\ze \[\[\//
  " The hidden marker on generated pages.
  syntax match WorknotesGenerated /\C^<!-- worknotes: [^>]*-->$/ conceal containedin=ALL
  syntax match WorknotesTaskLink /\[\[\/\%([^]|]*\/\)\=\%(tasks\|meetings\)\/[^]|]\+|[^]]*\]\]/
        \ contains=WorknotesTaskLinkHide containedin=ALL
  syntax match WorknotesTaskLinkHide /\[\[\/[^]|]*|\|\]\]/ contained conceal
  highlight default link WorknotesTaskLink Normal
endfunction

" Enter on a project page: on a generated line, open its source at that
" line (vimwiki back-link kept, so <BS> returns); otherwise vimwiki's Enter.
function! s:Follow() abort
  if s:FollowMention()
    return
  endif
  " Read the line first: saving (s:BeforeLeave, in OpenTask/OpenPage) may
  " regenerate the page and drop a just-ticked line from under the cursor.
  let l:line = getline('.')
  let l:h = search('\C^#\{1,2}\s', 'bnW')
  let l:hline = l:h > 0 ? getline(l:h) : ''
  if l:hline =~# '\C^## \%(Links\|Files\|Links and Files\)\s*$'
    " Open the item's own link (the first one on the line), not its source.
    call cursor(line('.'), 1)
    return s:FollowLine()
  endif
  let l:generated = 0
  if l:h > 0
    for [l:pat, l:type] in s:gen_sections
      if getline(l:h) =~# l:pat
        let l:generated = 1
      endif
    endfor
  endif
  let l:m = matchlist(l:line, '\C^- \%(\[.\] \)\=\%((\%(today\|\d\+ days\=\)) \)\=\(.\{-}\)\s\+\[\[/\=\([^]|]\+\)|[^]]*\]\]$')
  if !l:generated || empty(l:m)
    return s:FollowLine()
  endif
  let [l:text, l:target] = [l:m[1], s:SrcTarget(l:line, l:m[2])]
  if l:text =~# '\C^Sort \d\+ actions\= from '
    call s:BeforeLeave()
    return s:SortFrom(s:Path(l:target . '.md'))
  endif
  if l:hline =~# s:next_pat || l:hline =~# s:assigned_pat || l:hline =~# '\C^## Open Actions\s*$'
        \ || (l:hline =~# '\C^## \%(Open Items\|Open Actions\|Carried Over\)\s*$' && l:line =~# '\C^- \[.\] ')
    call s:BeforeLeave()
    return s:GoToTask(s:Path(l:target . '.md'), s:StripProgress(l:text))
  endif
  call s:OpenPage(s:Path(l:target . '.md'))
  call cursor(1, 1)
  if search('\V' . escape(l:text, '\') . '\$', 'cW') == 0
    echom 'worknotes: that line is no longer in ' . l:target
  endif
endfunction

" The wiki-relative target (no .md) of a line's trailing source link: as
" written for '[[/x|..]]', else relative to the current page's folder.
function! s:SrcTarget(line, target) abort
  if a:line =~# '\C\s\[\[/[^]]*\]\]$'
    return a:target
  endif
  return fnamemodify(s:RelOf(expand('%:p')), ':h') . '/' . a:target
endfunction

function! s:InWiki(file) abort
  return stridx(s:Key(a:file), substitute(s:Key(s:Root()), '/*$', '/', '')) == 0
endfunction

" ============================================================================
" === Step 8: files folder (g:worknotes_files_dir) and Files sections ===
" ============================================================================

" Files root from the vimrc, expanded; '' when not configured.
function! s:FilesDir() abort
  let l:d = get(g:, 'worknotes_files_dir', '')
  return l:d ==# '' ? '' : substitute(s:Slash(fnamemodify(expand(l:d), ':p')), '/\+$', '', '')
endfunction

function! s:RelOf(file) abort
  return s:InWiki(a:file) ? strpart(s:Slash(fnamemodify(a:file, ':p')), len(s:Root()) + 1) : ''
endfunction

" 'project', 'meeting', 'note' or '' for a wiki-relative page path.
let s:kindmemo = {}
function! s:PageKind(rel) abort
  let l:k = get(s:kindmemo, a:rel, -1)
  if type(l:k) == type('')
    return l:k
  endif
  let l:k = s:PageKindOf(a:rel)
  let s:kindmemo[a:rel] = l:k
  return l:k
endfunction

function! s:PageKindOf(rel) abort
  if a:rel =~# '\C^projects/[^/]\+\.md$'
    return 'project'
  elseif a:rel =~# '\C^areas/[^/]\+\.md$'
    return 'area'
  elseif a:rel =~# '\C^resources/[^/]\+\.md$' && a:rel !=# 'resources/worknotes-guide.md'
    return 'resource'
  elseif a:rel =~# '\C^people/[^/]\+\.md$'
    return 'person'
  elseif a:rel =~# '\C^\%(projects\|areas\)/[^/]\+/series/[^/]\+\.md$'
    return 'series'
  elseif a:rel =~# '\C^\%(projects\|areas\|resources\)/[^/]\+/meetings/[^/]\+\.md$'
    return 'meeting'
  elseif a:rel =~# '\C^\%(projects\|areas\|resources\)/[^/]\+/notes/[^/]\+\.md$'
        \ || a:rel =~# '\C^areas/[^/]\+/standards/[^/]\+\.md$'
    return 'note'
  elseif a:rel =~# '\C^\%(projects\|areas\|resources\)/[^/]\+/links-and-files\.md$'
    return 'links'
  elseif a:rel =~# '\C^\%(projects\|areas\|resources\)/[^/]\+/all-items\.md$'
    return 'allitems'
  elseif a:rel =~# '\C^\%(\%(projects\|areas\|resources\)/[^/]\+/\)\=tasks/[^/]\+\.md$'
    return 'task'
  endif
  return ''
endfunction

" The page's folder under the files root (mirrors the wiki path).
function! s:PageFolder(rel) abort
  return s:FilesDir() . '/' . fnamemodify(a:rel, ':r')
endfunction

" Entries [group, name, path, source] for the files directly in a page's
" folder. Groups: 'Folders', an extension in capitals, or 'Other'. Hidden
" and lock / temp files are skipped (s:JunkFile); a project skips its
" meetings/ and notes/ folders.
function! s:FileEntries(rel, src) abort
  let l:out = []
  for l:f in globpath(s:PageFolder(a:rel), '*', 1, 1)
    let l:name = fnamemodify(l:f, ':t')
    if s:JunkFile(l:name)
      continue
    endif
    if isdirectory(l:f)
      if s:PageKind(a:rel) =~# '\C^\%(project\|area\|resource\)$' && index(['meetings', 'notes', 'tasks', 'standards', 'series'], l:name) >= 0
        continue
      endif
      let l:g = 'Folders'
    else
      let l:ext = fnamemodify(l:name, ':e')
      let l:g = l:ext ==# '' ? 'Other' : toupper(l:ext)
    endif
    call add(l:out, [l:g, l:name, s:Slash(l:f), a:src])
  endfor
  return l:out
endfunction

" Lines for a Files section: ### Folders, then one ### per extension (A-Z),
" then ### Other; names A-Z (case-insensitive).
function! s:FilesLines(entries) abort
  let l:groups = {}
  for [l:g, l:name, l:path, l:src] in a:entries
    if !has_key(l:groups, l:g)
      let l:groups[l:g] = []
    endif
    call add(l:groups[l:g], [tolower(l:name) . "\n" . l:name . "\n" . l:src,
          \ '- [[file:' . l:path . '|' . l:name . ']]' . l:src])
  endfor
  let l:order = filter(sort(keys(l:groups)), 'v:val !=# "Folders" && v:val !=# "Other"')
  let l:order = (has_key(l:groups, 'Folders') ? ['Folders'] : []) + l:order
        \ + (has_key(l:groups, 'Other') ? ['Other'] : [])
  let l:body = []
  for l:g in l:order
    call extend(l:body, (empty(l:body) ? [''] : []) + ['### ' . l:g])
    for [l:k, l:line] in sort(l:groups[l:g], {a, b -> a[0] ==# b[0] ? 0 : a[0] ># b[0] ? 1 : -1})
      call add(l:body, l:line)
    endfor
    call add(l:body, '')
  endfor
  if !empty(l:body)
    call remove(l:body, -1)
  endif
  return l:body
endfunction

function! s:FilesBody(rel) abort
  return s:FilesLines(s:FileEntries(a:rel, ''))
endfunction

" a:list cut to g:worknotes_list_limit items after its first a:keep (which
" always stay), plus '[[...all-items|+ N more]]' when anything was cut.
function! s:Capped(list, keep, link) abort
  let l:max = get(g:, 'worknotes_list_limit', 10)
  if l:max <= 0 || len(a:list) <= a:keep + l:max
    return a:list
  endif
  return a:list[: a:keep + l:max - 1] + [a:link . '+ ' . (len(a:list) - a:keep - l:max) . ' more]]']
endfunction

" <hub>/all-items.md: the full Open Questions, Decisions and Meetings of a
" hub whose page shows only the first g:worknotes_list_limit of each.
function! s:FillAllItemsPage(save) abort
  if &readonly || !&modifiable
    return
  endif
  let l:rel = s:RelOf(expand('%:p'))
  let l:hubrel = substitute(l:rel, '\C/all-items\.md$', '.md', '')
  let l:hubfile = s:Path(l:hubrel)
  let l:title = s:PageHeading(l:hubfile, fnamemodify(l:hubrel, ':t:r'))
  let l:lists = s:ProjectLists(s:ProjectSources(l:hubfile))
  let l:new = ['# ' . l:title . ' - All Items', '',
        \ s:HubLabel(l:hubrel) . ': [[/' . fnamemodify(l:hubrel, ':r') . '|' . l:title . ']]']
  let l:lists.t = s:MeetingWeeks((l:lists.ns ? l:lists.t[: l:lists.ns - 1] : []), l:lists.mt, '')
  for [l:name, l:type] in [['Open Questions', 'q'], ['Decisions', 'd'], ['Meetings', 't']]
    if !empty(l:lists[l:type])
      call extend(l:new, ['', '## ' . l:name] + l:lists[l:type])
    endif
  endfor
  call s:ApplyLines(l:new + s:GenMarker(), a:save)
endfunction

" The hidden last line of a generated page.
function! s:GenMarker() abort
  return ['', '<!-- worknotes: generated page, edits are overwritten -->']
endfunction

" Create the page's folder if needed and fill (or add) its '## Files'.
" No-op when the files root is not configured or the page has no folder.
" Meetings and tasks get no folder (they link to their project's files and
" notes with <Leader>pl); one made before 0.48 is listed while it has files.
function! s:FillFiles(lines, rel, ...) abort
  let l:kind = s:PageKind(a:rel)
  if s:FilesDir() ==# '' || l:kind !~# '\C^\%(project\|area\|resource\|meeting\|note\|task\)$'
    return a:lines
  endif
  let l:order = a:0 ? a:1 : s:Ord(['Links', 'Files'])
  let l:dir = s:PageFolder(a:rel)
  if !isdirectory(l:dir)
    " A shared folder's note (Folder:) lists that folder instead.
    if l:kind =~# '\C^\%(meeting\|task\)$' || l:kind ==# 'note' && s:HeaderIndex(a:lines, 'Folder') >= 0
      return s:SetSection(a:lines, l:order, 'Files', '## Files', [])
    endif
    call mkdir(l:dir, 'p')
  endif
  let l:body = s:FilesBody(a:rel)
  return s:SetSection(a:lines, l:order, 'Files', '## Files', l:body)
endfunction

" Meeting and note pages: make sure '## Links' exists, refresh '## Files'.
function! s:FillSubPage(save) abort
  if &readonly || !&modifiable
    return
  endif
  let l:new = getline(1, '$')
  let l:rel = s:RelOf(expand('%:p'))
  " An empty occurrence (e.g. opened from the dashboard's Today list):
  " fill it from its series.
  let l:srel = substitute(l:rel, '\C/meetings/\d\{4}-\d\d-\d\d-\([^/]\+\)$', '/series/\1', '')
  if l:new ==# [''] && l:srel !=# l:rel && filereadable(s:Path(l:srel))
    let l:new = s:OccurrenceLines(l:srel, matchstr(l:rel, '\d\{4}-\d\d-\d\d'))
  endif
  if s:PageKind(l:rel) ==# 'meeting'
    call s:SetSection(l:new, s:meeting_order, 'Carried Over', '## Carried Over', s:CarriedOver(l:new, l:rel))
  endif
  call s:Backfill(l:rel, l:new)
  call s:FillFiles(l:new, s:RelOf(expand('%:p')))
  call s:ApplyLines(l:new, a:save)
endfunction

" A meeting's or task's old files folder (before 0.48), removed when empty
" (and its meetings/ or tasks/ parent with it, when that is empty too).
function! s:DropEmptyFolder(rel) abort
  let l:dir = s:PageFolder(a:rel)
  if isdirectory(l:dir) && delete(l:dir, 'd') == 0
    call delete(fnamemodify(l:dir, ':h'), 'd')
  endif
endfunction

" <Leader>gf: open the current page's files folder (created if needed); a
" meeting's or task's is its project's (unless an old folder of its own
" still has files).
function! s:OpenFolder() abort
  if s:FilesDir() ==# ''
    return s:Err('set g:worknotes_files_dir first')
  endif
  let l:rel = s:RelOf(expand('%:p'))
  let l:kind = s:PageKind(l:rel)
  if l:kind !~# '\C^\%(project\|area\|resource\|meeting\|note\|task\)$'
    return s:Err('open a project, area, meeting, note or task page first')
  endif
  let l:dir = s:PageFolder(l:rel)
  let l:shared = l:kind ==# 'note' ? s:HeaderValue(getline(1, 12), 'Folder') : ''
  if l:shared !=# ''
    if !isdirectory(l:shared)
      return s:Err('the shared folder is not on this computer: ' . l:shared)
    endif
    call s:OpenExternal(l:shared)
    echom 'worknotes: opened ' . l:shared
    return
  endif
  if l:kind =~# '\C^\%(meeting\|task\)$' && empty(globpath(l:dir, '*', 1, 1))
    let l:hub = matchstr(l:rel, '\C^\%(projects\|areas\|resources\)/[^/]\+\ze/')
    if l:hub ==# ''
      return s:Err('this task is in no project or area, so it has no files folder')
    endif
    let l:dir = s:PageFolder(l:hub . '.md')
  endif
  if !isdirectory(l:dir)
    call mkdir(l:dir, 'p')
  endif
  call s:OpenExternal(l:dir)
  echom 'worknotes: opened ' . l:dir
endfunction

" --- <Leader>pl: link a note or a file of the project ----------------------------

" [[label, line], ...] to link from page a:self of hub a:hub: the hub's notes
" (and standards) by title, the files and folders in the hub's folder by
" name, and those in each note's folder (or shared folder) as
" 'Note Title/name'. A-Z.
function! s:LinkChoices(hub, self) abort
  let l:all = []
  let l:notes = []
  for l:f in globpath(s:Path(a:hub), 'notes/*.md', 0, 1) + globpath(s:Path(a:hub), 'standards/*.md', 0, 1)
    let l:rel = a:hub . '/' . fnamemodify(l:f, ':h:t') . '/' . fnamemodify(l:f, ':t')
    if l:rel !=# a:self
      let l:nl = s:ReadLines(l:f)[0]
      let l:title = matchstr(get(l:nl, 0, ''), '\C^#\s\+\zs.*')
      let l:title = l:title ==# '' || l:title =~# '[][|]' ? fnamemodify(l:f, ':t:r') : l:title
      call add(l:notes, [l:rel, l:title, s:HeaderValue(l:nl, 'Folder')])
      call add(l:all, [l:title, '- [[/' . fnamemodify(l:rel, ':r') . '|' . l:title . ']]'])
    endif
  endfor
  " Files: the hub's folder and each note's (a shared folder's note: that
  " folder; the others need g:worknotes_files_dir).
  for [l:pre, l:rel, l:shared] in [['', a:hub . '.md', '']] + map(copy(l:notes), '[v:val[1] . "/", v:val[0], v:val[2]]')
    let l:entries = l:shared !=# '' ? s:DirEntries(l:shared) : s:FilesDir() ==# '' ? [] : s:FileEntries(l:rel, '')
    for [l:g, l:name, l:path, l:src] in l:entries
      let l:label = l:pre . l:name . (l:g ==# 'Folders' ? '/' : '')
      call add(l:all, [l:label, '- [[file:' . l:path . '|' . l:name . ']]'])
    endfor
  endfor
  " One choice per label (the first: a note before a file of that name).
  let [l:out, l:seen] = [[], {}]
  for l:c in l:all
    if !has_key(l:seen, tolower(l:c[0]))
      let l:seen[tolower(l:c[0])] = 1
      call add(l:out, l:c)
    endif
  endfor
  return sort(l:out, {a, b -> tolower(a[0]) ==# tolower(b[0]) ? 0 : tolower(a[0]) ># tolower(b[0]) ? 1 : -1})
endfunction

" Tab completion for <Leader>pl: choices holding every typed word.
function! s:CompleteLink(lead, line, pos) abort
  let l:words = split(tolower(a:lead))
  let l:out = []
  for [l:label, l:line] in get(s:, 'linkchoices', [])
    let l:low = tolower(l:label)
    if empty(filter(copy(l:words), 'stridx(l:low, v:val) < 0'))
      call add(l:out, l:label)
    endif
  endfor
  return l:out
endfunction

" <Leader>pl on a meeting, note or task of a project / area: pick one of its
" notes or files (Tab completes); its link goes at the end of '## Links'.
function! s:PutLink() abort
  let l:rel = s:RelOf(expand('%:p'))
  let l:hub = matchstr(l:rel, '\C^\%(projects\|areas\|resources\)/[^/]\+\ze/')
  if s:PageKind(l:rel) !~# '\C^\%(meeting\|note\|task\)$' || l:hub ==# ''
    return s:Err('open a meeting, note or task of a project or area first')
  endif
  let s:linkchoices = s:LinkChoices(l:hub, l:rel)
  if empty(s:linkchoices)
    return s:Err('nothing to link yet: ' . s:PageHeading(s:Path(l:hub . '.md'), l:hub) . ' has no notes or files')
  endif
  let l:prompt = 'Link to (Tab completes notes and files): '
  let l:pick = []
  while empty(l:pick)
    call inputsave()
    let l:ans = input(l:prompt, '', 'customlist,' . s:sid . 'CompleteLink')
    call inputrestore()
    redraw
    let l:ans = substitute(l:ans, '^\s\+\|\s\+$', '', 'g')
    if l:ans ==# ''
      return
    endif
    let l:pick = filter(copy(s:linkchoices), 'tolower(v:val[0]) ==# tolower(l:ans)')
    let l:prompt = 'No note or file "' . l:ans . '". Link to (Tab completes): '
  endwhile
  let l:line = l:pick[0][1]
  " A task lists its notes under ## Notes; files (and other pages' links) go under ## Links.
  let l:notes = s:PageKind(l:rel) ==# 'task' && l:line !~# '\C\[\[file:'
  let l:new = s:AppendToSection(getline(1, '$'), l:notes ? '## Notes' : '## Links', l:line,
        \ l:notes ? '## Links' : '')
  if type(l:new) != v:t_list
    return s:Err(l:pick[0][0] . ' is linked here already')
  endif
  call s:ApplyLines(l:new, 0)
  call search('\V\^' . escape(l:line, '\') . '\$', 'cw')
  echom 'worknotes: linked ' . l:pick[0][0]
endfunction

" a:lines with a:line added at the end of section a:heading (after its last
" line of text: blank lines and the divider stay below). A missing section is
" made above a:before (a heading; '' or not there: at the end). -1 when the
" section already holds a:line.
function! s:AppendToSection(lines, heading, line, before) abort
  let l:h = match(a:lines, '\C^' . a:heading . '\s*$')
  if l:h < 0
    let l:at = a:before ==# '' ? -1 : match(a:lines, '\C^' . a:before . '\s*$')
    if l:at < 0
      return s:TidySpacing(a:lines + ['', a:heading, a:line])
    endif
    while l:at > 0 && (a:lines[l:at - 1] ==# '' || a:lines[l:at - 1] =~# s:rule_pat)
      let l:at -= 1
    endwhile
    return s:TidySpacing(extend(a:lines, ['', a:heading, a:line], l:at))
  endif
  let l:e = s:SectionEnd(a:lines, l:h)
  if index(a:lines[l:h + 1 : l:e - 1], a:line) >= 0
    return -1
  endif
  while l:e > l:h + 1 && (a:lines[l:e - 1] ==# '' || a:lines[l:e - 1] =~# s:rule_pat)
    let l:e -= 1
  endwhile
  return s:TidySpacing(extend(a:lines, [a:line], l:e))
endfunction

" --- Git Bash / Cygwin Vim (has('win32unix')) ---------------------------------
" Files and web links open with Explorer there (s:OpenExternal).

" A Git Bash path as a Windows path: /c/Users/x -> C:\Users\x.
function! s:WinNative(path) abort
  let l:p = s:Slash(a:path)
  if l:p =~# '\C^/\%(cygdrive/\)\=\a\%(/\|$\)'
    let l:p = substitute(l:p, '\C^/\%(cygdrive/\)\=\(\a\)\%(/\|$\)', '\u\1:/', '')
  elseif l:p =~# '\C^/' && executable('cygpath')
    let l:p = substitute(system('cygpath -m ' . shellescape(l:p)), '\n\+$', '', '')
  endif
  return substitute(l:p, '/', '\\', 'g')
endfunction

" Open a file, folder or web address with the system's program.
" g:worknotes_open_cmd overrides it for files and folders, and
" g:worknotes_open_url_cmd for web and mailto: addresses (each gets the
" target as its last argument).
" Git Bash and WSL: web addresses go to Windows' "open with the default
" program" (explorer.exe opens File Explorer for many of them); files and
" folders open through Explorer.
function! s:GitBashOpenCmd(target) abort
  if a:target =~# '\C^\a\a\+:'
    return 'rundll32.exe url.dll,FileProtocolHandler ' . shellescape(substitute(a:target, ' ', '%20', 'g'))
  endif
  return 'explorer.exe ' . shellescape(s:WinNative(a:target))
endfunction

function! s:WslOpenCmd(target) abort
  if a:target =~# '\C^\a\a\+:'
    return 'rundll32.exe url.dll,FileProtocolHandler ' . shellescape(substitute(a:target, ' ', '%20', 'g'))
  endif
  return 'explorer.exe "$(wslpath -w ' . shellescape(a:target) . ')"'
endfunction

" Vim running in WSL (Linux on Windows)?
function! s:IsWsl() abort
  if !exists('s:wsl')
    let s:wsl = has('unix') && !has('win32unix') && ($WSL_DISTRO_NAME !=# ''
          \ || (filereadable('/proc/version') && join(readfile('/proc/version', '', 1)) =~? 'microsoft'))
  endif
  return s:wsl
endfunction

function! s:OpenExternal(target) abort
  let l:url = a:target =~# '\C^\a\a\+:'
  if l:url && exists('g:worknotes_open_url_cmd')
    call system(g:worknotes_open_url_cmd . ' ' . shellescape(a:target))
  elseif !l:url && exists('g:worknotes_open_cmd')
    call system(g:worknotes_open_cmd . ' ' . shellescape(a:target))
  elseif has('win32unix')
    call system(s:GitBashOpenCmd(a:target))
  elseif s:IsWsl()
    call system(s:WslOpenCmd(a:target))
  elseif has('win32') || has('win64')
    let l:t = l:url ? a:target : substitute(a:target, '/', '\\', 'g')
    if exists('+shellslash')
      let l:ssl = &shellslash
      set noshellslash
    endif
    silent execute '!start "" /B ' . shellescape(l:t, 1)
    if exists('l:ssl')
      let &shellslash = l:ssl
    endif
  elseif has('mac') || has('macunix')
    call system('open ' . shellescape(a:target) . ' &')
  else
    call system('xdg-open ' . shellescape(a:target) . ' >/dev/null 2>&1 &')
  endif
endfunction

" What a link points at: ['page', path], ['file', path], ['url', address]
" or ['', '']. Handles [[target|Title]], [[target]], [text](target) and
" bare web addresses; targets: /from/wiki/root, relative/to/this/page,
" file:path (also ~ and C:), http(s)://...
function! s:ResolveLink(link) abort
  if a:link =~# '^\[\['
    let l:t = substitute(a:link[2 : -3], '|.*', '', '')
  elseif a:link =~# '^\['
    let l:t = matchstr(a:link, '\](\zs[^)]*\ze)')
    let l:t = substitute(l:t, '\s\+".*"$', '', '')
  else
    let l:t = a:link
  endif
  let l:t = substitute(l:t, '^\s\+\|\s\+$', '', 'g')
  if l:t =~# '\C^\a[[:alnum:]+.-]\+://' || l:t =~# '\C^mailto:'
    return ['url', l:t]
  endif
  let l:here = expand('%:p:h')
  if l:t =~# '\C^\%(file\|local\):'
    let l:p = substitute(l:t, '\C^\%(file\|local\):/*\ze/', '', '')
    let l:p = substitute(l:p, '\C^\%(file\|local\):', '', '')
    if l:p =~# '^\~[/\\]'
      let l:p = expand('~') . l:p[1:]
    endif
    return ['file', l:p =~# '^/\|^\a:' ? l:p : l:here . '/' . l:p]
  endif
  let l:t = substitute(l:t, '#.*$', '', '')
  if l:t ==# ''
    return ['', '']
  endif
  let l:p = l:t[0] ==# '/' ? s:Root() . l:t : l:t =~# '^\a:' ? l:t : l:here . '/' . l:t
  let l:p = simplify(l:p)
  let l:ext = fnamemodify(l:p, ':e')
  if l:ext ==# ''
    return ['page', l:p . '.md']
  endif
  return l:ext ==? 'md' ? ['page', l:p] : ['file', l:p]
endfunction

" Follow a link: wiki pages open here (Backspace comes back), files and
" web addresses open in their own programs.
function! s:FollowLinkText(link) abort
  let [l:kind, l:target] = s:ResolveLink(a:link)
  if l:kind ==# 'page'
    let l:from = expand('%:t')
    call s:OpenPage(l:target)
    " From the day's schedule or the agenda: a meeting opens where its notes go on.
    if l:from =~# '\C^\%(index\|agenda\)\.md$' && s:InWiki(l:target) && s:PageKind(s:RelOf(l:target)) ==# 'meeting'
      call s:NotesEnd()
    elseif s:InWiki(l:target) && s:PageKind(s:RelOf(l:target)) ==# 'note'
      " A link titled with one of the note's tasks lands on its heading.
      let l:title = matchstr(a:link, '\C^\[\[[^]|]*|\zs[^]]*')
      let l:i = l:title ==# '' ? -1 : s:FindHead(getline(1, '$'), s:TaskKey(l:title), 1)
      if l:i >= 0
        call cursor(l:i + 1, 1)
      endif
    endif
  elseif l:kind ==# 'file'
    if !filereadable(l:target) && !isdirectory(l:target)
      return s:Err('no such file: ' . l:target)
    endif
    call s:OpenExternal(l:target)
  elseif l:kind ==# 'url'
    call s:OpenExternal(l:target)
  endif
endfunction

" ============================================================================
" === Step 11: task pages and two-way sync ===
" ============================================================================

" A task's text in its source once it has a page: [[/<...>tasks/<slug>|Title]]
" A task's lead before its page link: '@Assignee ' and/or '! '.
let s:lead_pat = '\C^\%(!\s*\|@\a[[:alnum:]._-]*\s\+\)*'
let s:tasklink_pat = '\C^\%(!\s*\|@\a[[:alnum:]._-]*\s\+\)*\[\[/\(\%([^]|]*/\)\=tasks/[^]|]\+\)|\([^]]*\)\]\]'

" The area a project page links to ('areas/<slug>' or ''): an 'Area:' line
" above the first ## heading, holding a wiki or Markdown link (with or
" without a leading /) or just the area's name.
function! s:ParseArea(lines) abort
  let l:first = match(a:lines, '\C^## ')
  for l:line in (l:first < 0 ? a:lines[: 9] : (l:first == 0 ? [] : a:lines[: l:first - 1]))
    let l:rest = matchstr(l:line, '\c^\s*\**area\**\s*:\**\s*\zs.*')
    if l:rest ==# '' && l:line !~? '^\s*\**area\**\s*:'
      continue
    endif
    let l:t = s:LinkTargets(l:rest)
    let l:target = empty(l:t) ? 'areas/' . s:Slug(s:Visible(l:rest)) : fnamemodify(l:t[0], ':r')
    if l:target =~# '\C^areas/[^/]\+$' && filereadable(s:Path(l:target . '.md'))
      return l:target
    endif
    if !empty(l:t)
      " A link to the area by a different path form, e.g. [[hiring]].
      let l:alt = 'areas/' . fnamemodify(l:t[0], ':t:r')
      return filereadable(s:Path(l:alt . '.md')) ? l:alt : ''
    endif
    return ''
  endfor
  return ''
endfunction

" --- task headings (0.68.0) ------------------------------------------------------
" A task is a heading of a note: '## [ ] Text' (## to ####). Its body runs to
" the next heading of the same or a higher level. Done = the '[ ]' is taken
" out and the heading stays an ordinary one. '- [ ]' lines elsewhere are
" checklists; only delegated ones ('- [ ] @Name ...') are still collected.
let s:head_pat = '\C^#\{2,4}\s\+\[ \]\s\+\S'
let s:head_strip = '\C^#\{2,4}\s\+\[ \]\s\+'
let s:anyhead_strip = '\C^#\{2,4}\s\+\%(\[ \]\s\+\)\='

" End (exclusive) of the body of the heading at a:i.
function! s:HeadEnd(lines, i) abort
  let l:level = len(matchstr(a:lines[a:i], '^#*'))
  let l:e = match(a:lines, '\C^#\{1,' . max([l:level, 1]) . '}\s', a:i + 1)
  return l:e < 0 ? len(a:lines) : l:e
endfunction

" A note's open task headings: [[index, level, text, blocked, [done, total]],
" ...]: text after '[ ] ', blocked from a 'Blocked:' line right under it,
" done / total of the checkboxes in its body before the next heading.
function! s:HeadTasks(lines) abort
  let l:out = []
  let l:i = match(a:lines, s:head_pat)
  while l:i >= 0
    let l:next = match(a:lines, '\C^#', l:i + 1)
    let l:body = a:lines[l:i + 1 : (l:next < 0 ? len(a:lines) : l:next) - 1]
    let l:b = match(l:body, '\C^Blocked:')
    let l:boxes = filter(copy(l:body), 'v:val =~# s:checkbox_pat')
    call add(l:out, [l:i, len(matchstr(a:lines[l:i], '^#*')),
          \ substitute(substitute(a:lines[l:i], s:head_strip, '', ''), '\s\+$', '', ''),
          \ l:b >= 0 && l:b < 3 ? matchstr(l:body[l:b], '\C^Blocked:\s*\zs.*') : '',
          \ [len(filter(copy(l:boxes), 'v:val =~# "\\C\\[X\\]"')), len(l:boxes)]])
    let l:i = match(a:lines, s:head_pat, l:i + 1)
  endwhile
  return l:out
endfunction

" A task's key (time log, done list, matching): its text without the
" '@Name' / '!' lead and due date.
function! s:TaskKey(text) abort
  return substitute(substitute(substitute(a:text, s:due_pat, '', 'g'), s:lead_pat, '', ''), '^\s\+\|\s\+$', '', 'g')
endfunction

" A task's id: 'note rel<Tab>key'.
function! s:Tid(rel, text) abort
  return a:rel . "\t" . s:TaskKey(a:text)
endfunction

function! s:TidRel(tid) abort
  return strpart(a:tid, 0, stridx(a:tid, "\t"))
endfunction

function! s:TidKey(tid) abort
  return strpart(a:tid, stridx(a:tid, "\t") + 1)
endfunction

" A link to a task: its note, titled with the task (Enter lands on it).
function! s:TidLink(tid) abort
  return '[[/' . fnamemodify(s:TidRel(a:tid), ':r') . '|' . substitute(s:Visible(s:TidKey(a:tid)), '[][|]', '', 'g') . ']]'
endfunction

" A page's lines: its buffer's when loaded (unsaved edits too), else the file.
function! s:PageLines(path) abort
  let l:bn = s:BufFor(a:path)
  return l:bn > 0 ? getbufline(l:bn, 1, '$') : s:ReadLines(a:path)[0]
endfunction

" The heading of task a:key in a:lines (open ones; a:any: done ones too),
" -1 if none.
function! s:FindHead(lines, key, any) abort
  let l:pat = a:any ? '\C^#\{2,4}\s' : s:head_pat
  let l:i = match(a:lines, l:pat)
  while l:i >= 0
    if s:KeyMatch(s:TaskKey(substitute(a:lines[l:i], s:anyhead_strip, '', '')), a:key)
      return l:i
    endif
    let l:i = match(a:lines, l:pat, l:i + 1)
  endwhile
  return -1
endfunction

" Is a:key (a heading's) the task a:want names? A link to a task is titled
" with the visible text of a heading that has links in it.
function! s:KeyMatch(key, want) abort
  return a:key ==# a:want || (stridx(a:key, '[') >= 0 && substitute(s:Visible(a:key), '[][|]', '', 'g') ==# a:want)
endfunction

" ' ' while task a:tid is open, 'X' once done (or gone).
function! s:TaskState(tid) abort
  let l:f = s:Path(s:TidRel(a:tid))
  return filereadable(l:f) && s:FindHead(s:PageLines(l:f), s:TidKey(a:tid), 0) >= 0 ? ' ' : 'X'
endfunction

" The open task heading the cursor is in on a note page: [index, text] (0-
" based), [] if none.
function! s:HeadAt(lines, lnum) abort
  let l:i = a:lnum - 1
  while l:i >= 0
    if a:lines[l:i] =~# '\C^#\{1,6}\s'
      let l:level = len(matchstr(a:lines[l:i], '^#*'))
      if a:lines[l:i] =~# s:head_pat
        return [l:i, substitute(substitute(a:lines[l:i], s:head_strip, '', ''), '\s\+$', '', '')]
      elseif l:level <= 2 && l:i < a:lnum - 1
        return []
      endif
    endif
    let l:i -= 1
  endwhile
  return []
endfunction

" ' (done/total)' of task a:text in note a:rel (from the scan cache), and
" with a:time ' (2h 15m)' logged on it.
function! s:HeadExtra(rel, text, time) abort
  let l:out = ''
  let l:key = s:TaskKey(a:text)
  for l:h in get(get(s:cache, s:RelKey(a:rel), []), 30, [])
    if s:TaskKey(l:h[2]) ==# l:key
      let l:out = l:h[4][1] > 0 ? ' (' . l:h[4][0] . '/' . l:h[4][1] . ')' : ''
      break
    endif
  endfor
  if a:time
    let l:tid = a:rel . "\t" . l:key
    let l:t = s:SpentMins(s:SessionsOf(l:tid), l:tid)
    let l:out .= l:t > 0 ? ' (' . s:FmtMins(l:t) . ')' : ''
  endif
  return l:out
endfunction

" rel -> cache key (s:Key(s:Path(rel)): a few string calls each time).
let s:relkey = {}
function! s:RelKey(rel) abort
  if !has_key(s:relkey, a:rel)
    let s:relkey[a:rel] = s:Key(s:Path(a:rel))
  endif
  return s:relkey[a:rel]
endfunction

" A generated task line's text without the ' (1/3)' and ' (2h 15m)' added
" to it.
function! s:StripProgress(text) abort
  return substitute(a:text, '\C\%( (\d\+/\d\+)\)\=\%( (\d\+[hm]\%( \d\+m\)\=)\)\=$', '', '')
endfunction

" Open note a:src with the cursor on the task a:text (a heading, or a
" delegated '- [ ]' line); a:1: no message when it is not there.
function! s:GoToTask(src, text) abort
  if !filereadable(a:src)
    return s:Err('no such page: ' . fnamemodify(a:src, ':t'))
  endif
  call s:OpenPage(a:src)
  let l:lines = getline(1, '$')
  let l:i = s:FindHead(l:lines, s:TaskKey(a:text), 1)
  if l:i < 0
    let [l:log, l:map] = s:Logical(map(copy(l:lines), 'substitute(v:val, ''[ \t\r]\+$'', "", "")'))
    for l:k in range(len(l:log))
      if l:log[l:k] =~# s:checkbox_pat && substitute(l:log[l:k], s:checkbox_pat, '', '') ==# a:text
        let l:i = l:map[l:k]
        break
      endif
    endfor
  endif
  if l:i < 0
    call cursor(1, 1)
    return s:Err('that task is no longer in ' . fnamemodify(a:src, ':t'))
  endif
  call cursor(l:i + 1, 1)
  normal! zv
endfunction

" --- the central time log: <wiki>/.worknotes-time ------------------------------------
" One session a line: 'YYYY-MM-DD HH:MM-HH:MM<Tab>note rel<Tab>task key'.
" Kept in step when a task or its note is renamed or moved (s:TimeRekey).

function! s:TimeFile() abort
  return s:Root() . '/.worknotes-time'
endfunction

" [[session, tid], ...] (file order), read once per change of the file.
let s:timememo = [-2, -2, [], {}]
let s:timegen = 0
let s:timechk = -1
function! s:TimeLog() abort
  " (the file is looked at once a second at most; worknotes' own writes
  " reset the memo at once)
  if s:timememo[0] != -2 && s:timechk == localtime()
    return s:timememo[2]
  endif
  let s:timechk = localtime()
  let l:f = s:TimeFile()
  let [l:t, l:s] = [getftime(l:f), getfsize(l:f)]
  if l:t != s:timememo[0] || l:s != s:timememo[1]
    let [l:out, l:by] = [[], {}]
    for l:line in l:t < 0 ? [] : readfile(l:f)
      let l:p = split(l:line, "\t", 1)
      if len(l:p) >= 3 && l:p[0] =~# '\C^\d\{4}-\d\d-\d\d \d\d:\d\d-\d\d:\d\d$'
        let l:tid = l:p[1] . "\t" . join(l:p[2:], "\t")
        call add(l:out, [l:p[0], l:tid])
        let l:by[l:tid] = get(l:by, l:tid, []) + [l:p[0]]
      endif
    endfor
    let s:timememo = [l:t, l:s, l:out, l:by]
    let s:timegen += 1
  endif
  return s:timememo[2]
endfunction

" Task a:tid's sessions ['YYYY-MM-DD HH:MM-HH:MM', ...].
function! s:SessionsOf(tid) abort
  call s:TimeLog()
  return get(s:timememo[3], a:tid, [])
endfunction

" Write the log ([[session, tid], ...]), sorted by session.
function! s:TimeSave(log) abort
  let l:lines = map(sort(copy(a:log), {a, b -> a[0] ==# b[0] ? 0 : a[0] ># b[0] ? 1 : -1}),
        \ 'v:val[0] . "\t" . v:val[1]')
  call s:WriteFile(l:lines, s:TimeFile())
  let s:timememo = [-2, -2, [], {}]
endfunction

function! s:TimeAdd(sess, tid) abort
  let l:log = copy(s:TimeLog())
  if index(l:log, [a:sess, a:tid]) < 0
    call s:TimeSave(add(l:log, [a:sess, a:tid]))
  endif
endfunction

" Session a:old of a:tid becomes a:new ('' = removed).
function! s:TimeRetime(old, new, tid) abort
  let l:log = copy(s:TimeLog())
  let l:i = index(l:log, [a:old, a:tid])
  if l:i >= 0
    if a:new ==# ''
      call remove(l:log, l:i)
    else
      let l:log[l:i] = [a:new, a:tid]
    endif
    call s:TimeSave(l:log)
  endif
endfunction

" Sessions of task a:from go to task a:to. With a:from 'rel<Tab>' (no key)
" every task of that note moves to note a:to's rel (keys kept); with a
" folder ('projects/x/' and a:to 'projects/y/') every note under it.
" The done list follows.
function! s:TimeRekey(from, to) abort
  let l:log = copy(s:TimeLog())
  let l:n = 0
  for l:e in l:log
    let l:new = s:Rekeyed(l:e[1], a:from, a:to)
    if l:new !=# l:e[1]
      let l:e[1] = l:new
      let l:n += 1
    endif
  endfor
  if l:n
    call s:TimeSave(l:log)
  endif
  call s:DoneRekey(a:from, a:to)
endfunction

function! s:Rekeyed(tid, from, to) abort
  if a:from =~# '/$'
    return stridx(a:tid, a:from) == 0 ? a:to . strpart(a:tid, len(a:from)) : a:tid
  elseif a:from =~# "\t$"
    return stridx(a:tid, a:from) == 0 ? s:TidRel(a:to) . "\t" . s:TidKey(a:tid) : a:tid
  endif
  return a:tid ==# a:from ? a:to : a:tid
endfunction

" The done list's 'date<Tab>page<Tab>item' lines follow a rename / move.
function! s:DoneRekey(from, to) abort
  let l:f = s:DoneFile()
  if !filereadable(l:f)
    return
  endif
  let l:lines = readfile(l:f)
  let l:new = map(copy(l:lines), {_, v -> s:DoneLineRekey(v, a:from, a:to)})
  if l:new !=# l:lines
    call writefile(l:new, l:f)
  endif
endfunction

function! s:DoneLineRekey(line, from, to) abort
  let l:t = stridx(a:line, "\t")
  if l:t < 0
    return a:line
  endif
  let l:rest = strpart(a:line, l:t + 1)
  let l:new = s:Rekeyed(l:rest, a:from, a:to)
  return l:new ==# l:rest ? a:line : strpart(a:line, 0, l:t + 1) . l:new
endfunction

" A note is being saved (a:old -> a:new lines): a task heading that lost its
" '[ ]' is done today; one renamed in place takes its time and done date
" along; a task pasted here from another note (where it is gone) takes its
" time from there.
function! s:HeadChanges(rel, old, new) abort
  let l:o = map(s:HeadTasks(s:NoFences(map(copy(a:old), 'substitute(v:val, ''[ \t\r]\+$'', "", "")'))), 's:TaskKey(v:val[2])')
  let l:n = map(s:HeadTasks(s:NoFences(map(copy(a:new), 'substitute(v:val, ''[ \t\r]\+$'', "", "")'))), 's:TaskKey(v:val[2])')
  if l:o ==# l:n
    return
  endif
  let l:gone = filter(copy(l:o), 'index(l:n, v:val) < 0')
  let l:added = filter(copy(l:n), 'index(l:o, v:val) < 0')
  " Done: still there as an ordinary heading.
  let l:plain = {}
  for l:line in filter(copy(a:new), 'v:val =~# ''\C^#\{2,4}\s'' && v:val !~# s:head_pat')
    let l:plain[s:TaskKey(substitute(l:line, s:anyhead_strip, '', ''))] = 1
  endfor
  let l:done = filter(copy(l:gone), 'has_key(l:plain, v:val)')
  if !empty(l:done)
    call s:DoneLog(a:rel, l:done)
  endif
  call filter(l:gone, 'index(l:done, v:val) < 0')
  " Renamed in place: the same place among the note's tasks.
  let l:moved = 0
  for l:key in copy(l:gone)
    let l:at = index(l:o, l:key)
    let l:to = get(l:n, l:at, '')
    if l:to !=# '' && index(l:added, l:to) >= 0 && (len(l:o) == len(l:n) || (len(l:gone) == 1 && len(l:added) == 1))
      call s:TimeRekey(a:rel . "\t" . l:key, a:rel . "\t" . l:to)
      call remove(l:added, index(l:added, l:to))
      let l:moved = 1
    endif
  endfor
  " Pasted from another note: its sessions are under a note that no longer
  " has it.
  let l:mine = {}
  for l:e in s:TimeLog()
    if s:TidRel(l:e[1]) !=# a:rel && index(l:added, s:TidKey(l:e[1])) >= 0
      let l:mine[l:e[1]] = 1
    endif
  endfor
  for l:tid in keys(l:mine)
    let l:f = s:Path(s:TidRel(l:tid))
    if empty(s:SessionsOf(a:rel . "\t" . s:TidKey(l:tid)))
          \ && (!filereadable(l:f) || s:FindHead(s:PageLines(l:f), s:TidKey(l:tid), 1) < 0)
      call s:TimeRekey(l:tid, a:rel . "\t" . s:TidKey(l:tid))
    endif
  endfor
endfunction

function! s:PageHeading(path, fallback) abort
  let l:t = matchstr(get(s:ReadLines(a:path)[0], 0, ''), '\C^#\s\+\zs.*')
  return (l:t ==# '' || l:t =~# '[][|]') ? a:fallback : l:t
endfunction

" --- Enter -------------------------------------------------------------------

" The link text under the cursor ('' if none).
function! s:LinkAtCursor() abort
  let l:line = getline('.')
  let l:col = col('.') - 1
  let l:pos = 0
  while 1
    let [l:str, l:start, l:end] = matchstrpos(l:line, '\[\[[^]]*\]\]\|\[[^]]*\]([^)]*)\|\a\+://\S\+', l:pos)
    if l:start < 0
      return ''
    elseif l:col >= l:start && l:col < l:end
      return l:str
    endif
    let l:pos = l:end
  endwhile
endfunction

" Enter: follow the link under the cursor; without one, Vim's Enter.
function! s:EnterLink() abort
  let l:link = s:LinkAtCursor()
  if l:link ==# ''
    execute "normal! \<CR>"
  else
    call s:FollowLinkText(l:link)
  endif
endfunction

" Enter on any line: follow the link under the cursor, else the first link
" on the line (so Enter anywhere on '- Budget 2027 (3)' opens the page);
" lines without links get vimwiki's normal Enter.
function! s:FollowLine() abort
  if s:FollowMention()
    return
  endif
  " A dashboard reminder to sort a meeting's actions: the meeting and its
  " sort popup.
  if getline('.') =~# '\C^- Sort \d\+ actions\=: \[\[' && expand('%:t') ==# 'index.md'
    return s:SortFrom(s:Path(s:LinkTargets(getline('.'))[0]))
  endif
  " A dashboard Open Questions row: to the question in its page.
  if getline('.') =~# '\C^- (\%(today\|\d\+ days\=\)) ' && expand('%:t') ==# 'index.md'
        \ && getline(search('\C^#\{1,2}\s', 'bnW')) =~# '\C^## Open Questions\s*$'
    return s:Follow()
  endif
  if s:LinkAtCursor() ==# ''
    let l:col = match(getline('.'), '\[\[\|\[[^]]*\](\|\a\+://')
    if l:col >= 0
      call cursor(line('.'), l:col + 1)
    endif
  endif
  call s:EnterLink()
endfunction

" Enter on ordinary wiki pages (meetings, notes, diary, ...): on a task
" line (unless the cursor is on another link) open its task page.
function! s:FollowAny() abort
  if s:FollowMention()
    return
  endif
  if getline(search('\C^#\{1,2}\s', 'bnW')) =~# '\C^## Carried Over\s*$'
    return s:Follow()
  endif
  let l:first = s:SpanAt(line('.'))[0] + 1
  let l:line = getline(l:first)
  let l:link = s:LinkAtCursor()
  " A meeting's own action: sort it into a note.
  if l:line =~# s:todo_pat && l:line !~# s:milestone_pat && l:link ==# ''
        \ && s:PageKind(s:RelOf(expand('%:p'))) ==# 'meeting'
        \ && s:Assignee(substitute(l:line, s:checkbox_pat, '', '')) ==# ''
    return s:SortActions(l:first)
  endif
  call s:FollowLine()
endfunction

" Enter on All Todos: a task line opens its task page.
function! s:FollowTodos() abort
  if s:FollowMention()
    return
  endif
  let l:line = getline('.')
  let l:m = matchlist(l:line, '\C^- \[.\] \(.\{-}\) \[\[/\([^]|]\+\)|[^]]*\]\]$')
  if !empty(l:m)
    call s:BeforeLeave()
    return s:GoToTask(s:Path(l:m[2] . '.md'), s:StripProgress(l:m[1]))
  endif
  let l:h = search('\C^### \[\[', 'bnW')
  if l:line =~# s:checkbox_pat && l:h > 0
    let l:src = matchstr(getline(l:h), '\C^### \[\[\zs[^]|]\+')
    call s:BeforeLeave()   " after reading the line: saving rebuilds the page
    return s:GoToTask(s:Path(l:src . '.md'), s:StripProgress(substitute(l:line, s:checkbox_pat, '', '')))
  endif
  call s:FollowLine()
endfunction

" --- two-way sync ------------------------------------------------------------

" Apply checkbox states to source files. a:edits: [src path, text, state,
" prefix?] - the source checkbox line whose text equals (or, with prefix?,
" starts with) text gets the state.
function! s:ApplyEdits(edits) abort
  let l:bysrc = {}
  for l:e in a:edits
    let l:bysrc[l:e[0]] = get(l:bysrc, l:e[0], []) + [l:e]
  endfor
  for [l:src, l:list] in items(l:bysrc)
    if filereadable(l:src)
      let s:pending = l:list
      call s:EditFile(l:src, function('s:ApplyStates'))
    endif
  endfor
endfunction

function! s:ApplyStates(lines) abort
  let [l:log, l:map] = s:Logical(a:lines)
  for l:k in range(len(l:log))
    if l:log[l:k] =~# '\C^#\{2,4}\s'
      " A task heading: done = its '[ ]' taken out, open = put back.
      let l:i = l:map[l:k]
      let l:open = l:log[l:k] =~# s:head_pat
      let l:key = s:TaskKey(substitute(l:log[l:k], s:anyhead_strip, '', ''))
      for [l:src, l:want, l:state, l:prefix] in s:pending
        if l:key !=# '' && s:KeyMatch(l:key, s:TaskKey(l:want))
          if l:open && l:state !~# '[ .oO]'
            let a:lines[l:i] = substitute(a:lines[l:i], '\C^\(#\+\s\+\)\[ \]\s\+', '\1', '')
          elseif !l:open && l:state =~# '[ .oO]'
            let a:lines[l:i] = substitute(a:lines[l:i], '\C^\(#\+\s\+\)', '\1[ ] ', '')
          endif
        endif
      endfor
      continue
    endif
    if l:log[l:k] !~# s:checkbox_pat
      continue
    endif
    let l:i = l:map[l:k]
    let l:text = substitute(substitute(l:log[l:k], s:checkbox_pat, '', ''), '[ \t\r]\+$', '', '')
    for [l:src, l:want, l:state, l:prefix] in s:pending
      if (l:prefix ? stridx(substitute(l:text, s:lead_pat, '', ''), l:want) == 0 : l:text ==# l:want)
        let a:lines[l:i] = substitute(a:lines[l:i], '\C\[\zs.\ze\]', escape(l:state, '\&'), '')
      endif
    endfor
  endfor
  return a:lines
endfunction

" Project page: states of generated Next Actions / Milestones -> sources.
function! s:SyncProject() abort
  call s:SyncSections('\C^## \%(Next Actions\|Assigned To\|Milestones\)\%(\s*(\d\+)\)\=\s*$')
endfunction

" Ticked generated checkbox lines in sections matching a:pat -> sources.
function! s:SyncSections(pat) abort
  let l:edits = []
  let l:sect = 0
  for l:line in getline(1, '$')
    if l:line =~# '\C^#\{1,2}\s'
      let l:sect = l:line =~# a:pat
      continue
    endif
    let l:m = matchlist(l:line, '\C^- \[\(.\)\] \(.\{-}\)\s\+\[\[/\=\([^]|]\+\)|[^]]*\]\]$')
    if l:sect && !empty(l:m)
      call add(l:edits, [s:Path(s:SrcTarget(l:line, l:m[3]) . '.md'), s:StripProgress(l:m[2]), l:m[1], 0])
    endif
  endfor
  call s:ApplyEdits(l:edits)
endfunction

" All Todos: states of the listed todos -> their pages.
function! s:SyncTodos() abort
  let l:edits = []
  let l:src = ''
  for l:line in getline(1, '$')
    let l:m = matchlist(l:line, '\C^- \[\(.\)\] \(.\{-}\) \[\[/\([^]|]\+\)|[^]]*\]\]$')
    if !empty(l:m)
      " An Assigned To line carries its own source.
      call add(l:edits, [s:Path(l:m[3] . '.md'), s:StripProgress(l:m[2]), l:m[1], 0])
    elseif l:line =~# '\C^#\{1,3}\s'
      let l:src = matchstr(l:line, '\C^### \[\[\zs[^]|]\+')
    elseif l:src !=# '' && l:line =~# s:checkbox_pat
      call add(l:edits, [s:Path(l:src . '.md'), s:StripProgress(substitute(l:line, s:checkbox_pat, '', '')),
            \ matchstr(l:line, '\C\[\zs.\ze\]'), 0])
    endif
  endfor
  call s:ApplyEdits(l:edits)
endfunction

" Enter on every wiki page follows the line's link (task-aware where tasks
" live). All pages keep links concealed on the cursor line in normal mode.
function! s:EnterSetup(rel) abort
  let l:kind = s:PageKind(a:rel)
  if exists('+conceallevel')
    if &l:conceallevel < 2
      setlocal conceallevel=2
    endif
    setlocal concealcursor=n
  endif
  if a:rel ==# 'todos.md'
    nmap <buffer> <CR> <Plug>(WorknotesFollowTodos)
  elseif a:rel ==# 'questions.md'
    nmap <buffer> <CR> <Plug>(WorknotesFollow)
  elseif a:rel =~# '\C^\%(index\|archive\|people\)\.md$'
    nmap <buffer> <CR> <Plug>(WorknotesFollowLine)
  elseif l:kind !~# '\C^\%(project\|area\|resource\|links\|allitems\|person\|series\)$'
    nmap <buffer> <CR> <Plug>(WorknotesFollowAny)
  endif
  " Lists with aligned columns and hidden links: wrapping would break them
  " by the unconcealed width.
  if a:rel =~# '\C^\%(index\|todos\|people\|schedule\|archive\|questions\|agenda\)\.md$\|^schedule/'
    setlocal nowrap
  endif
  " Moving around (what vimwiki used to provide): links, headings, back.
  nnoremap <buffer> <silent> <Tab>   :<C-u>call <SID>NextLink(1)<CR>
  nnoremap <buffer> <silent> <S-Tab> :<C-u>call <SID>NextLink(-1)<CR>
  nnoremap <buffer> <silent> ]]      :<C-u>call search('\C^#\{1,6}\s', 'W')<CR>
  nnoremap <buffer> <silent> [[      :<C-u>call search('\C^#\{1,6}\s', 'bW')<CR>
  nnoremap <buffer> <silent> <BS>    :<C-u>call <SID>GoBack()<CR>
  if l:kind ==# 'meeting'
    nmap <buffer> ]m <Plug>(WorknotesNextMeeting)
    nmap <buffer> [m <Plug>(WorknotesPrevMeeting)
  endif
  call s:ListKeys()
  call s:PopupKeys()
  call s:LocalKeys()
  call s:BarSetup(a:rel)
  call s:WikiSyntax()
  call s:TaskLinkSyntax()
  call s:DueSyntax()
endfunction

" --- wrapping at g:worknotes_width (80): items keep one logical line ------------------

" The start of a list item, task, question or decision line: '- ', '- [ ] ',
" '1. ', '! ' (with its indent); '' for other lines.
let s:prefix_pat = '\C^\s*\%(\%([-*+]\|\d\+[.)]\)\s\+\%(\[.\]\s\+\)\=\|!\s*\)'

function! s:ItemPrefix(line) abort
  return matchstr(a:line, s:prefix_pat)
endfunction

" A line that never joins a paragraph or item: blank, heading, table row,
" code fence, divider, hidden marker.
function! s:WrapBoundary(line) abort
  return a:line =~# '^\s*$' || a:line =~# '^\s*#' || a:line =~# '^\s*|' || a:line =~# '^\s*```'
        \ || a:line =~# s:rule_pat || a:line =~# '^<!--'
endfunction

" Is a:line the wrapped rest of an item whose text starts at column a:hang?
" (indented exactly a:hang, no bullet of its own)
function! s:IsContinuation(line, hang) abort
  return a:hang > 0 && !s:WrapBoundary(a:line) && s:ItemPrefix(a:line) ==# ''
        \ && strdisplaywidth(matchstr(a:line, '^\s*')) == a:hang
endfunction

" [lines with each wrapped item joined into one line, the physical index of
" each joined line's first line]. What worknotes reads: one item, one line.
function! s:Logical(lines) abort
  " Fast path: no indented line without a bullet means nothing is wrapped.
  if match(a:lines, '^\s\+\%([-*+]\s\|\d\+[.)]\s\|!\)\@!\S') < 0
    return [copy(a:lines), range(len(a:lines))]
  endif
  let l:out = []
  let l:map = []
  let l:n = len(a:lines)
  let l:i = 0
  let l:fence = 0
  while l:i < l:n
    let l:line = a:lines[l:i]
    call add(l:out, l:line)
    call add(l:map, l:i)
    let l:i += 1
    if l:line =~# '^\s*```'
      let l:fence = !l:fence
      continue
    endif
    " Only an item followed by an indented line can have wrapped lines.
    if l:fence || l:i >= l:n || a:lines[l:i] !~# '^\s\+\S' || l:line =~# '^\s*|'
      continue
    endif
    let l:pre = s:ItemPrefix(l:line)
    if l:pre ==# ''
      continue
    endif
    let l:hang = strdisplaywidth(l:pre)
    while l:i < l:n && s:IsContinuation(a:lines[l:i], l:hang)
      let l:out[-1] = substitute(l:out[-1], '\s\+$', '', '') . ' ' . substitute(a:lines[l:i], '^\s\+\|\s\+$', '', 'g')
      let l:i += 1
    endwhile
  endwhile
  return [l:out, l:map]
endfunction

" [first, last] physical indexes of the item containing index a:idx (an
" item with its wrapped lines; another line is its own item).
function! s:ItemSpan(lines, idx) abort
  let [l:log, l:map] = s:Logical(a:lines)
  let l:k = 0
  while l:k + 1 < len(l:map) && l:map[l:k + 1] <= a:idx
    let l:k += 1
  endwhile
  return [l:map[l:k], (l:k + 1 < len(l:map) ? l:map[l:k + 1] : len(a:lines)) - 1]
endfunction

" Re-wrap (while typing) the paragraph or item the cursor is in, keeping the
" cursor on the same character. Only on pages you write in (b:worknotes_wrap).
function! s:Reflow() abort
  " The cursor line as the last keystroke left it: where a paste began.
  let l:prev = get(b:, 'worknotes_prev', [0, ''])
  let b:worknotes_prev = [line('.'), getline('.')]
  if pumvisible() || get(b:, 'worknotes_reflowing', 0)
    return
  endif
  let l:grew = line('$') - get(b:, 'worknotes_lines', line('$'))
  " Cells split by Tab arrived (a paste from Excel, Word, a web page): a table.
  if l:grew > 0 && s:PasteTable(line('.') - l:grew, line('.'), line("'[") == line('.') - l:grew ? col("'[") - 1 : 0, col('.') - 1 < len(getline('.')) ? col('.') - 1 : -1, 0)
    return
  endif
  " Code or a log arrived: a ``` block, left as it is.
  if l:grew > 1 && s:PasteCode(line('.') - l:grew, line('.'),
        \ l:prev[0] == line('.') - l:grew && stridx(getline(l:prev[0]), l:prev[1]) == 0 ? len(l:prev[1]) : 0,
        \ col('.') - 1 < len(getline('.')) ? col('.') - 1 : -1)
    let b:worknotes_prev = [line('.'), getline('.')]
    return
  endif
  if get(b:, 'worknotes_wrap', 0) <= 0
    let b:worknotes_lines = line('$')
    return
  endif
  " Several lines arrived at once (a paste): re-wrap all of them.
  if l:grew > 1
    call s:ReflowRange(max([1, line('.') - l:grew]), line('.'))
  else
    call s:ReflowAt(line('.'), 1)
  endif
  let b:worknotes_lines = line('$')
  let b:worknotes_prev = [line('.'), getline('.')]
endfunction

" Re-wrap the paragraph or item holding line a:lnum (with the cursor on the
" same character when a:withcursor). [first line, old line count, new line
" count] of what it covered.
function! s:ReflowAt(lnum, withcursor) abort
  let l:w = get(b:, 'worknotes_wrap', 0)
  let l:lnum = a:lnum
  let l:line = getline(l:lnum)
  if l:w <= 0 || s:WrapBoundary(l:line) || s:InGeneratedSection(l:lnum) || s:InFence(l:lnum)
        \ || (l:line =~# s:header_pat && match(getline(1, l:lnum - 1), '\C^##\s') < 0
        \     && match(getline(l:lnum + 1, '$'), '\C^##\s') >= 0)
        \ || s:InAttendees(l:lnum)
    return [l:lnum, 1, 1, 0]
  endif
  " The group: an item (with its wrapped lines) or a plain paragraph.
  let [l:a, l:b] = s:SpanAt(l:lnum)
  let [l:a, l:b] = [l:a + 1, l:b + 1]
  " Tasks stay on one line (keep them short); only notes, questions and
  " paragraphs wrap.
  if getline(l:a) =~# s:checkbox_pat
    return [l:a, l:b - l:a + 1, l:b - l:a + 1, 0]
  endif
  let l:pre = s:ItemPrefix(getline(l:a))
  if l:pre ==# ''
    " A paragraph: plain lines with the same indent around the cursor.
    let l:ind = matchstr(l:line, '^\s*')
    let [l:a, l:b] = [l:lnum, l:lnum]
    while l:a > 1 && !s:WrapBoundary(getline(l:a - 1)) && s:ItemPrefix(getline(l:a - 1)) ==# ''
          \ && matchstr(getline(l:a - 1), '^\s*') ==# l:ind && getline(l:a - 1) !~# s:header_pat
      let l:a -= 1
    endwhile
    while l:b < line('$') && !s:WrapBoundary(getline(l:b + 1)) && s:ItemPrefix(getline(l:b + 1)) ==# ''
          \ && matchstr(getline(l:b + 1), '^\s*') ==# l:ind
      let l:b += 1
    endwhile
    let l:pre = l:ind
  endif
  " Keep the cursor on its character if it is in this group.
  let l:cl = line('.')
  let l:track = a:withcursor && l:cl >= l:a && l:cl <= l:b
  let l:hang = repeat(' ', strdisplaywidth(l:pre))
  " The group's text, and the cursor's place in it.
  let l:segs = []
  let l:off = -1
  let l:pos = 0
  for l:n in range(l:a, l:b)
    let l:t = getline(l:n)
    let l:lead = l:n == l:a ? len(l:pre) : len(matchstr(l:t, '^\s*'))
    let l:seg = strpart(l:t, l:lead)
    if l:n != l:cl || !l:track
      let l:seg = substitute(l:seg, '\s\+$', '', '')
    endif
    if l:n == l:cl && l:track
      let l:off = l:pos + max([0, col('.') - 1 - l:lead])
    endif
    call add(l:segs, l:seg)
    let l:pos += len(l:seg) + 1
  endfor
  let l:text = join(l:segs, ' ')
  " A link is never split: its spaces are held as \x01 while filling.
  let l:text = substitute(l:text, '\[\[[^]]*\]\]\|\[[^]]*\]([^)]*)', '\=substitute(submatch(0), " ", "\x01", "g")', 'g')
  " Greedy fill, word by word, remembering where the cursor's character goes.
  let l:out = ['']
  let l:empty = 1
  let l:avail = l:w - strdisplaywidth(l:pre)
  " Also keep the whole line (hidden link targets included) within the
  " window, or Vim splits it on screen anyway.
  let l:info = getwininfo(win_getid())[0]
  let l:rawmax = l:info.width - l:info.textoff - 1 - strdisplaywidth(l:pre)
  let l:cur = [0, 0]
  let l:found = 0
  let l:p = 0
  for l:tok in split(l:text, ' ', 1)
    if !l:empty && (strdisplaywidth(s:Visible(tr(l:out[-1] . ' ' . l:tok, "\x01", ' '))) > l:avail
          \ || strdisplaywidth(l:out[-1] . ' ' . l:tok) > l:rawmax)
      call add(l:out, '')
      let l:empty = 1
    endif
    if l:empty
      let l:start = 0
      let l:out[-1] = l:tok
      let l:empty = 0
    else
      let l:start = len(l:out[-1]) + 1
      let l:out[-1] .= ' ' . l:tok
    endif
    if !l:found && l:off >= l:p && l:off <= l:p + len(l:tok)
      let l:cur = [len(l:out) - 1, l:start + l:off - l:p]
      let l:found = 1
    endif
    let l:p += len(l:tok) + 1
  endfor
  let l:new = map(l:out, '(v:key == 0 ? l:pre : l:hang) . tr(v:val, "\x01", " ")')
  if l:new ==# getline(l:a, l:b)
    return [l:a, l:b - l:a + 1, l:b - l:a + 1, 0]
  endif
  let b:worknotes_reflowing = 1
  try
    let l:old = getline(l:a, l:b)
    let l:common = min([len(l:old), len(l:new)])
    for l:k in range(l:common)
      if l:new[l:k] !=# l:old[l:k]
        call setline(l:a + l:k, l:new[l:k])
      endif
    endfor
    if len(l:new) > len(l:old)
      call append(l:a + l:common - 1, l:new[l:common :])
    elseif len(l:old) > len(l:new)
      silent execute (l:a + l:common) . ',' . l:b . 'delete _'
    endif
    if l:track
      let l:row = l:a + l:cur[0]
      call cursor(l:row, (l:cur[0] == 0 ? len(l:pre) : len(l:hang)) + l:cur[1] + 1)
    endif
  finally
    let b:worknotes_reflowing = 0
  endtry
  return [l:a, l:b - l:a + 1, len(l:new), l:track]
endfunction

" Is line a:lnum under '## Attendees' (one name or a few per line: never
" joined into a paragraph)?
function! s:InAttendees(lnum) abort
  let l:h = s:LineAbove(a:lnum, '^#\{1,6}\s')
  return l:h > 0 && getline(l:h) =~# '\C^##\s\+Attendees\s*$'
endfunction

" Re-wrap every paragraph and item touching lines a:first..a:last (after a
" paste), bottom up, keeping the cursor on its character.
function! s:ReflowRange(first, last) abort
  if get(b:, 'worknotes_wrap', 0) <= 0 || a:first < 1 || a:last < a:first
    return
  endif
  let [l:cl, l:cc] = [line('.'), col('.')]
  let l:n = min([a:last, line('$')])
  while l:n >= a:first
    call cursor(l:cl, l:cc)
    let [l:a, l:old, l:new, l:here] = s:ReflowAt(l:n, 1)
    if l:here
      let [l:cl, l:cc] = [line('.'), col('.')]
    elseif l:a + l:old - 1 < l:cl
      let l:cl += l:new - l:old
    endif
    let l:n = l:a - 1
  endwhile
  call cursor(l:cl, l:cc)
endfunction

" <Leader>= / :WorknotesRewrap: re-wrap lines a:first..a:last at
" g:worknotes_width (pages written before wrapping, or pasted around it):
" long lines split, short ones joined, items keep their hanging indent.
" Headings, tables, code blocks, tasks and generated sections stay as they are.
function! s:Rewrap(first, last) abort
  if get(b:, 'worknotes_wrap', 0) <= 0
    return s:Err('this page does not wrap (meeting and note pages do; g:worknotes_width)')
  endif
  let l:before = line('$')
  let l:w = b:worknotes_wrap
  let l:long = len(filter(getline(a:first, a:last), 'strdisplaywidth(s:Visible(v:val)) > l:w'))
  " As s:ReflowRange, bottom up, but a one-line item that fits is left
  " alone (nothing to do: most lines of a long page). Paragraph lines
  " always go through (short ones may join).
  let [l:cl, l:cc] = [line('.'), col('.')]
  let l:n = min([a:last, line('$')])
  while l:n >= a:first
    let [l:a, l:b] = s:SpanAt(l:n)
    if l:a == l:b && s:ItemPrefix(getline(l:n)) !=# '' && strdisplaywidth(s:Visible(getline(l:n))) <= l:w
      let l:n -= 1
      continue
    endif
    call cursor(l:cl, l:cc)
    let [l:a, l:old, l:new, l:here] = s:ReflowAt(l:n, 1)
    if l:here
      let [l:cl, l:cc] = [line('.'), col('.')]
    elseif l:a + l:old - 1 < l:cl
      let l:cl += l:new - l:old
    endif
    let l:n = l:a - 1
  endwhile
  call cursor(l:cl, l:cc)
  let b:worknotes_lines = line('$')
  redraw
  echo 'worknotes: re-wrapped at ' . b:worknotes_wrap . ' (' . l:long . ' long line' . (l:long == 1 ? '' : 's')
        \ . ' before; ' . l:before . ' -> ' . line('$') . ' lines)'
endfunction

" p / P / gp / gP (and in Visual mode p / P) on a page that wraps: put, then
" re-wrap what came in.
function! s:Put(reg, count, cmd, visual) abort
  execute 'normal! ' . (a:visual ? 'gv' : '') . '"' . a:reg . a:count . a:cmd
  let l:type = getregtype(a:reg)
  if l:type !~# '^\%(v\|V\)$' || !s:PasteTable(line("'["), line("']"),
        \ l:type ==# 'v' ? col("'[") - 1 : 0, l:type ==# 'v' ? s:PasteEnd(line("']"), col("']")) : -1, 0)
    if l:type !~# '^\%(v\|V\)$' || !s:PasteCode(line("'["), line("']"),
          \ l:type ==# 'v' ? col("'[") - 1 : 0, l:type ==# 'v' ? s:PasteEnd(line("']"), col("']")) : -1)
      call s:ReflowRange(line("'["), line("']"))
    endif
  endif
  let b:worknotes_lines = line('$')
endfunction

" Normal mode: many lines arriving at once (a terminal paste, :read) are
" re-wrapped too; not after undo / redo.
function! s:ReflowChanged() abort
  let l:grew = line('$') - get(b:, 'worknotes_lines', line('$'))
  let b:worknotes_lines = line('$')
  if l:grew < 1 || get(b:, 'worknotes_reflowing', 0)
    return
  endif
  let l:u = undotree()
  if l:u.seq_cur != l:u.seq_last
    return
  endif
  " Only when the changed lines are the ones that arrived.
  if line("']") - line("'[") > l:grew + 1
    return
  endif
  if s:PasteTable(line("'["), line("']"), col("'[") - 1, s:PasteEnd(line("']"), col("']")), 0) || l:grew < 2
        \ || s:PasteCode(line("'["), line("']"), col("'[") - 1, s:PasteEnd(line("']"), col("']")))
    return
  endif
  call s:ReflowRange(line("'["), line("']"))
  let b:worknotes_lines = line('$')
endfunction

" Insert-mode Ctrl-T (1) / Ctrl-D (-1): on an item with wrapped lines (or on
" a page that wraps), indent / outdent all its lines and re-wrap it; else
" Vim's own key.
function! s:ShiftKey(dir) abort
  let [l:a, l:b] = s:SpanAt(line('.'))
  if l:a == l:b && !(get(b:, 'worknotes_wrap', 0) > 0 && s:ItemPrefix(getline(l:a + 1)) !=# '')
    return a:dir > 0 ? "\<C-t>" : "\<C-d>"
  endif
  return "\<Cmd>call " . s:sid . "ShiftItem(" . a:dir . ")\<CR>"
endfunction

function! s:ShiftItem(dir) abort
  let [l:a, l:b] = s:SpanAt(line('.'))
  let l:col = col('.')
  let l:before = indent('.')
  execute 'silent ' . (l:a + 1) . ',' . (l:b + 1) . (a:dir > 0 ? '>' : '<')
  call cursor(line('.'), max([1, l:col + indent('.') - l:before]))
  call s:Reflow()
endfunction

" Is line a:lnum inside a ``` code block?
function! s:InFence(lnum) abort
  return s:FenceCount(a:lnum) % 2 == 1 && getline(a:lnum) !~# '^\s*```'
endfunction

" How many ``` lines are in lines 1..a:last (match() scans in C: fast on
" long pages).
function! s:FenceCount(last) abort
  let l:lines = getline(1, a:last)
  let l:n = 0
  let l:i = match(l:lines, '^\s*```')
  while l:i >= 0
    let l:n += 1
    let l:i = match(l:lines, '^\s*```', l:i + 1)
  endwhile
  return l:n
endfunction

" The line number of the nearest line at or above a:lnum matching a:pat
" (0 if none).
function! s:LineAbove(lnum, pat) abort
  let l:i = match(reverse(getline(1, a:lnum)), a:pat)
  return l:i < 0 ? 0 : a:lnum - l:i
endfunction

" [first, last] (0-based, as s:ItemSpan) of the item holding buffer line
" a:lnum: walks up to the item's first line and down its wrapped lines (the
" rules of s:Logical), so it costs the same on a long page.
function! s:SpanAt(lnum) abort
  if s:InFence(a:lnum)
    return [a:lnum - 1, a:lnum - 1]   " nothing is joined in a ``` block
  endif
  let l:start = a:lnum
  let l:line = getline(a:lnum)
  if a:lnum > 1 && l:line =~# '^\s\+\S' && !s:WrapBoundary(l:line) && s:ItemPrefix(l:line) ==# ''
    " A possible wrapped line: find the line it would hang from.
    let l:k = a:lnum - 1
    while l:k > 1 && a:lnum - l:k < 100 && getline(l:k) =~# '^\s\+\S'
          \ && !s:WrapBoundary(getline(l:k)) && s:ItemPrefix(getline(l:k)) ==# ''
      let l:k -= 1
    endwhile
    let l:top = getline(l:k)
    let l:pre = l:top =~# '^\s*|' ? '' : s:ItemPrefix(l:top)
    if l:pre !=# ''
      let l:hang = strdisplaywidth(l:pre)
      let l:ok = 1
      for l:j in range(l:k + 1, a:lnum)
        if !s:IsContinuation(getline(l:j), l:hang)
          let l:ok = 0
          break
        endif
      endfor
      let l:start = l:ok ? l:k : a:lnum
    endif
  endif
  let l:end = l:start
  let l:top = getline(l:start)
  let l:pre = l:top =~# '^\s*|' ? '' : s:ItemPrefix(l:top)
  if l:pre !=# ''
    let l:hang = strdisplaywidth(l:pre)
    let l:last = line('$')
    while l:end < l:last && s:IsContinuation(getline(l:end + 1), l:hang)
      let l:end += 1
    endwhile
  endif
  return [l:start - 1, l:end - 1]
endfunction

" --- typing lists (what vimwiki used to provide) ---------------------------------

" [indent, marker, checkbox, text] of a list line ('- ', '1. ', '[ ] '), or [].
function! s:ListParts(line) abort
  let l:m = matchlist(a:line, '\C^\(\s*\)\([-*+]\|\d\+[.)]\)\(\s\+\)\(\[.\]\s\+\|\[.\]$\)\=\(.*\)$')
  return empty(l:m) ? [] : [l:m[1], l:m[2] . l:m[3], l:m[4] ==# '' ? '' : '[ ] ', l:m[5]]
endfunction

" The start of the next item after a:parts: same indent and marker (numbers
" count up), an empty checkbox if the item had one.
function! s:NextItem(parts) abort
  let l:marker = a:parts[1]
  let l:n = matchstr(l:marker, '^\d\+')
  if l:n !=# ''
    let l:marker = (str2nr(l:n) + 1) . strpart(l:marker, len(l:n))
  endif
  return a:parts[0] . l:marker . a:parts[2]
endfunction

" Insert-mode Enter on a list item: a new item below (an empty item instead
" ends the list, leaving a blank line). '0 CTRL-D' clears autoindent first.
function! s:ListCR() abort
  if s:InTable(line('.'))
    return "\<Cmd>call " . s:sid . "TableMove(0)\<CR>"
  endif
  let l:p = s:ListParts(getline('.'))
  if empty(l:p) && get(b:, 'worknotes_wrap', 0) > 0
    " A wrapped line of an item: the next item, after the whole item.
    let l:first = s:SpanAt(line('.'))[0] + 1
    if l:first < line('.')
      let l:fp = s:ListParts(getline(l:first))
      if !empty(l:fp)
        return "\<CR>0\<C-d>" . s:NextItem(l:fp)
      endif
    endif
  endif
  if empty(l:p) || col('.') <= len(l:p[0] . l:p[1])
    return "\<CR>"
  endif
  if l:p[3] =~# '^\s*$'
    return "\<C-o>0\<C-o>D"
  endif
  return "\<CR>0\<C-d>" . s:NextItem(l:p)
endfunction

" Insert-mode Backspace at the end of an empty item: an empty '- [ ] '
" becomes '- ' (a plain bullet, e.g. after a task), an empty '- ' at the
" margin an empty line. Anywhere else: Vim's own Backspace.
function! s:ListBS() abort
  let l:line = getline('.')
  if col('.') <= len(l:line) || l:line !~# '\C^\s*\%([-*+]\|\d\+[.)]\)\s'
    return "\<BS>"
  endif
  if l:line =~# '\C^\s*\%([-*+]\|\d\+[.)]\)\s\+\[.\]\s*$'
    return "\<Cmd>call " . s:sid . "ListBSDo(1)\<CR>"
  elseif l:line =~# '\C^\%([-*+]\|\d\+[.)]\)\s\+$'
    return "\<Cmd>call " . s:sid . "ListBSDo(0)\<CR>"
  endif
  return "\<BS>"
endfunction

function! s:ListBSDo(box) abort
  call setline('.', a:box ? substitute(getline('.'), '\C\[.\]\s*$', '', '') : '')
  call cursor(line('.'), col([line('.'), '$']))
endfunction

" Normal-mode o / O on a list item: open a new item below / above.
function! s:ListOpen(cmd) abort
  " o on the heading of a section you write lists in: its first (or next) item.
  if a:cmd ==# 'o' && getline('.') =~# '\C^#\{2,3}\s'
    let l:lines = getline(1, '$')
    if s:ManualHeading(l:lines, line('.') - 1)
      return 'o' . s:SectionLead(l:lines, line('.') - 1, s:SectionAppendAt(l:lines, line('.') - 1))
    endif
    return 'o'
  endif
  let [l:a, l:b] = s:SpanAt(line('.'))
  let l:p = s:ListParts(getline(l:a + 1))
  if !empty(l:p) && (l:a != l:b)
    " o below a wrapped item: after its last line; O: above its first.
    return (a:cmd ==# 'o' ? (l:b + 1) . 'G' : (l:a + 1) . 'G') . a:cmd . "0\<C-d>" . (a:cmd ==# 'O' && l:p[1] =~# '^\d' ? l:p[0] . l:p[1] . l:p[2] : s:NextItem(l:p))
  endif
  if empty(l:p)
    return a:cmd
  endif
  let l:item = s:NextItem(l:p)
  if a:cmd ==# 'O' && l:p[1] =~# '^\d'
    let l:item = l:p[0] . l:p[1] . l:p[2]
  endif
  return a:cmd . "0\<C-d>" . l:item
endfunction

" Ctrl-Space: tick / untick the task on the line (a list item without a
" checkbox gets one; on a note a task heading loses its '[ ]', another
" heading gets one). Works on a visual selection too.
function! s:ToggleBox(first, last) abort
  for l:n in range(a:first, a:last)
    let l:line = getline(l:n)
    if l:line =~# s:head_pat
      " A task heading is done: its '[ ]' goes.
      call setline(l:n, substitute(l:line, '\C^\(#\+\s\+\)\[ \]\s\+', '\1', ''))
    elseif l:line =~# '\C^#\{2,4}\s\+\S' && s:PageKind(s:RelOf(expand('%:p'))) ==# 'note'
      " Any heading of a note becomes a task (or is open again).
      call setline(l:n, substitute(l:line, '\C^\(#\+\s\+\)', '\1[ ] ', ''))
    elseif l:line =~# s:checkbox_pat
      let l:state = matchstr(l:line, '\C\[\zs.\ze\]')
      call setline(l:n, substitute(l:line, '\C\[\zs.\ze\]', l:state ==# 'X' ? ' ' : 'X', ''))
    elseif l:line =~# '\C^\s*\%([-*+]\|\d\+[.)]\)\s'
      call setline(l:n, substitute(l:line, '\C^\s*\%([-*+]\|\d\+[.)]\)\s\+\zs', '[ ] ', ''))
    endif
  endfor
endfunction

function! s:ListKeys() abort
  if exists('b:worknotes_list_keys')
    return
  endif
  let b:worknotes_list_keys = 1
  " worknotes continues lists itself; Vim's comment continuation would double them.
  setlocal formatoptions-=r formatoptions-=o
  " Sub-items step in 2 spaces whatever the vimrc says (Tab, Ctrl-T, >>).
  setlocal shiftwidth=2 softtabstop=2 expandtab
  " Pages you write in wrap at g:worknotes_width, re-flowing as you type
  " (worknotes does it, so items keep their hanging indent; Vim's own
  " textwidth is off there).
  let l:rel = s:RelOf(expand('%:p'))
  let l:w = get(g:, 'worknotes_width', 80)
  if l:w > 0 && s:PageKind(l:rel) =~# '\C^\%(meeting\|note\|\)$'
        \ && l:rel !~# '\C^\%(index\|todos\|people\|schedule\|archive\)\.md$\|^schedule/'
    let b:worknotes_wrap = l:w
    setlocal textwidth=0
  endif
  inoremap <buffer> <expr> <CR> <SID>ListCR()
  inoremap <buffer> <expr> <BS> <SID>ListBS()
  inoremap <buffer> <expr> <Tab> <SID>TableTab(1)
  inoremap <buffer> <expr> <S-Tab> <SID>TableTab(-1)
  " Shift-Enter: the cell above in a table; elsewhere a new line without a bullet.
  inoremap <buffer> <expr> <S-CR> <SID>TableShiftCR()
  " Ctrl-T / Ctrl-D move a wrapped item's lines along with it.
  inoremap <buffer> <expr> <C-t> <SID>ShiftKey(1)
  inoremap <buffer> <expr> <C-d> <SID>ShiftKey(-1)
  augroup worknotes_table
    autocmd! * <buffer>
    autocmd InsertLeave <buffer> call s:TableLeave()
    autocmd TextChangedI <buffer> call s:Reflow()
    " Pastes are re-wrapped too (see s:Put, s:ReflowChanged), and cells split
    " by Tab (from Excel, Word, a web page) become a table on any page.
    autocmd InsertEnter,BufEnter <buffer> let b:worknotes_lines = line('$') | let b:worknotes_prev = [line('.'), getline('.')]
    autocmd TextChanged <buffer> call s:ReflowChanged()
  augroup END
  let b:worknotes_lines = line('$')
  for l:k in ['p', 'P', 'gp', 'gP']
    execute 'nnoremap <buffer> <silent> ' . l:k . ' :<C-u>call <SID>Put(v:register, v:count1, "' . l:k . '", 0)<CR>'
  endfor
  for l:k in ['p', 'P']
    execute 'xnoremap <buffer> <silent> ' . l:k . ' :<C-u>call <SID>Put(v:register, v:count1, "' . l:k . '", 1)<CR>'
  endfor
  nnoremap <buffer> <expr> o <SID>ListOpen('o')
  nnoremap <buffer> <expr> O <SID>ListOpen('O')
  for l:k in ['<C-Space>', '<C-@>', '<Nul>']
    execute 'nnoremap <buffer> <silent> ' . l:k . ' :<C-u>call <SID>ToggleBox(line("."), line("."))<CR>'
    execute 'xnoremap <buffer> <silent> ' . l:k . ' :<C-u>call <SID>ToggleBox(line("''<"), line("''>"))<CR>'
  endfor
endfunction

" --- section lines on every page (real lines, set on save) ------------------------

let s:rule_pat = '^\%(=\{3,}\|-\{3,}\)\s*$'

" How wide a line shows: links show their titles; on pages whose generated
" lines hide their source link, that link is not counted.
function! s:ShownWidth(line, hidesrc) abort
  let l:t = a:line
  if a:hidesrc
    let l:t = substitute(l:t, '\C\%(^\s*[-*+]\s\+\%(\[.\]\s\+\)\=\S.\{-}\)\@<=\s\+\[\[/[^]]\+\]\]$', '', '')
  endif
  return strdisplaywidth(s:Visible(l:t))
endfunction

" The page's dividers (like All Todos): a '=' line above every ## heading, a
" '-' line above every ### heading and one below the last ### section when no
" ## heading follows; each with a blank line around it, as wide as the
" page's widest line. Only lines worknotes put there are touched: a line of
" = or - right above a ## / ### heading, or the last line of the page.
" g:worknotes_rules = 0 removes them. Changes a:lines in place.
function! s:SetRules(lines, ...) abort
  let l:rel = a:0 ? a:1 : s:RelOf(expand('%:p'))
  " 1. Take out the old dividers.
  let l:i = len(a:lines) - 1
  let l:after = ''   " the next non-blank line below l:i
  let l:last = 1
  while l:i >= 0
    let l:line = a:lines[l:i]
    if l:line =~# s:rule_pat && (l:after =~# '\C^#\{2,3}\s' || (l:last && l:after =~# '^\%(<!-- worknotes:.*\)\=$'))
      call remove(a:lines, l:i)
      " and a blank line it leaves doubled
      if l:i < len(a:lines) && a:lines[l:i] ==# '' && l:i > 0 && a:lines[l:i - 1] ==# ''
        call remove(a:lines, l:i)
      endif
    elseif l:line !~# '^\s*$'
      let l:after = l:line
      let l:last = l:line =~# '^<!-- worknotes:' ? l:last : 0
    endif
    let l:i -= 1
  endwhile
  if !get(g:, 'worknotes_rules', 1)
    return a:lines
  endif
  " 2. Where the headings are (not in code blocks).
  let l:heads = []
  let l:fence = 0
  for l:i in range(len(a:lines))
    if a:lines[l:i] =~# '^\s*```'
      let l:fence = !l:fence
    elseif !l:fence && a:lines[l:i] =~# '\C^#\{2,3}\s'
      call add(l:heads, [l:i, len(matchstr(a:lines[l:i], '^#\+'))])
    endif
  endfor
  if empty(l:heads)
    return a:lines
  endif
  let l:hide = s:PageKind(l:rel) =~# '\C^\%(project\|area\|resource\|series\|links\|allitems\)$'
  let l:w = max([3] + map(copy(a:lines), 'v:val =~# "^<!-- worknotes:" ? 0 : s:ShownWidth(v:val, l:hide)'))
  if get(g:, 'worknotes_width', 80) > 0 && s:PageKind(l:rel) =~# '\C^\%(meeting\|note\|task\|\)$'
        \ && l:rel !~# '\C^\%(index\|todos\|people\|schedule\|archive\)\.md$\|^schedule/'
    let l:w = min([l:w, get(g:, 'worknotes_width', 80)])
  endif
  " 3. The closing line after the last ### section, unless a ## follows.
  if l:heads[-1][1] == 3
    let l:e = len(a:lines) - 1
    while l:e > l:heads[-1][0] && (a:lines[l:e] =~# '^\s*$' || a:lines[l:e] =~# '^<!-- worknotes:')
      let l:e -= 1
    endwhile
    call extend(a:lines, ['', repeat('-', l:w)], l:e + 1)
    if l:e + 3 < len(a:lines) && a:lines[l:e + 3] !=# ''
      call insert(a:lines, '', l:e + 3)
    endif
  endif
  " 4. Above each heading (bottom up, so the indexes stay right).
  for [l:i, l:lvl] in reverse(l:heads)
    let l:block = [repeat(l:lvl == 2 ? '=' : '-', l:w), '']
    let l:j = l:i
    while l:j > 0 && a:lines[l:j - 1] ==# ''
      let l:j -= 1
    endwhile
    " blank, divider, blank, heading (no blank above at the top of the page)
    if l:j < l:i
      call remove(a:lines, l:j, l:i - 1)
    endif
    call extend(a:lines, (l:j > 0 ? [''] : []) + l:block, l:j)
  endfor
  return a:lines
endfunction

" Tab / Shift-Tab: the next / previous link on the page (wrapping).
" Links in generated sections (Next Actions, Assigned To, Milestones,
" Decisions, Open Questions, Mentions, Carried Over ...) are skipped.
function! s:NextLink(dir) abort
  let l:start = getpos('.')
  let l:first = []
  " All Todos and person pages: Tab goes heading to heading, not task to task.
  let l:rel = s:RelOf(expand('%:p'))
  let l:skiptasks = l:rel ==# 'todos.md' || s:PageKind(l:rel) ==# 'person'
  while 1
    let l:pos = searchpos('\[\[\|\[[^]]*\](\|\a\a\+://', a:dir > 0 ? 'w' : 'bw')
    if l:pos == [0, 0] || l:pos == l:first
      " No link outside generated sections: stay put.
      call setpos('.', l:start)
      return
    endif
    if empty(l:first)
      let l:first = l:pos
    endif
    if l:rel ==# 'index.md'
      " The dashboard: Today's schedule and notices are skipped; Open
      " Questions (named like the hub pages' generated copies) stops only on
      " its All Questions link.
      let l:h = s:LineAbove(l:pos[0], '\C^#\{1,2}\s')
      let l:head = l:h > 0 ? getline(l:h) : ''
      if l:head =~# '\C^## Open Questions\s*$'
        if strpart(getline(l:pos[0]), l:pos[1] - 1) =~# '\C^\[\[questions|'
          return
        endif
      elseif l:head !~# '\C^## Today\s*$' && !s:InGeneratedSection(l:pos[0])
        return
      endif
    elseif !s:InGeneratedSection(l:pos[0]) && !(l:skiptasks && getline(l:pos[0]) =~# s:checkbox_pat)
      return
    endif
  endwhile
endfunction

function! s:InGeneratedSection(lnum) abort
  let l:h = s:LineAbove(a:lnum, '\C^#\{1,2}\s')
  if l:h == 0
    return 0
  endif
  let l:head = getline(l:h)
  " Meetings lists are skipped too (Tab is for getting around, not browsing them).
  if l:head =~# '\C^## Meetings\s*$'
    return 1
  endif
  for [l:pat, l:type] in s:gen_sections
    if l:head =~# l:pat
      return 1
    endif
  endfor
  return 0
endfunction

" Wiki pages as Markdown (no vimwiki): [[target|Title]] shows as Title,
" [[target]] as target; done tasks are dimmed.
function! s:WikiSyntax() abort
  if !exists('g:syntax_on') || &filetype ==# 'vimwiki'
    return
  endif
  silent! syntax clear WorknotesWikiLink WorknotesWikiLinkHide WorknotesDone WorknotesCheckbox
        \ WorknotesMdLink WorknotesMdLinkHide WorknotesRule WorknotesMention
  " Vim's Markdown shows an underscore inside a word (file_name) in red as
  " an error; here it is just a character.
  silent! syntax clear markdownError
  " A line of '=' (All Todos' group divider) shows like a '---' rule.
  syntax match WorknotesRule /^=\{3,}\s*$/
  highlight default link WorknotesRule markdownRule
  " The checkbox is ours: otherwise Markdown reads '[ ] [[x]]' as a
  " reference link and swallows the wiki link after it.
  syntax match WorknotesCheckbox /\C\%(^\s*[-*+]\s\+\)\@<=\[.\]\ze\%(\s\|$\)/ containedin=ALL
  syntax match WorknotesDone /\C^\s*[-*+]\s\+\[[xX-]\]\s.*$/ containedin=ALL
  " Not inside worknotes' own link rules (task links, hidden sources).
  syntax match WorknotesWikiLink /\[\[[^]]\+\]\]/ contains=WorknotesWikiLinkHide
        \ containedin=ALLBUT,WorknotesWikiLink,WorknotesWikiLinkHide,WorknotesTaskLink,WorknotesTaskLinkHide,WorknotesSource,WorknotesSourceHide,WorknotesCarriedSource,WorknotesGenerated
  syntax match WorknotesWikiLinkHide /\[\[\%([^]|]*|\)\=\|\]\]/ contained conceal
  " [text](address) shows as text.
  syntax match WorknotesMdLink /\[[^]]*\]([^)]*)/ contains=WorknotesMdLinkHide
        \ containedin=ALLBUT,WorknotesMdLink,WorknotesMdLinkHide,WorknotesWikiLink,WorknotesWikiLinkHide,WorknotesTaskLinkHide,WorknotesSource,WorknotesSourceHide,WorknotesGenerated
  syntax match WorknotesMdLinkHide /\[\ze[^]]*\](\|\]([^)]*)/ contained conceal
  " @Name (as s:mention_pat: not an email address; a trailing . _ - is
  " punctuation). Not in links, code or done tasks (those stay dim).
  syntax match WorknotesMention /\C\%(^\|[^[:alnum:]_@.\/-]\)\@1<=@\a\%([[:alnum:]._-]*[[:alnum:]]\)\=/
        \ containedin=ALLBUT,WorknotesMention,WorknotesWikiLink,WorknotesWikiLinkHide,WorknotesMdLink,WorknotesMdLinkHide,WorknotesTaskLink,WorknotesTaskLinkHide,WorknotesSource,WorknotesSourceHide,WorknotesCarriedSource,WorknotesGenerated,WorknotesDone,markdownCode,markdownCodeBlock
  highlight default link WorknotesMention Identifier
  silent! syntax clear WorknotesOldQuestion
  if expand('%:t') =~# '\C^\%(index\|questions\)\.md$'
    execute 'syntax match WorknotesOldQuestion /' . s:OldQuestionPat() . '/ containedin=ALL'
    highlight default link WorknotesOldQuestion Todo
  endif
  highlight default link WorknotesMdLink Underlined
  highlight default link WorknotesWikiLink Underlined
  highlight default link WorknotesDone Comment
  highlight default link WorknotesCheckbox Special
endfunction

" ============================================================================
" === Step 12: Areas (hub pages like projects) and project <-> area links ===
" ============================================================================

let s:sid = expand('<SID>')

let s:area_order = s:Ord(['Description', 'Standards', 'People', 'Open Questions', 'Next Actions',
      \ 'Assigned To', 'Milestones', 'Decisions', 'Projects', 'Notes', 'Meetings', 'Links', 'Files'])

function! s:AreaTemplate(name) abort
  return ['# ' . a:name, '', '## Description', '', '## People']
endfunction

" Area pages from before 0.15 (just '# Name'): add the typed sections.
function! s:MigrateArea(lines) abort
  for l:h in ['Description', 'Standards', 'People']
    if match(a:lines, '\C^## ' . l:h . '\s*$') >= 0
      return a:lines
    endif
  endfor
  let l:at = empty(a:lines) ? 0 : 1
  while l:at < len(a:lines) && a:lines[l:at] !~# '\C^#\{1,2}\s' && a:lines[l:at] =~# '^\s*$'
    let l:at += 1
  endwhile
  call s:InsertSection(a:lines, l:at, ['## Description', '', '## People'])
  return a:lines
endfunction

" Standards became a generated list of standard pages (0.16). Text typed
" under '## Standards' before that is moved into a 'General' standard page
" so nothing is lost.
function! s:MigrateStandards(lines, rel) abort
  let l:h = match(a:lines, '\C^## Standards\s*$')
  if l:h < 0
    return
  endif
  let l:area = fnamemodify(a:rel, ':r')
  let l:typed = filter(a:lines[l:h + 1 : s:SectionEnd(a:lines, l:h) - 1],
        \ {_, v -> v =~# '\S' && v !~# s:rule_pat && v !~# '\C^- \[\[/' . l:area . '/standards/'})
  if empty(l:typed)
    return
  endif
  let l:base = l:area . '/standards/general'
  let l:prel = l:base
  let l:n = 2
  while filereadable(s:Path(l:prel . '.md'))
    let l:prel = l:base . '-' . l:n
    let l:n += 1
  endwhile
  let l:atitle = matchstr(get(a:lines, 0, ''), '\C^#\s\+\zs.*')
  call mkdir(fnamemodify(s:Path(l:prel . '.md'), ':h'), 'p')
  call s:WriteFile(['# General', '', 'Area: [[/' . l:area . '|' . l:atitle . ']]', '', '## Notes']
        \ + l:typed + ['', '## Links'], s:Path(l:prel . '.md'))
  call s:ReplaceBody(a:lines, l:h, [])
  echom 'worknotes: moved your Standards text into the standard page "General"'
endfunction

" Active (not archived) pages of a kind: [[title, rel], ...] sorted by title.
function! s:ActivePages(dir) abort
  let l:archived = s:ArchivedPages()
  let l:out = []
  for l:f in globpath(s:Root(), a:dir . '/*.md', 0, 1)
    let l:rel = a:dir . '/' . fnamemodify(l:f, ':t')
    if has_key(l:archived, s:Key(l:f)) || l:rel ==# 'resources/worknotes-guide.md'
      continue
    endif
    call add(l:out, [s:PageHeading(l:f, fnamemodify(l:rel, ':t:r')), l:rel])
  endfor
  return sort(l:out, {a, b -> tolower(a[0]) ==# tolower(b[0]) ? 0 : tolower(a[0]) ># tolower(b[0]) ? 1 : -1})
endfunction

function! s:CompleteArea(lead, line, pos) abort
  return filter(map(s:ActivePages('areas'), 'v:val[0]'), 'stridx(tolower(v:val), tolower(a:lead)) == 0')
endfunction

function! s:CompleteProject(lead, line, pos) abort
  return filter(map(s:ActivePages('projects'), 'v:val[0]'), 'stridx(tolower(v:val), tolower(a:lead)) == 0')
endfunction

" Ask for an existing page of a kind ('areas'/'projects'). Returns
" [title, rel], [] for an empty answer, or 0 for an unknown name.
function! s:AskPage(prompt, dir) abort
  call inputsave()
  let l:ans = input(a:prompt, '', 'customlist,' . s:sid
        \ . get({'areas': 'CompleteArea', 'resources': 'CompleteResource'}, a:dir, 'CompleteProject'))
  call inputrestore()
  redraw
  let l:ans = substitute(l:ans, '^\s\+\|\s\+$', '', 'g')
  if l:ans ==# ''
    return []
  endif
  for l:p in s:ActivePages(a:dir)
    if tolower(l:p[0]) ==# tolower(l:ans)
      return l:p
    endif
  endfor
  call s:Err('no such ' . get({'areas': 'area', 'resources': 'resource'}, a:dir, 'project') . ': ' . l:ans)
  return 0
endfunction

" The project's 'Area:' line set to a:area ([title, rel]) or removed ([]).
function! s:SetAreaLine(lines, area) abort
  let l:i = match(a:lines, '\C^Area: ')
  if empty(a:area)
    if l:i >= 0
      call remove(a:lines, l:i)
      if l:i < len(a:lines) && l:i > 0 && a:lines[l:i] ==# '' && a:lines[l:i - 1] ==# ''
        call remove(a:lines, l:i)
      endif
    endif
    return a:lines
  endif
  let l:line = 'Area: [[/' . fnamemodify(a:area[1], ':r') . '|' . a:area[0] . ']]'
  if l:i >= 0
    let a:lines[l:i] = l:line
  else
    call s:InsertSection(a:lines, min([1, len(a:lines)]), [l:line])
  endif
  return a:lines
endfunction

" The value of header line 'a:key: value' (above the first ##), or ''.
function! s:HeaderValue(lines, key) abort
  let l:first = match(a:lines, '\C^## ')
  let l:i = match(a:lines[: (l:first < 0 ? 11 : l:first)], '\C^' . a:key . ':')
  return l:i < 0 ? '' : matchstr(a:lines[l:i], '\C^' . a:key . ':\s*\zs.\{-}\ze\s*$')
endfunction

" Set 'Time Code: a:code' in a project / area page's header.
function! s:SetTimeCode(lines, code) abort
  let l:first = match(a:lines, '\C^## ')
  let l:head = l:first < 0 ? a:lines : l:first == 0 ? [] : a:lines[: l:first - 1]
  if match(l:head, s:header_pat) >= 0
    call s:SetHeader(a:lines, 'Time Code', a:code)
  else
    call s:InsertSection(a:lines, min([1, len(a:lines)]), ['Time Code: ' . a:code])
  endif
  return a:lines
endfunction

" The time code of project / area a:rel ('projects/x.md'): its own, else
" (a project) its area's. '' = none.
function! s:TimeCode(rel) abort
  let l:k = s:Key(s:Path(a:rel))
  let l:c = get(s:cache, l:k, [])
  if empty(l:c) && filereadable(s:Path(a:rel))
    let l:c = s:ScanFile(s:Path(a:rel), l:k, a:rel, '')
  endif
  let l:code = get(l:c, 23, '')
  if l:code ==# '' && a:rel =~# '\C^projects/' && get(l:c, 8, '') !=# ''
    let l:code = s:TimeCode(l:c[8] . '.md')
  endif
  return l:code
endfunction

" Ask for a time code (trimmed; '' = Enter or Esc).
function! s:AskCode(prompt) abort
  call inputsave()
  let l:ans = input(a:prompt)
  call inputrestore()
  redraw
  return substitute(l:ans, '^\s\+\|\s\+$', '', 'g')
endfunction

function! s:SetPendingArea(lines) abort
  return s:SetAreaLine(a:lines, s:pending)
endfunction

" Projects whose 'Area:' links to a:arearel, as '- [[/projects/x|T]] (N)'.
function! s:AreaProjects(arearel) abort
  let l:target = fnamemodify(a:arearel, ':r')
  let l:out = []
  for [l:title, l:rel] in s:ActivePages('projects')
    let l:f = s:Path(l:rel)
    let l:k = s:Key(l:f)
    let l:c = s:ScanFile(l:f, l:k, l:rel, '')
    let s:cache[l:k] = l:c
    if get(l:c, 8, '') ==# l:target
      let l:pl = s:ProjectLists(s:ProjectSources(l:f))
      let l:n = len(l:pl.a) + len(l:pl.g)
      call add(l:out, '- [[/' . fnamemodify(l:rel, ':r') . '|' . l:title . ']] (' . l:n . ')')
    endif
  endfor
  return l:out
endfunction


" ============================================================================
" === Step 13: Resources (hub pages), Related backlinks, one Link key ===
" ============================================================================

let s:res_order = s:Ord(['Description', 'Key Points', 'Notes', 'Open Questions', 'Next Actions',
      \ 'Assigned To', 'Milestones', 'Decisions', 'Related', 'Links', 'Files'])

function! s:ResourceTemplate(name) abort
  return ['# ' . a:name, '', '## Description', '', '## Key Points']
endfunction

" Resource pages from before 0.17 (just '# Name'): add the typed sections.
function! s:MigrateResource(lines) abort
  for l:h in ['Description', 'Key Points']
    if match(a:lines, '\C^## ' . l:h . '\s*$') >= 0
      return a:lines
    endif
  endfor
  let l:at = empty(a:lines) ? 0 : 1
  while l:at < len(a:lines) && a:lines[l:at] !~# '\C^#\{1,2}\s' && a:lines[l:at] =~# '^\s*$'
    let l:at += 1
  endwhile
  call s:InsertSection(a:lines, l:at, ['## Description', '', '## Key Points'])
  return a:lines
endfunction

" Resource targets ('resources/<slug>') linked from a page's lines.
function! s:ResourceLinks(lines) abort
  let l:out = {}
  for l:line in filter(copy(a:lines), {_, v -> stridx(v, 'resources/') >= 0})
    for l:t in s:LinkTargets(l:line)
      if l:t =~# '\C^resources/[^/]\+\.md$'
        let l:out[fnamemodify(l:t, ':r')] = 1
      endif
    endfor
  endfor
  return keys(l:out)
endfunction

" '- [[/page|Title]]' for every page linking to resource a:resrel, except
" generated/system pages, the resource's own sub-pages and archived pages.
function! s:Related(resrel) abort
  call s:CountTodos()
  let l:target = fnamemodify(a:resrel, ':r')
  let l:out = []
  for [l:k, l:c] in items(s:cache)
    let l:rel = l:c[3]
    if index(get(l:c, 9, []), l:target) < 0 || l:rel ==# a:resrel
          \ || stridx(l:rel, l:target . '/') == 0 || s:PageKind(l:rel) =~# '\C^\%(links\|allitems\)$'
          \ || l:rel =~# '\C^\%(index\|archive\|todos\)\.md$' || l:rel ==# 'resources/worknotes-guide.md'
      continue
    endif
    let l:title = matchstr(l:c[4], '\C^#\s\+\zs.*')
    if l:title ==# '' || l:title =~# '[][|]'
      let l:title = fnamemodify(l:rel, ':t:r')
    endif
    if l:c[5] !=# ''
      let l:oc = get(s:cache, l:c[5], [])
      let l:otitle = empty(l:oc) ? '' : matchstr(l:oc[4], '\C^#\s\+\zs.*')
      let l:title = (l:otitle ==# '' ? matchstr(l:rel, '\C^[^/]\+/\zs[^/]\+') : l:otitle) . ' / ' . l:title
    endif
    call add(l:out, [tolower(l:title), '- [[/' . fnamemodify(l:rel, ':r') . '|' . l:title . ']]'])
  endfor
  return map(sort(l:out, {a, b -> a[0] ==# b[0] ? 0 : a[0] ># b[0] ? 1 : -1}), 'v:val[1]')
endfunction

" Toggle resource a:res ([title, rel]) on a page's 'Resources:' line (A-Z),
" placed after 'Area:' (or the title); the line goes when it is empty.
function! s:ToggleResource(lines, res) abort
  let l:i = match(a:lines, '\C^Resources:')
  let l:items = {}
  if l:i >= 0
    let l:pos = 0
    while 1
      let l:m = matchlist(a:lines[l:i], '\C\[\[/\([^]|]\+\)|\([^]]*\)\]\]', l:pos)
      if empty(l:m)
        break
      endif
      let l:items[l:m[1]] = l:m[2]
      let l:pos = matchend(a:lines[l:i], '\C\[\[/\([^]|]\+\)|\([^]]*\)\]\]', l:pos)
    endwhile
  endif
  let l:t = fnamemodify(a:res[1], ':r')
  if has_key(l:items, l:t)
    call remove(l:items, l:t)
    let s:toggled = 'unlinked'
  else
    let l:items[l:t] = a:res[0]
    let s:toggled = 'linked'
  endif
  if empty(l:items)
    if l:i >= 0
      call remove(a:lines, l:i)
      if l:i < len(a:lines) && l:i > 0 && a:lines[l:i] ==# '' && a:lines[l:i - 1] ==# ''
        call remove(a:lines, l:i)
      endif
    endif
    return a:lines
  endif
  let l:line = 'Resources: ' . join(map(sort(items(l:items), {a, b -> tolower(a[1]) ==# tolower(b[1]) ? 0 : tolower(a[1]) ># tolower(b[1]) ? 1 : -1}),
        \ '''[[/'' . v:val[0] . ''|'' . v:val[1] . '']]'''), ', ')
  if l:i >= 0
    let a:lines[l:i] = l:line
  else
    let l:a = match(a:lines, '\C^Area: ')
    if l:a >= 0
      call insert(a:lines, l:line, l:a + 1)
    else
      call s:InsertSection(a:lines, min([1, len(a:lines)]), [l:line])
    endif
  endif
  return a:lines
endfunction

function! s:ToggleResourcePending(lines) abort
  return s:ToggleResource(a:lines, s:pending)
endfunction

" <Leader>m: one link key. Project: 1) Area 2) Resource. Area: 1) Project
" 2) Resource. Resource: 1) Project 2) Area (adds this resource there).
function! s:Link() abort
  let l:save = [&ttimeout, &ttimeoutlen]
  set ttimeout ttimeoutlen=10
  try
    let l:file = expand('%:p')
    let l:rel = s:RelOf(l:file)
    let l:kind = s:PageKind(l:rel)
    let l:first = getline(s:SpanAt(line('.'))[0] + 1)
    let l:box = l:first =~# s:todo_pat && l:first !~# s:milestone_pat
    " On a note, in a task (not on a checklist line): it moves to another
    " note.
    if l:kind ==# 'note' && !empty(s:HeadAt(getline(1, '$'), line('.')))
          \ && (!l:box || s:Assignee(substitute(l:first, s:checkbox_pat, '', '')) ==# '')
      return s:MoveTask()
    endif
    " On an open task's line in a meeting or note: that action moves.
    if (l:kind ==# 'meeting' || l:kind ==# 'note') && !s:InGeneratedSection(line('.')) && l:box
      return s:MoveAction()
    endif
    if l:kind ==# 'meeting' || l:kind ==# 'series'
      call s:MoveMeeting()
      if l:rel =~# '\C^areas/inbox/'
        call s:RetireInbox(1)
      endif
      " Filed: its actions can be sorted into the notes there now.
      if s:PageKind(s:RelOf(expand('%:p'))) ==# 'meeting' && expand('%:p') !~# '/areas/inbox/'
            \ && !empty(s:UnsortedItems(getline(1, '$')))
        call s:SortActions(0)
      endif
      return
    endif
    if l:rel ==# s:capture_rel
      return s:FileCapture()
    endif
    let l:m = matchstr(getline('.'), '\C\[\[/\=\zsareas/inbox/\%(meetings\|series\)/[^]|]\+')
    if l:rel ==# 'areas/inbox.md' && l:m !=# ''
      " Move an Inbox meeting from its line, then come back to the Inbox.
      call s:OpenPage(s:Path(l:m . '.md'))
      call s:MoveMeeting()
      if !s:RetireInbox(1)
        call s:OpenPage(s:Path('areas/inbox.md'))
      endif
      return
    endif
    let l:menus = {'project': ['Area', 'Resource'], 'area': ['Project', 'Resource'], 'resource': ['Project', 'Area']}
    if !has_key(l:menus, l:kind)
      return s:Err('open a project, area or resource page first')
    endif
    echo 'Link: 1) ' . l:menus[l:kind][0] . '  2) ' . l:menus[l:kind][1] . '  '
    let l:c = nr2char(getchar())
    redraw | echo ''
    if l:c !~# '^[12]$'
      return
    endif
    let l:what = l:menus[l:kind][str2nr(l:c) - 1]
    let l:me = [s:PageHeading(l:file, fnamemodify(l:rel, ':t:r')), l:rel]
    if l:kind ==# 'project' && l:what ==# 'Area'
      let l:area = s:AskPage('Area (Tab completes, Enter for none): ', 'areas')
      if type(l:area) == type([])
        let s:pending = l:area
        call s:EditFile(l:file, function('s:SetPendingArea'))
        echom 'worknotes: ' . (empty(l:area) ? 'area link removed' : 'linked to area ' . l:area[0])
      endif
    elseif l:kind ==# 'area' && l:what ==# 'Project'
      let l:proj = s:AskPage('Project to link (Tab completes): ', 'projects')
      if type(l:proj) == type([]) && !empty(l:proj)
        let s:pending = l:me
        if s:EditFile(s:Path(l:proj[1]), function('s:SetPendingArea'))
          call s:FillProjectPage(1)
          echom 'worknotes: linked project ' . l:proj[0]
        endif
      endif
    elseif l:what ==# 'Resource'
      let l:res = s:AskPage('Resource (Tab completes; an already linked one is unlinked): ', 'resources')
      if type(l:res) == type([]) && !empty(l:res)
        let s:pending = l:res
        call s:EditFile(l:file, function('s:ToggleResourcePending'))
        echom 'worknotes: ' . s:toggled . ' resource ' . l:res[0]
      endif
    else
      " On a resource page: add/remove this resource on a project or area.
      let l:dir = l:what ==# 'Project' ? 'projects' : 'areas'
      let l:page = s:AskPage(l:what . ' (Tab completes; an already linked one is unlinked): ', l:dir)
      if type(l:page) == type([]) && !empty(l:page)
        let s:pending = l:me
        if s:EditFile(s:Path(l:page[1]), function('s:ToggleResourcePending'))
          call s:FillProjectPage(1)
          echom 'worknotes: ' . s:toggled . ' ' . tolower(l:what) . ' ' . l:page[0]
        endif
      endif
    endif
  finally
    let [&ttimeout, &ttimeoutlen] = l:save
  endtry
endfunction

function! s:CompleteResource(lead, line, pos) abort
  return filter(map(s:ActivePages('resources'), 'v:val[0]'), 'stridx(tolower(v:val), tolower(a:lead)) == 0')
endfunction

" ============================================================================
" === Step 14: People (@mentions, completion, person pages, Assigned To) ===
" ============================================================================

" '@Name': a letter, then letters, digits, . _ - ; the @ must start a word
" (not an email address). Trailing . _ - are punctuation, not the name.
let s:mention_pat = '\%(^\|[^[:alnum:]_@./-]\)\zs@\a[[:alnum:]._-]*'

" Is byte a:idx of a:line inside `inline code`? (@Override there is code,
" not a person.)
function! s:InCode(line, idx) abort
  return stridx(a:line, '`') >= 0 && count(strpart(a:line, 0, a:idx), '`') % 2 == 1
endfunction

function! s:CleanName(raw) abort
  return substitute(substitute(a:raw, '^@', '', ''), '[._-]\+$', '', '')
endfunction

" Mentions in a page: [[lower name, name, line index, line text], ...]
" Copies written by worknotes don't count - they are counted where they
" were written: on hub pages (a:1 'hub') only the typed sections count; on
" task pages (a:1 'task') the header block (title, Project:, Source:, the
" task's own checkbox) is a copy of the source task, only ## sections count.
let s:typed_sections = '\C^## \%(Description\|People\|Key Points\|Attendees\|Standing Agenda\|Links\)\s*$'
" A hub page's '## People' lines [first, end): its people, not mentions
" (person pages skip them, as they skip meeting Attendees).
function! s:PeopleRange(lines) abort
  let l:h = match(a:lines, '\C^## People\s*$')
  return l:h < 0 ? [0, 0] : [l:h + 1, s:SectionEnd(a:lines, l:h)]
endfunction

function! s:Mentions(lines, ...) abort
  let l:mode = a:0 ? a:1 : ''
  if exists('*matchstrlist')
    return s:MentionsFast(a:lines, l:mode)
  endif
  let l:out = []
  let l:typed = l:mode !=# 'task'
  " Only headings (for hub/task sections) and lines with '@' matter: jump
  " straight to them with the built-in list search.
  let l:jump = l:mode ==# '' ? '@' : '@\|\C^#\{1,2}\s'
  let l:i = match(a:lines, l:jump)
  while l:i >= 0
    if l:mode ==# 'hub' && a:lines[l:i] =~# '\C^#\{1,2}\s'
      let l:typed = a:lines[l:i] =~# s:typed_sections || a:lines[l:i] =~# '\C^# '
      let l:i = match(a:lines, l:jump, l:i + 1)
      continue
    elseif l:mode ==# 'task' && a:lines[l:i] =~# '\C^##\s'
      let l:typed = 1
      let l:i = match(a:lines, l:jump, l:i + 1)
      continue
    endif
    if stridx(a:lines[l:i], '@') < 0 || !l:typed
      let l:i = match(a:lines, l:jump, l:i + 1)
      continue
    endif
    let l:pos = 0
    while 1
      let [l:m, l:start, l:end] = matchstrpos(a:lines[l:i], s:mention_pat, l:pos)
      if l:start < 0
        break
      endif
      let l:name = s:CleanName(l:m)
      if !s:InCode(a:lines[l:i], l:start)
        call add(l:out, [tolower(l:name), l:name, l:i, a:lines[l:i]])
      endif
      let l:pos = l:end
    endwhile
    let l:i = match(a:lines, l:jump, l:i + 1)
  endwhile
  return l:out
endfunction

" Same as s:Mentions, with one built-in call per page (Vim 9.1+).
function! s:MentionsFast(lines, mode) abort
  " Lines that count: all; on hub pages the typed sections (and the title);
  " on task pages everything from the first ## heading on.
  let l:skip = {}
  if a:mode !=# ''
    let l:typed = a:mode !=# 'task'
    let l:h = match(a:lines, '\C^#\{1,2}\s')
    let l:from = 0
    while 1
      let l:to = l:h < 0 ? len(a:lines) : l:h
      if !l:typed
        for l:i in range(l:from, l:to - 1)
          let l:skip[l:i] = 1
        endfor
      endif
      if l:h < 0
        break
      endif
      let l:typed = a:mode ==# 'task' ? (l:typed || a:lines[l:h] =~# '\C^##\s')
            \ : (a:lines[l:h] =~# s:typed_sections || a:lines[l:h] =~# '\C^# ')
      let l:skip[l:h] = 1
      let l:from = l:h + 1
      let l:h = match(a:lines, '\C^#\{1,2}\s', l:h + 1)
    endwhile
  endif
  let l:out = []
  for l:m in matchstrlist(a:lines, s:mention_pat)
    if get(l:skip, l:m.idx, 0) || s:InCode(a:lines[l:m.idx], l:m.byteidx)
      continue
    endif
    let l:name = substitute(strpart(l:m.text, 1), '[._-]\+$', '', '')
    call add(l:out, [tolower(l:name), l:name, l:m.idx, a:lines[l:m.idx]])
  endfor
  return l:out
endfunction

" Pages whose mentions don't count (system and generated pages).
function! s:MentionSkip(rel) abort
  return a:rel =~# '\C^\%(index\|archive\|todos\|people\)\.md$' || a:rel ==# 'resources/worknotes-guide.md'
        \ || s:PageKind(a:rel) =~# '\C^\%(links\|allitems\|person\)$'
endfunction

" {lower name: [name, mentions, role]}: name = the spelling used most.
let s:people = [-1, {}]
function! s:People() abort
  if empty(s:cache)
    call s:CountTodos()
  endif
  if s:people[0] == s:gen
    return s:people[1]
  endif
  let l:map = s:PersonKeyMap()
  let l:spell = {}
  let l:pages = {}
  for l:c in values(s:cache)
    if s:PageKind(l:c[3]) ==# 'person'
      let l:pages[fnamemodify(l:c[3], ':t:r')] = l:c
    endif
    if s:MentionSkip(l:c[3])
      continue
    endif
    for l:m in get(l:c, 10, [])
      let l:low = l:m[0]
      let l:slug = has_key(l:map, l:low) ? l:map[l:low] : s:Slug(l:low)
      if !has_key(l:spell, l:slug)
        let l:spell[l:slug] = {}
      endif
      let l:spell[l:slug][l:m[1]] = get(l:spell[l:slug], l:m[1], 0) + 1
    endfor
  endfor
  " {slug: [name, mentions, role, [other handles]]}: name = the page title,
  " else the spelling used most.
  let l:out = {}
  " Groups, and the people they list, are known even if never mentioned.
  let l:size = {}
  for [l:slug, l:c] in items(l:pages)
    if empty(get(l:c, 19, []))
      continue
    endif
    let l:spell[l:slug] = get(l:spell, l:slug, {})
    let l:mem = {}
    for [l:low, l:name] in l:c[19] + (get(l:c, 20, '') ==# '' ? [] : [[tolower(l:c[20]), l:c[20]]])
      let l:ms = get(l:map, l:low, s:Slug(l:low))
      if !empty(get(get(l:pages, l:ms, []), 19, []))
        continue
      endif
      let l:mem[l:ms] = 1
      let l:d = get(l:spell, l:ms, {})
      let l:d[l:name] = get(l:d, l:name, 0)
      let l:spell[l:ms] = l:d
    endfor
    let l:size[l:slug] = len(l:mem)
  endfor
  for [l:slug, l:d] in items(l:spell)
    let l:best = ''
    let l:total = 0
    for [l:name, l:n] in items(l:d)
      let l:total += l:n
      if l:best ==# '' || l:n > l:d[l:best] || (l:n == l:d[l:best] && l:name <# l:best)
        let l:best = l:name
      endif
    endfor
    let l:c = get(l:pages, l:slug, [])
    let l:title = empty(l:c) ? '' : matchstr(l:c[4], '\C^#\s\+\zs\S\+')
    let l:out[l:slug] = [l:title !=# '' ? l:title : l:best, l:total, empty(l:c) ? '' : get(l:c, 11, ''),
          \ empty(l:c) ? [] : map(copy(get(l:c, 17, [])), 'v:val[1]'),
          \ get(l:size, l:slug, -1)]
  endfor
  let s:people = [s:gen, l:out]
  return l:out
endfunction

" Person page identity: [[lower, name] of the 'Also:' handles,
" [name, email] from 'Outlook: Name <email>'].
function! s:PersonIdentity(lines) abort
  let l:first = match(a:lines, '\C^## ')
  let l:head = l:first < 0 ? a:lines[: 9] : (l:first == 0 ? [] : a:lines[: l:first - 1])
  let l:also = []
  let l:outlook = ['', '']
  let l:members = []
  let l:lead = ''
  for l:line in l:head
    if l:line =~# '\C^Members:'
      let l:members = map(s:Mentions([l:line]), '[v:val[0], v:val[1]]')
    elseif l:line =~# '\C^Lead:'
      let l:lead = get(get(s:Mentions([l:line]), 0, []), 1, '')
    elseif l:line =~# '\C^Also:'
      let l:also = map(s:Mentions([l:line]), '[v:val[0], v:val[1]]')
    elseif l:line =~# '\C^Outlook:'
      let l:outlook = [substitute(matchstr(l:line, '\C^Outlook:\s*\zs[^<]*'), '\s\+$', '', ''),
            \ tolower(matchstr(l:line, '<\zs[^>]\+\ze>'))]
    elseif l:line =~# '\C^Email:'
      let l:typed = tolower(matchstr(l:line, s:email_pat))
    endif
  endfor
  " An address typed on the Email: line also matches Outlook invitations.
  if l:outlook[1] ==# '' && get(l:, 'typed', '') !=# ''
    let l:outlook[1] = l:typed
  endif
  return [l:also, l:outlook, l:members, l:lead]
endfunction

" {lower handle: person page slug} for every person page: its file name,
" its title and its 'Also:' handles. Unknown handles map to their own slug.
let s:keymap = [-1, {}]
function! s:PersonKeyMap() abort
  if s:keymap[0] == s:gen
    return s:keymap[1]
  endif
  let l:map = {}
  for l:c in values(s:cache)
    if s:PageKind(l:c[3]) ==# 'person'
      let l:slug = fnamemodify(l:c[3], ':t:r')
      let l:map[l:slug] = l:slug
      let l:map[tolower(matchstr(l:c[4], '\C^#\s\+\zs\S\+'))] = l:slug
      for [l:low, l:name] in get(l:c, 17, [])
        let l:map[l:low] = l:slug
      endfor
    endif
  endfor
  if has_key(l:map, '')
    call remove(l:map, '')
  endif
  let s:keymap = [s:gen, l:map]
  return l:map
endfunction

function! s:PersonOf(name) abort
  if empty(s:cache)
    call s:CountTodos()
  endif
  let l:map = s:PersonKeyMap()
  let l:low = tolower(a:name)
  return has_key(l:map, l:low) ? l:map[l:low] : s:Slug(l:low)
endfunction

function! s:PersonLink(name) abort
  return '[[/people/' . s:PersonOf(a:name) . '|' . a:name . ']]'
endfunction

" The assignee of a task text ('' if it does not start with @Name).
function! s:Assignee(text) abort
  let l:m = matchstr(s:Visible(a:text), '^\s*\zs@\a[[:alnum:]._-]*')
  return l:m ==# '' ? '' : s:CleanName(l:m)
endfunction

" Assigned task lines ([name, line] pairs) as one flat list, by person A-Z
" (each line starts with the @Name); a person's tasks keep their order.
function! s:AssignedBody(pairs, people) abort
  let l:groups = {}
  for [l:name, l:line] in a:pairs
    let l:slug = s:PersonOf(l:name)
    let l:groups[l:slug] = get(l:groups, l:slug, []) + [l:line]
  endfor
  let l:body = []
  for l:slug in sort(keys(l:groups))
    call extend(l:body, l:groups[l:slug])
  endfor
  return l:body
endfunction

" --- completion while typing -------------------------------------------------

function! s:MentionComplete() abort
  if !s:InWiki(expand('%:p'))
    return
  endif
  let l:col = col('.') - 1
  let l:before = l:col > 0 ? getline('.')[: l:col - 1] : ''
  let l:typed = matchstr(l:before, '\%(^\|[^[:alnum:]_@./-]\)@\zs\a[[:alnum:]._-]*$')
  if l:typed ==# ''
    return
  endif
  let l:people = copy(s:People())
  " Names typed in this page count too, even before it is saved.
  if s:InCode(l:before, len(l:before)) || s:InFence(line('.'))
    return
  endif
  for [l:low, l:name, l:idx, l:text] in s:Mentions(s:NoFences(getline(1, '$')))
    let l:slug = s:PersonOf(l:low)
    if !has_key(l:people, l:slug) && l:low !=# tolower(l:typed)
      let l:people[l:slug] = [l:name, 0, '', [], -1]
    endif
  endfor
  " Every handle of a person is offered (an Also: handle shows whose it is).
  let l:items = []
  for [l:slug, l:p] in sort(items(l:people), {a, b -> tolower(a[1][0]) ==# tolower(b[1][0]) ? 0 : tolower(a[1][0]) ># tolower(b[1][0]) ? 1 : -1})
    let [l:name, l:n, l:role, l:also, l:size] = l:p + (len(l:p) < 5 ? [-1] : [])
    for l:handle in [l:name] + l:also
      if stridx(tolower(l:handle), tolower(l:typed)) == 0
        call add(l:items, {'word': l:handle, 'menu': (l:handle ==# l:name ? '' : '= ' . l:name . ' ')
              \ . (l:size >= 0 ? '(group: ' . l:size . ') ' : '') . (l:role ==# '' ? '' : l:role . ' ') . '(' . l:n . ')'})
      endif
    endfor
  endfor
  if !empty(l:items)
    call complete(col('.') - len(l:typed), l:items)
  endif
endfunction

" Insert-mode keys for the popup, wrapping whatever the key did before
" (vimwiki's table Tab, list-continuing Enter, ...).
function! s:WrapInsertKey(key, name) abort
  let l:d = maparg(a:key, 'i', 0, 1)
  let l:plug = '<Plug>(WorknotesOrig' . a:name . ')'
  if empty(l:d) || get(l:d, 'buffer', 0) == 0 && l:d.rhs =~# 'Worknotes'
    execute 'inoremap <buffer> ' . l:plug . ' ' . a:key
  else
    execute (l:d.noremap ? 'inoremap' : 'imap') . (l:d.expr ? ' <expr>' : '') . (l:d.silent ? ' <silent>' : '')
          \ . ' <buffer> ' . l:plug . ' ' . l:d.rhs
  endif
endfunction

function! s:PopupKeys() abort
  if exists('b:worknotes_popup_keys')
    return
  endif
  let b:worknotes_popup_keys = 1
  setlocal completeopt=menuone,noinsert,noselect
  call s:WrapInsertKey('<Tab>', 'Tab')
  call s:WrapInsertKey('<S-Tab>', 'STab')
  call s:WrapInsertKey('<CR>', 'CR')
  imap <buffer> <expr> <Tab>   pumvisible() ? "\<C-n>" : "\<Plug>(WorknotesOrigTab)"
  imap <buffer> <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<Plug>(WorknotesOrigSTab)"
  imap <buffer> <expr> <CR>    !pumvisible() ? "\<Plug>(WorknotesOrigCR)"
        \ : complete_info(['selected']).selected < 0 ? "\<C-e>\<Plug>(WorknotesOrigCR)"
        \ : complete_info(['mode']).mode ==# 'eval' ? "\<C-y> " : "\<C-y>"
endfunction

" --- person pages ------------------------------------------------------------

" A page's date: YYYY-MM-DD in its path (meetings, diary), else its mtime.
function! s:PageDate(c) abort
  let l:d = matchstr(a:c[3], '\d\{4}-\d\d-\d\d')
  return l:d !=# '' ? l:d : strftime('%Y-%m-%d', a:c[0])
endfunction

function! s:SourceTitle(c) abort
  let l:title = matchstr(a:c[4], '\C^#\s\+\zs.*')
  if l:title ==# '' || l:title =~# '[][|]'
    let l:title = fnamemodify(a:c[3], ':t:r')
  endif
  if a:c[5] !=# ''
    let l:oc = get(s:cache, a:c[5], [])
    let l:otitle = empty(l:oc) ? '' : matchstr(l:oc[4], '\C^#\s\+\zs.*')
    let l:title = (l:otitle ==# '' ? matchstr(a:c[3], '\C^[^/]\+/\zs[^/]\+') : l:otitle) . ' / ' . l:title
  endif
  return l:title
endfunction

" {slug: {cache key: 1}} - pages that mention a person or list them as an
" attendee; rebuilt once per scan generation.
let s:personidx = [-1, {}]
function! s:PersonIndex() abort
  if s:personidx[0] == s:gen
    return s:personidx[1]
  endif
  let l:idx = {}
  let l:slugs = {}   " each distinct name is resolved once
  for [l:k, l:c] in items(s:cache)
    if s:MentionSkip(l:c[3])
      continue
    endif
    for l:m in get(l:c, 10, []) + get(l:c, 12, [])
      let l:low = l:m[0]
      if !has_key(l:slugs, l:low)
        let l:slugs[l:low] = s:PersonOf(l:low)
      endif
      let l:slug = l:slugs[l:low]
      if !has_key(l:idx, l:slug)
        let l:idx[l:slug] = {}
      endif
      let l:idx[l:slug][l:k] = 1
    endfor
  endfor
  let s:personidx = [s:gen, l:idx]
  return l:idx
endfunction

" Open Actions and Mentions of the person with page slug a:slug.
function! s:PersonLists(slug) abort
  call s:CountTodos()
  let l:actions = []
  let l:dated = []
  let l:meetings = []
  for l:k in keys(get(s:PersonIndex(), a:slug, {}))
    let l:c = s:cache[l:k]
    let l:src = ' [[/' . fnamemodify(l:c[3], ':r') . '|' . s:SourceTitle(l:c) . ']]'
    " Listed as an attendee: the meeting goes under Meetings, and the
    " Attendees line is not repeated as a mention.
    let l:range = get(l:c, 16, [0, 0])
    if s:PageKind(l:c[3]) ==# 'meeting' && !empty(filter(copy(get(l:c, 12, [])), 's:PersonOf(v:val[0]) ==# a:slug'))
      let l:title = matchstr(l:c[4], '\C^#\s\+\zs.*')
      let l:hub = matchstr(l:c[3], '\C^[^/]\+/[^/]\+')
      call add(l:meetings, [s:PageDate(l:c), l:c[3], ['- [[/' . fnamemodify(l:c[3], ':r') . '|' . l:title . ']]'
            \ . (s:IsCancelled(l:c) ? ' (cancelled)' : ''),
            \ s:PageHeading(s:Path(l:hub . '.md'), fnamemodify(l:hub, ':t'))]])
    endif
    let l:seen = {}
    for [l:low, l:name, l:idx, l:text] in get(l:c, 10, [])
      if s:PersonOf(l:low) !=# a:slug || has_key(l:seen, l:idx) || (l:idx >= l:range[0] && l:idx < l:range[1])
        continue
      endif
      let l:seen[l:idx] = 1
      if l:text =~# s:head_pat
        " A task heading naming them (a note's delegated task).
        call add(l:actions, '- [ ] ' . substitute(l:text, s:head_strip, '', '') . l:src)
        continue
      elseif l:text =~# s:checkbox_pat
        let l:item = '- [' . matchstr(l:text, '\C\[\zs.\ze\]') . '] ' . substitute(l:text, s:checkbox_pat, '', '')
        if l:text =~# s:todo_pat && l:text !~# s:milestone_pat
          " An open task is listed under Open Actions, not again under Mentions.
          call add(l:actions, l:item . l:src)
          continue
        endif
      else
        let l:item = '- ' . substitute(l:text, '\C^\s*\%([-*+]\|\d\+[.)]\|#\+\)\s\+\|^\s\+', '', '')
      endif
      call add(l:dated, [s:PageDate(l:c), l:c[0], l:c[3], l:idx, l:item . l:src])
    endfor
  endfor
  " Newest date first; within a date newer pages first, then page order.
  call sort(l:dated, {a, b -> a[0] !=# b[0] ? (a[0] <# b[0] ? 1 : -1)
        \ : a[1] != b[1] ? (a[1] < b[1] ? 1 : -1) : a[2] !=# b[2] ? (a[2] ># b[2] ? 1 : -1)
        \ : a[3] - b[3]})
  let l:mentions = []
  let l:date = ''
  for l:d in l:dated
    if l:d[0] !=# l:date
      call extend(l:mentions, (empty(l:mentions) ? [] : ['']) + ['### ' . l:d[0]])
      let l:date = l:d[0]
    endif
    call add(l:mentions, l:d[4])
  endfor
  call sort(l:meetings, {a, b -> a[0] !=# b[0] ? (a[0] <# b[0] ? 1 : -1) : (a[1] ># b[1] ? 1 : a[1] ==# b[1] ? 0 : -1)})
  return [l:actions, l:mentions, s:AlignColumn(map(l:meetings, 'v:val[2]'))]
endfunction

" A person page's 'Email:' line: email addresses typed there become mailto
" links ([jane@x.com](mailto:jane@x.com); Enter writes them an email).
let s:email_pat = '[[:alnum:]._%+-]\+@[[:alnum:].-]\+\.\a\{2,}'
function! s:MailLinks(line) abort
  return substitute(a:line, '\%([[:alnum:]._%+-]\|\[\|mailto:\)\@<!' . s:email_pat . '\%([[:alnum:].-]*\]\)\@!',
        \ '[&](mailto:&)', 'g')
endfunction

" Make sure the header has an 'Email:' line (under Role:, filled from the
" Outlook line when there is one) and that its addresses are links.
function! s:EmailHeader(lines) abort
  let l:first = match(a:lines, '\C^## ')
  let l:end = l:first < 0 ? len(a:lines) : l:first
  let l:i = match(a:lines[: max([0, l:end - 1])], '\C^Email:')
  if l:i < 0 || l:end == 0
    let l:o = match(a:lines[: max([0, l:end - 1])], '\C^Outlook:.*<[^>]\+>')
    let l:mail = l:o < 0 || l:end == 0 ? '' : matchstr(a:lines[l:o], '<\zs[^>]\+\ze>')
    let l:at = s:HeaderIndex(a:lines, 'Manager')
    let l:at = l:at >= 0 ? l:at : s:HeaderIndex(a:lines, 'Role')
    let l:i = l:at < 0 ? min([1, len(a:lines)]) : l:at + 1
    call insert(a:lines, 'Email: ' . l:mail, l:i)
  endif
  let a:lines[l:i] = s:MailLinks(a:lines[l:i])
  return a:lines
endfunction

" Insert mode left on the Email: line: its addresses become links.
function! s:EmailLeave() abort
  let l:line = getline('.')
  if l:line =~# '\C^Email:'
    let l:new = s:MailLinks(l:line)
    if l:new !=# l:line
      call setline('.', l:new)
    endif
  endif
endfunction

function! s:FillPersonPage(save) abort
  if &readonly || !&modifiable
    return
  endif
  let l:rel = s:RelOf(expand('%:p'))
  let l:slug = fnamemodify(l:rel, ':t:r')
  if !isdirectory(s:Path('people'))
    call mkdir(s:Path('people'), 'p')
  endif
  let l:new = getline(1, '$')
  if l:new ==# [''] || l:new[0] !~# '^#'
    let l:name = get(get(s:People(), l:slug, []), 0, l:slug)
    let l:new = ['# ' . l:name, '', 'Role: '] + (l:new ==# [''] ? [] : l:new)
  endif
  call s:Backfill(l:rel, l:new)
  let [l:actions, l:mentions, l:meetings] = s:PersonLists(l:slug)
  let l:order = s:Ord(['Members', 'Direct Reports', 'Open Actions', 'Meetings', 'Mentions'])
  call s:SetSection(l:new, l:order, 'Members', '## Members', s:GroupMembers(l:slug))
  call s:SetSection(l:new, l:order, 'Direct Reports', '## Direct Reports', s:DirectReports(l:slug))
  call s:GenHeader(l:new, 'Groups', join(s:GroupsOf(l:slug), ', '), '')
  " Above the manager: the chain to the top ('@Dana > @Priya').
  let l:chain = s:ChainOf(l:slug, l:new)
  call s:GenHeader(l:new, 'Org Chain', len(l:chain) < 2 ? '' : join(map(l:chain, '"@" . v:val'), ' > '), 'Manager')
  call s:SetSection(l:new, l:order, 'Open Actions', '## Open Actions', l:actions)
  call s:SetSection(l:new, l:order, 'Meetings', '## Meetings', l:meetings)
  call s:SetSection(l:new, l:order, 'Mentions', '## Mentions', l:mentions)
  call s:ApplyLines(l:new, a:save)
endfunction

function! s:SyncPerson() abort
  call s:SyncSections('\C^## \%(Open Actions\|Mentions\)\s*$')
endfunction

" --- the org: managers, direct reports, external contacts ---------------------

" A person page's [manager handle, company] from its 'Manager: @Name' and
" 'Company: Name' header lines ('' when not set).
function! s:PersonOrgLines(lines) abort
  let l:m = s:HeaderValue(a:lines, 'Manager')
  return [get(get(s:Mentions([' ' . l:m]), 0, []), 1, ''), s:HeaderValue(a:lines, 'Company')]
endfunction

" The org, rebuilt once per scan generation:
"   who:  {slug: [name, role, group size (-1 = a person), group lead]} for
"         everyone known: mentioned, with a page, or named as a manager;
"   mgr:  {slug: manager slug}; kids: {manager slug: [slugs]};
"   co:   {slug: company} for external contacts.
" A manager line is ignored on a group, naming a group or oneself, or
" crossing a company line; a loop is broken at its first name A-Z.
let s:org = [-1, {}]
function! s:Org() abort
  if empty(s:cache)
    call s:CountTodos()
  endif
  if s:org[0] == s:gen
    return s:org[1]
  endif
  let l:who = {}
  for [l:slug, l:p] in items(s:People())
    let l:who[l:slug] = [l:p[0], l:p[2], get(l:p, 4, -1), '']
  endfor
  let l:pages = {}
  let l:co = {}
  let l:dom = {}
  for l:c in values(s:cache)
    if l:c[3] !~# '\C^people/[^/]\+\.md$'   " s:PageKind() 'person', without a call per page
      continue
    endif
    let l:slug = fnamemodify(l:c[3], ':t:r')
    let l:pages[l:slug] = l:c
    if !has_key(l:who, l:slug)
      let l:title = matchstr(l:c[4], '\C^#\s\+\zs\S\+')
      let l:who[l:slug] = [l:title ==# '' ? l:slug : l:title, get(l:c, 11, ''), empty(get(l:c, 19, [])) ? -1 : len(l:c[19]), '']
    endif
    if !empty(get(l:c, 19, [])) && get(l:c, 20, '') !=# ''
      let l:who[l:slug][3] = l:c[20]
    endif
    if get(l:c, 27, '') !=# ''
      let l:co[l:slug] = l:c[27]
    elseif get(get(l:c, 18, []), 1, '') =~# '@'
      let l:d = s:DomainCompany(matchstr(l:c[18][1], '@\zs.*'))
      if l:d !=# ''
        let l:dom[l:slug] = l:d
      endif
    endif
  endfor
  let l:mgr = {}
  for [l:slug, l:c] in items(l:pages)
    let l:h = get(l:c, 26, '')
    if l:h ==# '' || !empty(get(l:c, 19, []))
      continue
    endif
    let l:ms = s:PersonOf(l:h)
    if !empty(get(get(l:pages, l:ms, []), 19, []))
      echom 'worknotes: @' . l:h . ' is a group - a manager is one person'
      continue
    elseif l:ms ==# l:slug || get(l:co, l:ms, '') !=# get(l:co, l:slug, '')
      continue
    endif
    let l:mgr[l:slug] = l:ms
    if !has_key(l:who, l:ms)
      let l:who[l:ms] = [s:CleanName(l:h), '', -1, '']
    endif
  endfor
  " Loops (A manages B, B manages A): the first name A-Z goes to the top.
  for l:start in sort(keys(l:mgr))
    let l:seen = {}
    let l:s = l:start
    while has_key(l:mgr, l:s) && !has_key(l:seen, l:s)
      let l:seen[l:s] = 1
      let l:s = l:mgr[l:s]
    endwhile
    if has_key(l:mgr, l:s)
      let l:loop = [l:s]
      let l:t = l:mgr[l:s]
      while l:t !=# l:s
        call add(l:loop, l:t)
        let l:t = l:mgr[l:t]
      endwhile
      let l:top = sort(l:loop, {a, b -> s:NameCmp(l:who[a][0], l:who[b][0])})[0]
      call remove(l:mgr, l:top)
      echom 'worknotes: managers go in a circle - @' . l:who[l:top][0] . ' is shown at the top'
    endif
  endfor
  let l:kids = {}
  for [l:slug, l:ms] in items(l:mgr)
    let l:kids[l:ms] = get(l:kids, l:ms, []) + [l:slug]
  endfor
  for l:k in keys(l:kids)
    call sort(l:kids[l:k], {a, b -> s:NameCmp(l:who[a][0], l:who[b][0])})
  endfor
  let s:org = [s:gen, {'who': l:who, 'mgr': l:mgr, 'kids': l:kids, 'co': l:co, 'dom': l:dom}]
  return s:org[1]
endfunction

" --- companies from email addresses ---------------------------------------------

let s:free_mail = ['gmail', 'googlemail', 'outlook', 'hotmail', 'live', 'msn', 'yahoo', 'ymail', 'icloud',
      \ 'me', 'mac', 'aol', 'proton', 'protonmail', 'pm', 'gmx', 'mail', 'zoho', 'fastmail']

" The company of an email domain: 'pseg.com' -> 'Pseg', 'us.acme-corp.co.uk'
" -> 'Acme Corp'; '' for free mail (gmail, outlook, ...).
" g:worknotes_companies = {'pseg.com': 'PSEG'} names a domain.
function! s:DomainCompany(domain) abort
  let l:d = tolower(a:domain)
  let l:parts = split(l:d, '\.')
  if len(l:parts) < 2
    return ''
  endif
  let l:tld = remove(l:parts, -1)
  if len(l:parts) >= 2 && strlen(l:tld) == 2 && l:parts[-1] =~# '\C^\%(co\|com\|org\|net\|gov\|ac\|edu\|ltd\|plc\)$'
    let l:tld = remove(l:parts, -1) . '.' . l:tld
  endif
  let l:label = l:parts[-1]
  let l:names = get(g:, 'worknotes_companies', {})
  for l:k in [l:d, l:label . '.' . l:tld]
    if has_key(l:names, l:k)
      return l:names[l:k]
    endif
  endfor
  if index(s:free_mail, l:label) >= 0
    return ''
  endif
  return substitute(substitute(l:label, '\C[-_]\+', ' ', 'g'), '\C\<\(\a\)\(\a*\)', '\u\1\L\2', 'g')
endfunction

" A person's company: their 'Company:' line, else their address's ('').
function! s:CompanyOf(org, slug) abort
  return get(a:org.co, a:slug, get(a:org.dom, a:slug, ''))
endfunction

" Your own company: g:worknotes_my_domain's, else the most common company
" from people's addresses ('' when no one has one).
function! s:OwnCompany(org) abort
  let l:mine = get(g:, 'worknotes_my_domain', '')
  if l:mine !=# ''
    return s:DomainCompany(substitute(l:mine, '^.*@', '', ''))
  endif
  let l:n = {}
  for l:c in values(a:org.dom)
    let l:n[l:c] = get(l:n, l:c, 0) + 1
  endfor
  let l:best = ''
  for l:c in sort(keys(l:n), function('s:NameCmp'))
    if l:best ==# '' || l:n[l:c] > l:n[l:best]
      let l:best = l:c
    endif
  endfor
  return l:best
endfunction

function! s:NameCmp(a, b) abort
  let [l:a, l:b] = [tolower(a:a), tolower(a:b)]
  return l:a ==# l:b ? (a:a ==# a:b ? 0 : a:a ># a:b ? 1 : -1) : l:a ># l:b ? 1 : -1
endfunction

" {slug: [open actions, last met 'YYYY-MM-DD']}: the open todos that name
" them (what their page lists under Open Actions) and the newest meeting up
" to today with them under Attendees (cancelled ones don't count).
let s:pstats = ['', {}]
function! s:PersonStats() abort
  let l:sig = s:gen . ' ' . s:Today()
  if s:pstats[0] ==# l:sig
    return s:pstats[1]
  endif
  let l:today = s:Today()
  " By handle first (few distinct ones), then by person.
  let l:open = {}
  let l:byday = {}
  for l:c in values(s:cache)
    if !empty(get(l:c, 28, []))
      let l:seen = {}
      for l:m in l:c[28]
        let l:seen[l:m[0] . ' ' . l:m[1]] = l:m[0]
      endfor
      for l:low in values(l:seen)
        let l:open[l:low] = get(l:open, l:low, 0) + 1
      endfor
    endif
    if !empty(get(l:c, 12, [])) && get(l:c, 22, '') ==# '' && l:c[3] =~# '\C/meetings/'
      let l:d = matchstr(l:c[3], '\d\{4}-\d\d-\d\d')
      let l:d = l:d ==# '' ? s:PageDate(l:c) : l:d
      if l:d <=# l:today
        if !has_key(l:byday, l:d)
          let l:byday[l:d] = []
        endif
        call add(l:byday[l:d], l:c[12])
      endif
    endif
  endfor
  " Newest day first: the first meeting seen with someone is the last met.
  let l:last = {}
  for l:d in reverse(sort(keys(l:byday)))
    for l:att in l:byday[l:d]
      for l:m in l:att
        if !has_key(l:last, l:m[0])
          let l:last[l:m[0]] = l:d
        endif
      endfor
    endfor
  endfor
  let l:out = {}
  for [l:low, l:n] in items(l:open)
    let l:slug = s:PersonOf(l:low)
    let l:out[l:slug] = [get(get(l:out, l:slug, []), 0, 0) + l:n, '']
  endfor
  for [l:low, l:d] in items(l:last)
    let l:slug = s:PersonOf(l:low)
    let l:s = get(l:out, l:slug, [0, ''])
    if l:d ># l:s[1]
      let l:out[l:slug] = [l:s[0], l:d]
    endif
  endfor
  let s:pstats = [l:sig, l:out]
  return l:out
endfunction

" One row of the People page / Direct Reports: name (indented a:depth
" levels), role, open actions, last met.
function! s:PersonRow(org, stats, slug, depth) abort
  let l:w = a:org.who[a:slug]
  let l:s = get(a:stats, a:slug, [0, ''])
  return [repeat('  ', a:depth) . '- ' . s:PersonLink(l:w[0]), l:w[1],
        \ l:s[0] > 0 ? l:s[0] . ' open' : '', l:s[1] !=# '' ? 'met ' . l:s[1] : '']
endfunction

" Rows of a:slug and everyone under them, depth first, A-Z on each level.
function! s:OrgWalk(org, stats, slug, depth, rows, seen) abort
  if has_key(a:seen, a:slug)
    return
  endif
  let a:seen[a:slug] = 1
  call add(a:rows, s:PersonRow(a:org, a:stats, a:slug, a:depth))
  for l:k in get(a:org.kids, a:slug, [])
    call s:OrgWalk(a:org, a:stats, l:k, a:depth + 1, a:rows, a:seen)
  endfor
endfunction

" The org chain above a:slug, top first: [name, ...] ([] = no manager).
function! s:OrgChain(slug) abort
  let l:org = s:Org()
  let l:out = []
  let l:s = a:slug
  while has_key(l:org.mgr, l:s) && len(l:out) < 50
    let l:s = l:org.mgr[l:s]
    call insert(l:out, l:org.who[l:s][0])
  endwhile
  return l:out
endfunction

" The chain above person a:slug from their page's own lines (the buffer
" may be newer than the scan): their manager's chain, then the manager.
function! s:ChainOf(slug, lines) abort
  let [l:h, l:co] = s:PersonOrgLines(a:lines)
  if l:h ==# '' || s:HeaderIndex(a:lines, 'Members') >= 0
    return []
  endif
  let l:org = s:Org()
  let l:ms = s:PersonOf(l:h)
  if l:ms ==# a:slug || get(get(l:org.who, l:ms, []), 2, -1) >= 0 || get(l:org.co, l:ms, '') !=# l:co
    return []
  endif
  let l:up = s:OrgChain(l:ms)
  return index(map(copy(l:up), 's:PersonOf(v:val)'), a:slug) >= 0 ? []
        \ : l:up + [get(get(l:org.who, l:ms, []), 0, s:CleanName(l:h))]
endfunction

" '## Direct Reports' of a person page: everyone whose Manager: is them.
function! s:DirectReports(slug) abort
  let l:org = s:Org()
  let l:kids = get(l:org.kids, a:slug, [])
  if empty(l:kids)
    return []
  endif
  let l:stats = s:PersonStats()
  return s:DotColumns(map(copy(l:kids), 's:PersonRow(l:org, l:stats, v:val, 0)'))
endfunction

" people.md by company: your own company first (the org tree, each person
" under their manager, then No Manager Set), other companies A-Z (flat lists),
" No Company (no address, no Company: line), then groups.
function! s:FillPeoplePage(save) abort
  if &readonly || !&modifiable
    return
  endif
  call s:CountTodos()
  let l:org = s:Org()
  let l:stats = s:PersonStats()
  let l:own = s:OwnCompany(l:org)
  let l:all = sort(keys(l:org.who), {a, b -> s:NameCmp(l:org.who[a][0], l:org.who[b][0])})
  let l:tree = []
  let l:loose = []
  let l:groups = []
  let l:other = {}   " company ('' = none): rows
  let l:seen = {}
  for l:slug in l:all
    let l:w = l:org.who[l:slug]
    if l:w[2] >= 0
      call add(l:groups, ['- ' . s:PersonLink(l:w[0]), l:w[1], l:w[2] . (l:w[2] == 1 ? ' member' : ' members'),
            \ l:w[3] ==# '' ? '' : 'lead @' . l:w[3]])
      continue
    endif
    " The top of their chain: a tree is yours when its top person is (or has
    " no company: a tree is data you have about your own people).
    let l:top = l:slug
    let l:n = 0
    while has_key(l:org.mgr, l:top) && l:n < 50
      let [l:top, l:n] = [l:org.mgr[l:top], l:n + 1]
    endwhile
    let l:tc = s:CompanyOf(l:org, l:top)
    let l:c = s:CompanyOf(l:org, l:slug)
    if l:tc ==# l:own || (l:tc ==# '' && has_key(l:org.kids, l:top))
      if l:top !=# l:slug
        continue   " listed under their manager
      elseif has_key(l:org.kids, l:slug)
        call s:OrgWalk(l:org, l:stats, l:slug, 0, l:tree, l:seen)
      else
        call add(l:loose, s:PersonRow(l:org, l:stats, l:slug, 0))
      endif
    else
      " Another company (or none): flat, A-Z, under their own company,
      " else their top person's.
      let l:k = l:c !=# '' ? l:c : l:tc
      let l:other[l:k] = get(l:other, l:k, []) + [s:PersonRow(l:org, l:stats, l:slug, 0)]
    endif
  endfor
  " Sections [heading, sub-heading or '', rows], aligned all together.
  let l:sects = []
  let l:mine = l:own ==# '' ? 'People' : l:own
  if !empty(l:tree)
    call add(l:sects, ['## ' . l:mine, l:tree])
  endif
  if !empty(l:loose)
    call add(l:sects, [empty(l:tree) ? '## ' . l:mine : '### No Manager Set', l:loose])
  endif
  for l:name in sort(filter(keys(l:other), 'v:val !=# ""'), function('s:NameCmp'))
    call add(l:sects, ['## ' . l:name, l:other[l:name]])
  endfor
  if has_key(l:other, '')
    call add(l:sects, ['## No Company', l:other['']])
  endif
  let l:new = ['# People']
  if !empty(l:sects)
    let l:rows = []
    for l:s in l:sects
      call extend(l:rows, l:s[1])
    endfor
    let l:lines = s:DotColumns(l:rows)
    let l:i = 0
    for l:s in l:sects
      call extend(l:new, ['', l:s[0]] + l:lines[l:i : l:i + len(l:s[1]) - 1])
      let l:i += len(l:s[1])
    endfor
  endif
  if !empty(l:groups)
    call extend(l:new, ['', '## Groups'] + s:DotColumns(l:groups))
  endif
  call s:ApplyLines(l:new + s:GenMarker(), a:save)
endfunction

" Rows of cells -> lines with every column (and its dot) aligned, by the
" width vimwiki displays. Columns empty in every row are dropped; an empty
" cell is blank space (no dot); trailing empty cells are left off.
function! s:DotColumns(rows) abort
  let l:ncol = len(a:rows[0])
  let l:keep = []
  for l:c in range(l:ncol)
    for l:r in a:rows
      if l:r[l:c] !=# ''
        call add(l:keep, l:c)
        break
      endif
    endfor
  endfor
  let l:w = {}
  for l:c in l:keep
    let l:w[l:c] = max(map(copy(a:rows), 'strdisplaywidth(s:Visible(v:val[l:c]))'))
  endfor
  let l:out = []
  for l:r in a:rows
    let l:last = l:keep[-1]
    while l:last > l:keep[0] && l:r[l:last] ==# ''
      let l:last = l:keep[index(l:keep, l:last) - 1]
    endwhile
    let l:line = ''
    for l:c in l:keep
      if l:c > l:last
        break
      endif
      let l:cell = l:r[l:c]
      let l:line .= (l:c == l:keep[0] ? '' : l:cell ==# '' ? repeat(' ', strdisplaywidth(s:dot)) : s:dot) . l:cell
      if l:c < l:last
        let l:line .= repeat(' ', l:w[l:c] - strdisplaywidth(s:Visible(l:cell)))
      endif
    endfor
    call add(l:out, l:line)
  endfor
  return l:out
endfunction

" The @Name under the cursor ('' if none).
function! s:MentionAtCursor() abort
  let l:line = getline('.')
  let l:col = col('.') - 1
  let l:pos = 0
  while 1
    let [l:m, l:start, l:end] = matchstrpos(l:line, s:mention_pat, l:pos)
    if l:start < 0
      return ''
    elseif l:col >= l:start && l:col < l:end
      return s:CleanName(l:m)
    endif
    let l:pos = l:end
  endwhile
endfunction

" Open (creating on first use) the page of a person.
function! s:OpenPerson(name) abort
  let l:file = s:Path('people/' . s:PersonOf(a:name) . '.md')
  if !filereadable(l:file)
    call mkdir(fnamemodify(l:file, ':h'), 'p')
    call s:WriteFile(['# ' . a:name, '', 'Role: '], l:file)
  endif
  call s:OpenPage(l:file)
endfunction

" Enter on an @Name anywhere opens the person; returns 1 if it did.
function! s:FollowMention() abort
  let l:name = s:MentionAtCursor()
  if l:name ==# ''
    return 0
  endif
  call s:OpenPerson(l:name)
  return 1
endfunction

" ============================================================================
" === Step 15: recurring meetings (series), Carried Over, dashboard Today ===
" ============================================================================

" --- dates (pure Vimscript, no external tools) -------------------------------

" Days since 1970-01-01 for a civil date (proleptic Gregorian).
function! s:DaysFromCivil(y, m, d) abort
  let l:y = a:m <= 2 ? a:y - 1 : a:y
  let l:era = (l:y >= 0 ? l:y : l:y - 399) / 400
  let l:yoe = l:y - l:era * 400
  let l:doy = (153 * ((a:m + 9) % 12) + 2) / 5 + a:d - 1
  let l:doe = l:yoe * 365 + l:yoe / 4 - l:yoe / 100 + l:doy
  return l:era * 146097 + l:doe - 719468
endfunction

function! s:DateParts(date) abort
  return map(split(a:date, '-'), 'str2nr(v:val, 10)')
endfunction

function! s:DateNum(date) abort
  let [l:y, l:m, l:d] = s:DateParts(a:date)
  return s:DaysFromCivil(l:y, l:m, l:d)
endfunction

" 0 = Sunday ... 6 = Saturday.
function! s:Weekday(date) abort
  return ((s:DateNum(a:date) + 4) % 7 + 7) % 7
endfunction

function! s:DaysInMonth(y, m) abort
  return s:DaysFromCivil(a:m == 12 ? a:y + 1 : a:y, a:m == 12 ? 1 : a:m + 1, 1) - s:DaysFromCivil(a:y, a:m, 1)
endfunction

function! s:ValidDate(date) abort
  if a:date !~# '^\d\{4}-\d\d-\d\d$'
    return 0
  endif
  let [l:y, l:m, l:d] = s:DateParts(a:date)
  return l:m >= 1 && l:m <= 12 && l:d >= 1 && l:d <= s:DaysInMonth(l:y, l:m)
endfunction

" 'H:MM' / 'HH:MM' -> 'HH:MM', '' if not a time.
function! s:NormTime(t) abort
  let l:m = matchlist(a:t, '^\s*\(\d\{1,2}\):\(\d\d\)\s*$')
  if empty(l:m) || str2nr(l:m[1], 10) > 23 || str2nr(l:m[2], 10) > 59
    return ''
  endif
  return printf('%02d:%s', str2nr(l:m[1], 10), l:m[2])
endfunction

" A time with an optional end: 'HH:MM', 'HH:MM-HH:MM', 'HH:MM to HH:MM',
" 'HH:MM 45m', 'HH:MM 1h30m', 'HH:MM +45' -> 'HH:MM' or 'HH:MM-HH:MM';
" '' if not understood (or the end is not later the same day).
function! s:NormSpan(t) abort
  let l:t = substitute(a:t, '^\s\+\|\s\+$', '', 'g')
  let l:start = s:NormTime(matchstr(l:t, '^\d\{1,2}:\d\d'))
  if l:start ==# ''
    return ''
  endif
  let l:rest = substitute(substitute(l:t, '^\d\{1,2}:\d\d', '', ''), '^\s\+', '', '')
  if l:rest ==# ''
    return l:start
  elseif l:rest =~# '\c^\%(-\|to\s\)'
    let l:end = s:NormTime(substitute(l:rest, '\c^\%(-\|to\)\s*', '', ''))
  else
    let l:m = matchlist(l:rest, '\c^+\=\s*\%(\(\d\+\)\s*h\)\=\s*\%(\(\d\+\)\s*m\=\)\=$')
    if empty(l:m) || l:m[1] . l:m[2] ==# ''
      return ''
    endif
    let l:e = s:Minutes(l:start) + str2nr(l:m[1], 10) * 60 + str2nr(l:m[2], 10)
    let l:end = l:e > 1439 ? '' : printf('%02d:%02d', l:e / 60, l:e % 60)
  endif
  return l:end ># l:start ? l:start . '-' . l:end : ''
endfunction

" A span ('HH:MM' or 'HH:MM-HH:MM') -> [start, end] in minutes; with no
" end it lasts g:worknotes_slot minutes.
function! s:SpanMins(span) abort
  let l:s = s:Minutes(a:span)
  return [l:s, a:span =~# '-' ? s:Minutes(matchstr(a:span, '-\zs.*'))
        \ : min([l:s + get(g:, 'worknotes_slot', 30), 1440])]
endfunction

" --- schedules -----------------------------------------------------------------

let s:daynames = {'sunday': 0, 'sun': 0, 'monday': 1, 'mon': 1, 'tuesday': 2, 'tue': 2, 'tues': 2,
      \ 'wednesday': 3, 'wed': 3, 'thursday': 4, 'thu': 4, 'thur': 4, 'thurs': 4,
      \ 'friday': 5, 'fri': 5, 'saturday': 6, 'sat': 6}
let s:nths = {'first': 1, 'second': 2, 'third': 3, 'fourth': 4, 'last': -1}
let s:schedule_help = 'Daily, Weekdays, Weekly on Mon, Weekly on Mon, Thu, Every 2 weeks on Tue,'
      \ . ' Monthly on 15, Monthly on first Monday - each optionally followed by "at 10:00" or "at 10:00-11:00"'

function! s:ParseDays(text) abort
  let l:days = []
  for l:w in split(tolower(a:text), '[,[:space:]]\+\|\<and\>')
    if l:w ==# ''
      continue
    endif
    if !has_key(s:daynames, l:w)
      return []
    endif
    call add(l:days, s:daynames[l:w])
  endfor
  return l:days
endfunction

" A schedule line -> {'kind', 'days', 'n', 'nth', 'day', 'time'}, {} if not understood.
function! s:ParseSchedule(text) abort
  let l:t = tolower(substitute(a:text, '^\s\+\|\s\+$', '', 'g'))
  let l:time = ''
  let l:m = matchlist(l:t, '^\(.\{-}\)\s\+at\s\+\(.\+\)$')
  if !empty(l:m)
    let l:time = s:NormSpan(l:m[2])
    if l:time ==# ''
      return {}
    endif
    let l:t = l:m[1]
  endif
  let l:r = {'time': l:time}
  if l:t =~# '^\%(daily\|every day\)$'
    let l:r.kind = 'daily'
  elseif l:t =~# '^\%(weekdays\|every weekday\)$'
    let l:r.kind = 'weekdays'
  elseif l:t =~# '^weekly on '
    let l:r.kind = 'every'
    let l:r.n = 1
    let l:r.days = s:ParseDays(matchstr(l:t, '^weekly on \zs.*'))
  elseif l:t =~# '^\%(biweekly\|fortnightly\) on '
    let l:r.kind = 'every'
    let l:r.n = 2
    let l:r.days = s:ParseDays(matchstr(l:t, '^\a\+ on \zs.*'))
  elseif l:t =~# '^every \%(\d\+ \)\=weeks\= on '
    let l:r.kind = 'every'
    let l:r.n = max([1, str2nr(matchstr(l:t, '^every \zs\d\+'), 10)])
    let l:r.days = s:ParseDays(matchstr(l:t, ' on \zs.*'))
  elseif l:t =~# '^monthly on \d\{1,2}\%(st\|nd\|rd\|th\)\=$'
    let l:r.kind = 'monthday'
    let l:r.day = str2nr(matchstr(l:t, '\d\+'), 10)
    if l:r.day < 1 || l:r.day > 31
      return {}
    endif
  elseif l:t =~# '^monthly on \a\+ \a\+$'
    let l:w = split(matchstr(l:t, '^monthly on \zs.*'))
    if !has_key(s:nths, l:w[0]) || !has_key(s:daynames, l:w[1])
      return {}
    endif
    let l:r.kind = 'monthnth'
    let l:r.nth = s:nths[l:w[0]]
    let l:r.days = [s:daynames[l:w[1]]]
  else
    return {}
  endif
  if has_key(l:r, 'days') && empty(l:r.days)
    return {}
  endif
  return l:r
endfunction

" Is a series with rule a:r (first meeting a:anchor) due on a:date?
function! s:DueOn(r, date, anchor) abort
  let l:wd = s:Weekday(a:date)
  let [l:y, l:m, l:d] = s:DateParts(a:date)
  if a:r.kind ==# 'daily'
    return 1
  elseif a:r.kind ==# 'weekdays'
    return l:wd >= 1 && l:wd <= 5
  elseif a:r.kind ==# 'every'
    if index(a:r.days, l:wd) < 0
      return 0
    endif
    if a:r.n <= 1
      return 1
    endif
    " Weeks (Sunday-based) since the week of the first meeting.
    let l:weeks = ((s:DateNum(a:date) - l:wd) - (s:DateNum(a:anchor) - s:Weekday(a:anchor))) / 7
    return l:weeks >= 0 && l:weeks % a:r.n == 0
  elseif a:r.kind ==# 'monthday'
    let l:dim = s:DaysInMonth(l:y, l:m)
    return l:d == a:r.day || (a:r.day > l:dim && l:d == l:dim)
  elseif a:r.kind ==# 'monthnth'
    if l:wd != a:r.days[0]
      return 0
    endif
    return a:r.nth > 0 ? (l:d - 1) / 7 + 1 == a:r.nth : l:d + 7 > s:DaysInMonth(l:y, l:m)
  endif
  return 0
endfunction

" --- meeting metadata (scan cache fields 12-15) --------------------------------

" [[lower, name] attendees (## Attendees), series target, time, schedule,
"  [first, end) line range of the ## Attendees section].
" A meeting's 'Status: Cancelled' header: '' (on), 'hand' or 'outlook' (set
" by the import, which may take it back).
let s:cancel_pat = '\C^Status:\s*Cancelled\>'
function! s:CancelState(lines) abort
  let l:first = match(a:lines, '\C^## ')
  let l:i = match(a:lines[: (l:first < 0 ? 11 : l:first)], s:cancel_pat)
  return l:i < 0 ? '' : a:lines[l:i] =~# '\C(Outlook)' ? 'outlook' : 'hand'
endfunction

" Is the cached page a:c a cancelled meeting?
function! s:IsCancelled(c) abort
  return get(a:c, 22, '') !=# ''
endfunction

" Mark a meeting page cancelled (a:how 'Cancelled' or 'Cancelled (Outlook)'),
" or with a:how '' take an import's cancellation back. 1 if it changed.
function! s:SetCancelled(rel, how) abort
  let l:file = s:Path(a:rel)
  if !filereadable(l:file)
    return 0
  endif
  let l:lines = s:ReadLines(l:file)[0]
  let l:new = copy(l:lines)
  let l:first = match(l:new, '\C^## ')
  let l:i = match(l:new[: (l:first < 0 ? 11 : l:first)], s:cancel_pat)
  if a:how !=# ''
    if l:i >= 0
      return 0   " already cancelled (by hand or by Outlook): left as it is
    endif
    call s:SetHeader(l:new, 'Status', a:how)
  elseif l:i >= 0 && l:new[l:i] =~# '\C(Outlook)'
    call remove(l:new, l:i)
  else
    return 0
  endif
  let s:pending = l:new
  call s:EditFile(l:file, function('s:ReturnPending'))
  return 1
endfunction

function! s:MeetingMeta(lines) abort
  let l:first = match(a:lines, '\C^## ')
  let l:head = l:first < 0 ? a:lines[: 9] : (l:first == 0 ? [] : a:lines[: l:first - 1])
  let l:series = ''
  let l:time = ''
  let l:sched = ''
  for l:line in l:head
    if l:line =~# '\C^Series: \[\[/'
      let l:series = matchstr(l:line, '\C^Series: \[\[/\zs[^]|]\+')
    elseif l:line =~# '\C^Time:'
      let l:time = s:NormSpan(matchstr(l:line, '\C^Time:\s*\zs.*'))
    elseif l:line =~# '\C^Schedule:'
      let l:sched = matchstr(l:line, '\C^Schedule:\s*\zs.*')
    endif
  endfor
  let l:att = []
  let l:range = [0, 0]
  let l:h = match(a:lines, '\C^## Attendees\s*$')
  if l:h >= 0
    let l:range = [l:h + 1, s:SectionEnd(a:lines, l:h)]
    let l:seen = {}
    for [l:low, l:name, l:idx, l:text] in s:Mentions(a:lines[l:h + 1 : s:SectionEnd(a:lines, l:h) - 1])
      if !has_key(l:seen, l:low)
        let l:seen[l:low] = 1
        call add(l:att, [l:low, l:name])
      endif
    endfor
  endif
  return [l:att, l:series, l:time, l:sched, l:range]
endfunction

" A meeting's lines with its generated '## Carried Over' section blanked
" (same length, so line numbers stay right): copies never count twice.
function! s:DropCarried(lines) abort
  let l:h = match(a:lines, '\C^## Carried Over\s*$')
  if l:h < 0
    return a:lines
  endif
  let l:out = copy(a:lines)
  for l:i in range(l:h + 1, s:SectionEnd(l:out, l:h) - 1)
    let l:out[l:i] = ''
  endfor
  return l:out
endfunction

" --- series and occurrences ----------------------------------------------------

let s:meeting_order = s:Ord(['Attendees', 'Agenda', 'Carried Over', 'Notes', 'Action Items', 'Links', 'Files'])
let s:series_order = s:Ord(['Attendees', 'Standing Agenda', 'Open Items', 'Open Questions', 'Open Actions',
      \ 'Decisions', 'Attendance', 'Meetings'])

" Series of a hub: [[title, rel], ...] A-Z.
function! s:SeriesPages(hubrel) abort
  let l:hub = fnamemodify(a:hubrel, ':r')
  let l:out = []
  for l:f in globpath(s:Path(l:hub), 'series/*.md', 0, 1)
    let l:rel = l:hub . '/series/' . fnamemodify(l:f, ':t')
    call add(l:out, [s:PageHeading(l:f, fnamemodify(l:f, ':t:r')), l:rel])
  endfor
  return sort(l:out, {a, b -> tolower(a[0]) ==# tolower(b[0]) ? 0 : tolower(a[0]) ># tolower(b[0]) ? 1 : -1})
endfunction

function! s:CompleteSeries(lead, line, pos) abort
  return filter(map(s:SeriesPages(s:series_hub), 'v:val[0]'), 'stridx(tolower(v:val), tolower(a:lead)) == 0')
endfunction

" Occurrences of a series: [[date, rel, cache entry], ...] oldest first.
function! s:Occurrences(srel) abort
  let l:target = fnamemodify(a:srel, ':r')
  let l:hub = matchstr(a:srel, '\C^[^/]\+/[^/]\+')
  let l:out = []
  for l:f in globpath(s:Path(l:hub), 'meetings/*.md', 0, 1)
    let l:rel = l:hub . '/meetings/' . fnamemodify(l:f, ':t')
    let l:k = s:Key(l:f)
    let l:c = s:ScanFile(l:f, l:k, l:rel, s:OwnerKey(l:rel))
    let s:cache[l:k] = l:c
    if get(l:c, 13, '') ==# l:target
      call add(l:out, [s:PageDate(l:c), l:rel, l:c])
    endif
  endfor
  return sort(l:out, {a, b -> a[0] !=# b[0] ? (a[0] ># b[0] ? 1 : -1) : (a[1] ># b[1] ? 1 : a[1] ==# b[1] ? 0 : -1)})
endfunction

function! s:OccurrencePath(srel, date) abort
  return matchstr(a:srel, '\C^[^/]\+/[^/]\+') . '/meetings/' . a:date . '-' . fnamemodify(a:srel, ':t:r') . '.md'
endfunction

" The body of a section of a page's lines, without surrounding blank lines.
function! s:SectionBody(lines, name) abort
  let l:h = match(a:lines, '\C^## ' . a:name . '\s*$')
  if l:h < 0
    return []
  endif
  let l:body = a:lines[l:h + 1 : s:SectionEnd(a:lines, l:h) - 1]
  while !empty(l:body) && l:body[0] =~# '^\s*$'
    call remove(l:body, 0)
  endwhile
  while !empty(l:body) && (l:body[-1] =~# '^\s*$' || l:body[-1] =~# s:rule_pat)
    call remove(l:body, -1)
  endwhile
  return l:body
endfunction

" A new occurrence of series a:srel on a:date, pre-filled from the series.
function! s:OccurrenceLines(srel, date) abort
  let l:lines = s:ReadLines(s:Path(a:srel))[0]
  let l:title = matchstr(get(l:lines, 0, ''), '\C^#\s\+\zs.*')
  let l:title = l:title ==# '' ? fnamemodify(a:srel, ':t:r') : l:title
  let l:hub = matchstr(a:srel, '\C^[^/]\+/[^/]\+')
  let l:out = ['# ' . a:date . ' ' . l:title, '',
        \ s:HubLabel(l:hub) . ': [[/' . l:hub . '|' . s:PageHeading(s:Path(l:hub . '.md'), fnamemodify(l:hub, ':t')) . ']]',
        \ 'Series: [[/' . fnamemodify(a:srel, ':r') . '|' . l:title . ']]']
  let l:prev = filter(s:Occurrences(a:srel), 'v:val[0] <# a:date')
  if !empty(l:prev)
    let l:p = l:prev[-1]
    call add(l:out, 'Previous: [[/' . fnamemodify(l:p[1], ':r') . '|' . matchstr(l:p[2][4], '\C^#\s\+\zs.*') . ']]')
  endif
  let l:rule = s:ParseSchedule(matchstr(join(l:lines[: 9], "\n"), '\C\%(^\|\n\)Schedule:\s*\zs[^\n]*'))
  if get(l:rule, 'time', '') !=# ''
    call add(l:out, 'Time: ' . l:rule.time)
  endif
  return l:out + ['', '## Attendees'] + s:SectionBody(l:lines, 'Attendees')
        \ + ['', '## Agenda'] + s:SectionBody(l:lines, 'Standing Agenda')
        \ + ['', '## Notes', '', '## Links']
endfunction

" Create (if needed) and open the occurrence of a series on a date.
function! s:StartOccurrence(srel, date) abort
  let l:file = s:Path(s:OccurrencePath(a:srel, a:date))
  let l:new = !filereadable(l:file)
  if l:new
    call mkdir(fnamemodify(l:file, ':h'), 'p')
    call s:WriteFile(s:OccurrenceLines(a:srel, a:date), l:file)
    let l:kind = s:PageKind(s:RelOf(expand('%:p')))
    if l:kind =~# '\C^\%(project\|area\)$'
      call s:FillProjectPage(1)
    elseif l:kind ==# 'series'
      call s:FillSeriesPage(1)
    endif
  endif
  call s:OpenPage(l:file)
  if l:new
    call s:CursorUnder('Notes')
  endif
  echom 'worknotes: ' . (l:new ? 'started ' : 'opened ') . a:date . ' ' . s:PageHeading(s:Path(a:srel), '')
endfunction

function! s:CreateSeries(hubrel, title, schedule) abort
  let l:hub = fnamemodify(a:hubrel, ':r')
  let l:srel = l:hub . '/series/' . s:Slug(a:title) . '.md'
  if !filereadable(s:Path(l:srel))
    call mkdir(fnamemodify(s:Path(l:srel), ':h'), 'p')
    call s:WriteFile(['# ' . a:title, '',
          \ s:HubLabel(l:hub) . ': [[/' . l:hub . '|' . s:PageHeading(s:Path(a:hubrel), fnamemodify(l:hub, ':t')) . ']]',
          \ 'Schedule: ' . a:schedule, '', '## Attendees', '', '## Standing Agenda'], s:Path(l:srel))
  endif
  return l:srel
endfunction

" <Leader>nm: one prompt. A series' title starts its meeting; any other
" title is a one-off, now - or planned, when the title ends with a date or
" time ('Design Review 2026-11-19 14:00 1h').
function! s:MeetingFlow(hubrel, args) abort
  let l:text = join(a:args, ' ')
  if l:text ==# ''
    let s:series_hub = a:hubrel
    call inputsave()
    let l:text = input('Meeting (Tab: series; add a time to plan one, e.g. Review 2026-11-19 14:00 1h): ', '', 'customlist,' . s:sid . 'CompleteSeries')
    call inputrestore()
    redraw
  endif
  let [l:title, l:when] = s:SplitWhen(substitute(l:text, '^\s\+\|\s\+$', '', 'g'))
  if l:title ==# ''
    return
  elseif l:title =~# '[][|]'
    return s:Err('title cannot contain [ ] or |')
  elseif s:Slug(l:title) ==# ''
    return s:Err('title needs at least one letter or digit')
  endif
  " No time given: it starts now (so it is on Today and in the time report).
  let [l:date, l:time] = empty(l:when) ? [s:Today(), s:HHMM(s:Minutes(s:Now()) / 5 * 5)] : l:when
  for [l:stitle, l:srel] in s:SeriesPages(a:hubrel)
    if tolower(l:stitle) ==# tolower(l:title)
      return s:StartOccurrence(l:srel, l:date)
    endif
  endfor
  let l:hub = fnamemodify(a:hubrel, ':r')
  let l:full = l:date . ' ' . l:title
  let l:file = s:Path(l:hub . '/meetings/' . s:Slug(l:full) . '.md')
  let l:new = !filereadable(l:file)
  if l:new
    call mkdir(fnamemodify(l:file, ':h'), 'p')
    call s:WriteFile(['# ' . l:full, '',
          \ s:HubLabel(l:hub) . ': [[/' . l:hub . '|' . s:PageHeading(s:Path(a:hubrel), fnamemodify(l:hub, ':t')) . ']]']
          \ + (l:time ==# '' ? [] : ['Time: ' . l:time])
          \ + ['', '## Attendees', '', '## Agenda', '', '## Notes', '', '## Links'], l:file)
    if s:InWiki(expand('%:p')) && s:RelOf(expand('%:p')) ==# a:hubrel
      call s:FillProjectPage(1)
    endif
  endif
  call s:OpenPage(l:file)
  if l:new && l:date ># s:Today()
    call s:CursorUnder('Attendees')   " planned: who and what first
  elseif l:new
    call s:NotesEnd()
  endif
  echom 'worknotes: ' . (l:new ? 'created' : 'opened existing') . ' meeting ' . l:full
endfunction

" 'Title 2026-11-19 14:00 1h' -> ['Title', [date, time]] (s:ParseWhen reads
" the end: a date, a time, or both, the time with an optional length or
" end); a title with no such end -> [title, []].
function! s:SplitWhen(text) abort
  let l:words = split(a:text)
  for l:i in range(1, len(l:words) - 1)
    if l:words[l:i] =~# '^\d\{4}-\d\d-\d\d$\|^\d\{1,2}:\d\d'
      let l:when = s:ParseWhen(join(l:words[l:i :]))
      if !empty(l:when)
        return [join(l:words[: l:i - 1]), l:when]
      endif
    endif
  endfor
  return [a:text, []]
endfunction

" <Leader>nM: a new recurring meeting (a series page): title, then schedule.
function! s:NewSeries() abort
  let l:save = [&ttimeout, &ttimeoutlen]
  set ttimeout ttimeoutlen=10
  try
    let [l:hubrel, l:onhub] = s:HubForNew('Recurring meeting', 0)
    if l:hubrel ==# ''
      return
    endif
    call inputsave()
    let l:title = substitute(input('Recurring meeting title: '), '^\s\+\|\s\+$', '', 'g')
    call inputrestore()
    redraw
    if l:title ==# ''
      return
    elseif l:title =~# '[][|]'
      return s:Err('title cannot contain [ ] or |')
    elseif s:Slug(l:title) ==# ''
      return s:Err('title needs at least one letter or digit')
    endif
    let l:srel = fnamemodify(l:hubrel, ':r') . '/series/' . s:Slug(l:title) . '.md'
    let l:new = !filereadable(s:Path(l:srel))
    if l:new
      let l:prompt = 'Schedule (e.g. Weekly on Monday at 10:00): '
      while 1
        call inputsave()
        let l:sched = input(l:prompt)
        call inputrestore()
        redraw
        if l:sched ==# ''
          return
        elseif !empty(s:ParseSchedule(l:sched))
          break
        endif
        " The hint goes in the prompt itself, so nothing interrupts retyping.
        let l:prompt = 'Not understood. Try ' . s:schedule_help . ': '
      endwhile
      call s:CreateSeries(l:hubrel, l:title, l:sched)
      if l:onhub
        call s:FillProjectPage(1)
      endif
    endif
    call s:OpenPage(s:Path(l:srel))
    if l:new
      call s:CursorUnder('Attendees')
    endif
    echom 'worknotes: ' . (l:new ? 'created' : 'opened existing') . ' series ' . l:title
  finally
    let [&ttimeout, &ttimeoutlen] = l:save
  endtry
endfunction

" '' -> [today, ''], 'HH:MM', 'YYYY-MM-DD' or 'YYYY-MM-DD HH:MM' -> [date,
" time]; the time may have an end (s:NormSpan). [] when not understood.
function! s:ParseWhen(text) abort
  let l:t = substitute(a:text, '^\s\+\|\s\+$', '', 'g')
  let l:date = matchstr(l:t, '^\d\{4}-\d\d-\d\d')
  let l:rest = substitute(strpart(l:t, len(l:date)), '^\s\+', '', '')
  if l:date !=# '' && !s:ValidDate(l:date)
    return []
  endif
  let l:time = l:rest ==# '' ? '' : s:NormSpan(l:rest)
  if l:rest !=# '' && l:time ==# ''
    return []
  endif
  return [l:date ==# '' ? s:Today() : l:date, l:time]
endfunction

" Put the cursor on the line under '## a:name' (a new page, ready to type).
function! s:CursorUnder(name) abort
  let l:h = search('\C^## ' . a:name . '\s*$', 'cnw')
  if l:h > 0
    call cursor(l:h + 1, 1)
  endif
endfunction

" '## Carried Over' of an occurrence: open actions and unanswered questions
" of the EARLIER occurrences of its series (live; ticks sync to them).
function! s:CarriedOver(lines, rel) abort
  let l:series = s:MeetingMeta(a:lines)[1]
  if l:series ==# ''
    return []
  endif
  let l:date = matchstr(a:rel, '\d\{4}-\d\d-\d\d')
  let l:out = []
  for [l:d, l:orel, l:c] in reverse(s:Occurrences(l:series . '.md'))
    if l:d >=# l:date || l:orel ==# a:rel
      continue
    endif
    " Two spaces before the source: only these get hidden on meeting pages.
    " A short link, relative to the meetings folder (long hidden links make
    " wrapped lines leave blank screen rows).
    let l:src = '  [[' . fnamemodify(l:orel, ':t:r') . '|' . l:d[5:] . ']]'
    for [l:type, l:text, l:extra] in l:c[6]
      if l:type ==# 'a'
        call add(l:out, '- [' . l:extra . '] ' . l:text . l:src)
      elseif l:type ==# 'q' && !l:extra
        call add(l:out, '- ' . l:text . l:src)
      endif
    endfor
  endfor
  return l:out
endfunction

" Series page: Open Questions, Open Actions, Decisions, Attendance, Meetings (all generated).
function! s:FillSeriesPage(save) abort
  if &readonly || !&modifiable
    return
  endif
  let l:rel = s:RelOf(expand('%:p'))
  let l:occ = reverse(s:Occurrences(l:rel))
  let l:today = s:Today()
  let [l:open, l:oq, l:dec, l:list, l:att] = [[], [], [], [], {}]
  for [l:d, l:orel, l:c] in l:occ
    let l:title = matchstr(l:c[4], '\C^#\s\+\zs.*')
    let l:link = '[[/' . fnamemodify(l:orel, ':r') . '|' . l:title . ']]'
    call add(l:list, '- ' . l:link . (s:IsCancelled(l:c) ? ' (cancelled)' : ''))
    for [l:type, l:text, l:extra] in l:c[6]
      if l:type ==# 'a'
        call add(l:open, '- [' . l:extra . '] ' . l:text . ' ' . l:link)
      elseif l:type ==# 'q' && !l:extra
        call add(l:oq, '- ' . l:text . ' ' . l:link)
      elseif l:type ==# 'd'
        call add(l:dec, '- ' . l:text . ' ' . l:link)
      endif
    endfor
    " Attendance: meetings held up to today (imports fill future ones too).
    for [l:low, l:name] in s:IsCancelled(l:c) || l:d ># l:today ? [] : get(l:c, 12, [])
      let l:pk = s:PersonOf(l:low)
      let l:att[l:pk] = [get(get(s:People(), l:pk, []), 0, l:name), get(get(l:att, l:pk, []), 1, 0) + 1]
    endfor
  endfor
  let l:attendance = map(sort(values(l:att), {a, b -> a[1] != b[1] ? b[1] - a[1]
        \ : tolower(a[0]) ==# tolower(b[0]) ? 0 : tolower(a[0]) ># tolower(b[0]) ? 1 : -1}),
        \ '''- '' . s:PersonLink(v:val[0]) . '' '' . v:val[1] . ''/' . len(filter(copy(l:occ), '!s:IsCancelled(v:val[2]) && v:val[0] <=# l:today')) . '''')
  let l:new = s:Backfill(l:rel, getline(1, '$'))
  call s:SetSection(l:new, s:series_order, 'Open Items', '## Open Items', [])
  call s:SetSection(l:new, s:series_order, 'Open Questions', '## Open Questions', l:oq)
  call s:SetSection(l:new, s:series_order, 'Open Actions', '## Open Actions', l:open)
  call s:SetSection(l:new, s:series_order, 'Decisions', '## Decisions', l:dec)
  call s:SetSection(l:new, s:series_order, 'Attendance', '## Attendance', l:attendance)
  call s:SetSection(l:new, s:series_order, 'Meetings', '## Meetings', l:list)
  call s:ApplyLines(l:new, a:save)
endfunction

" Hidden sources on meeting pages: only the two-space form used by Carried
" Over, so a link you type at the end of a line stays visible.
function! s:MeetingSyntax() abort
  if !exists('g:syntax_on')
    return
  endif
  if hlexists('WorknotesCarriedSource')
    silent! syntax clear WorknotesCarriedSource
  endif
  syntax match WorknotesCarriedSource /\s\s\[\[[^]]\+\]\]$/ conceal containedin=ALL
  syntax match WorknotesCarriedSource /^<!-- outlook:\S\+ -->$/ conceal
  highlight default link WorknotesCarriedSource Comment
endfunction

" --- dashboard Today -------------------------------------------------------------

" Today's meetings: those dated today, plus series due today by their
" schedule that have not been started yet. Sorted by time (untimed last).
function! s:TodayList() abort
  return s:TodayGrid(s:TodayRows())
endfunction

" Today's rows: [time, title, rel, hub] for meetings (started or due),
" [time, '[x] [[link|Title]]', rel, hub, 1] for scheduled tasks.
function! s:TodayRows() abort
  return s:DayRows([s:Today()])[s:Today()]
endfunction

" {date: rows like s:TodayRows} for each of a:dates: one pass over the cache
" and the series. A series counts as on a day from its occurrence page there
" (even cancelled: then it is left out), else from its schedule.
function! s:DayRows(dates) abort
  let l:items = {}
  let l:started = {}
  for l:d in a:dates
    let [l:items[l:d], l:started[l:d]] = [[], {}]
  endfor
  for l:c in values(s:cache)
    if s:PageKind(l:c[3]) !=# 'meeting'
      continue
    endif
    let l:d = matchstr(l:c[3], '\C/meetings/\zs\d\{4}-\d\d-\d\d')
    if !has_key(l:items, l:d)
      continue
    endif
    let l:started[l:d][get(l:c, 13, '')] = 1
    if s:IsCancelled(l:c)
      continue
    endif
    let l:hub = matchstr(l:c[3], '\C^[^/]\+/[^/]\+')
    let l:title = substitute(matchstr(l:c[4], '\C^#\s\+\zs.*'), '\C^\d\{4}-\d\d-\d\d\s\+', '', '')
    let l:time = get(l:c, 14, '')
    if l:time ==# '' && get(l:c, 13, '') !=# ''
      let l:time = get(s:ParseSchedule(s:SeriesSchedule(l:c[13] . '.md')), 'time', '')
    endif
    call add(l:items[l:d], [l:time, l:title, l:c[3], l:hub])
  endfor
  let l:archived = s:ArchivedPages()
  for l:dir in ['projects', 'areas']
    for l:f in globpath(s:Root(), l:dir . '/*/series/*.md', 0, 1)
      let l:srel = strpart(s:Slash(l:f), len(s:Root()) + 1)
      let l:hub = matchstr(l:srel, '\C^[^/]\+/[^/]\+')
      if has_key(l:archived, s:Key(s:Path(l:hub . '.md')))
        continue
      endif
      let l:rule = s:ParseSchedule(s:SeriesSchedule(l:srel))
      if empty(l:rule)
        continue
      endif
      let l:first = get(s:SeriesFirst(), fnamemodify(l:srel, ':r'), '')
      let l:anchor = l:first !=# '' ? l:first : strftime('%Y-%m-%d', getftime(l:f))
      " From Outlook: the import knows its days up to its last imported
      " meeting (moved or dropped ones included); only later days are guessed.
      let l:after = s:LastImported(l:srel)
      for l:d in a:dates
        if l:d ># l:after && !has_key(l:started[l:d], fnamemodify(l:srel, ':r')) && s:DueOn(l:rule, l:d, l:anchor)
          call add(l:items[l:d], [l:rule.time, s:PageHeading(l:f, fnamemodify(l:f, ':t:r')),
                \ s:OccurrencePath(l:srel, l:d), l:hub])
        endif
      endfor
    endfor
  endfor
  let l:Key = {r -> (r[0] ==# '' ? '99:99' : r[0]) . tolower(r[1])}
  let l:tasks = s:ScheduledOn(a:dates)
  for l:d in a:dates
    call sort(l:items[l:d], {a, b -> l:Key(a) ==# l:Key(b) ? 0 : l:Key(a) ># l:Key(b) ? 1 : -1})
    let l:items[l:d] += l:tasks[l:d]
  endfor
  return l:items
endfunction

" {series target: first occurrence date}, from the scan cache.
let s:seriesfirst = [-1, {}]
function! s:SeriesFirst() abort
  if s:seriesfirst[0] != s:gen
    let l:out = {}
    for l:c in values(s:cache)
      let l:t = get(l:c, 13, '')
      if l:t !=# ''
        let l:d = s:PageDate(l:c)
        if !has_key(l:out, l:t) || l:d <# l:out[l:t]
          let l:out[l:t] = l:d
        endif
      endif
    endfor
    let s:seriesfirst = [s:gen, l:out]
  endif
  return s:seriesfirst[1]
endfunction

" 1 if a page's header holds an Outlook id (it came from an import); memo
" by mtime.
let s:fromoutlook = {}
function! s:FromOutlook(file) abort
  let l:t = getftime(a:file)
  let l:m = get(s:fromoutlook, a:file, [-2, 0])
  if l:m[0] != l:t
    let l:m = [l:t, l:t < 0 ? 0 : match(readfile(a:file, '', 12), '\C^<!-- outlook:\S\+ -->$') >= 0]
    let s:fromoutlook[a:file] = l:m
  endif
  return l:m[1]
endfunction

" The date of the last imported (Outlook) meeting page of series a:srel
" from today on, or '' (none, or not an Outlook series). Up to that day the
" import knows the series' meetings; later days are guessed from its
" schedule. Pages made by opening a guessed meeting have no Outlook id.
let s:lastimport = [-1, {}]
function! s:LastImported(srel) abort
  if s:lastimport[0] != s:gen
    let s:lastimport = [s:gen, {}]
  endif
  if !has_key(s:lastimport[1], a:srel)
    let l:last = ''
    if s:FromOutlook(s:Path(a:srel))
      let l:today = s:Today()
      let l:pat = '\C^\d\{4}-\d\d-\d\d-' . escape(fnamemodify(a:srel, ':t:r'), '.~\') . '\.md$'
      let l:files = filter(globpath(s:Path(matchstr(a:srel, '\C^[^/]\+/[^/]\+') . '/meetings'), '*.md', 0, 1),
            \ 'fnamemodify(v:val, ":t") =~# l:pat && fnamemodify(v:val, ":t")[: 9] >=# l:today')
      for l:f in reverse(sort(l:files))
        if s:FromOutlook(l:f)
          let l:last = fnamemodify(l:f, ':t')[: 9]
          break
        endif
      endfor
    endif
    let s:lastimport[1][a:srel] = l:last
  endif
  return s:lastimport[1][a:srel]
endfunction

function! s:SeriesSchedule(srel) abort
  let l:f = s:Path(a:srel)
  if !filereadable(l:f)
    return ''
  endif
  let l:k = s:Key(l:f)
  let l:c = s:ScanFile(l:f, l:k, a:srel, s:OwnerKey(a:srel))
  let s:cache[l:k] = l:c
  return get(l:c, 15, '')
endfunction

" ============================================================================
" === Step 19: tasks scheduled for today, aligned Today, schedule log ===
" ============================================================================

" Task sessions on each of a:dates ({date: rows}): rows [span, '[x]
" [[note|Task]]', tid, hub, 1], one per session (a task worked on twice that
" day has two). One pass over the time log for all the days.
function! s:ScheduledOn(dates) abort
  let l:out = {}
  for l:d in a:dates
    let l:out[l:d] = []
  endfor
  let l:state = {}
  for [l:sess, l:tid] in s:TimeLog()
    if !has_key(l:out, l:sess[: 9])
      continue
    endif
    if !has_key(l:state, l:tid)
      let l:state[l:tid] = s:TaskState(l:tid)
    endif
    let l:rel = s:TidRel(l:tid)
    call add(l:out[l:sess[: 9]], [l:sess[11:], '[' . l:state[l:tid] . '] ' . s:TidLink(l:tid), l:tid,
          \ matchstr(l:rel, '\C^[^/]\+/[^/]\+\ze/'), 1])
  endfor
  return l:out
endfunction

" --- the time log on task pages --------------------------------------------------

let s:log_pat = '\C^- \(\d\{4}-\d\d-\d\d\) \(\d\d:\d\d-\d\d:\d\d\)\>'

" A task page's sessions ['YYYY-MM-DD HH:MM-HH:MM', ...]: the ## Time Log
" lines, plus an old 'Scheduled:' header not moved there yet.
function! s:LogSessions(lines) abort
  let l:out = []
  let l:h = match(a:lines, '\C^## Time Log\s*$')
  if l:h >= 0
    for l:line in a:lines[l:h + 1 : s:SectionEnd(a:lines, l:h) - 1]
      let l:m = matchlist(l:line, s:log_pat)
      if !empty(l:m)
        call add(l:out, l:m[1] . ' ' . l:m[2])
      endif
    endfor
  endif
  for l:old in s:OldScheduled(a:lines)
    if index(l:out, l:old) < 0
      call add(l:out, l:old)
    endif
  endfor
  return l:out
endfunction

" Old 'Scheduled: date HH:MM[-HH:MM]' header lines as sessions.
function! s:OldScheduled(lines) abort
  let l:out = []
  for l:line in filter(a:lines[: 9], {_, v -> v =~# '\C^Scheduled:'})
    let l:m = matchlist(l:line, '\C^Scheduled:\s*\(\d\{4}-\d\d-\d\d\) \(\d\d:\d\d\%(-\d\d:\d\d\)\=\)')
    if !empty(l:m)
      call add(l:out, l:m[1] . ' ' . s:FullSpan(l:m[2]))
    endif
  endfor
  return l:out
endfunction

" 'HH:MM' -> 'HH:MM-HH:MM' (g:worknotes_slot long); a span with an end as is.
function! s:FullSpan(span) abort
  let l:e = min([s:SpanMins(a:span)[1], 1439])
  return a:span =~# '-' ? a:span : a:span . printf('-%02d:%02d', l:e / 60, l:e % 60)
endfunction

" {session: {task rel: 1}} - the tasks logging exactly that session (a
" bundle shares its time).
let s:sesscount = [-1, {}]
function! s:SessionTasks() abort
  let l:log = s:TimeLog()
  if s:sesscount[0] != s:timegen
    let l:out = {}
    for [l:s, l:tid] in l:log
      if !has_key(l:out, l:s)
        let l:out[l:s] = {}
      endif
      let l:out[l:s][l:tid] = 1
    endfor
    let s:sesscount = [s:timegen, l:out]
  endif
  return s:sesscount[1]
endfunction

" Minutes task a:tid spent over a:sessions: a bundle's time is split evenly
" between its tasks.
function! s:SpentMins(sessions, tid) abort
  let l:tasks = s:SessionTasks()
  let l:t = 0.0
  for l:s in a:sessions
    let [l:a, l:b] = s:SpanMins(l:s[11:])
    let l:n = len(filter(keys(get(l:tasks, l:s, {})), 'v:val !=# a:tid')) + 1
    let l:t += (l:b - l:a) * 1.0 / l:n
  endfor
  return float2nr(round(l:t))
endfunction

" 45 -> '45m', 135 -> '2h 15m', 120 -> '2h'.
function! s:FmtMins(n) abort
  return a:n < 60 ? a:n . 'm' : a:n / 60 . 'h' . (a:n % 60 ? ' ' . a:n % 60 . 'm' : '')
endfunction

" Bundles: the tasks of session a:sess, remembered for today.
function! s:FixBundle(sess) abort
  let l:tids = keys(get(s:SessionTasks(), a:sess, {}))
  if !empty(l:tids)
    let s:bundlemem[a:sess] = l:tids
  endif
endfunction

" --- bundles: ticking a task off during its block ---------------------------------

let s:bundlemem = {}   " today's sessions -> their task ids
let s:ticking = 0

" After a save: a task whose session is running now and that is ticked done
" ends its session now; in a bundle the unticked ones go on from now. Cheap:
" no session running, nothing; one running, its task page and source are
" read (no scan) to see whether it was ticked.
function! s:BundleTick(file) abort
  if s:ticking || !s:InWiki(a:file)
    return
  endif
  let l:today = s:Today()
  let l:now = s:Minutes(s:Now())
  let l:Running = {sess -> sess[: 9] ==# l:today && s:SpanMins(sess[11:])[0] < l:now && l:now < s:SpanMins(sess[11:])[1]}
  " Today's bundles: from the cache once a day, plus those made since.
  " (Waits for the first scan of the session, e.g. the dashboard: a save
  " never pays for a scan.)
  if get(s:, 'bundleday', '') !=# l:today && !empty(s:cache)
    let s:bundleday = l:today
    for [l:sess, l:tasks] in items(s:SessionTasks())
      if l:sess[: 9] ==# l:today
        let s:bundlemem[l:sess] = keys(l:tasks)
      endif
    endfor
  endif
  let l:ticked = 0
  for l:sess in filter(keys(s:bundlemem), 'l:Running(v:val)')
    for l:rel in s:bundlemem[l:sess]
      let l:ticked = l:ticked || s:TaskState(l:rel) ==# 'X'
    endfor
  endfor
  if !l:ticked
    return
  endif
  let s:ticking = 1
  try
    for [l:sess, l:tasks] in items(s:SessionTasks())
      if !l:Running(l:sess)
        continue
      endif
      let l:rels = keys(l:tasks)
      let l:done = filter(copy(l:rels), 's:TaskState(v:val) ==# "X"')
      if empty(l:done)
        continue
      endif
      let l:mid = s:HHMM(l:now)
      if len(l:rels) > len(l:done)
        let s:bundlemem[l:sess[: 10] . l:mid . '-' . l:sess[17 : 21]] = filter(copy(l:rels), 'index(l:done, v:val) < 0')
      endif
      silent! call remove(s:bundlemem, l:sess)
      for l:rel in l:rels
        let l:new = l:sess[: 10] . (index(l:done, l:rel) >= 0 ? l:sess[11 : 15] . '-' . l:mid : l:mid . '-' . l:sess[17 : 21])
        call s:TimeRetime(l:sess, l:new, l:rel)
      endfor
    endfor
  finally
    let s:ticking = 0
  endtry
endfunction

" Drop a page from the scan cache: it was rewritten with the same size,
" maybe within the second of its last scan (a retimed '10:40-11:40' ->
" '10:40-11:00'), so its time and size would not show the change.
function! s:Forget(rel) abort
  silent! call remove(s:cache, s:Key(s:Path(a:rel)))
  call s:Dirty()
endfunction

" A new session a:span (today) starts while another task's session is still
" running: that one ends where this one starts (you moved on). Not a:rel's
" own, not one with the same span (a bundle), never a meeting.
function! s:TrimRunning(span, rel) abort
  let l:a = s:SpanMins(a:span)[0]
  for l:r in s:TodayRows()
    if l:r[0] ==# '' || len(l:r) <= 4 || l:r[2] ==# a:rel || s:FullSpan(l:r[0]) ==# a:span
      continue
    endif
    let [l:c, l:d] = s:SpanMins(l:r[0])
    if l:c < l:a && l:a < l:d
      call s:TimeRetime(s:Today() . ' ' . s:FullSpan(l:r[0]), s:Today() . ' ' . s:HHMM(l:c) . '-' . s:HHMM(l:a), l:r[2])
    endif
  endfor
endfunction

" What a:span (today) would clash with: 'Title HH:MM-HH:MM', '' if
" nothing. Touching ends are fine; another task with exactly the same span
" is a bundle, not a clash; a:rel's own sessions count too.
function! s:Clash(span, rel) abort
  return s:ClashIn(s:TodayRows(), a:span, [a:rel], 0)
endfunction

" Today rows -> the day's schedule, one line per slot (g:worknotes_slot
" minutes): every slot of the working day (g:worknotes_day, on
" g:worknotes_workdays) plus any slot used outside it. An item sits in the
" slot it starts in; several stack, the time shown only when it differs from
" the line above; '  |' while an item runs on; a run of unused slots
" outside the day is one '  ...' line; untimed items come last as 'Anytime'.
" The project/area is aligned in one column (by displayed width).
function! s:TodayGrid(rows) abort
  let l:slot = max([5, get(g:, 'worknotes_slot', 30)])
  let l:items = {}
  let l:cover = {}
  let l:untimed = []
  for l:r in a:rows
    let l:task = len(l:r) > 4
    let l:link = l:task ? l:r[1] : '[[/' . fnamemodify(l:r[2], ':r') . '|' . l:r[1] . ']]'
    let l:hub = l:r[3] ==# '' ? 'Tasks' : s:PageHeading(s:Path(l:r[3] . '.md'), fnamemodify(l:r[3], ':t'))
    if l:r[0] ==# ''
      call add(l:untimed, ['- Anytime ' . l:link, l:hub])
      continue
    endif
    let [l:s, l:e] = s:SpanMins(l:r[0])
    let l:to = l:e - l:s > l:slot ? printf(' (to %02d:%02d)', l:e / 60, l:e % 60) : ''
    let l:k = l:s / l:slot
    " Meetings before tasks at the same time, then by title.
    let l:items[l:k] = get(l:items, l:k, []) + [[printf('%04d%d', l:s, l:task) . tolower(s:Visible(l:link)),
          \ printf('%02d:%02d', l:s / 60, l:s % 60), l:link, l:hub, l:to]]
    for l:j in range(l:k + 1, (max([l:e, l:s + 1]) - 1) / l:slot)
      let l:cover[l:j] = 1
    endfor
  endfor
  let l:slots = map(keys(l:items) + keys(l:cover), 'str2nr(v:val)')
  if index(get(g:, 'worknotes_workdays', [1, 2, 3, 4, 5]), s:Weekday(s:Today())) >= 0
    let l:day = get(g:, 'worknotes_day', ['08:00', '17:00'])
    let l:slots += range(s:Minutes(l:day[0]) / l:slot, (s:Minutes(l:day[1]) - 1) / l:slot)
  endif
  let l:out = []
  let l:prev = -1
  for l:k in uniq(sort(l:slots, 'n'))
    if l:prev >= 0 && l:k > l:prev + 1
      call add(l:out, ['  ...', ''])
    endif
    let l:prev = l:k
    if has_key(l:items, l:k)
      let l:last = ''
      for l:it in sort(l:items[l:k], {a, b -> a[0] ==# b[0] ? 0 : a[0] ># b[0] ? 1 : -1})
        " A bundle (same start and end) says '(to ...)' once.
        call add(l:out, ['- ' . (l:it[1] ==# l:last ? '     ' : l:it[1]) . ' ' . l:it[2]
              \ . (l:it[1] . l:it[4] ==# l:last . get(l:, 'lastto', '') ? '' : l:it[4]), l:it[3]])
        let [l:last, l:lastto] = [l:it[1], l:it[4]]
      endfor
    elseif has_key(l:cover, l:k)
      call add(l:out, ['  |', ''])
    else
      call add(l:out, [printf('- %02d:%02d', l:k * l:slot / 60, l:k * l:slot % 60), ''])
    endif
  endfor
  let l:out += sort(l:untimed, {a, b -> tolower(s:Visible(a[0])) ==# tolower(s:Visible(b[0])) ? 0
        \ : tolower(s:Visible(a[0])) ># tolower(s:Visible(b[0])) ? 1 : -1})
  let l:w = max(map(filter(copy(l:out), 'v:val[1] !=# ""'), 'strdisplaywidth(s:Visible(v:val[0]))'))
  return map(l:out, 'v:val[1] ==# "" ? v:val[0]'
        \ . ' : v:val[0] . repeat(" ", l:w - strdisplaywidth(s:Visible(v:val[0])) + 4) . v:val[1]')
endfunction

" --- the dashboard schedule: the slot now and the slots already over -------------

" [[lnum, start, end, col, len], ...] for the schedule lines of Today in
" a:lines (lnum 1-based; minutes; the time (or | or ...) at col, len long,
" 0 when the line shows none; 6 = a free slot's time, 5 long). Anytime
" lines are left out.
function! s:TodaySlots(lines) abort
  let l:h = match(a:lines, '\C^## Today\s*$')
  if l:h < 0
    return []
  endif
  let l:slot = max([5, get(g:, 'worknotes_slot', 30)])
  let l:out = []
  let l:cur = -1
  let l:gap = -1
  for l:i in range(l:h + 1, s:SectionEnd(a:lines, l:h) - 1)
    let l:line = a:lines[l:i]
    let l:t = matchstr(l:line, '\C^- \zs\d\d:\d\d\>')
    if l:t !=# ''
      let l:cur = s:Minutes(l:t) / l:slot * l:slot
      if l:gap >= 0
        let l:out[l:gap][2] = l:cur
        let l:gap = -1
      endif
      call add(l:out, [l:i + 1, l:cur, l:cur + l:slot, 3, l:line =~# '\C^- \d\d:\d\d$' ? 6 : 5])
    elseif l:cur < 0
      continue
    elseif l:line =~# '\C^- \{7}\S'
      call add(l:out, [l:i + 1, l:cur, l:cur + l:slot, 0, 0])
    elseif l:line ==# '  |'
      let l:cur += l:slot
      call add(l:out, [l:i + 1, l:cur, l:cur + l:slot, 3, 1])
    elseif l:line ==# '  ...'
      let l:gap = len(l:out)
      call add(l:out, [l:i + 1, l:cur + l:slot, 1440, 3, 3])
    endif
  endfor
  return l:out
endfunction

let s:todaym = {}   " window id -> its match ids

" Lunch [start, end] in minutes (g:worknotes_lunch; [] = none -> [0, 0]).
function! s:Lunch() abort
  let l:l = get(g:, 'worknotes_lunch', ['12:00', '13:00'])
  return len(l:l) == 2 ? [s:Minutes(l:l[0]), s:Minutes(l:l[1])] : [0, 0]
endfunction

" Paint the schedule in window a:win: the slot now in WorknotesNow, the
" slots already over (and every | and ...) in WorknotesPast.
function! s:PaintToday(win) abort
  call s:UnpaintToday(a:win)
  let l:buf = winbufnr(a:win)
  if l:buf < 0 || !getbufvar(l:buf, 'worknotes_dash', 0)
    return
  endif
  highlight default link WorknotesNow markdownH1
  highlight default link WorknotesPast Comment
  highlight default link WorknotesLunch markdownH2
  let l:now = s:Minutes(s:Now())
  let l:lunch = s:Lunch()
  let [l:past, l:cur, l:eat] = [[], [], []]
  for [l:lnum, l:s, l:e, l:col, l:len] in s:TodaySlots(getbufline(l:buf, 1, '$'))
    if l:s <= l:now && l:now < l:e
      if l:len > 0
        call add(l:cur, [l:lnum, l:col, min([l:len, 5])])
      endif
    elseif l:e <= l:now || l:len == 1 || l:len == 3
      call add(l:past, [l:lnum])
    elseif l:len == 6 && l:s < l:lunch[1] && l:lunch[0] < l:e
      call add(l:eat, [l:lnum])
    endif
  endfor
  let l:ids = []
  try
    for l:i in range(0, len(l:past) - 1, 8)
      call add(l:ids, matchaddpos('WorknotesPast', l:past[l:i : l:i + 7], 10, -1, {'window': a:win}))
    endfor
    for l:i in range(0, len(l:eat) - 1, 8)
      call add(l:ids, matchaddpos('WorknotesLunch', l:eat[l:i : l:i + 7], 10, -1, {'window': a:win}))
    endfor
    for l:i in range(0, len(l:cur) - 1, 8)
      call add(l:ids, matchaddpos('WorknotesNow', l:cur[l:i : l:i + 7], 11, -1, {'window': a:win}))
    endfor
  catch
  endtry
  let s:todaym[a:win] = l:ids
endfunction

function! s:UnpaintToday(win) abort
  for l:id in has_key(s:todaym, a:win) ? remove(s:todaym, a:win) : []
    silent! call matchdelete(l:id, a:win)
  endfor
endfunction

" Every minute: repaint the windows showing the dashboard, clear the others.
function! s:PaintTodayAll(...) abort
  for l:w in keys(s:todaym)
    if getbufvar(winbufnr(str2nr(l:w)), 'worknotes_dash', 0) == 0
      call s:UnpaintToday(str2nr(l:w))
    endif
  endfor
  for l:w in getwininfo()
    if getbufvar(l:w.bufnr, 'worknotes_dash', 0)
      call s:PaintToday(l:w.winid)
    endif
  endfor
endfunction

" The dashboard is shown: mark it, paint it, keep it painted.
function! s:DashSetup() abort
  let b:worknotes_dash = 1
  augroup worknotes_dash
    autocmd! * <buffer>
    autocmd TextChanged,InsertLeave <buffer> call s:PaintToday(win_getid())
  augroup END
  call s:PaintToday(win_getid())
  if !exists('s:todaytimer') && has('timers')
    let s:todaytimer = timer_start(60000, function('s:PaintTodayAll'), {'repeat': -1})
  endif
endfunction

" [[left, right], ...] -> lines with the rights in one column (by the width
" vimwiki displays, links concealed), four spaces after the widest left.
function! s:AlignColumn(rows) abort
  let l:w = max(map(copy(a:rows), 'strdisplaywidth(s:Visible(v:val[0]))'))
  return map(copy(a:rows), 'v:val[0] . repeat(" ", l:w - strdisplaywidth(s:Visible(v:val[0])) + 4) . v:val[1]')
endfunction

" Keep each day's schedule: schedule/<date>.md (rewritten only when it
" changed, and only on its own day) and the schedule.md index.
function! s:SaveSchedule(lines) abort
  if match(a:lines, '\[\[') < 0
    return
  endif
  let l:date = s:Today()
  let l:file = s:Path('schedule/' . l:date . '.md')
  let l:new = ['# Schedule ' . l:date, ''] + a:lines + s:GenMarker()
  if filereadable(l:file) && s:ReadLines(l:file)[0] ==# l:new
    return
  endif
  call mkdir(s:Path('schedule'), 'p')
  call s:WriteFile(l:new, l:file)
  let l:days = reverse(sort(map(glob(s:Path('schedule') . '/*.md', 0, 1), 'fnamemodify(v:val, ":t:r")')))
  call s:WriteFile(['# Schedule', '']
        \ + map(l:days, '"- [[/schedule/" . v:val . "|" . v:val . "]]"') + s:GenMarker(), s:Path('schedule.md'))
endfunction

" Dashboard save: a ticked scheduled task in Today ticks its source.
function! s:SyncToday() abort
  let l:lines = getline(1, '$')
  let l:h = match(l:lines, '\C^## Today\s*$')
  if l:h < 0
    return
  endif
  for l:line in l:lines[l:h + 1 : s:SectionEnd(l:lines, l:h) - 1]
    let l:m = matchlist(l:line, '\C^-\s\+\%(\d\d:\d\d\s\+\|Anytime\s\+\)\=\[\(.\)\] \[\[/\([^]|]*/notes/[^]|]\+\)|\([^]]*\)\]\]')
    if empty(l:m)
      continue
    endif
    let l:tid = l:m[2] . ".md\t" . l:m[3]
    if s:TaskState(l:tid) !=# (l:m[1] =~# '[ .oO]' ? ' ' : 'X')
      call s:ApplyEdits([[s:Path(l:m[2] . '.md'), l:m[3], l:m[1], 0]])
    endif
  endfor
endfunction

" The task under the cursor as its id ('' if none): on a note, the task
" heading the cursor is in; on a list line, the task its source link names;
" on a link to a note titled with one of its tasks (a sorted meeting
" action, a Today row), that task.
function! s:TaskUnderCursor() abort
  let l:rel = s:RelOf(expand('%:p'))
  let l:line = getline('.')
  if s:PageKind(l:rel) ==# 'note'
    let l:h = s:HeadAt(getline(1, '$'), line('.'))
    if !empty(l:h)
      return s:Tid(l:rel, l:h[1])
    endif
  endif
  let l:m = matchlist(l:line, '\C^\s*-\s\+\%(\d\d:\d\d\s\+\|Anytime\s\+\)\=\[.\] \(.\{-}\)\s\+\[\[/\([^]|]*/notes/[^]|]\+\)|[^]]*\]\]$')
  if !empty(l:m)
    return s:Tid(l:m[2] . '.md', s:StripProgress(l:m[1]))
  endif
  for l:m in [matchlist(l:line, '\C\[\[/\([^]|]*/notes/[^]|]\+\)|\([^]]*\)\]\]')]
    if !empty(l:m) && filereadable(s:Path(l:m[1] . '.md'))
      let l:nl = s:PageLines(s:Path(l:m[1] . '.md'))
      let l:i = s:FindHead(l:nl, s:TaskKey(l:m[2]), 0)
      if l:i >= 0
        return s:Tid(l:m[1] . '.md', substitute(l:nl[l:i], s:anyhead_strip, '', ''))
      endif
    endif
  endfor
  return ''
endfunction

" <Leader>nt: log a session on the task under the cursor today (the time
" popup, s:TimePop; refuses one that clashes). Works on a task's line
" anywhere.
function! s:ScheduleTask() abort
  let l:save = [&ttimeout, &ttimeoutlen]
  set ttimeout ttimeoutlen=10
  try
    let l:rel = s:RelOf(expand('%:p'))
    let l:tid = s:TaskUnderCursor()
    if l:tid ==# ''
      return s:Err('put the cursor on a task (a ## [ ] heading of a note, or its line in a list)')
    endif
    if exists('*popup_create')
      return s:TimePop([l:tid], s:Visible(s:TidKey(l:tid)), '', {})
    endif
    " (Vim without popups: ask on the command line.)
    call inputsave()
    " Filled in with now: Enter starts it now, for an hour or up to the next
    " thing today; a typed time or length (14:30 45m) is taken as it is.
    let l:nowm = s:Minutes(s:Now()) / 5 * 5
    let l:t = input('Work on it today (Enter = from now; or 14:30, 14:30-15:30, 14:30 45m): ', s:HHMM(l:nowm))
    call inputrestore()
    redraw
    let l:t = substitute(l:t, '^\s\+\|\s\+$', '', 'g')
    if l:t ==# ''
      return
    elseif s:NormSpan(l:t) ==# ''
      return s:Err('not a time: ' . l:t)
    endif
    call s:CountTodos()
    if l:t ==# s:HHMM(l:nowm)
      let l:next = s:FreeTime(s:TodayRows(), s:HHMM(l:nowm))[1]
      let l:end = min([l:nowm + 60, l:next > l:nowm ? l:next : l:nowm + 60, 1439])
      let l:span = s:HHMM(l:nowm) . '-' . s:HHMM(l:end)
    else
      let l:span = s:FullSpan(s:NormSpan(l:t))
    endif
    call s:TrimRunning(l:span, l:tid)
    let l:clash = s:Clash(l:span, l:tid)
    if l:clash !=# ''
      return s:Err('clashes with ' . l:clash)
    endif
    call s:TimeAdd(s:Today() . ' ' . l:span, l:tid)
    call s:FixBundle(s:Today() . ' ' . l:span)
    if l:rel ==# 'index.md'
      call s:RefreshIndex(1)
    endif
    echom 'worknotes: ' . l:span . ' today: ' . s:TidKey(l:tid)
  finally
    let [&ttimeout, &ttimeoutlen] = l:save
  endtry
endfunction

" ============================================================================
" === Step 31: due dates - '- [ ] Text (due 2026-11-19)' ===
" ============================================================================
" A task's due date is text at the end of its heading in its note (or of a
" delegated line, or a Capture line). Every copy of the line carries it; the
" dashboard's Today, the agenda, All Todos, the gn picker and the standup
" read it from the scan cache's todo lines (no cache field of its own).

let s:due_pat = '\C\s*(due \d\{4}-\d\d-\d\d)'

function! s:DueOf(text) abort
  return matchstr(a:text, '\C(due \zs\d\{4}-\d\d-\d\d\ze)')
endfunction

" What was typed -> a date: 2026-11-19, 11-19 (the next one), +3 (days),
" today, tomorrow, or a weekday (thu: the next Thursday, never today).
" '' if not understood.
function! s:ParseDue(text) abort
  let l:t = tolower(substitute(a:text, '^\s\+\|\s\+$', '', 'g'))
  let l:today = s:Today()
  let l:n = s:DateNum(l:today)
  if l:t =~# '^\d\{4}-\d\d-\d\d$'
    return s:ValidDate(l:t) ? l:t : ''
  elseif l:t =~# '^\d\{1,2}-\d\{1,2}$'
    let [l:m, l:d] = map(split(l:t, '-'), 'str2nr(v:val, 10)')
    let l:date = printf('%s-%02d-%02d', l:today[: 3], l:m, l:d)
    if s:ValidDate(l:date) && l:date <# l:today
      let l:date = printf('%04d-%02d-%02d', str2nr(l:today[: 3], 10) + 1, l:m, l:d)
    endif
    return s:ValidDate(l:date) ? l:date : ''
  elseif l:t =~# '^+\d\+$'
    return s:DayStr(l:n + str2nr(l:t[1 :], 10))
  elseif l:t ==# 'today'
    return l:today
  elseif l:t ==# 'tomorrow'
    return s:DayStr(l:n + 1)
  endif
  let l:wd = index(['su', 'mo', 'tu', 'we', 'th', 'fr', 'sa'], l:t[: 1])
  if l:wd >= 0 && l:t =~# '^\%(sun\|mon\|tue\|wed\|thu\|fri\|sat\)\a*$'
    let l:delta = (l:wd - s:Weekday(l:today) + 7) % 7
    return s:DayStr(l:n + (l:delta == 0 ? 7 : l:delta))
  endif
  return ''
endfunction

" Open tasks with a due date: [[date, text (no checkbox), page rel], ...]
" by date. From the cache's todo lines; rebuilt when a page changed.
let s:duememo = [-1, []]
function! s:DueTasks() abort
  if s:duememo[0] != s:gen
    let l:out = []
    for l:c in values(s:cache)
      for l:t in l:c[2]
        if stridx(l:t, '(due ') >= 0 && s:DueOf(l:t) !=# ''
          call add(l:out, [s:DueOf(l:t), substitute(l:t, s:checkbox_pat, '', ''), l:c[3]])
        endif
      endfor
    endfor
    let s:duememo = [s:gen, sort(l:out, {a, b -> a[0] ==# b[0] ? (a[1] ==# b[1] ? 0 : a[1] ># b[1] ? 1 : -1) : a[0] ># b[0] ? 1 : -1})]
  endif
  return s:duememo[1]
endfunction

" A due task as a list line: its text without the date, and its page as the
" link when the text has none of its own (Enter opens the first link).
function! s:DueLine(lead, it) abort
  let l:text = substitute(substitute(a:it[1], s:due_pat, '', ''), '\s\+$', '', '')
  let l:c = get(s:cache, s:Key(s:Path(a:it[2])), [])
  if !empty(filter(copy(get(l:c, 30, [])), 'v:val[2] ==# a:it[1]'))
    " A task heading: the link lands on it; its note after the dot.
    return a:lead . s:TidLink(s:Tid(a:it[2], a:it[1])) . s:dot . s:PageTitleOf(a:it[2], l:c[4])
  endif
  return a:lead . l:text . (l:text =~# '\[\[' ? '' : s:dot . '[[/' . fnamemodify(a:it[2], ':r') . '|'
        \ . (empty(l:c) ? fnamemodify(a:it[2], ':t:r') : s:PageTitleOf(a:it[2], l:c[4])) . ']]')
endfunction

" The dashboard's Today: tasks overdue and due today (5 at most, then a
" pointer to All Todos, where they come first).
function! s:DueNotice() abort
  let l:today = s:Today()
  let l:due = filter(copy(s:DueTasks()), 'v:val[0] <=# l:today')
  let l:out = map(l:due[: 4], 's:DueLine(v:val[0] ==# l:today ? "- Due Today: " : "- Overdue " . v:val[0] . ": ", v:val)')
  if len(l:due) > 5
    call add(l:out, '- and ' . (len(l:due) - 5) . ' more due: [[todos|All Todos]]')
  endif
  return l:out
endfunction

" a:lines (list lines, no sub-items) with the tasks overdue or due today
" first, by date; the rest keep their order.
function! s:DueFirst(lines) abort
  if match(a:lines, '(due \d') < 0 || match(a:lines, '^\s') >= 0
    return a:lines
  endif
  let l:today = s:Today()
  let [l:first, l:rest] = [[], []]
  for l:l in a:lines
    let l:d = s:DueOf(l:l)
    call add(l:d !=# '' && l:d <=# l:today ? l:first : l:rest, l:l)
  endfor
  return sort(l:first, {a, b -> s:DueOf(a) ==# s:DueOf(b) ? 0 : s:DueOf(a) ># s:DueOf(b) ? 1 : -1}) + l:rest
endfunction

" The task line a:text (as in its source, checkbox dropped; '' = the item
" at line a:lnum) of s:pending_due's file gets the due date s:pending_due[2]
" ('' takes it away), re-wrapped.
function! s:SetDueLines(lines) abort
  let [l:text, l:lnum, l:date] = s:pending_due
  let [l:log, l:map] = s:Logical(a:lines)
  let l:k = -1
  if l:lnum > 0
    let l:k = 0
    while l:k + 1 < len(l:map) && l:map[l:k + 1] <= l:lnum - 1
      let l:k += 1
    endwhile
  else
    for l:i in range(len(l:log))
      if l:log[l:i] =~# s:checkbox_pat
            \ && (l:text[: 1] ==# '[['
            \   ? stridx(l:log[l:i], l:text) >= 0
            \   : substitute(substitute(l:log[l:i], s:checkbox_pat, '', ''), '[ \t\r]\+$', '', '') ==# l:text)
        let l:k = l:i
        break
      endif
    endfor
  endif
  if l:k < 0 || l:log[l:k] !~# s:checkbox_pat
    " A task heading: the one at / around line a:lnum, or by its text.
    let l:hi = l:lnum > 0 ? get(s:HeadAt(a:lines, l:lnum), 0, -1) : s:FindHead(a:lines, s:TaskKey(l:text), 0)
    if l:hi < 0
      let s:pending_due = []
    else
      let a:lines[l:hi] = substitute(substitute(a:lines[l:hi], s:due_pat, '', 'g'), '\s\+$', '', '')
            \ . (l:date ==# '' ? '' : ' (due ' . l:date . ')')
    endif
    return a:lines
  endif
  let l:idx = l:map[l:k]
  let l:last = (l:k + 1 < len(l:map) ? l:map[l:k + 1] : len(a:lines)) - 1
  " (the item's own lines only: not the blank lines or rule after it)
  while l:last > l:idx && (a:lines[l:last] =~# '^\s*$' || a:lines[l:last] =~# s:rule_pat || s:ItemPrefix(a:lines[l:last]) !=# '' || a:lines[l:last] =~# '^\S')
    let l:last -= 1
  endwhile
  let l:new = substitute(substitute(l:log[l:k], s:due_pat, '', 'g'), '\s\+$', '', '') . (l:date ==# '' ? '' : ' (due ' . l:date . ')')
  call remove(a:lines, l:idx, l:last)
  call extend(a:lines, s:WrapLines([l:new], get(g:, 'worknotes_width', 80)), l:idx)
  return a:lines
endfunction

" <Leader>nd: a due date for the task under the cursor - in a task's body
" or on its heading in a note, on a delegated line, or on a generated line
" (Next Actions, All Todos, ...). The date goes at the end of the task's
" heading (or line).
function! s:SetDue() abort
  let l:save = [&ttimeout, &ttimeoutlen]
  set ttimeout ttimeoutlen=10
  try
    if !s:InWiki(expand('%:p'))
      return s:Err('put the cursor on a task')
    endif
    let l:rel = s:RelOf(expand('%:p'))
    let l:kind = s:PageKind(l:rel)
    let [l:a, l:b] = s:SpanAt(line('.'))
    let l:line = join(map(getline(l:a + 1, l:b + 1), 'substitute(v:val, ''^\s\+\|\s\+$'', "", "g")'))
    let l:m = matchlist(l:line, '\C^- \[.\] \(.\{-}\)\s\+\[\[/\=\([^]|]\+\)|[^]]*\]\]$')
    let l:h = search('\C^### \[\[', 'bnW')
    let l:head = l:kind ==# 'note' ? s:HeadAt(getline(1, '$'), line('.')) : []
    if !empty(l:head) && (l:line !~# s:checkbox_pat || s:Assignee(substitute(l:line, s:checkbox_pat, '', '')) ==# '')
      " In a task's body (a checklist line too): the task heading.
      let [l:src, l:text, l:lnum, l:old] = [expand('%:p'), '', l:head[0] + 1, s:DueOf(l:head[1])]
    elseif l:line !~# s:checkbox_pat || l:line =~# s:milestone_pat
      return s:Err('put the cursor on a task')
    elseif l:kind =~# '\C^\%(meeting\|note\|\)$' && l:rel !~# '\C^\%(index\|todos\|people\|questions\|agenda\)\.md$'
          \ && !s:InGeneratedSection(line('.'))
      let [l:src, l:text, l:lnum, l:old] = [expand('%:p'), '', l:a + 1, s:DueOf(l:line)]
    elseif !empty(l:m) && l:m[1] !~# '^\s*$'
      let [l:src, l:text, l:lnum, l:old] = [s:Path(s:SrcTarget(l:line, l:m[2]) . '.md'), s:StripProgress(l:m[1]), 0, s:DueOf(l:line)]
    elseif l:rel ==# 'todos.md' && l:h > 0
      let [l:src, l:text, l:lnum, l:old] = [s:Path(matchstr(getline(l:h), '\C^### \[\[\zs[^]|]\+') . '.md'),
            \ s:StripProgress(substitute(l:line, s:checkbox_pat, '', '')), 0, s:DueOf(l:line)]
    else
      return s:Err('open the task''s meeting or note to give it a due date')
    endif
    if l:src ==# '' || !filereadable(l:src)
      return s:Err('this task has no source page')
    endif
    call inputsave()
    let l:t = input('Due' . (l:old ==# '' ? '' : ' (now ' . l:old . ')') . ' - thu, +3, 11-19, 2026-11-19; - removes it: ')
    call inputrestore()
    redraw
    let l:t = substitute(l:t, '^\s\+\|\s\+$', '', 'g')
    if l:t ==# ''
      return
    endif
    let l:date = l:t ==# '-' ? '' : s:ParseDue(l:t)
    if l:t !=# '-' && l:date ==# ''
      return s:Err('not a date: ' . l:t)
    endif
    silent! update
    let s:pending_due = [l:text, l:lnum, l:date]
    if !s:EditFile(l:src, function('s:SetDueLines'))
      return
    endif
    if empty(s:pending_due)
      return s:Err('that task is no longer in ' . fnamemodify(l:src, ':t'))
    endif
    call s:Forget(s:RelOf(l:src))
    if s:Key(l:src) !=# s:Key(expand('%:p'))
      call s:OnEnter(expand('%:p'))   " the copy on this page follows
    endif
    echom 'worknotes: ' . (l:date ==# '' ? 'no due date now' : 'due ' . s:icsnames[s:Weekday(l:date)] . ' ' . l:date)
  finally
    let [&ttimeout, &ttimeoutlen] = l:save
  endtry
endfunction

" Tasks overdue or due today on this page show their '(due ...)' as a
" warning; later ones dimmed. (The dates on the page now: set on entering.)
function! s:DueSyntax() abort
  silent! syntax clear WorknotesDue
  silent! syntax clear WorknotesDueNow
  if search('\C(due \d\{4}-\d\d-\d\d)', 'cnw') == 0
    return
  endif
  syntax match WorknotesDue /\C(due \d\{4}-\d\d-\d\d)/ containedin=ALLBUT,markdownCode,markdownCodeBlock
  highlight default link WorknotesDue Comment
  let l:today = s:Today()
  let l:now = {}
  for l:l in filter(getline(1, '$'), 'stridx(v:val, "(due ") >= 0')
    let l:d = s:DueOf(l:l)
    if l:d !=# '' && l:d <=# l:today
      let l:now[l:d] = 1
    endif
  endfor
  if !empty(l:now)
    execute 'syntax match WorknotesDueNow /\C(due \%(' . join(keys(l:now), '\|') . '\))/ containedin=ALLBUT,markdownCode,markdownCodeBlock'
    highlight default link WorknotesDueNow WarningMsg
  endif
endfunction

" ============================================================================
" === Step 18: <Leader>? key help popup ===
" ============================================================================

" --- the key help: a filterable palette (<Leader>?) --------------------------------

" Every key, once: [key (<Leader> = your leader), title (two or three
" words; under New / Go to without the verb, the heading gives it),
" description, group, pages it applies to, <Plug> name it runs ('' = just
" shown), scope]. Pages: page
" kinds, 'index' / 'archive' / 'todos' / 'people' for those pages, 'any'.
" Scope: 'g' mapped everywhere, 'l' on wiki pages only, '' mapped elsewhere.
" The keys follow Vim: n new, g go, y copy out, p bring in, cc / dd change /
" delete the page. Visual-mode keys: s:visual_keys.
function! s:KeyList() abort
  let l:hubs = ['project', 'area', 'resource']
  let l:write = ['meeting', 'note', '']
  let l:manage = l:hubs + ['meeting', 'note', 'series', 'person']
  return [
        \ ['<Leader>np', 'Project', 'A project, area or resource', 'New', ['any'], 'New', 'g'],
        \ ['<Leader>nm', 'Meeting', 'Starts now; a date or time after the title plans it. Off a project: asks which', 'New', ['any'], 'Meeting', 'g'],
        \ ['<Leader>nM', 'Meeting Series', 'A recurring meeting: its title and schedule', 'New', ['any'], 'Series', 'g'],
        \ ['<Leader>na', 'Task', 'On a note: a task heading (a - [ ] line becomes one); in a meeting: sort the action; elsewhere into Quick Capture', 'New', ['any'], 'Action', 'g'],
        \ ['<Leader>nn', 'Note', 'Here; in a meeting or note it is linked from there. Visual: the words name it', 'New', ['any'], 'Note', 'g'],
        \ ['<Leader>ns', 'Standard', 'A standard of this area', 'New', ['area'], 'Standard', 'l'],
        \ ['<Leader>ng', 'Group', 'A group of people, e.g. @ITTeam', 'New', ['any'], 'Group', 'g'],
        \ ['<Leader>nc', 'Capture', 'A task (or a question?) to file later', 'New', ['any'], 'Capture', 'g'],
        \ ['<Leader>nr', 'Reply', 'Answer the question under the cursor', 'New', l:hubs + l:write + ['series', 'allitems', 'questions'], 'Reply', 'l'],
        \ ['<Leader>nd', 'Due Date', 'For the task under the cursor: thu, +3, 11-19 or a date; - removes it', 'New', ['any'], 'Due', 'l'],
        \ ['<Leader>nt', 'Time Log', 'Today, on the task under the cursor: a start (back to the last thing today), then how long', 'New', ['meeting', 'note', 'index', 'todos', 'person'] + l:hubs, 'Schedule', 'l'],
        \ ['<Leader>nT', 'Table', 'Tab / S-Tab move between cells. Visual: the lines become a table', 'New', l:write, 'Table', 'l'],
        \ ['<Leader>nf', 'Code Block', 'A ``` block for code or a log. Visual: around the lines', 'New', l:write, 'Fence', 'l'],
        \ ['<Leader>nS', 'Subsection', 'A ### at the end of the section you are in', 'New', l:write, 'Subsection', 'l'],
        \ ['<Leader>gh', 'Home', 'The dashboard (also ww after the leader)', 'Go to', ['any'], 'Home', 'g'],
        \ ['<Leader>gt', 'All Todos', 'Every open todo on one page; tick them there', 'Go to', ['any'], 'Todos', 'g'],
        \ ['<Leader>gr', 'Time Report', 'This week''s 40 hours by time code', 'Reports', ['any'], 'TimeReport', 'g'],
        \ ['<Leader>gs', 'Work Summary', 'Standup day / week / month / year, to copy for AI', 'Reports', ['any'], 'Summary', 'g'],
        \ ['<Leader>gq', 'Open Questions', 'Oldest first; nr answers one', 'Go to', ['any'], 'Questions', 'g'],
        \ ['<Leader>ga', 'Agenda', 'The workdays ahead, to prepare meetings', 'Go to', ['any'], 'Agenda', 'g'],
        \ ['<Leader>gp', 'People', 'The org chart: everyone and their open actions', 'Go to', ['any'], 'People', 'g'],
        \ ['<Leader>gc', 'Capture Page', 'What you captured; m files an item in a project or area', 'Go to', ['any'], 'GoCapture', 'g'],
        \ ['<Leader>gP', 'Passwords', 'Logins: o opens the URL, u / p copy user / password, n new, e edit, c change password', 'Go to', ['any'], 'Passwords', 'g'],
        \ ['<Leader>gA', 'Archive Page', 'Archived projects, areas and resources; a restores one', 'Go to', ['any'], 'GoArchive', 'g'],
        \ ['<Leader>gS', 'Schedule', 'Each day''s Today, kept', 'Go to', ['any'], 'GoSchedule', 'g'],
        \ ['<Leader>gO', 'On Call', 'The on-call schedule (paste the Excel sheet there)', 'Go to', ['any'], 'OnCall', 'g'],
        \ ['<Leader>gT', 'PTO', 'Holidays, time off, sick time and their codes', 'Go to', ['any'], 'PTO', 'g'],
        \ ['<Leader>gn', 'Now', 'The meeting or task on now; nothing on: pick a task', 'Go to', ['any'], 'Now', 'g'],
        \ ['<Leader>gu', 'Up', 'Meeting / note -> project or area -> dashboard', 'Go to', l:manage + ['series', 'links', 'allitems', 'todos', 'people', 'archive'], 'Up', 'l'],
        \ ['<Leader>gf', 'Files Folder', 'This page''s folder', 'Go to', l:hubs + ['meeting', 'note'], 'Files', 'l'],
        \ ['<Leader>e', 'Edit Page', 'Any page by name (Tab completes)', 'Go to', ['any'], 'Jump', 'g'],
        \ ['<Leader>f', 'Follow Hints', 'Label everything Enter opens; type a label to open it', 'Go to', ['any'], 'Hints', 'l'],
        \ [']m  [m', 'Next Meeting', 'Next / previous meeting of the series', 'Go to', ['meeting'], 'NextMeeting', ''],
        \ ['Enter', 'Open Link', 'The link on the line; a listed task opens its note at the heading; a meeting action: sort it', 'Go to', ['any'], '', ''],
        \ ['Backspace', 'Go Back', 'To the page you came from', 'Go to', ['any'], '', ''],
        \ ['Tab  S-Tab', 'Next Link', 'Next / previous link', 'Go to', ['any'], '', ''],
        \ [']]  [[', 'Next Heading', 'Next / previous heading', 'Go to', ['any'], '', ''],
        \ ['<Leader>i', 'Insert In Section', 'Label the sections; type one to add a line at its end', 'Write', l:write + l:hubs + ['series', 'index'], 'WriteIn', 'l'],
        \ ['<Leader>=', 'Rewrap', 'The page (or the selection) at 80 columns', 'Write', l:write, 'Rewrap', 'l'],
        \ ['<Leader>ts', 'Sort Table', 'By the column under the cursor; again: the other way', 'Write', ['any'], 'SortTable', 'l'],
        \ ['<Leader>tl', 'Align Column Left', 'The table column under the cursor', 'Write', ['any'], 'AlignLeft', 'l'],
        \ ['<Leader>tc', 'Align Column Center', 'The table column under the cursor', 'Write', ['any'], 'AlignCenter', 'l'],
        \ ['<Leader>tr', 'Align Column Right', 'The table column under the cursor', 'Write', ['any'], 'AlignRight', 'l'],
        \ ['@ + letter', 'Mention', 'Suggests people and groups (Tab picks, Enter accepts)', 'Write', l:write + l:hubs, '', ''],
        \ ['- [ ] ...', 'Item Types', '- [ ] task   ! decision   - ...? question', 'Write', l:write, '', ''],
        \ ['- [ ] DATE', 'Milestone', 'A task starting with YYYY-MM-DD', 'Write', l:write, '', ''],
        \ ['Ctrl-Space', 'Tick Task', 'Tick / untick the task on the line; on a note a task heading is done, a heading becomes a task', 'Write', ['any'], '', ''],
        \ ['C-T  C-D', 'Indent', 'Insert mode: indent / outdent the list line', 'Write', l:write, '', ''],
        \ ['<Leader>yA', 'Yank for AI', 'A section or the selection, names hidden', 'Copy & share', ['any'], 'CopyAI', 'l'],
        \ ['<Leader>yT', 'Yank for Teams', 'A section or the selection, formatted for Teams / Word / email', 'Copy & share', ['any'], 'CopyFormatted', 'l'],
        \ ['<Leader>yt', 'Yank Table', 'The table under the cursor, for Word, Outlook, Teams or Excel', 'Copy & share', l:write, 'CopyTable', 'l'],
        \ ['<Leader>yO', 'Yank to Outlook', 'This page or the selection as an Outlook email draft', 'Copy & share', ['any'], 'Share', 'l'],
        \ ['<Leader>pA', 'Put AI Names Back', 'Real names back into an AI answer (page or selection)', 'Copy & share', ['any'], 'NamesBack', 'l'],
        \ ['<Leader>pO', 'Put Outlook Calendar', 'Import the .ics files waiting in uploads/', 'Copy & share', ['any'], 'Import', 'g'],
        \ ['<Leader>pl', 'Put Link', 'A note or file of the project, under ## Links. Tab completes', 'Write', ['meeting', 'note'], 'PutLink', 'l'],
        \ ['<Leader>pS', 'Put Shared Folder', 'One note per folder of the synced SharePoint folder; again to re-sync', 'Organise', l:hubs, 'Shared', 'l'],
        \ ['<Leader>m', 'Move / Link', 'Project <-> area / resources; a meeting; a capture; in a task: to another note; on a - [ ] line: that action', 'Organise', l:hubs + ['meeting', 'series', 'note', 'capture'], 'LinkArea', 'l'],
        \ ['<Leader>a', 'Archive', 'Dashboard: archive the item; archive page: restore it', 'Organise', ['index', 'archive'], 'ArchiveToggle', 'l'],
        \ ['<Leader>cc', 'Change Name', 'Rename this page; links everywhere follow', 'Organise', l:manage, 'Rename', 'l'],
        \ ['<Leader>ct', 'Change Time', 'Today''s session of the task under the cursor (or its Today row): new start and length', 'Organise', ['meeting', 'note', 'index', 'todos', 'person'] + l:hubs, 'ChangeTime', 'l'],
        \ ['<Leader>dd', 'Delete Page', 'Kept in .trash; on a dashboard Today row: cancel it', 'Organise', l:manage + ['index'], 'Delete', 'l'],
        \ ['<Leader>/', 'Search', 'The whole wiki (quickfix: Enter opens, :cn / :cp)', 'Find', ['any'], 'Search', 'g'],
        \ ['<Leader>?', 'Key Help', 'This list', 'Help', ['any'], 'Keys', 'g']]
endfunction

let s:key_groups = ['New', 'Go to', 'Reports', 'Write', 'Copy & share', 'Organise', 'Find', 'Help']
" Keys that also work on a Visual selection.
let s:visual_keys = ['<Leader>nn', '<Leader>nT', '<Leader>nf', '<Leader>yA', '<Leader>yT', '<Leader>yO', '<Leader>pA', '<Leader>=']

" A key as typed (<Leader>yA -> <Space>yA).
function! s:KeyText(k) abort
  let l:lead = get(g:, 'mapleader', '\')
  return substitute(a:k, '\C<Leader>', l:lead ==# ' ' ? '<Space>' : escape(l:lead, '\&'), 'g')
endfunction

" Does key entry a:e apply to the page a:rel?
function! s:KeyApplies(e, rel) abort
  let l:kind = s:PageKind(a:rel)
  " Generated pages have their own scope names (none for most: only
  " 'any' keys apply there), not the '' of a plain page.
  let l:special = a:rel =~# '\C^\%(reports\|schedule\)/\|^resources/worknotes-guide\.md$' ? 'generated'
        \ : matchstr(a:rel, '\C^\zs\%(index\|archive\|todos\|people\|agenda\|questions\|oncall\|pto\|capture\|schedule\)\ze\.md$')
  return index(a:e[4], 'any') >= 0 || (l:special !=# '' ? index(a:e[4], l:special) >= 0 : index(a:e[4], l:kind) >= 0)
endfunction

" Rows to show for search text a:q: [[line, entry or {} for a heading], ...].
" No search: 'On this page' first, then every group; a search: matches only,
" this page's first.
function! s:KeyRows(q, rel) abort
  let l:list = s:KeyList()
  let l:Fmt = {e -> printf('  %-12s %-22s %s', s:KeyText(e[0]), e[1], e[2])}
  let l:rows = []
  if a:q =~# '^\s*$'
    let l:here = filter(copy(l:list), 's:KeyApplies(v:val, a:rel) && v:val[4] !=# ["any"] && v:val[5] !=# ""')
    if !empty(l:here)
      call add(l:rows, ['ON THIS PAGE', {}])
      call extend(l:rows, map(copy(l:here), '[l:Fmt(v:val), v:val]'))
    endif
    for l:g in s:key_groups
      call add(l:rows, ['', {}])
      call add(l:rows, [toupper(l:g), {}])
      call extend(l:rows, map(filter(copy(l:list), 'v:val[3] ==# l:g && index(l:here, v:val) < 0'), '[l:Fmt(v:val), v:val]'))
    endfor
    return l:rows
  endif
  let l:words = split(tolower(a:q))
  let l:hits = filter(copy(l:list), {_, e -> empty(filter(copy(l:words),
        \ {_, w -> stridx(tolower(s:KeyText(e[0]) . ' ' . e[1] . ' ' . e[2]), w) < 0}))})
  call sort(l:hits, {a, b -> s:KeyApplies(b, a:rel) - s:KeyApplies(a, a:rel)})
  return map(l:hits, '[l:Fmt(v:val), v:val]')
endfunction

" <Leader>?: the palette. Type to filter (any words, any order); Up / Down
" (or Ctrl-N / Ctrl-P) choose; Enter runs the chosen key; Esc closes.
function! s:KeyHelp() abort
  let l:rel = s:InWiki(expand('%:p')) ? s:RelOf(expand('%:p')) : ''
  if !exists('*popup_create')
    echo join(map(s:KeyRows('', l:rel), 'v:val[0]'), "\n")
    return
  endif
  " Your normal text colours; the key letter only bold + underlined.
  highlight default WorknotesKeyLetter cterm=bold,underline gui=bold,underline
  highlight default WorknotesKeyHead cterm=bold gui=bold
  for [l:t, l:h] in [['WorknotesKeyLetter', 'WorknotesKeyLetter'], ['WorknotesKeyHead', 'WorknotesKeyHead']]
    if empty(prop_type_get(l:t))
      call prop_type_add(l:t, {'highlight': l:h})
    endif
  endfor
  let s:kh = {'q': '', 'sel': 0, 'rel': l:rel, 'rows': []}
  let s:kh.id = popup_create([''], {'title': ' worknotes keys - type to filter, Enter runs, Esc closes ',
        \ 'border': [], 'padding': [0, 1, 0, 1], 'pos': 'center', 'mapping': 0, 'cursorline': 1,
        \ 'highlight': 'Normal', 'borderhighlight': ['Normal'],
        \ 'minwidth': 70, 'maxheight': max([8, &lines - 4]), 'filter': function('s:KeyHelpFilter')})
  call s:KeyHelpDraw()
endfunction

" Redraw the palette for the current search; the selection skips headings.
function! s:KeyHelpDraw() abort
  let s:kh.rows = s:KeyRows(s:kh.q, s:kh.rel)
  let l:sel = filter(range(len(s:kh.rows)), '!empty(s:kh.rows[v:val][1])')
  let s:kh.picks = l:sel
  let s:kh.sel = empty(l:sel) ? 0 : min([max([0, s:kh.sel]), len(l:sel) - 1])
  let l:lines = ['  Search: ' . s:kh.q . '_', ''] + map(copy(s:kh.rows), 'v:val[0]')
  if empty(s:kh.rows)
    call add(l:lines, '  (no key matches "' . s:kh.q . '")')
  endif
  call popup_settext(s:kh.id, l:lines)
  let l:buf = winbufnr(s:kh.id)
  for l:i in range(len(s:kh.rows))
    let [l:line, l:e] = s:kh.rows[l:i]
    if empty(l:e)
      if l:line !=# ''
        call prop_add(l:i + 3, 1, {'type': 'WorknotesKeyHead', 'length': len(l:line), 'bufnr': l:buf})
      endif
    elseif l:e[0] =~# '\C^<Leader>'
      " The key's letters in its title, in order, at the start of words
      " (Yank for AI); one the title lacks (the g of All Todos) is skipped.
      let l:lab = 2 + 12 + 1
      let l:from = 0
      for l:c in split(l:e[0][8 :], '\zs')
        let l:pat = escape(l:c, '\/.*$^~[]')
        let l:at = match(l:e[1], '\C\<' . l:pat, l:from)
        let l:at = l:at < 0 ? match(l:e[1], '\c\<' . l:pat, l:from) : l:at
        if l:at < 0
          continue
        endif
        call prop_add(l:i + 3, l:lab + l:at + 1, {'type': 'WorknotesKeyLetter', 'length': 1, 'bufnr': l:buf})
        let l:from = l:at + 1
      endfor
    endif
  endfor
  let l:row = empty(s:kh.picks) ? 1 : s:kh.picks[s:kh.sel] + 3
  call win_execute(s:kh.id, 'call cursor(' . l:row . ', 1)')
endfunction

function! s:KeyHelpFilter(id, key) abort
  let l:k = a:key
  if l:k ==# "\<Esc>" || l:k ==# "\<C-c>"
    call popup_close(a:id)
  elseif l:k ==# "\<CR>"
    call popup_close(a:id)
    if !empty(s:kh.picks)
      let l:e = s:kh.rows[s:kh.picks[s:kh.sel]][1]
      if l:e[5] !=# ''
        call feedkeys("\<Plug>(Worknotes" . l:e[5] . ")", 'm')
      endif
    endif
  elseif l:k ==# "\<Down>" || l:k ==# "\<C-n>" || l:k ==# "\<Tab>"
    let s:kh.sel = (s:kh.sel + 1) % max([1, len(s:kh.picks)])
    call s:KeyHelpDraw()
  elseif l:k ==# "\<Up>" || l:k ==# "\<C-p>" || l:k ==# "\<S-Tab>"
    let s:kh.sel = (s:kh.sel - 1 + max([1, len(s:kh.picks)])) % max([1, len(s:kh.picks)])
    call s:KeyHelpDraw()
  elseif l:k ==# "\<BS>" || l:k ==# "\<C-h>"
    let s:kh.q = strcharpart(s:kh.q, 0, strchars(s:kh.q) - 1)
    let s:kh.sel = 0
    call s:KeyHelpDraw()
  elseif l:k ==# "\<C-u>"
    let s:kh.q = ''
    let s:kh.sel = 0
    call s:KeyHelpDraw()
  elseif l:k[0] ==# "\x80"
    return 0   " Vim's own internal keys (mouse, focus, ...)
  elseif l:k =~# '^\p$'
    let s:kh.q .= l:k
    let s:kh.sel = 0
    call s:KeyHelpDraw()
  endif
  return 1
endfunction

" The guide's 'All Keys' section, from the same list.
function! s:KeysGuide() abort
  let l:out = ['', '## All Keys', '- `' . s:KeyText('<Leader>?') . '` opens them as a list you can filter: type a few letters, Enter runs one.']
  for l:g in s:key_groups
    let l:rows = map(filter(s:KeyList(), 'v:val[3] ==# l:g'), '["`" . s:KeyText(v:val[0]) . "`", v:val[1], v:val[2]]')
    call extend(l:out, ['', '### ' . l:g] + s:AlignedTable(map([['Key', 'Title', 'What It Does'], ['-', '-', '-']] + l:rows,
          \ '"| " . join(map(v:val, "escape(v:val, \"|\")"), " | ") . " |"')))
  endfor
  return l:out
endfunction

" ============================================================================
" === Step 17: Groups (a people page with Members:) ===
" ============================================================================

function! s:PersonPage(slug) abort
  return get(s:cache, s:Key(s:Path('people/' . a:slug . '.md')), [])
endfunction

" '## Members' of a group page: lead first, then A-Z, with roles. Groups
" inside Members are ignored (no nesting), with a warning.
function! s:GroupMembers(slug) abort
  let l:c = s:PersonPage(a:slug)
  if empty(get(l:c, 19, []))
    return []
  endif
  let l:people = s:People()
  let l:lead = get(l:c, 20, '') ==# '' ? '' : s:PersonOf(l:c[20])
  let l:rows = []
  for [l:low, l:name] in l:c[19] + (l:lead ==# '' ? [] : [[tolower(l:c[20]), l:c[20]]])
    let l:slug = s:PersonOf(l:low)
    if !empty(get(s:PersonPage(l:slug), 19, []))
      echom 'worknotes: @' . l:name . ' is a group - groups cannot contain groups'
      continue
    endif
    if index(map(copy(l:rows), 'v:val[0]'), l:slug) >= 0
      continue
    endif
    let l:p = get(l:people, l:slug, [l:name, 0, '', [], -1])
    call add(l:rows, [l:slug, (l:slug ==# l:lead ? '0' : '1') . tolower(l:p[0]),
          \ '- ' . join([s:PersonLink(l:p[0])] + (l:slug ==# l:lead ? ['lead'] : []) + (l:p[2] ==# '' ? [] : [l:p[2]]), s:dot)])
  endfor
  return map(sort(l:rows, {a, b -> a[1] ==# b[1] ? 0 : a[1] ># b[1] ? 1 : -1}), 'v:val[2]')
endfunction

" '@Group (lead)' for every group listing person a:slug.
function! s:GroupsOf(slug) abort
  let l:out = []
  for l:c in values(s:cache)
    if s:PageKind(l:c[3]) !=# 'person' || empty(get(l:c, 19, []))
      continue
    endif
    let l:lead = get(l:c, 20, '') !=# '' && s:PersonOf(l:c[20]) ==# a:slug
    if l:lead || index(map(copy(l:c[19]), 's:PersonOf(v:val[0])'), a:slug) >= 0
      call add(l:out, '@' . matchstr(l:c[4], '\C^#\s\+\zs\S\+') . (l:lead ? ' (lead)' : ''))
    endif
  endfor
  return sort(l:out, 'i')
endfunction

" Handles typed so far + completion of the last one (for prompts).
function! s:CompleteHandles(lead, line, pos) abort
  let l:pre = matchstr(a:lead, '^.*\s\ze\S*$')
  let l:word = substitute(matchstr(a:lead, '\S*$'), '^@', '', '')
  let l:names = map(values(s:People()), 'v:val[0]')
  return map(sort(filter(l:names, 'stridx(tolower(v:val), tolower(l:word)) == 0'), 'i'), 'l:pre . "@" . v:val')
endfunction

" <Leader>ng: make a group (or turn the person page you are on into one).
function! s:NewGroup() abort
  let l:save = [&ttimeout, &ttimeoutlen]
  set ttimeout ttimeoutlen=10
  try
    call s:CountTodos()
    let l:rel = s:RelOf(expand('%:p'))
    call inputsave()
    if s:PageKind(l:rel) ==# 'person'
      let l:name = matchstr(getline(1), '\C^#\s\+\zs\S\+')
    else
      let l:name = s:CleanName(substitute(input('Group name (one word, e.g. ITTeam): '), '^\s*@\=\|\s\+$', '', 'g'))
    endif
    if l:name ==# '' || l:name !~# '^\a[[:alnum:]._-]*$'
      call inputrestore()
      return l:name ==# '' ? 0 : s:Err('a group name is one word: letters, digits, . _ -')
    endif
    let l:members = input('Members of @' . l:name . ' (@handles, Tab completes): ', '', 'customlist,' . s:sid . 'CompleteHandles')
    let l:lead = input('Lead (Tab completes; Enter = none): ', '', 'customlist,' . s:sid . 'CompleteHandles')
    let l:dl = input('Distribution list email (Enter = none): ')
    call inputrestore()
    redraw
    let l:mem = map(s:Mentions([' ' . l:members]), '"@" . v:val[1]')
    let l:lead = get(get(s:Mentions([' ' . l:lead]), 0, []), 1, '')
    if l:lead !=# '' && index(map(copy(l:mem), 'tolower(v:val)'), '@' . tolower(l:lead)) < 0
      call insert(l:mem, '@' . l:lead)
    endif
    if empty(l:mem)
      return s:Err('a group needs at least one member')
    endif
    let l:file = s:Path('people/' . s:PersonOf(l:name) . '.md')
    let l:lines = filereadable(l:file) ? s:ReadLines(l:file)[0] : ['# ' . l:name, '', 'Role: ']
    if l:lead !=# ''
      call s:SetHeader(l:lines, 'Lead', '@' . l:lead)
    endif
    call s:SetHeader(l:lines, 'Members', join(l:mem, ' '))
    let l:dl = substitute(l:dl, '^\s\+\|\s\+$', '', 'g')
    if l:dl =~# '@'
      call s:SetHeader(l:lines, 'Outlook', l:name . ' <' . tolower(l:dl) . '>')
    endif
    call mkdir(s:Path('people'), 'p')
    let s:pending = l:lines
    call s:EditFile(l:file, function('s:ReturnPending'))
    call s:OpenPage(l:file)
    echom 'worknotes: @' . l:name . ' is a group of ' . len(l:mem)
  finally
    let [&ttimeout, &ttimeoutlen] = l:save
  endtry
endfunction

" ============================================================================
" === Step 16: Outlook calendar import (.ics), Inbox, moving meetings ===
" ============================================================================

" --- more date math ------------------------------------------------------------

" [y, m, d] for a day number (inverse of s:DaysFromCivil).
function! s:CivilFromDays(z) abort
  let l:z = a:z + 719468
  let l:era = (l:z >= 0 ? l:z : l:z - 146096) / 146097
  let l:doe = l:z - l:era * 146097
  let l:yoe = (l:doe - l:doe / 1460 + l:doe / 36524 - l:doe / 146096) / 365
  let l:doy = l:doe - (365 * l:yoe + l:yoe / 4 - l:yoe / 100)
  let l:mp = (5 * l:doy + 2) / 153
  let l:d = l:doy - (153 * l:mp + 2) / 5 + 1
  let l:m = l:mp < 10 ? l:mp + 3 : l:mp - 9
  return [l:yoe + l:era * 400 + (l:m <= 2 ? 1 : 0), l:m, l:d]
endfunction

" Day of month of the nth (1-4, or -1 = last) weekday wd (0 = Sunday).
function! s:NthWeekday(y, m, nth, wd) abort
  if a:nth > 0
    let l:first = s:Weekday(printf('%04d-%02d-01', a:y, a:m))
    return 1 + (a:wd - l:first + 7) % 7 + (a:nth - 1) * 7
  endif
  let l:dim = s:DaysInMonth(a:y, a:m)
  return l:dim - (s:Weekday(printf('%04d-%02d-%02d', a:y, a:m, l:dim)) - a:wd + 7) % 7
endfunction

" --- reading .ics --------------------------------------------------------------

let s:icsdays = {'SU': 0, 'MO': 1, 'TU': 2, 'WE': 3, 'TH': 4, 'FR': 5, 'SA': 6}
let s:icsnames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']

" iCalendar text value -> plain text (\n \, \; \\).
function! s:IcsText(v) abort
  return substitute(a:v, '\\\([nN,;\\]\)', '\=submatch(1) =~# "[nN]" ? "\n" : submatch(1)', 'g')
endfunction

" 'NAME;P=V;P2="a:b":value' -> [NAME, {P: V}, value].
function! s:IcsProp(line) abort
  let l:c = stridx(a:line, ':')
  let l:q = stridx(a:line, '"')
  if l:q >= 0 && l:q < l:c
    " A quoted parameter may hold ':' - find the first one outside quotes.
    let l:in = 0
    let l:c = -1
    for l:i in range(len(a:line))
      if a:line[l:i] ==# '"'
        let l:in = !l:in
      elseif a:line[l:i] ==# ':' && !l:in
        let l:c = l:i
        break
      endif
    endfor
  endif
  if l:c <= 0
    return ['', {}, '']
  endif
  let l:head = strpart(a:line, 0, l:c)
  let l:params = {}
  let l:pos = 0
  while 1
    let l:m = matchlist(l:head, ';\([A-Za-z-]\+\)=\("[^"]*"\|[^;]*\)', l:pos)
    if empty(l:m)
      break
    endif
    let l:params[toupper(l:m[1])] = substitute(l:m[2], '^"\(.*\)"$', '\1', '')
    let l:pos = matchend(l:head, ';\([A-Za-z-]\+\)=\("[^"]*"\|[^;]*\)', l:pos)
  endwhile
  return [toupper(matchstr(l:head, '^[^;]*')), l:params, strpart(a:line, l:c + 1)]
endfunction

function! s:IcsOffset(v) abort
  let l:m = matchlist(a:v, '^\([+-]\)\(\d\d\)\(\d\d\)')
  return empty(l:m) ? 0 : (l:m[1] ==# '-' ? -1 : 1) * (str2nr(l:m[2], 10) * 60 + str2nr(l:m[3], 10))
endfunction

" A calendar: {'owner': email, 'tzid': owner's zone, 'tz': {tzid: rules},
" 'clip': [start, end], 'events': [...]}.
function! s:ReadIcs(file) abort
  let l:lines = []
  for l:l in readfile(a:file)
    let l:l = substitute(l:l, '\r$', '', '')
    if l:l =~# '^[ \t]' && !empty(l:lines)
      let l:lines[-1] .= strpart(l:l, 1)
    else
      call add(l:lines, l:l)
    endif
  endfor
  let l:cal = {'owner': '', 'tzid': '', 'tz': {}, 'clip': ['', ''], 'range': ['', ''], 'events': []}
  let l:stack = []
  let l:ev = {}
  let l:tz = ''
  let l:rule = {}
  for l:line in l:lines
    let [l:name, l:p, l:v] = s:IcsProp(l:line)
    if l:name ==# 'BEGIN'
      call add(l:stack, l:v)
      if l:v ==# 'VEVENT'
        let l:ev = {'summary': '', 'start': '', 'start_tz': '', 'end': '', 'end_tz': '', 'duration': '',
              \ 'allday': 0, 'rrule': '', 'recurid': '',
              \ 'uid': '', 'status': '', 'busy': '', 'location': '', 'desc': '', 'organizer': [],
              \ 'attendees': []}
      elseif l:v ==# 'STANDARD' || l:v ==# 'DAYLIGHT'
        let l:rule = {'offset': 0, 'month': 0, 'nth': 0, 'wd': 0, 'at': 0}
      endif
      continue
    elseif l:name ==# 'END'
      if l:v ==# 'VEVENT' && !empty(l:ev)
        call add(l:cal.events, l:ev)
        let l:ev = {}
      elseif (l:v ==# 'STANDARD' || l:v ==# 'DAYLIGHT') && l:tz !=# ''
        let l:cal.tz[l:tz][l:v ==# 'STANDARD' ? 'std' : 'dst'] = l:rule
      endif
      if !empty(l:stack)
        call remove(l:stack, -1)
      endif
      continue
    endif
    let l:where = empty(l:stack) ? '' : l:stack[-1]
    if l:where ==# 'VCALENDAR'
      if l:name ==# 'X-OWNER'
        let l:cal.owner = tolower(matchstr(l:v, '\c^mailto:\zs.*'))
      elseif l:name ==# 'X-MS-OLK-WKHRSTART'
        let l:cal.tzid = get(l:p, 'TZID', '')
      elseif l:name ==# 'X-CLIPSTART' || l:name ==# 'X-CLIPEND'
        let l:cal.clip[l:name ==# 'X-CLIPSTART' ? 0 : 1] = l:v
      elseif l:name ==# 'X-CALSTART' || l:name ==# 'X-CALEND'
        " the span of time the export covers (Save Calendar's Date Range)
        let l:cal.range[l:name ==# 'X-CALSTART' ? 0 : 1] = l:v
      endif
    elseif l:where ==# 'VTIMEZONE' && l:name ==# 'TZID'
      let l:tz = l:v
      let l:cal.tz[l:tz] = {'std': {}, 'dst': {}}
    elseif l:where ==# 'STANDARD' || l:where ==# 'DAYLIGHT'
      if l:name ==# 'TZOFFSETTO'
        let l:rule.offset = s:IcsOffset(l:v)
      elseif l:name ==# 'DTSTART'
        let l:rule.at = str2nr(l:v[9:10], 10) * 60 + str2nr(l:v[11:12], 10)
      elseif l:name ==# 'RRULE'
        let l:rule.month = str2nr(matchstr(l:v, 'BYMONTH=\zs\d\+'), 10)
        let l:bd = matchlist(l:v, 'BYDAY=\(-\=\d\+\)\(\a\a\)')
        if !empty(l:bd)
          let l:rule.nth = str2nr(l:bd[1], 10)
          let l:rule.wd = get(s:icsdays, l:bd[2], 0)
        endif
      endif
    elseif l:where ==# 'VEVENT'
      if l:name ==# 'SUMMARY'
        let l:ev.summary = s:IcsText(l:v)
      elseif l:name ==# 'DTSTART'
        let l:ev.start = l:v
        let l:ev.start_tz = get(l:p, 'TZID', '')
        let l:ev.allday = get(l:p, 'VALUE', '') ==? 'DATE' || l:v =~# '^\d\{8}$'
      elseif l:name ==# 'DTEND'
        let l:ev.end = l:v
        let l:ev.end_tz = get(l:p, 'TZID', '')
      elseif l:name ==# 'DURATION'
        let l:ev.duration = l:v
      elseif l:name ==# 'RRULE'
        let l:ev.rrule = l:v
      elseif l:name ==# 'RECURRENCE-ID'
        let l:ev.recurid = l:v
        let l:ev.recurid_tz = get(l:p, 'TZID', '')
      elseif l:name ==# 'UID'
        let l:ev.uid = l:v
      elseif l:name ==# 'STATUS'
        let l:ev.status = toupper(l:v)
      elseif l:name ==# 'X-MICROSOFT-CDO-BUSYSTATUS'
        let l:ev.busy = toupper(l:v)
      elseif l:name ==# 'LOCATION'
        let l:ev.location = s:IcsText(l:v)
      elseif l:name ==# 'DESCRIPTION'
        let l:ev.desc = s:IcsText(l:v)
      elseif l:name ==# 'ORGANIZER'
        let l:ev.organizer = [get(l:p, 'CN', ''), tolower(matchstr(l:v, '\c^mailto:\zs.*'))]
      elseif l:name ==# 'ATTENDEE'
        call add(l:ev.attendees, {'cn': get(l:p, 'CN', ''), 'email': tolower(matchstr(l:v, '\c^mailto:\zs.*')),
              \ 'partstat': toupper(get(l:p, 'PARTSTAT', '')), 'cutype': toupper(get(l:p, 'CUTYPE', ''))})
      endif
    endif
  endfor
  return l:cal
endfunction

" Offset (minutes) of zone a:tz at a local wall time.
function! s:TzOffset(tz, y, m, d, mins) abort
  if empty(a:tz.dst) || a:tz.dst.month == 0
    return get(a:tz.std, 'offset', 0)
  endif
  let l:key = (a:m * 100 + a:d) * 1440 + a:mins
  let l:on = (a:tz.dst.month * 100 + s:NthWeekday(a:y, a:tz.dst.month, a:tz.dst.nth, a:tz.dst.wd)) * 1440 + a:tz.dst.at
  let l:off = (a:tz.std.month * 100 + s:NthWeekday(a:y, a:tz.std.month, a:tz.std.nth, a:tz.std.wd)) * 1440 + a:tz.std.at
  let l:dst = l:on < l:off ? (l:key >= l:on && l:key < l:off) : (l:key >= l:on || l:key < l:off)
  return l:dst ? a:tz.dst.offset : a:tz.std.offset
endfunction

" An event time ('YYYYMMDDTHHMMSS[Z]' in zone a:tzid) -> [date, 'HH:MM'] in
" the calendar owner's zone.
function! s:IcsLocal(cal, v, tzid) abort
  let [l:y, l:m, l:d] = [str2nr(a:v[0:3], 10), str2nr(a:v[4:5], 10), str2nr(a:v[6:7], 10)]
  let l:mins = str2nr(a:v[9:10], 10) * 60 + str2nr(a:v[11:12], 10)
  let l:own = get(a:cal.tz, a:cal.tzid, {})
  if a:v !~# 'Z$' && (a:tzid ==# a:cal.tzid || !has_key(a:cal.tz, a:tzid) || empty(l:own))
    return [printf('%04d-%02d-%02d', l:y, l:m, l:d), printf('%02d:%02d', l:mins / 60, l:mins % 60)]
  endif
  let l:t = s:DaysFromCivil(l:y, l:m, l:d) * 1440 + l:mins
  let l:utc = a:v =~# 'Z$' ? l:t : l:t - s:TzOffset(a:cal.tz[a:tzid], l:y, l:m, l:d, l:mins)
  if empty(l:own)
    let l:z = strftime('%z')
    let l:local = l:utc + (l:z =~# '^[+-]\d\{4}$' ? s:IcsOffset(l:z) : 0)
  else
    let l:guess = l:utc + get(l:own.std, 'offset', 0)
    let [l:gy, l:gm, l:gd] = s:CivilFromDays(l:guess / 1440)
    let l:local = l:utc + s:TzOffset(l:own, l:gy, l:gm, l:gd, l:guess % 1440)
  endif
  let [l:ly, l:lm, l:ld] = s:CivilFromDays(l:local / 1440)
  let l:lmin = l:local % 1440
  return [printf('%04d-%02d-%02d', l:ly, l:lm, l:ld), printf('%02d:%02d', l:lmin / 60, l:lmin % 60)]
endfunction

" An event's 'HH:MM-HH:MM' from DTEND or DURATION (just the start when it
" has neither, or ends on another day).
function! s:EventSpan(cal, ev, date, time) abort
  if a:ev.end =~# '^\d\{8}T\d\{4}'
    let [l:d, l:t] = s:IcsLocal(a:cal, a:ev.end, a:ev.end_tz !=# '' ? a:ev.end_tz : a:ev.start_tz)
    return l:d ==# a:date && l:t ># a:time ? a:time . '-' . l:t : a:time
  endif
  let l:m = matchlist(a:ev.duration, '^+\=PT\%(\(\d\+\)H\)\=\%(\(\d\+\)M\)\=\%(\d\+S\)\=$')
  if empty(l:m)
    return a:time
  endif
  let l:e = s:Minutes(a:time) + str2nr(l:m[1], 10) * 60 + str2nr(l:m[2], 10)
  return l:e > s:Minutes(a:time) && l:e <= 1439 ? a:time . printf('-%02d:%02d', l:e / 60, l:e % 60) : a:time
endfunction

" RRULE -> a Step 15 schedule line ('' if it has no equivalent).
function! s:RruleToSchedule(rrule, date, time) abort
  let l:r = {}
  for l:part in split(a:rrule, ';')
    let l:kv = split(l:part, '=')
    if len(l:kv) == 2
      let l:r[toupper(l:kv[0])] = toupper(l:kv[1])
    endif
  endfor
  let l:n = str2nr(get(l:r, 'INTERVAL', '1'), 10)
  let l:freq = get(l:r, 'FREQ', '')
  let l:days = filter(map(split(get(l:r, 'BYDAY', ''), ','), 'matchstr(v:val, "\\a\\a$")'), 'has_key(s:icsdays, v:val)')
  let l:s = ''
  if l:freq ==# 'DAILY'
    let l:s = l:n <= 1 ? 'Daily' : ''
  elseif l:freq ==# 'WEEKLY'
    if empty(l:days)
      let l:days = [toupper(s:icsnames[s:Weekday(a:date)][0:1])]
    endif
    if l:n <= 1 && sort(copy(l:days)) == ['FR', 'MO', 'TH', 'TU', 'WE']
      let l:s = 'Weekdays'
    else
      let l:names = map(sort(map(copy(l:days), 's:icsdays[v:val]'), 'n'), 's:icsnames[v:val]')
      let l:s = (l:n <= 1 ? 'Weekly on ' : 'Every ' . l:n . ' weeks on ') . join(l:names, ', ')
    endif
  elseif l:freq ==# 'MONTHLY' && l:n <= 1
    if has_key(l:r, 'BYMONTHDAY')
      let l:s = 'Monthly on ' . str2nr(l:r.BYMONTHDAY, 10)
    else
      let l:m = matchlist(get(l:r, 'BYDAY', ''), '^\(-\=\d\)\=\(\a\a\)$')
      let l:nth = empty(l:m) ? 0 : str2nr(l:m[1] !=# '' ? l:m[1] : get(l:r, 'BYSETPOS', '0'), 10)
      let l:word = get({1: 'first', 2: 'second', 3: 'third', 4: 'fourth', -1: 'last'}, l:nth, '')
      if l:word !=# ''
        let l:s = 'Monthly on ' . l:word . ' ' . s:icsnames[s:icsdays[l:m[2]]]
      endif
    endif
  endif
  return l:s ==# '' ? '' : l:s . (a:time ==# '' ? '' : ' at ' . a:time)
endfunction

" --- the meeting body: keep what people wrote, drop invite boilerplate ----------

function! s:CleanBody(text) abort
  let l:lines = map(split(a:text, "\n", 1), 'substitute(substitute(v:val, nr2char(160), " ", "g"), "\\s\\+$", "", "")')
  " Google Calendar invite: only the organizer's text (between the phone
  " numbers and 'When') is theirs.
  if match(l:lines, '\C^\%(Join with Google Meet\|Sent by Google Calendar\)') >= 0
    let l:a = match(l:lines, '\C^More phone numbers')
    let l:b = match(l:lines, '\C^When$', l:a < 0 ? 0 : l:a)
    let l:lines = l:a < 0 || l:b < 0 ? [] : l:lines[l:a + 1 : l:b - 1]
  endif
  let l:out = []
  let l:i = 0
  let l:n = len(l:lines)
  while l:i < l:n
    let l:line = l:lines[l:i]
    if l:line =~# '^_\{30,}' && match(l:lines[l:i : l:i + 5], 'Microsoft Teams') >= 0
      " Teams join block: up to the closing rule after the dial-in details.
      let l:j = l:i + 1
      let l:end = -1
      while l:j < l:n && l:j < l:i + 40
        if l:lines[l:j] =~# '^_\{30,}' && match(l:lines[l:i : l:j], '\c\%(meeting options\|dial-in\|learn more\|external guests\)') >= 0
          let l:end = l:j
          break
        endif
        let l:j += 1
      endwhile
      let l:i = (l:end < 0 ? l:i + 1 : l:end + 1)
      continue
    elseif l:line =~# '^\*\*\*CAUTION\*\*\*'
      " External-mail banner and its paragraph.
      let l:i += 1
      while l:i < l:n && l:lines[l:i] =~# '^\s*$'
        let l:i += 1
      endwhile
      while l:i < l:n && l:lines[l:i] !~# '^\s*$'
        let l:i += 1
      endwhile
      continue
    elseif l:line =~# '^\s*<https\=://\S\+>$'
      " A link on its own line: keep it, without the angle brackets.
      call add(l:out, matchstr(l:line, '<\zs[^>]\+'))
      let l:i += 1
      continue
    endif
    call add(l:out, substitute(l:line, '^\s*\*\s\+', '- ', ''))
    let l:i += 1
  endwhile
  " Collapse blank runs, trim blank ends.
  let l:res = []
  for l:line in l:out
    if l:line =~# '^\s*$' && (empty(l:res) || l:res[-1] ==# '')
      continue
    endif
    call add(l:res, l:line =~# '^\s*$' ? '' : l:line)
  endfor
  while !empty(l:res) && l:res[-1] ==# ''
    call remove(l:res, -1)
  endwhile
  return s:WrapLines(l:res, get(g:, 'worknotes_width', 80))
endfunction

" a:lines with each line longer than a:width (as shown: link targets
" hidden) split as typing would wrap it: items hang under their text,
" links and URLs stay whole. Lines are never joined (an invite's short
" lines belong apart). Headings, tables, code blocks and rules stay.
function! s:WrapLines(lines, width) abort
  if a:width <= 0
    return a:lines
  endif
  let l:out = []
  let l:fence = 0
  for l:line in a:lines
    if l:line =~# '^\s*```'
      let l:fence = !l:fence
    endif
    if l:fence || l:line =~# '^\s*```' || s:WrapBoundary(l:line)
          \ || strdisplaywidth(s:Visible(l:line)) <= a:width
      call add(l:out, l:line)
      continue
    endif
    let l:pre = s:ItemPrefix(l:line)
    let l:pre = l:pre !=# '' && l:line !~# s:checkbox_pat ? l:pre : matchstr(l:line, '^\s*')
    if l:line =~# s:checkbox_pat
      " Tasks stay on one line, as when typing.
      call add(l:out, l:line)
      continue
    endif
    let l:hang = repeat(' ', strdisplaywidth(l:pre))
    let l:text = substitute(strpart(l:line, len(l:pre)), '\[\[[^]]*\]\]\|\[[^]]*\]([^)]*)',
          \ '\=substitute(submatch(0), " ", "\x01", "g")', 'g')
    let l:avail = max([20, a:width - strdisplaywidth(l:pre)])
    let l:cur = ''
    let l:first = 1
    for l:tok in split(l:text, ' \+')
      if l:cur !=# '' && strdisplaywidth(s:Visible(tr(l:cur . ' ' . l:tok, "\x01", ' '))) > l:avail
        call add(l:out, (l:first ? l:pre : l:hang) . tr(l:cur, "\x01", ' '))
        let [l:cur, l:first] = [l:tok, 0]
      else
        let l:cur = l:cur ==# '' ? l:tok : l:cur . ' ' . l:tok
      endif
    endfor
    call add(l:out, (l:first ? l:pre : l:hang) . tr(l:cur, "\x01", ' '))
  endfor
  return l:out
endfunction

" The join link: the real host must be Teams, Google Meet or Zoom (links
" wrapped by mail security, e.g. urldefense, are not used). Location first.
function! s:JoinLink(ev) abort
  let l:u = matchstr(a:ev.location, s:join_pat)
  return l:u !=# '' ? l:u : matchstr(a:ev.desc, s:join_pat)
endfunction

function! s:CleanTitle(s) abort
  let l:t = substitute(a:s, s:canceled_pat, '', '')
  return substitute(substitute(l:t, '[][|]', '', 'g'), '^\s\+\|\s\+$\|\s\{2,}', '', 'g')
endfunction

" Outlook's title prefix on a cancelled meeting.
let s:canceled_pat = '\C^\s*\%(Canceled\|Cancelled\|CANCELED\|CANCELLED\)\s*:\s*'

" A meeting that is off: cancelled by its organizer, or declined by you.
function! s:EventCancelled(cal, ev) abort
  if a:ev.status ==# 'CANCELLED' || a:ev.summary =~# s:canceled_pat
    return 1
  endif
  for l:a in a:ev.attendees
    if l:a.email ==# a:cal.owner && l:a.partstat ==# 'DECLINED'
      return 1
    endif
  endfor
  return 0
endfunction

" --- people from Outlook attendees --------------------------------------------

let s:latin = {}
for [s:codes, s:base] in [[[192, 193, 194, 195, 196, 197], 'A'], [[199], 'C'], [[200, 201, 202, 203], 'E'],
      \ [[204, 205, 206, 207], 'I'], [[209], 'N'], [[210, 211, 212, 213, 214, 216], 'O'], [[217, 218, 219, 220], 'U'],
      \ [[221], 'Y'], [[224, 225, 226, 227, 228, 229], 'a'], [[231], 'c'], [[232, 233, 234, 235], 'e'],
      \ [[236, 237, 238, 239], 'i'], [[241], 'n'], [[242, 243, 244, 245, 246, 248], 'o'], [[249, 250, 251, 252], 'u'],
      \ [[253, 255], 'y']]
  for s:code in s:codes
    let s:latin[nr2char(s:code)] = s:base
  endfor
endfor
unlet s:codes s:base s:code

" Letters/digits only, accents folded (Rodriguez for an accented name).
function! s:HandlePart(s) abort
  return substitute(join(map(split(a:s, '\zs'), 'char2nr(v:val) > 127 ? get(s:latin, v:val, "") : v:val'), ''),
        \ '[^A-Za-z0-9]', '', 'g')
endfunction

" [First, Last] from 'Last, First M.', 'First Last' or an email address.
function! s:SplitName(cn, email) abort
  let l:cn = substitute(a:cn, '^[''"]\+\|[''"]\+$', '', 'g')
  if l:cn ==# '' || l:cn =~# '@'
    let l:parts = filter(split(matchstr(a:email, '^[^@]*'), '[._]'), 'v:val !~# "^\\d*$"')
    let l:parts = map(l:parts, 'toupper(v:val[0]) . v:val[1:]')
    return [get(l:parts, 0, ''), len(l:parts) > 1 ? l:parts[-1] : '']
  elseif l:cn =~# ','
    return [get(split(matchstr(l:cn, ',\s*\zs.*')), 0, ''), matchstr(l:cn, '^[^,]*')]
  endif
  let l:w = split(l:cn)
  return [get(l:w, 0, ''), len(l:w) > 1 ? l:w[-1] : '']
endfunction

" Who is who, for one import run.
function! s:ImportPeople() abort
  let l:ctx = {'emails': {}, 'keys': copy(s:PersonKeyMap()), 'titles': {}, 'hasmail': {}, 'new': 0, 'known': 0, 'groups': {}}
  for l:c in values(s:cache)
    if s:PageKind(l:c[3]) ==# 'person'
      let l:slug = fnamemodify(l:c[3], ':t:r')
      let l:ctx.titles[l:slug] = matchstr(l:c[4], '\C^#\s\+\zs\S\+')
      let l:email = get(get(l:c, 18, ['', '']), 1, '')
      if l:email !=# '' && !empty(get(l:c, 19, []))
        let l:ctx.groups[l:email] = l:ctx.titles[l:slug]
      elseif l:email !=# ''
        let l:ctx.emails[l:email] = l:slug
        let l:ctx.hasmail[l:slug] = 1
      endif
    endif
  endfor
  return l:ctx
endfunction

function! s:SetIdentityPending(lines) abort
  let [l:outlook, l:also] = s:pending
  let l:first = match(a:lines, '\C^## ')
  let l:at = match(a:lines, '\C^Role:')
  let l:at = l:at < 0 ? min([1, len(a:lines)]) : l:at + 1
  if match(a:lines, '\C^Outlook:') < 0 || (l:first >= 0 && match(a:lines, '\C^Outlook:') > l:first)
    call insert(a:lines, l:outlook, l:at)
    let l:at += 1
  endif
  if l:also !=# ''
    let l:i = match(a:lines, '\C^Also:')
    if l:i < 0
      call insert(a:lines, 'Also: ' . l:also, l:at)
    elseif a:lines[l:i] !~? '\V' . escape(l:also, '\')
      let a:lines[l:i] .= ', ' . l:also
    endif
  endif
  return a:lines
endfunction

" An attendee -> the handle of their person page (created if needed).
function! s:MatchAttendee(ctx, cn, email) abort
  let l:ctx = a:ctx
  if has_key(l:ctx.emails, a:email)
    let l:ctx.known += 1
    return l:ctx.titles[l:ctx.emails[a:email]]
  endif
  let [l:first, l:last] = s:SplitName(a:cn, a:email)
  let l:short = s:HandlePart(l:first)
  let l:long = l:short . s:HandlePart(l:last)
  if l:long ==# ''
    return ''
  endif
  let l:outlook = 'Outlook: ' . (a:cn ==# '' ? a:email : a:cn) . (a:email ==# '' ? '' : ' <' . a:email . '>')
  let l:slug = get(l:ctx.keys, tolower(l:long), '')
  let l:claim = l:slug ==# '' && l:short !=# '' && has_key(l:ctx.keys, tolower(l:short))
        \ && !has_key(l:ctx.hasmail, l:ctx.keys[tolower(l:short)])
  if l:claim
    let l:slug = l:ctx.keys[tolower(l:short)]
  endif
  if l:slug !=# ''
    " A known person: record their Outlook identity (and long handle) once.
    if !has_key(l:ctx.hasmail, l:slug) && a:email !=# ''
      let s:pending = [l:outlook, has_key(l:ctx.keys, tolower(l:long)) || l:long ==# l:short ? '' : '@' . l:long]
      call s:EditFile(s:Path('people/' . l:slug . '.md'), function('s:SetIdentityPending'))
      let l:ctx.hasmail[l:slug] = 1
      let l:ctx.emails[a:email] = l:slug
      let l:ctx.keys[tolower(l:long)] = l:slug
    endif
    let l:ctx.known += 1
    return get(l:ctx.titles, l:slug, l:slug)
  endif
  " A new person: @First unless taken, else @FirstLast; the other is logged.
  let l:main = l:short !=# '' && !has_key(l:ctx.keys, tolower(l:short)) ? l:short : l:long
  if has_key(l:ctx.keys, tolower(l:main))
    let l:n = 2
    while has_key(l:ctx.keys, tolower(l:long . l:n))
      let l:n += 1
    endwhile
    let l:main = l:long . l:n
  endif
  let l:slug = tolower(l:main)
  call mkdir(s:Path('people'), 'p')
  call s:WriteFile(s:Backfill('people/' . l:slug . '.md',
        \ ['# ' . l:main, '', 'Role: ', l:outlook] + (l:main ==# l:long ? [] : ['Also: @' . l:long])),
        \ s:Path('people/' . l:slug . '.md'))
  let l:ctx.keys[l:slug] = l:slug
  let l:ctx.keys[tolower(l:long)] = l:slug
  let l:ctx.titles[l:slug] = l:main
  let l:ctx.emails[a:email] = l:slug
  let l:ctx.hasmail[l:slug] = 1
  let l:ctx.new += 1
  return l:main
endfunction

" The ## Attendees body for an event: @handles (minus the calendar owner,
" rooms and groups), or a note when it is a big meeting.
function! s:EventAttendees(cal, ev, ctx) abort
  let l:seen = {}
  let l:people = []
  let l:groups = []
  for l:a in a:ev.attendees + (empty(a:ev.organizer) ? [] : [{'cn': a:ev.organizer[0], 'email': a:ev.organizer[1], 'cutype': ''}])
    " A distribution list that is one of your groups is tagged as the group.
    if has_key(a:ctx.groups, l:a.email)
      if index(l:groups, '@' . a:ctx.groups[l:a.email]) < 0
        call add(l:groups, '@' . a:ctx.groups[l:a.email])
      endif
      continue
    endif
    if l:a.email ==# a:cal.owner || has_key(l:seen, l:a.email) || l:a.cutype =~# '^\%(RESOURCE\|ROOM\|GROUP\)$'
          \ || l:a.cn =~? '^\s*RSRC\>'
      continue
    endif
    let l:seen[l:a.email] = 1
    call add(l:people, l:a)
  endfor
  let l:cap = get(g:, 'worknotes_max_attendees', 20)
  if len(l:people) > l:cap
    return [join(l:groups + ['(' . len(l:people) . ' invited - too many to list)'], ' ')]
  endif
  let l:handles = l:groups + map(filter(map(l:people, 's:MatchAttendee(a:ctx, v:val.cn, v:val.email)'), 'v:val !=# ""'), '"@" . v:val')
  return empty(l:handles) ? [] : [join(l:handles, ' ')]
endfunction

" --- the import ------------------------------------------------------------------

function! s:SkipEvent(cal, ev) abort
  if a:ev.allday || a:ev.status ==# 'CANCELLED' || a:ev.busy =~# '^\%(TENTATIVE\|FREE\|OOF\|WORKINGELSEWHERE\)$'
    return 1
  endif
  for l:a in a:ev.attendees
    if l:a.email ==# a:cal.owner && l:a.partstat =~# '^\%(DECLINED\|TENTATIVE\)$'
      return 1
    endif
  endfor
  return 0
endfunction

" Outlook IDs already in the wiki: {'uid|date': 1, 'uid|series': srel}.
function! s:ImportedKeys() abort
  let l:out = {}
  for l:f in globpath(s:Root(), '*/*/meetings/*.md', 0, 1) + globpath(s:Root(), '*/*/series/*.md', 0, 1)
    let l:uid = matchstr(join(readfile(l:f, '', 12), "\n"), '<!-- outlook:\zs\S\+\ze -->')
    if l:uid ==# ''
      continue
    endif
    let l:rel = strpart(s:Slash(l:f), len(s:Root()) + 1)
    if l:rel =~# '/series/'
      let l:out[l:uid . '|series'] = l:rel
    else
      let l:out[l:uid . '|' . matchstr(l:rel, '\d\{4}-\d\d-\d\d')] = l:rel
    endif
  endfor
  return l:out
endfunction

" {lowercase meeting title: hub rel} - where meetings of that title went
" last (the old Inbox left out): the import offers it again.
function! s:TitleHubs() abort
  let l:out = {}
  let l:when = {}
  for l:c in values(s:cache)
    if s:PageKind(l:c[3]) !=# 'meeting' || l:c[3] =~# '\C^areas/inbox/'
      continue
    endif
    let l:t = tolower(substitute(matchstr(l:c[4], '\C^#\s\+\zs.*'), '^\d\{4}-\d\d-\d\d\s\+', '', ''))
    let l:d = s:PageDate(l:c)
    if l:t !=# '' && l:d >=# get(l:when, l:t, '')
      let [l:out[l:t], l:when[l:t]] = [matchstr(l:c[3], '\C^[^/]\+/[^/]\+') . '.md', l:d]
    endif
  endfor
  return l:out
endfunction

" Where an imported meeting goes: Enter takes the project / area typed in
" (pre-filled with where this title went last); Esc or empty = ''.
function! s:AskMeetingHub(prompt, titles, title) abort
  let l:last = get(a:titles, tolower(a:title), '')
  let l:pre = l:last ==# '' || !filereadable(s:Path(l:last)) ? '' : s:PageHeading(s:Path(l:last), '')
  return s:AskHub(a:prompt, '', l:pre)
endfunction

" The hubs s:AskHub offers: projects and areas (s:hub_resources: resources too).
let s:hub_resources = 0
function! s:HubPages() abort
  return s:ActivePages('projects') + s:ActivePages('areas') + (s:hub_resources ? s:ActivePages('resources') : [])
endfunction

function! s:CompleteHub(lead, line, pos) abort
  return filter(map(s:HubPages(), 'v:val[0]'),
        \ 'stridx(tolower(v:val), tolower(a:lead)) == 0')
endfunction

" Ask for a project or area by title; Enter = a:default rel. a:1: text the
" answer starts with; a:2: resources can be chosen too.
function! s:AskHub(prompt, default, ...) abort
  let s:hub_resources = a:0 > 1 && a:2
  try
    return s:AskHubLoop(a:prompt, a:default, a:0 ? a:1 : '')
  finally
    let s:hub_resources = 0
  endtry
endfunction

" The project or area (or resource) a new meeting, note or action goes in:
" [the page you are on, 1] when that is one, else [the one asked for, 0]
" (filled in with the hub of the page you are on; '' = cancelled).
function! s:HubForNew(label, resources) abort
  let l:rel = s:InWiki(expand('%:p')) ? s:RelOf(expand('%:p')) : ''
  let l:kinds = a:resources ? 'projects\|areas\|resources' : 'projects\|areas'
  if l:rel =~# '\C^\%(' . l:kinds . '\)/[^/]\+\.md$'
    return [l:rel, 1]
  endif
  let l:own = matchstr(l:rel, '\C^\%(' . l:kinds . '\)/[^/]\+\ze/')
  let l:pre = l:own ==# '' ? '' : s:PageHeading(s:Path(l:own . '.md'), '')
  return [s:AskHub(a:label . ' in (Tab completes): ', '', l:pre, a:resources), 0]
endfunction

function! s:AskHubLoop(prompt, default, pre) abort
  let l:prompt = a:prompt
  let l:pre = a:pre
  while 1
    call inputsave()
    let l:ans = input(l:prompt, l:pre, 'customlist,' . s:sid . 'CompleteHub')
    let l:pre = ''
    call inputrestore()
    redraw
    let l:ans = substitute(l:ans, '^\s\+\|\s\+$', '', 'g')
    if l:ans ==# ''
      return a:default
    endif
    for l:p in s:HubPages()
      if tolower(l:p[0]) ==# tolower(l:ans)
        return l:p[1]
      endif
    endfor
    let l:prompt = 'No project or area "' . l:ans . '". ' . a:prompt
  endwhile
endfunction

" Header line 'Key: value' set (replaced or added after the header lines).
function! s:SetHeader(lines, key, value) abort
  let l:first = match(a:lines, '\C^## ')
  let l:i = match(a:lines, '\C^' . a:key . ':')
  if l:i >= 0 && (l:first < 0 || l:i < l:first)
    let a:lines[l:i] = a:key . ': ' . a:value
    return
  endif
  let l:at = l:first < 0 ? len(a:lines) : l:first
  " After the last 'Key: value' line of the header, when there is one.
  let l:last = -1
  for l:i in range(1, l:at - 1)
    if a:lines[l:i] =~# s:header_pat
      let l:last = l:i
    endif
  endfor
  if l:last >= 0
    call insert(a:lines, a:key . ': ' . a:value, l:last + 1)
    return
  endif
  while l:at > 1 && (a:lines[l:at - 1] ==# '' || a:lines[l:at - 1] =~# s:rule_pat)
    let l:at -= 1
  endwhile
  call insert(a:lines, a:key . ': ' . a:value, l:at)
endfunction

let s:header_pat = '\C^\a[[:alnum:] ]*:\s'
" ' . ' with a middle dot: separates the parts of a generated line.
let s:dot = ' ' . nr2char(183) . ' '

" Fill an imported meeting's lines: time, location, Outlook id, attendees,
" join link (and agenda for one-offs).
function! s:ImportDetails(lines, cal, ev, time, ctx, agenda) abort
  call s:SetHeader(a:lines, 'Time', a:time)
  let l:loc = s:EventLocation(a:ev)
  if l:loc !=# ''
    call s:SetHeader(a:lines, 'Location', l:loc)
  endif
  let l:first = match(a:lines, '\C^## ')
  call insert(a:lines, '<!-- outlook:' . a:ev.uid . ' -->', l:first < 0 ? len(a:lines) : max([1, l:first - 1]))
  let l:att = s:EventAttendees(a:cal, a:ev, a:ctx)
  let l:h = match(a:lines, '\C^## Attendees\s*$')
  if l:h >= 0 && !empty(l:att)
    call s:ReplaceBody(a:lines, l:h, l:att)
  endif
  let l:h = match(a:lines, '\C^## Agenda\s*$')
  if l:h >= 0 && !empty(a:agenda)
    call s:ReplaceBody(a:lines, l:h, a:agenda)
  endif
  let l:join = s:JoinLink(a:ev)
  let l:h = match(a:lines, '\C^## Links\s*$')
  if l:join !=# '' && l:h >= 0
    call insert(a:lines, '- [Join](' . l:join . ')', l:h + 1)
  endif
  return a:lines
endfunction

" <Leader>pO: import every .ics waiting in <files>/uploads/.
function! s:Import() abort
  let l:save = [&ttimeout, &ttimeoutlen]
  set ttimeout ttimeoutlen=10
  try
    call s:ImportFiles()
  finally
    let [&ttimeout, &ttimeoutlen] = l:save
  endtry
endfunction

function! s:ImportFiles() abort
  if s:FilesDir() ==# ''
    return s:Err('set g:worknotes_files_dir first (calendar files go in its uploads/ folder)')
  endif
  let l:files = glob(s:UploadsDir() . '/*.[iI][cC][sS]', 0, 1)
  if empty(l:files)
    echom 'worknotes: no calendar files waiting in ' . s:UploadsDir()
    return
  endif
  " Oldest export first: a newer one then has the last word on times and
  " cancellations (a file left for later can wait while newer ones arrive).
  call sort(l:files, {a, b -> getftime(a) - getftime(b)})
  silent! update
  call s:CountTodos()
  let l:ctx = s:ImportPeople()
  let l:known = s:ImportedKeys()
  let l:st = {'meetings': 0, 'recurring': 0, 'skipped': 0, 'existing': 0, 'moved': 0, 'cancelled': 0, 'back': 0, 'later': 0, 'days': 0}
  let [l:pairs, l:retitle] = [[], []]   " link rewrites for meetings moved to another day
  let l:titles = s:TitleHubs()
  let l:later = {}   " Outlook IDs left for later in this run (asked once)
  let l:kept = 0
  for l:f in l:files
    let l:cal = s:ReadIcs(l:f)
    let l:real = filter(copy(l:cal.events), '!empty(v:val.attendees) || !empty(v:val.organizer)')
    if !empty(l:cal.events) && empty(l:real)
      call s:Err('no meeting details in ' . fnamemodify(l:f, ':t')
            \ . ' (removed) - in Outlook use Save Calendar > More Options > Detail: Full details')
      call delete(l:f)
      continue
    endif
    let l:seen = {}   " 'uid|date' of every event in this file
    for l:ev in l:cal.events
      if l:ev.start !=# '' && !l:ev.allday
        let l:seen[l:ev.uid . '|' . s:IcsLocal(l:cal, l:ev.start, l:ev.start_tz)[0]] = 1
      endif
    endfor
    let l:left = 0
    for l:ev in l:cal.events
      if l:ev.start !=# '' && !l:ev.allday
        let l:date = s:IcsLocal(l:cal, l:ev.start, l:ev.start_tz)[0]
        if s:EventCancelled(l:cal, l:ev)
          " Cancelled or declined: an imported meeting says so; a new one is skipped.
          if has_key(l:known, l:ev.uid . '|' . l:date)
            let l:st.cancelled += s:SetCancelled(l:known[l:ev.uid . '|' . l:date], 'Cancelled (Outlook)')
          else
            let l:st.skipped += 1
          endif
          continue
        endif
      endif
      if s:SkipEvent(l:cal, l:ev) || l:ev.start ==# '' || s:CleanTitle(l:ev.summary) ==# ''
        let l:st.skipped += 1
        continue
      endif
      let [l:date, l:time] = s:IcsLocal(l:cal, l:ev.start, l:ev.start_tz)
      let l:time = s:EventSpan(l:cal, l:ev, l:date, l:time)
      if has_key(l:known, l:ev.uid . '|' . l:date)
        " Already imported (wherever it lives now): only time/location follow Outlook.
        let l:st.existing += 1
        let l:st.moved += s:Reschedule(l:known[l:ev.uid . '|' . l:date], l:time, s:EventLocation(l:ev))
        let l:st.back += s:SetCancelled(l:known[l:ev.uid . '|' . l:date], '')
        continue
      endif
      " Moved to another day in Outlook: its page (and any prep in it) moves too.
      let l:okey = s:MovedFrom(l:cal, l:ev, l:date, l:known, l:seen)
      if l:okey !=# ''
        let l:nrel = s:MoveToDay(l:known[l:okey], l:date, l:pairs, l:retitle)
        if l:nrel !=# ''
          call remove(l:known, l:okey)
          let l:known[l:ev.uid . '|' . l:date] = l:nrel
          let l:st.days += 1
          call s:Reschedule(l:nrel, l:time, s:EventLocation(l:ev))
          call s:SetCancelled(l:nrel, '')
          continue
        endif
      endif
      let l:title = s:CleanTitle(l:ev.summary)
      if has_key(l:later, l:ev.uid)
        let l:left += 1
        continue
      endif
      if l:ev.rrule !=# '' || l:ev.recurid !=# ''
        let l:srel = get(l:known, l:ev.uid . '|series', '')
        if l:srel ==# ''
          for l:f2 in globpath(s:Root(), '*/*/series/*.md', 0, 1)
            if tolower(s:PageHeading(l:f2, '')) ==# tolower(l:title)
              let l:srel = strpart(s:Slash(l:f2), len(s:Root()) + 1)
            endif
          endfor
        endif
        if l:srel ==# ''
          let l:hub = s:AskMeetingHub('Recurring "' . l:title . '" goes to (Tab completes; Esc = later): ', l:titles, l:title)
          if l:hub ==# ''
            let [l:later[l:ev.uid], l:left] = [1, l:left + 1]
            continue
          endif
          let l:srel = s:CreateSeries(l:hub, l:title, s:RruleToSchedule(l:ev.rrule, l:date, l:time))
          let l:sl = s:ReadLines(s:Path(l:srel))[0]
          call insert(l:sl, '<!-- outlook:' . l:ev.uid . ' -->', max([1, match(l:sl, '\C^## ') - 1]))
          let l:body = s:CleanBody(l:ev.desc)
          if !empty(l:body)
            call s:ReplaceBody(l:sl, match(l:sl, '\C^## Standing Agenda\s*$'), l:body)
          endif
          call s:WriteFile(l:sl, s:Path(l:srel))
          let l:known[l:ev.uid . '|series'] = l:srel
        endif
        let l:file = s:Path(s:OccurrencePath(l:srel, l:date))
        let l:lines = s:OccurrenceLines(l:srel, l:date)
        let l:st.recurring += 1
        let l:agenda = []
      else
        let l:hub = s:AskMeetingHub('"' . l:title . '" ' . l:date . ' ' . l:time . ' goes to (Tab completes; Esc = later): ',
              \ l:titles, l:title)
        if l:hub ==# ''
          let [l:later[l:ev.uid], l:left] = [1, l:left + 1]
          continue
        endif
        let l:titles[tolower(l:title)] = l:hub
        let l:hub = fnamemodify(l:hub, ':r')
        let l:file = s:Path(l:hub . '/meetings/' . s:Slug(l:date . ' ' . l:title) . '.md')
        if filereadable(l:file) && stridx(join(readfile(l:file, '', 12), "\n"), '<!-- outlook:' . l:ev.uid . ' -->') < 0
          " Another meeting of the same title that day: the time tells them apart.
          let l:file = s:Path(l:hub . '/meetings/' . s:Slug(l:date . ' ' . l:title . ' ' . l:time[: 4]) . '.md')
        endif
        let l:lines = ['# ' . l:date . ' ' . l:title, '', s:HubLabel(l:hub) . ': [[/' . l:hub . '|'
              \ . s:PageHeading(s:Path(l:hub . '.md'), fnamemodify(l:hub, ':t')) . ']]', '',
              \ '## Attendees', '', '## Agenda', '', '## Notes', '', '## Links']
        let l:agenda = s:CleanBody(l:ev.desc)
      endif
      if filereadable(l:file)
        let l:st.existing += 1
        continue
      endif
      call mkdir(fnamemodify(l:file, ':h'), 'p')
      call s:WriteFile(s:ImportDetails(l:lines, l:cal, l:ev, l:time, l:ctx, l:agenda), l:file)
      let l:known[l:ev.uid . '|' . l:date] = strpart(s:Slash(l:file), len(s:Root()) + 1)
      let l:st.meetings += 1
    endfor
    let l:st.cancelled += s:ImportMissing(l:cal, l:known, l:seen)
    " Not kept: a later export of the same day is matched by Outlook IDs.
    " Kept while meetings in it wait for a project or area.
    let l:st.later += l:left
    if l:left
      let l:kept += 1
    else
      call delete(l:f)
    endif
    call s:Dirty()
  endfor
  if !empty(l:pairs)
    " Paths first, then the titles (with their date) of links to the moved pages.
    call s:RewriteAll(l:pairs)
    call s:RewriteAll(l:retitle)
  endif
  let s:cache = {}
  let s:gen += 1
  if s:RelOf(expand('%:p')) ==# 'index.md'
    call s:RefreshIndex(1)
  endif
  echom printf('worknotes: %d new meeting%s (%d recurring), %d already there, %d rescheduled,%s %d cancelled,'
        \ . '%s %d skipped; %d people (%d new); %d file%s removed%s', l:st.meetings, l:st.meetings == 1 ? '' : 's',
        \ l:st.recurring, l:st.existing, l:st.moved,
        \ l:st.days ? ' ' . l:st.days . ' moved to another day,' : '', l:st.cancelled,
        \ l:st.back ? ' ' . l:st.back . ' back on,' : '', l:st.skipped, l:ctx.known + l:ctx.new, l:ctx.new,
        \ len(l:files) - l:kept, len(l:files) - l:kept == 1 ? '' : 's',
        \ l:st.later ? printf('; %d left for later (%s again to file them)', l:st.later, s:KeyText('<Leader>pO')) : '')
endfunction

" The known key ('uid|date') of an imported meeting that Outlook moved to
" a:date, or ''. Its old day must be today or later and gone from this
" export. A one-off's Outlook id is that meeting alone, so any such page of
" it counts (the nearest); a series occurrence needs a RECURRENCE-ID naming
" its old day (without one, a new day of a series is just a new meeting).
function! s:MovedFrom(cal, ev, date, known, seen) abort
  let l:today = s:Today()
  if a:ev.rrule ==# '' && a:ev.recurid ==# ''
    let [l:best, l:dist] = ['', -1]
    let l:pre = a:ev.uid . '|'
    for l:key in keys(a:known)
      if stridx(l:key, l:pre) != 0
        continue
      endif
      let l:d = strpart(l:key, len(l:pre))
      if l:d !~# '\C^\d\{4}-\d\d-\d\d$' || l:d ==# a:date || l:d <# l:today || has_key(a:seen, l:key)
        continue
      endif
      let l:n = abs(s:DateNum(l:d) - s:DateNum(a:date))
      if l:dist < 0 || l:n < l:dist
        let [l:best, l:dist] = [l:key, l:n]
      endif
    endfor
    return l:best
  endif
  if a:ev.recurid ==# ''
    return ''
  endif
  let l:d = s:IcsLocal(a:cal, a:ev.recurid, get(a:ev, 'recurid_tz', ''))[0]
  let l:key = a:ev.uid . '|' . l:d
  return l:d !=# a:date && l:d >=# l:today && has_key(a:known, l:key) && !has_key(a:seen, l:key) ? l:key : ''
endfunction

" Move an imported meeting page to another day: file (date part of its
" name), files folder and the date in its heading. Link rewrites are added
" to a:pairs (paths) and a:retitle (link titles) for the caller to apply.
" Returns the new rel, or '' when it cannot move (left as it is).
function! s:MoveToDay(oldrel, date, pairs, retitle) abort
  let l:od = matchstr(a:oldrel, '\C/meetings/\zs\d\{4}-\d\d-\d\d')
  if l:od ==# ''
    return ''
  endif
  let l:newrel = substitute(a:oldrel, '\C/meetings/\zs' . l:od, a:date, '')
  let [l:old, l:new] = [s:Path(a:oldrel), s:Path(l:newrel)]
  if !filereadable(l:old) || filereadable(l:new)
    return ''
  endif
  let l:bn = s:BufFor(l:old)
  if l:bn > 0 && getbufvar(l:bn, '&modified')
    return ''   " unsaved edits there: never moved under them
  endif
  call s:Dirty()
  if rename(l:old, l:new) != 0
    return ''
  endif
  if l:bn > 0
    if l:bn == bufnr('%')
      execute 'keepalt edit ' . fnameescape(l:new)
    endif
    silent! execute 'bwipeout! ' . l:bn
  endif
  let [l:or, l:nr] = [fnamemodify(a:oldrel, ':r'), fnamemodify(l:newrel, ':r')]
  if s:FilesDir() !=# '' && isdirectory(s:PageFolder(a:oldrel)) && !isdirectory(s:PageFolder(l:newrel))
    call rename(s:PageFolder(a:oldrel), s:PageFolder(l:newrel))
    call add(a:pairs, [s:FilesDir() . '/' . l:or . '/', s:FilesDir() . '/' . l:nr . '/'])
  endif
  call extend(a:pairs, s:LinkPairs(l:or, l:nr))
  let l:t1 = s:PageHeading(l:new, '')
  if stridx(l:t1, l:od . ' ') == 0
    let l:t2 = a:date . strpart(l:t1, len(l:od))
    let s:pending = [l:t1, l:t2]
    call s:EditFile(l:new, function('s:RenameHeading'))
    for l:pre in ['[[/', '[[']
      call add(a:retitle, [l:pre . l:nr . '|' . l:t1 . ']]', l:pre . l:nr . '|' . l:t2 . ']]'])
    endfor
  endif
  return l:newrel
endfunction

" Imported meetings from today on that fall inside the export's date range
" but are not in it any more were taken off the calendar: cancelled.
function! s:ImportMissing(cal, known, seen) abort
  if a:cal.range[0] ==# '' || a:cal.range[1] ==# ''
    return 0
  endif
  let l:from = join(s:IcsLocal(a:cal, a:cal.range[0], ''), ' ')
  let l:to = join(s:IcsLocal(a:cal, a:cal.range[1], ''), ' ')
  let l:today = s:Today()
  let l:n = 0
  for [l:key, l:rel] in items(a:known)
    let l:date = matchstr(l:key, '\C|\zs\d\{4}-\d\d-\d\d$')
    if l:date ==# '' || l:date <# l:today || has_key(a:seen, l:key) || l:date <# l:from[: 9] || l:date ># l:to[: 9]
      continue
    endif
    let l:time = s:MeetingMeta(s:ReadLines(s:Path(l:rel))[0])[2]
    let l:at = l:date . ' ' . (l:time ==# '' ? '00:00' : l:time[: 4])
    " untimed: only when the export covers that whole day
    if l:at >=# l:from && (l:time ==# '' ? l:date <# l:to[: 9] : l:at <# l:to)
      let l:n += s:SetCancelled(l:rel, 'Cancelled (Outlook)')
    endif
  endfor
  return l:n
endfunction

" <files_dir>/uploads, created when missing ('' if no files dir is set).
function! s:UploadsDir() abort
  if s:FilesDir() ==# ''
    return ''
  endif
  let l:dir = s:FilesDir() . '/uploads'
  if !isdirectory(l:dir)
    call mkdir(l:dir, 'p')
  endif
  return l:dir
endfunction

" Location text of an event (URLs left out).
function! s:EventLocation(ev) abort
  return substitute(substitute(a:ev.location, '\chttps\=://\S\+', '', 'g'), '^[;, ]\+\|[;, ]\+$', '', 'g')
endfunction

" An already imported meeting: follow Outlook's time and location. 1 if changed.
function! s:Reschedule(rel, time, loc) abort
  let l:file = s:Path(a:rel)
  if !filereadable(l:file)
    return 0
  endif
  let l:lines = s:ReadLines(l:file)[0]
  let l:new = copy(l:lines)
  call s:SetHeader(l:new, 'Time', a:time)
  if a:loc !=# ''
    call s:SetHeader(l:new, 'Location', a:loc)
  endif
  if l:new ==# l:lines
    return 0
  endif
  let s:pending = l:new
  call s:EditFile(l:file, function('s:ReturnPending'))
  return 1
endfunction

function! s:ReturnPending(lines) abort
  return s:pending
endfunction

" Dashboard notices until every project and area on it (a:lines) has a
" time code, and until the old Inbox is empty. Cheap: the dashboard's own
" items, looked up in the scan cache.
function! s:CodeNotice(lines) abort
  let l:none = []
  for l:sec in ['Projects', 'Areas']
    let [l:h, l:e] = s:Section(a:lines, l:sec)
    for l:i in range(l:h < 0 ? 0 : l:h + 1, l:h < 0 ? -1 : l:e - 1)
      let l:t = s:LinkTargets(a:lines[l:i])
      if a:lines[l:i] !~# s:item_pat || empty(l:t) || l:t[0] ==# 'areas/inbox.md'
        continue
      endif
      if s:TimeCode(l:t[0]) ==# '' && filereadable(s:Path(l:t[0]))
        let l:name = s:ItemName(substitute(a:lines[l:i], s:itemcount_pat, '', ''))
        call add(l:none, [tolower(l:name), '[[' . fnamemodify(l:t[0], ':r') . '|' . l:name . ']]'])
      endif
    endfor
  endfor
  let l:out = []
  if !empty(l:none)
    let l:none = map(sort(l:none), 'v:val[1]')
    call add(l:out, '- No Time Code: ' . join(l:none[: 4], ', ') . (len(l:none) > 5 ? ' and ' . (len(l:none) - 5) . ' more' : ''))
  endif
  if filereadable(s:Path('areas/inbox.md'))
    let l:pages = globpath(s:Path('areas/inbox'), '**/*.md', 0, 1)
    let l:meet = len(filter(copy(l:pages), {_, v -> v =~# '\C/meetings/'}))
    let l:other = len(l:pages) - l:meet
    if l:meet + l:other
      call add(l:out, '- Inbox: ' . l:meet . ' meeting' . (l:meet == 1 ? '' : 's')
            \ . (l:other ? ' and ' . l:other . ' other page' . (l:other == 1 ? '' : 's') : '')
            \ . ' to file (' . s:KeyText('<Leader>m') . ' on each) - [[areas/inbox|Inbox]]')
    endif
  endif
  return l:out
endfunction

" Dashboard notice line for waiting calendar files ([] if none).
function! s:UploadsNotice() abort
  if s:UploadsDir() ==# ''
    return []
  endif
  let l:n = len(glob(s:UploadsDir() . '/*.[iI][cC][sS]', 0, 1))
  if l:n == 0
    return []
  endif
  let l:key = s:KeyText('<Leader>pO')
  return ['- ' . l:n . ' calendar file' . (l:n == 1 ? '' : 's') . ' waiting - press ' . l:key . ' to import']
endfunction

" --- moving a meeting (or a whole series) to another project or area -----------

function! s:ReplacePending(lines) abort
  for l:i in range(len(a:lines))
    for [l:from, l:to] in s:pending
      if stridx(a:lines[l:i], l:from) >= 0
        let a:lines[l:i] = join(split(a:lines[l:i], '\V' . escape(l:from, '\'), 1), l:to)
      endif
    endfor
  endfor
  return a:lines
endfunction

function! s:MoveMeeting() abort
  let l:rel = s:RelOf(expand('%:p'))
  let l:kind = s:PageKind(l:rel)
  let l:hub = matchstr(l:rel, '\C^[^/]\+/[^/]\+')
  let l:target = s:AskHub('Move to (Tab completes projects and areas): ', '')
  if l:target ==# ''
    return
  endif
  let l:newhub = fnamemodify(l:target, ':r')
  if l:newhub ==# l:hub
    return s:Err('it is already there')
  endif
  let l:series = l:kind ==# 'series' ? l:rel : s:MeetingMeta(getline(1, '$'))[1]
  let l:series = l:series ==# '' || l:series =~# '\.md$' ? l:series : l:series . '.md'
  let l:whole = l:kind ==# 'series'
  if !l:whole && l:series !=# ''
    echo 'Move the whole series "' . s:PageHeading(s:Path(l:series), '') . '"? (Y/n) '
    let l:c = getchar()
    redraw | echo ''
    if l:c == 27
      return
    endif
    let l:whole = nr2char(l:c) !~? 'n'
  endif
  let l:moves = l:whole ? [l:series] + map(s:Occurrences(l:series), 'v:val[1]') : [l:rel]
  " Task pages made from these meetings move along.
  let l:srcs = map(copy(l:moves), '"[[/" . fnamemodify(v:val, ":r") . "|"')
  for l:f in globpath(s:Path(l:hub), 'tasks/*.md', 0, 1)
    let l:src = matchstr(join(readfile(l:f, '', 8), "\n"), '\nSource: \zs\[\[/[^|]*|')
    if index(l:srcs, l:src) >= 0
      call add(l:moves, l:hub . '/tasks/' . fnamemodify(l:f, ':t'))
    endif
  endfor
  let l:pairs = map(copy(l:moves), '[v:val, l:newhub . strpart(v:val, len(l:hub))]')
  for [l:old, l:new] in l:pairs
    if filereadable(s:Path(l:new))
      return s:Err(l:new . ' already exists - nothing moved')
    endif
  endfor
  silent! update
  for [l:old, l:new] in l:pairs
    call mkdir(fnamemodify(s:Path(l:new), ':h'), 'p')
    call s:Dirty()
    call rename(s:Path(l:old), s:Path(l:new))
    if s:FilesDir() !=# '' && isdirectory(s:PageFolder(l:old))
      call mkdir(fnamemodify(s:PageFolder(l:new), ':h'), 'p')
      call rename(s:PageFolder(l:old), s:PageFolder(l:new))
    endif
  endfor
  " Rewrite links everywhere, and the moved pages' Project:/Area: line.
  let l:newtitle = s:PageHeading(s:Path(l:target), fnamemodify(l:newhub, ':t'))
  let l:repl = map(copy(l:pairs), '["[[/" . fnamemodify(v:val[0], ":r") . "|", "[[/" . fnamemodify(v:val[1], ":r") . "|"]')
  for l:f in globpath(s:Root(), '**/*.md', 0, 1)
    let l:frel = strpart(s:Slash(l:f), len(s:Root()) + 1)
    let l:text = join(readfile(l:f), "\n")
    let l:moved = index(map(copy(l:pairs), 'v:val[1]'), l:frel) >= 0
    let s:pending = filter(copy(l:repl), 'stridx(l:text, v:val[0]) >= 0')
    if l:moved
      for l:label in ['Project', 'Area', 'Resource']
        let l:m = matchstr(l:text, '\C\%(^\|\n\)\zs' . l:label . ': \[\[/' . l:hub . '|[^]]*\]\]')
        if l:m !=# ''
          call add(s:pending, [l:m, s:HubLabel(l:newhub) . ': [[/' . l:newhub . '|' . l:newtitle . ']]'])
        endif
      endfor
    endif
    if !empty(s:pending)
      call s:EditFile(l:f, function('s:ReplacePending'))
    endif
  endfor
  let l:cur = l:newhub . strpart(l:rel, len(l:hub))
  for [l:old, l:new] in l:pairs
    let l:bn = s:BufFor(s:Path(l:old))
    if l:bn > 0 && l:bn != bufnr('%')
      silent! execute 'bwipeout ' . l:bn
    endif
  endfor
  let l:oldbuf = bufnr('%')
  let s:cache = {}
  let s:gen += 1
  execute 'edit ' . fnameescape(s:Path(l:cur))
  if l:oldbuf != bufnr('%')
    silent! execute 'bwipeout ' . l:oldbuf
  endif
  echom 'worknotes: moved ' . len(l:pairs) . ' page' . (len(l:pairs) == 1 ? '' : 's') . ' to ' . l:newtitle
endfunction

" 'Project' or 'Area' for a hub path (projects/x or areas/x, with or without .md).
function! s:HubLabel(rel) abort
  return a:rel =~# '\C^areas/' ? 'Area' : a:rel =~# '\C^resources/' ? 'Resource' : 'Project'
endfunction

" ============================================================================
" === Step 5/6: Meetings and Notes (sub-pages of a project page) ===
" ============================================================================

" kind -> [folder, section, label, dated?]
" Meetings: dated, newest first. Notes: topic pages, alphabetical.
let s:subkinds = {'meeting': ['meetings', 'Meetings', 'Meeting', 1],
      \           'note':    ['notes',    'Notes',    'Note',    0],
      \           'standard': ['standards', 'Standards', 'Standard', 0]}

" :WorknotesMeeting [title] / :WorknotesNote [title] - prompt if omitted.
function! s:SubPage(kind, ...) abort
  let l:save = [&ttimeout, &ttimeoutlen]
  set ttimeout ttimeoutlen=10
  try
    call call('s:SubPageItem', [a:kind] + a:000)
  finally
    let [&ttimeout, &ttimeoutlen] = l:save
  endtry
endfunction

function! s:SubPageItem(kind, ...) abort
  let [l:folder, l:section, l:label, l:dated] = s:subkinds[a:kind]
  let l:file = expand('%:p')
  let l:rel = s:InWiki(l:file) ? strpart(s:Slash(l:file), len(s:Root()) + 1) : ''
  if a:kind ==# 'meeting' && s:PageKind(l:rel) ==# 'series'
    return s:StartOccurrence(l:rel, s:Today())
  endif
  " On a meeting, note or task page: a new note of the same project or area,
  " linked from here (the selection or the end of the line) and back.
  let l:from = ''
  if a:kind ==# 'note' && s:PageKind(l:rel) =~# '\C^\%(meeting\|note\|series\)$'
    let l:hub = matchstr(l:rel, '\C^\%(projects\|areas\|resources\)/[^/]\+\ze/')
    if l:hub ==# ''
      return s:Err('this page has no project or area to put the note in')
    endif
    let l:from = l:rel
    let l:rel = l:hub . '.md'
  endif
  " Not on a project, area or resource page: ask which one it goes in.
  let l:onhub = l:from ==# '' && s:PageKind(l:rel) =~# '\C^\%(project\|area\|resource\)$'
  if !l:onhub && a:kind !=# 'standard' && l:from ==# ''
    let l:rel = s:HubForNew(l:label, a:kind ==# 'note')[0]
    if l:rel ==# ''
      return
    endif
  endif
  if s:PageKind(l:rel) !~# '\C^\%(project\|area\|resource\)$'
    return s:Err('open a project or area page first')
  endif
  if a:kind ==# 'meeting' && s:PageKind(l:rel) ==# 'resource'
    return s:Err('meetings belong to projects and areas - resources have notes')
  endif
  if a:kind ==# 'standard' && s:PageKind(l:rel) !=# 'area'
    return s:Err('standards belong to areas - open an area page first')
  endif
  if a:kind ==# 'meeting'
    return s:MeetingFlow(l:rel, a:000)
  endif
  let l:title = join(a:000, ' ')
  if l:title ==# ''
    call inputsave()
    let l:title = input(l:label . ' title: ')
    call inputrestore()
    redraw
  endif
  let l:title = substitute(l:title, '^\s\+\|\s\+$', '', 'g')
  if l:title ==# ''
    return
  endif
  if l:from !=# ''
    let l:title = s:TitleCase(l:title)
  endif
  if l:title =~# '[][|]'
    return s:Err('title cannot contain [ ] or |')
  endif
  if s:Slug(l:title) ==# ''
    return s:Err('title needs at least one letter or digit')
  endif
  let l:proj = fnamemodify(l:rel, ':r')
  let l:full = l:dated ? s:Today() . ' ' . l:title : l:title
  let l:prel = l:proj . '/' . l:folder . '/' . s:Slug(l:full)
  let l:pfile = s:Path(l:prel . '.md')
  let l:new = !filereadable(l:pfile)
  if l:new
    let l:ptitle = l:onhub ? matchstr(getline(1), '\C^#\s\+\zs.*') : s:PageHeading(s:Path(l:rel), '')
    if l:ptitle ==# '' || l:ptitle =~# '[][|]'
      let l:ptitle = fnamemodify(l:proj, ':t')
    endif
    let l:lines = ['# ' . l:full, '', s:HubLabel(l:proj) . ': [[/' . l:proj . '|' . l:ptitle . ']]']
    if l:from !=# ''
      let l:ftitle = matchstr(getline(1), '\C^#\s\+\zs.*')
      let l:ftitle = l:ftitle ==# '' || l:ftitle =~# '[][|]' ? fnamemodify(l:from, ':t:r') : l:ftitle
      call add(l:lines, 'Source: [[/' . fnamemodify(l:from, ':r') . '|' . l:ftitle . ']]')
    endif
    call add(l:lines, '')
    if a:kind ==# 'meeting'
      call extend(l:lines, ['## Attendees', '', '## Agenda', '', '## Notes', ''])
    else
      call extend(l:lines, ['## Notes', ''])
    endif
    call add(l:lines, '## Links')
    call mkdir(fnamemodify(l:pfile, ':h'), 'p')
    call s:WriteFile(l:lines, l:pfile)
    if l:onhub
      call s:FillProjectPage(1)   " the project's Notes/Meetings list picks it up
    endif
  endif
  if l:from !=# ''
    call s:LinkHere('[[/' . l:prel . '|' . l:full . ']]')
  endif
  call s:OpenPage(l:pfile)
  if l:new
    call s:WriteInNotes()
  endif
  echom 'worknotes: ' . (l:new ? 'created' : 'opened existing') . ' ' . tolower(l:label) . ' ' . l:full
endfunction

" Put a:link where a spun-off note is linked from: over the selection
" (s:spin_sel = [line, first col, last col]), else at the end of the line
" (a blank line gets '- ' first). Re-wraps the line on pages that wrap.
function! s:LinkHere(link) abort
  let l:sel = get(s:, 'spin_sel', [])
  let s:spin_sel = []
  if !empty(l:sel)
    let l:line = getline(l:sel[0])
    call setline(l:sel[0], strpart(l:line, 0, l:sel[1] - 1) . a:link . strpart(l:line, l:sel[2]))
    let l:lnum = l:sel[0]
  else
    let l:lnum = line('.')
    let l:line = getline(l:lnum)
    call setline(l:lnum, l:line =~# '^\s*$' ? '- ' . a:link : substitute(l:line, '\s\+$', '', '') . ' ' . a:link)
  endif
  call s:ReflowAt(l:lnum, 0)
  silent! update
endfunction

" A task page lists its notes at the end of its ## Notes (made above ## Links
" if missing), wherever the cursor is; a link already there is not repeated.
function! s:LinkInNotes(line) abort
  let l:new = s:AppendToSection(getline(1, '$'), '## Notes', a:line, '## Links')
  if type(l:new) == v:t_list
    call s:ApplyLines(l:new, 0)
  endif
  silent! update
endfunction

" Visual <Leader>nn: the selected words (on one line) become a new note,
" and a link to it.
function! s:NoteFromSelection() abort
  let [l:l1, l:c1] = getpos("'<")[1 : 2]
  let [l:l2, l:c2] = getpos("'>")[1 : 2]
  if l:l1 != l:l2
    return s:Err('select words on one line')
  endif
  let l:line = getline(l:l1)
  " The last selected character may be several bytes long.
  let l:c2 = min([len(l:line), l:c2 + len(matchstr(strpart(l:line, l:c2 - 1), '^.')) - 1])
  " The item's text only: its bullet (a whole-line selection has it) stays.
  let l:c1 = max([l:c1, len(s:ItemPrefix(l:line)) + 1])
  let l:c2 = len(substitute(strpart(l:line, 0, l:c2), '\s\+$', '', ''))
  let l:text = strpart(l:line, l:c1 - 1, l:c2 - l:c1 + 1)
  let l:title = substitute(l:text, '^\s\+\|\s\+$', '', 'g')
  if l:title ==# ''
    return
  endif
  let s:spin_sel = [l:l1, l:c1, l:c2]
  try
    call s:SubPage('note', l:title)
  finally
    let s:spin_sel = []
  endtry
endfunction


" ============================================================================
" === Step 33: task headings - sorting meeting actions into notes ===
" ============================================================================
" A meeting's own actions ('- [ ] Text', not delegated) are sorted into the
" notes of its project or area, where each becomes a task heading. The sort
" popup opens on :w of a meeting that has some (s:AfterMeetingSave), and from
" the reminders (dashboard, the hub's Next Actions: 'Sort N actions').

" A hub's notes for the picker: [[rel, title], ...], Quick Capture first
" (offered before it exists), then A-Z.
function! s:HubNotes(hub) abort
  let l:qc = a:hub . '/notes/quick-capture.md'
  let l:out = []
  for l:f in globpath(s:Path(a:hub . '/notes'), '*.md', 0, 1)
    let l:rel = s:RelOf(l:f)
    if l:rel !=# l:qc
      call add(l:out, [l:rel, s:PageHeading(l:f, fnamemodify(l:f, ':t:r'))])
    endif
  endfor
  call sort(l:out, {a, b -> tolower(a[1]) ==# tolower(b[1]) ? 0 : tolower(a[1]) ># tolower(b[1]) ? 1 : -1})
  return [[l:qc, 'Quick Capture']] + l:out
endfunction

" Note a:rel's file, made when missing (Quick Capture, or a new note of its
" hub titled a:title).
function! s:EnsureNote(rel, title) abort
  let l:hub = matchstr(a:rel, '\C^\%(projects\|areas\|resources\)/[^/]\+\ze/')
  if a:rel ==# l:hub . '/notes/quick-capture.md'
    return s:QuickCaptureFile(l:hub . '.md')
  endif
  let l:file = s:Path(a:rel)
  if !filereadable(l:file)
    call mkdir(fnamemodify(l:file, ':h'), 'p')
    call s:WriteFile(['# ' . a:title, '', s:HubLabel(l:hub) . ': [[/' . l:hub . '|'
          \ . s:PageHeading(s:Path(l:hub . '.md'), fnamemodify(l:hub, ':t')) . ']]', '', '## Notes', '', '## Links'], l:file)
  endif
  return l:file
endfunction

" A free note path of hub a:hub for title a:title.
function! s:NewNoteRel(hub, title) abort
  let l:base = a:hub . '/notes/' . s:Slug(a:title)
  let l:rel = l:base . '.md'
  let l:n = 2
  while filereadable(s:Path(l:rel))
    let l:rel = l:base . '-' . l:n . '.md'
    let l:n += 1
  endwhile
  return l:rel
endfunction

" Add s:pending (a task's lines: its heading, then its body) as the note's
" last task: before '## Links', a blank line around it.
function! s:TaskInsert(lines) abort
  let l:at = match(a:lines, '\C^## Links\s*$')
  let l:at = l:at < 0 ? len(a:lines) : l:at
  while l:at > 0 && (a:lines[l:at - 1] =~# '^\s*$' || a:lines[l:at - 1] =~# s:rule_pat)
    let l:at -= 1
  endwhile
  call extend(a:lines, [''] + s:pending, l:at)
  return s:TidySpacing(a:lines)
endfunction

" A task heading's text for an action's text: as written, its '@Name' /
" '!' lead and due date kept.
function! s:HeadLine(text, level) abort
  return repeat('#', a:level) . ' [ ] ' . substitute(a:text, '^\s\+\|\s\+$', '', 'g')
endfunction

" A meeting's actions to sort: [{'idx', 'last', 'text'}, ...] - open
" '- [ ]' items that are not delegated or milestones, outside Carried Over,
" Links, Files and code blocks (as s:Classify finds them).
function! s:UnsortedItems(lines) abort
  let l:trim = map(copy(a:lines), 'substitute(v:val, ''[ \t\r]\+$'', "", "")')
  let [l:log, l:map] = s:Logical(copy(l:trim))
  let l:log = s:NoFences(l:log)
  let [l:out, l:carried] = [[], 0]
  for l:k in range(len(l:log))
    let l:l = l:log[l:k]
    if l:l =~# '\C^#\{1,2}\s'
      let l:carried = l:l =~# '\C^## \%(Carried Over\|Links\|Files\)\s*$'
    elseif !l:carried && l:l =~# s:todo_pat && l:l !~# s:milestone_pat
      let l:text = substitute(l:l, s:checkbox_pat, '', '')
      if l:text !~# '^\s*$' && s:Assignee(l:text) ==# ''
        let l:idx = l:map[l:k]
        let l:last = (l:k + 1 < len(l:map) ? l:map[l:k + 1] : len(l:trim)) - 1
        while l:last > l:idx && (l:trim[l:last] ==# '' || l:trim[l:last] =~# s:rule_pat
              \ || s:ItemPrefix(l:trim[l:last]) !=# '' || l:trim[l:last] =~# '^\S')
          let l:last -= 1
        endwhile
        call add(l:out, {'idx': l:idx, 'last': l:last, 'text': l:text})
      endif
    endif
  endfor
  return l:out
endfunction

" File action a:text of the meeting in the current buffer into note
" a:rel (a:title: a new note's title): the note gets the task heading
" with a 'From' line, the meeting keeps a link to it. Returns 1 if done.
function! s:FileAction(text, rel, title) abort
  let l:items = filter(s:UnsortedItems(getline(1, '$')), 'v:val.text ==# a:text')
  if empty(l:items)
    return s:Err('that action is no longer on this page')
  endif
  let l:it = l:items[0]
  let l:mrel = s:RelOf(expand('%:p'))
  let l:file = s:EnsureNote(a:rel, a:title)
  let s:pending = [s:HeadLine(a:text, 2), '- From [[/' . fnamemodify(l:mrel, ':r') . '|'
        \ . s:PageHeading(expand('%:p'), fnamemodify(l:mrel, ':t:r')) . ']]']
  if !s:EditFile(l:file, function('s:TaskInsert'))
    return 0
  endif
  call s:Forget(a:rel)
  let l:ind = matchstr(getline(l:it.idx + 1), '^\s*')
  let l:title = substitute(s:Visible(s:TaskKey(a:text)), '[][|]', '', 'g')
  silent execute (l:it.idx + 1) . ',' . (l:it.last + 1) . 'delete _'
  call append(l:it.idx, l:ind . '- [[/' . fnamemodify(a:rel, ':r') . '|' . l:title . ']]')
  call s:ReflowAt(l:it.idx + 1, 0)
  return 1
endfunction

" --- the note picker (sorting, moving a task) ------------------------------------

let s:sa = {}

" The sort popup for the meeting in the current buffer: each of its
" unsorted actions in turn (a:lnum > 0: only the one at that line).
function! s:SortActions(lnum) abort
  if !exists('*popup_create')
    return s:Err('sorting actions needs Vim 8.2 or newer: move them by hand')
  endif
  let l:rel = s:RelOf(expand('%:p'))
  if s:PageKind(l:rel) !=# 'meeting'
    return s:Err('open a meeting to sort its actions')
  endif
  let l:hub = matchstr(l:rel, '\C^\%(projects\|areas\|resources\)/[^/]\+\ze/')
  if l:hub ==# '' || l:hub ==# 'areas/inbox'
    return s:Err('file this meeting into a project or area first (' . s:KeyText('<Leader>m') . ')')
  endif
  let l:items = s:UnsortedItems(getline(1, '$'))
  if a:lnum > 0
    call filter(l:items, 'v:val.idx < a:lnum && a:lnum <= v:val.last + 1')
  endif
  if empty(l:items)
    echom 'worknotes: no actions to sort here'
    return
  endif
  call s:NoteMenu({'mode': 'sort', 'file': expand('%:p'), 'hub': l:hub,
        \ 'texts': map(l:items, 'v:val.text'), 'i': 0, 'done': 0})
endfunction

" Reminder lines: open the meeting and its sort popup.
function! s:SortFrom(file) abort
  call s:OpenPage(a:file)
  call s:SortActions(0)
endfunction

" Open the note picker for s:sa (a:sa: 'mode' sort or move, 'hub', ...).
function! s:NoteMenu(sa) abort
  let s:sa = extend(a:sa, {'notes': s:HubNotes(a:sa.hub), 'sel': 0, 'typed': '', 'filter': '', 'filtering': 0,
        \ 'vis': [], 'asking': 0, 'name': ''})
  for [l:t, l:h] in [['WorknotesKeyLetter', 'WorknotesKeyLetter'], ['WorknotesKeyHead', 'WorknotesKeyHead']]
    if empty(prop_type_get(l:t))
      call prop_type_add(l:t, {'highlight': l:h})
    endif
  endfor
  highlight default WorknotesKeyLetter cterm=bold,underline gui=bold,underline
  highlight default WorknotesKeyHead cterm=bold gui=bold
  let s:sa.id = popup_create([''], {'border': [], 'padding': [0, 1, 0, 1], 'pos': 'center', 'mapping': 0,
        \ 'cursorline': 1, 'highlight': 'Normal', 'borderhighlight': ['Normal'], 'minwidth': 60,
        \ 'maxheight': max([8, &lines - 4]), 'filter': function('s:NoteMenuFilter')})
  call s:NoteMenuDraw()
endfunction

function! s:NoteMenuText() abort
  return s:sa.mode ==# 'sort' ? s:sa.texts[s:sa.i] : s:sa.text
endfunction

function! s:NoteMenuDraw() abort
  let l:buf = winbufnr(s:sa.id)
  let l:sort = s:sa.mode ==# 'sort'
  call popup_setoptions(s:sa.id, {'title': l:sort
        \ ? ' Sort Actions (' . (s:sa.i + 1) . ' of ' . len(s:sa.texts) . ') - into which note? '
        \ : ' Move the task to which note? '})
  let l:lines = ['  ' . s:Visible(s:NoteMenuText()), '']
  let l:props = [[1, 3, len(l:lines[0]) - 2, 'WorknotesKeyHead']]
  if s:sa.asking
    call extend(l:lines, ['  New note title: ' . s:sa.name . '_', '', '  Enter makes it, Esc goes back'])
    call popup_settext(s:sa.id, l:lines)
    return
  endif
  if s:sa.filtering || s:sa.filter !=# ''
    call extend(l:lines, ['  Filter: /' . s:sa.filter . (s:sa.filtering ? '_' : ''), ''])
  endif
  let l:words = split(tolower(s:sa.filter))
  let l:all = filter(range(len(s:sa.notes)), 'empty(filter(copy(l:words), "stridx(tolower(s:sa.notes[" . v:val . "][1]), v:val) < 0"))')
  let l:labels = s:HintLabels(len(l:all), 'ns')
  let s:sa.vis = []
  for l:j in range(len(l:all))
    let l:n = s:sa.notes[l:all[l:j]]
    call add(l:lines, '  ' . printf('%-2s', l:labels[l:j]) . '  ' . l:n[1])
    call add(l:props, [len(l:lines), 3, len(l:labels[l:j]), 'WorknotesKeyLetter'])
    call add(s:sa.vis, [l:all[l:j], len(l:lines), l:labels[l:j]])
  endfor
  if empty(s:sa.vis)
    call add(l:lines, '  (no note matches "' . s:sa.filter . '")')
  endif
  call extend(l:lines, ['', '  n new note   / filter   Enter the chosen one   '
        \ . (l:sort ? 's skip it   Esc skip the rest' : 'Esc cancels')])
  let s:sa.sel = empty(s:sa.vis) ? 0 : min([max([0, s:sa.sel]), len(s:sa.vis) - 1])
  call popup_settext(s:sa.id, l:lines)
  for [l:lnum, l:col, l:len, l:type] in l:props
    if l:len > 0
      call prop_add(l:lnum, l:col, {'type': l:type, 'length': l:len, 'bufnr': l:buf})
    endif
  endfor
  call win_execute(s:sa.id, 'call cursor(' . (empty(s:sa.vis) ? 1 : s:sa.vis[s:sa.sel][1]) . ', 1)')
endfunction

function! s:NoteMenuFilter(id, key) abort
  let l:k = a:key
  if l:k[0] ==# "\x80" && l:k !=# "\<BS>" && l:k !=# "\<Up>" && l:k !=# "\<Down>" && l:k !=# "\<S-Tab>"
    return 0
  endif
  let l:n = len(s:sa.vis)
  if s:sa.asking
    if l:k ==# "\<Esc>" || l:k ==# "\<C-c>"
      let [s:sa.asking, s:sa.name] = [0, '']
    elseif l:k ==# "\<CR>"
      let l:title = s:TitleCase(substitute(s:sa.name, '^\s\+\|\s\+$', '', 'g'))
      if l:title !=# '' && l:title !~# '[][|]' && s:Slug(l:title) !=# ''
        return s:NoteMenuPick(s:NewNoteRel(s:sa.hub, l:title), l:title)
      endif
    elseif l:k ==# "\<BS>" || l:k ==# "\<C-h>"
      let s:sa.name = strcharpart(s:sa.name, 0, strchars(s:sa.name) - 1)
    elseif l:k ==# "\<C-u>"
      let s:sa.name = ''
    elseif l:k =~# '^\p$'
      let s:sa.name .= l:k
    endif
  elseif l:k ==# "\<Down>" || l:k ==# "\<C-n>" || l:k ==# "\<Tab>"
    let s:sa.sel = (s:sa.sel + 1) % max([1, l:n])
  elseif l:k ==# "\<Up>" || l:k ==# "\<C-p>" || l:k ==# "\<S-Tab>"
    let s:sa.sel = (s:sa.sel - 1 + max([1, l:n])) % max([1, l:n])
  elseif s:sa.filtering
    if l:k ==# "\<Esc>" || l:k ==# "\<C-c>"
      let [s:sa.filter, s:sa.filtering] = ['', 0]
    elseif l:k ==# "\<CR>"
      let s:sa.filtering = 0
    elseif l:k ==# "\<BS>" || l:k ==# "\<C-h>"
      if s:sa.filter ==# ''
        let s:sa.filtering = 0
      endif
      let s:sa.filter = strcharpart(s:sa.filter, 0, strchars(s:sa.filter) - 1)
    elseif l:k ==# "\<C-u>"
      let s:sa.filter = ''
    elseif l:k =~# '^\p$'
      let [s:sa.filter, s:sa.sel] = [s:sa.filter . l:k, 0]
    endif
  elseif l:k ==# "\<Esc>" || l:k ==# "\<C-c>"
    call popup_close(a:id)
    call timer_start(0, {-> s:NoteMenuEnd()})
    return 1
  elseif l:k ==# '/'
    let [s:sa.filtering, s:sa.typed] = [1, '']
  elseif l:k ==# 'n'
    let [s:sa.asking, s:sa.name] = [1, '']
  elseif l:k ==# 's' && s:sa.mode ==# 'sort'
    call popup_close(a:id)
    call timer_start(0, {-> s:NoteMenuNext()})
    return 1
  elseif l:k ==# "\<CR>" && l:n
    let l:note = s:sa.notes[s:sa.vis[s:sa.sel][0]]
    return s:NoteMenuPick(l:note[0], l:note[1])
  elseif l:k =~# '^\l$'
    let s:sa.typed .= l:k
    let l:hit = filter(copy(s:sa.vis), 'v:val[2] ==# s:sa.typed')
    if !empty(l:hit)
      let l:note = s:sa.notes[l:hit[0][0]]
      return s:NoteMenuPick(l:note[0], l:note[1])
    elseif empty(filter(copy(s:sa.vis), 'stridx(v:val[2], s:sa.typed) == 0'))
      let s:sa.typed = ''
    endif
  endif
  call s:NoteMenuDraw()
  return 1
endfunction

" A note was chosen: file / move after the popup has gone (pages can be
" written then), then the next action.
function! s:NoteMenuPick(rel, title) abort
  call popup_close(s:sa.id)
  let s:sa.pick = [a:rel, a:title]
  call timer_start(0, {-> s:NoteMenuDo()})
  return 1
endfunction

function! s:NoteMenuDo() abort
  let [l:rel, l:title] = s:sa.pick
  if s:sa.mode ==# 'move'
    return s:MoveHeadTo(l:rel, l:title)
  endif
  if s:Key(expand('%:p')) !=# s:Key(s:sa.file)
    call s:OpenPage(s:sa.file)
  endif
  if s:FileAction(s:sa.texts[s:sa.i], l:rel, l:title)
    let s:sa.done += 1
    call remove(s:sa.texts, s:sa.i)
    let s:sa.i -= 1
  endif
  silent! update
  call s:NoteMenuNext()
endfunction

" Sorting: on to the next action, or finish.
function! s:NoteMenuNext() abort
  silent! call popup_close(s:sa.id)
  let s:sa.i += 1
  if s:sa.i < len(s:sa.texts)
    let l:sa = s:sa
    call s:NoteMenu(l:sa)
  else
    call s:NoteMenuEnd()
  endif
  return 1
endfunction

" The popup is done (or Esc): skipped actions are remembered for this Vim,
" so saving again does not ask again; the reminders show them.
function! s:NoteMenuEnd() abort
  if get(s:sa, 'mode', '') !=# 'sort'
    return
  endif
  let l:left = len(s:UnsortedItems(s:PageLines(s:sa.file)))
  if l:left
    let s:sort_skipped[s:Key(s:sa.file)] = 1
  endif
  redraw
  echom 'worknotes: ' . (s:sa.done ? s:sa.done . (s:sa.done == 1 ? ' action' : ' actions') . ' sorted into notes' . (l:left ? '; ' : '') : '')
        \ . (l:left ? l:left . (l:left == 1 ? ' action' : ' actions') . ' left to sort (the dashboard and the '
        \ . tolower(s:HubLabel(s:sa.hub)) . ' page remind you)' : '')
  let s:sa.mode = ''
endfunction

" --- the sort popup on :w of a meeting ---------------------------------------------

let s:sort_skipped = {}   " meeting keys skipped in this Vim: no popup on save
let s:userwrite = 0       " the time of the last typed :w (not autosave)
let s:userquit = 0

" A typed write command (:w, :up, :wa, ...) - autosave and worknotes' own
" writes never go through the command line. :wq / :x close the page, so
" no popup then (the reminders still show).
function! s:CmdWrite() abort
  if getcmdtype() !=# ':'
    return
  endif
  let l:c = getcmdline()
  if l:c =~# '^\s*\%(w\%[rite]\|up\%[date]\|wa\%[ll]\)!\=\%(\s.*\)\=$'
    let [s:userwrite, s:userquit] = [localtime(), 0]
  elseif l:c =~# '^\s*\%(wq\|x\%[it]\|xa\%[ll]\|wqa\%[ll]\|exi\%[t]\)!\=\%(\s.*\)\=$'
    let [s:userwrite, s:userquit] = [localtime(), 1]
  endif
endfunction

" After a meeting is written: a typed :w with actions to sort opens the
" popup (once per meeting per Vim if you skip).
function! s:AfterMeetingSave(file) abort
  if !s:InWiki(a:file) || s:PageKind(s:RelOf(a:file)) !=# 'meeting' || s:userquit
        \ || localtime() - s:userwrite > 1 || has_key(s:sort_skipped, s:Key(a:file))
        \ || s:Key(expand('%:p')) !=# s:Key(a:file) || !exists('*popup_create')
    return
  endif
  let s:userwrite = 0
  let l:hub = matchstr(s:RelOf(a:file), '\C^\%(projects\|areas\|resources\)/[^/]\+\ze/')
  if l:hub !=# '' && l:hub !=# 'areas/inbox' && !empty(s:UnsortedItems(getline(1, '$')))
    call timer_start(0, {-> s:SortActions(0)})
  endif
endfunction

" The dashboard's reminders: '- Sort N actions: [[meeting]]' (5 at most).
function! s:SortNotice() abort
  let l:out = []
  for l:c in values(s:cache)
    let l:n = len(get(l:c, 31, []))
    if l:n
      call add(l:out, [l:c[3], '- Sort ' . l:n . (l:n == 1 ? ' action' : ' actions') . ': [[/'
            \ . fnamemodify(l:c[3], ':r') . '|' . s:PageTitleOf(l:c[3], l:c[4]) . ']]'])
    endif
  endfor
  call sort(l:out, {a, b -> a[0] ==# b[0] ? 0 : a[0] ># b[0] ? -1 : 1})
  let l:lines = map(l:out[: 4], 'v:val[1]')
  if len(l:out) > 5
    call add(l:lines, '- and ' . (len(l:out) - 5) . ' more meetings with actions to sort')
  endif
  return l:lines
endfunction

" --- new tasks and moving them ------------------------------------------------------

" <Leader>na: a new task. On a note: a '- [ ]' line under the cursor
" becomes a task heading (its sub-items its body); elsewhere on a note a
" new task heading goes in at the end of the section the cursor is in. In
" a meeting, on an action: sort it. Anywhere else it asks the text, and
" (off a project / area / resource) which one: it goes in that one's Quick
" Capture note; Enter at that question puts it in Capture to file later.
function! s:NewAction() abort
  let l:save = [&ttimeout, &ttimeoutlen]
  set ttimeout ttimeoutlen=10
  try
    let l:rel = s:InWiki(expand('%:p')) ? s:RelOf(expand('%:p')) : ''
    let l:kind = s:PageKind(l:rel)
    if l:kind ==# 'meeting' && getline(s:SpanAt(line('.'))[0] + 1) =~# s:todo_pat
      return s:SortActions(line('.'))
    endif
    if l:kind ==# 'note'
      return s:NoteTask()
    endif
    let l:onhub = l:kind =~# '\C^\%(project\|area\|resource\)$'
    let l:own = matchstr(l:rel, '\C^\%(projects\|areas\|resources\)/[^/]\+\ze/')
    let l:hub = l:onhub ? l:rel : l:own ==# '' ? '' : l:own . '.md'
    let l:name = l:hub ==# '' ? '' : s:PageHeading(s:Path(l:hub), fnamemodify(l:hub, ':t:r'))
    call inputsave()
    let l:text = input('Task' . (l:name ==# '' ? '' : ' for ' . l:name) . ': ')
    call inputrestore()
    redraw
    let l:text = substitute(substitute(l:text, '^\s\+\|\s\+$', '', 'g'), '\C^[-*+#]*\s*\%(\[.\]\s\+\)\=', '', '')
    if l:text ==# ''
      return
    endif
    if l:hub ==# ''
      let l:hub = s:AskHub('For (Tab completes; Enter = Capture, to file later): ', '', '', 1)
      if l:hub ==# ''
        return s:CaptureLine(l:text)
      endif
      let l:name = s:PageHeading(s:Path(l:hub), fnamemodify(l:hub, ':t:r'))
    endif
    silent! update
    let s:pending = [s:HeadLine(l:text, 2)]
    if !s:EditFile(s:QuickCaptureFile(l:hub), function('s:TaskInsert'))
      return
    endif
    call s:Forget(fnamemodify(l:hub, ':r') . '/notes/quick-capture.md')
    if l:onhub
      call s:FillProjectPage(1)
    endif
    echom 'worknotes: task added to ' . l:name . ' / Quick Capture: ' . l:text
  finally
    let [&ttimeout, &ttimeoutlen] = l:save
  endtry
endfunction

" <Leader>na on a note: a '- [ ]' item under the cursor becomes a task
" (its sub-items its body), else a new one is asked for. It goes at the end
" of the task the cursor is in, as a sub-task one level down; outside a
" task after the note's other tasks (before ## Links), so the notes around
" it stay where they are.
function! s:NoteTask() abort
  let [l:a, l:b] = s:SpanAt(line('.'))
  let l:first = getline(l:a + 1)
  let l:in = s:HeadAt(getline(1, '$'), line('.'))
  let l:level = s:TaskLevel(line('.'))
  if l:first =~# s:checkbox_pat
    let l:item = join(map(getline(l:a + 1, l:b + 1), 'substitute(v:val, ''^\s\+\|\s\+$'', "", "g")'))
    let l:ind = len(matchstr(l:first, '^\s*'))
    let l:e = l:b + 1
    while l:e < line('$') && getline(l:e + 1) !~# '^\s*$' && len(matchstr(getline(l:e + 1), '^\s*')) > l:ind
      let l:e += 1
    endwhile
    let l:body = map(getline(l:b + 2, l:e), 'substitute(v:val, ''^\s\{' . (l:ind + 2) . '}'', "", "")')
    let l:head = s:HeadLine(substitute(l:item, s:checkbox_pat, '', ''), l:level)
    silent execute (l:a + 1) . ',' . l:e . 'delete _'
    let l:msg = 'now a task'
  else
    call inputsave()
    let l:text = input('Task: ')
    call inputrestore()
    redraw
    let l:text = substitute(substitute(l:text, '^\s\+\|\s\+$', '', 'g'), '\C^[-*+#]*\s*\%(\[.\]\s\+\)\=', '', '')
    if l:text ==# ''
      return
    endif
    let [l:head, l:body] = [s:HeadLine(l:text, l:level), []]
    let l:msg = 'task added'
  endif
  let l:lines = getline(1, '$')
  if empty(l:in)
    let s:pending = [l:head] + l:body
    let l:lines = s:TaskInsert(l:lines)
  else
    " The end of the task it is in (found again: lines may have gone).
    let l:i = s:FindHead(l:lines, s:TaskKey(l:in[1]), 0)
    let l:end = l:i < 0 ? len(l:lines) : s:HeadEnd(l:lines, l:i)
    while l:end > 0 && (l:lines[l:end - 1] =~# '^\s*$' || l:lines[l:end - 1] =~# s:rule_pat)
      let l:end -= 1
    endwhile
    call extend(l:lines, ['', l:head] + l:body + [''], l:end)
    let l:lines = s:TidySpacing(l:lines)
  endif
  call s:ApplyLines(l:lines, 0)
  call cursor(search('\V\^' . escape(l:head, '\') . '\$', 'cw'), 1)
  silent! update
  echom 'worknotes: ' . l:msg
endfunction

" The level for a new task heading at line a:lnum: one below the task the
" cursor is in (a sub-task, up to ####), else ##.
function! s:TaskLevel(lnum) abort
  let l:h = s:HeadAt(getline(1, '$'), a:lnum)
  return empty(l:h) ? 2 : min([4, len(matchstr(getline(l:h[0] + 1), '^#*')) + 1])
endfunction

" <Leader>m on a task heading of a note (or in its body): the task, its
" body and sub-headings, moves to another note of the hub; its time and
" done date go with it.
function! s:MoveTask() abort
  let l:rel = s:RelOf(expand('%:p'))
  let l:h = s:HeadAt(getline(1, '$'), line('.'))
  let l:hub = matchstr(l:rel, '\C^\%(projects\|areas\|resources\)/[^/]\+\ze/')
  if empty(l:h) || l:hub ==# ''
    return s:Err('put the cursor on a task heading')
  endif
  if !exists('*popup_create')
    return s:Err('moving a task needs Vim 8.2 or newer: cut and paste it')
  endif
  silent! update
  call s:NoteMenu({'mode': 'move', 'hub': l:hub, 'file': expand('%:p'), 'text': l:h[1], 'line': l:h[0]})
  " (the current note is in the list too; choosing it does nothing)
endfunction

function! s:MoveHeadTo(rel, title) abort
  let l:from = s:RelOf(s:sa.file)
  if a:rel ==# l:from
    return
  endif
  if s:Key(expand('%:p')) !=# s:Key(s:sa.file)
    call s:OpenPage(s:sa.file)
  endif
  let l:lines = getline(1, '$')
  let l:i = s:FindHead(l:lines, s:TaskKey(s:sa.text), 0)
  if l:i < 0
    return s:Err('that task is no longer here')
  endif
  let l:e = s:HeadEnd(l:lines, l:i)
  let l:sect = l:lines[l:i : l:e - 1]
  while len(l:sect) > 1 && (l:sect[-1] =~# '^\s*$' || l:sect[-1] =~# s:rule_pat)
    call remove(l:sect, -1)
  endwhile
  " As a ## task in the other note (its sub-headings keep their levels
  " relative to it).
  let l:shift = 2 - len(matchstr(l:sect[0], '^#*'))
  if l:shift
    call map(l:sect, {_, v -> v =~# '\C^#\{2,6}\s' ? repeat('#', max([2, min([6, len(matchstr(v, '^#*')) + l:shift])])) . matchstr(v, '\C^#*\zs.*') : v})
  endif
  let l:file = s:EnsureNote(a:rel, a:title)
  let s:pending = l:sect
  if !s:EditFile(l:file, function('s:TaskInsert'))
    return
  endif
  call s:Forget(a:rel)
  call remove(l:lines, l:i, l:e - 1)
  call s:ApplyLines(s:TidySpacing(l:lines), 0)
  silent update
  let l:key = s:TaskKey(s:sa.text)
  call s:TimeRekey(l:from . "\t" . l:key, a:rel . "\t" . l:key)
  call s:GoToTask(l:file, s:sa.text)
  echom 'worknotes: task moved to ' . a:title
endfunction


" --- :WorknotesMigrateTasks: task pages and meeting actions into notes --------------
" One-off (0.68.0). Each task page becomes a task heading - open '## [ ] Title'
" or done '## Title' - at the end of its source note, else of its hub's Quick
" Capture note: its Blocked: line, Subtasks (a checklist), Notes, Links and
" other sections as its body; its Time Log goes to .worknotes-time and its
" done date along. The source line becomes a link to the note (or goes, in
" the note that now holds the heading). Then every meeting's unsorted
" actions go to its hub's Quick Capture note as the sort popup files them.
" Task pages and empty tasks/ folders are deleted last; a report lists it all.

" The logical item of a:lines whose text holds a:needle: [first, last] line
" indexes (its own lines, not blank lines or rules after it), [] if none.
function! s:ItemWith(lines, needle) abort
  let l:trim = map(copy(a:lines), 'substitute(v:val, ''[ \t\r]\+$'', "", "")')
  let [l:log, l:map] = s:Logical(copy(l:trim))
  for l:k in range(len(l:log))
    if l:log[l:k] =~# s:checkbox_pat && stridx(l:log[l:k], a:needle) >= 0
      let l:idx = l:map[l:k]
      let l:last = (l:k + 1 < len(l:map) ? l:map[l:k + 1] : len(l:trim)) - 1
      while l:last > l:idx && (l:trim[l:last] ==# '' || l:trim[l:last] =~# s:rule_pat
            \ || s:ItemPrefix(l:trim[l:last]) !=# '' || l:trim[l:last] =~# '^\S')
        let l:last -= 1
      endwhile
      return [l:idx, l:last, l:log[l:k]]
    endif
  endfor
  return []
endfunction

" A task page's parts: {'title', 'src' (rel or ''), 'state', 'blocked',
" 'body' (lines), 'sessions'}.
function! s:OldTaskParts(lines, rel) abort
  let l:first = match(a:lines, '\C^## ')
  let l:head = l:first < 0 ? a:lines : (l:first == 0 ? [] : a:lines[: l:first - 1])
  let l:src = ''
  for l:line in l:head
    if l:line =~# '\C^Source: \[\[/'
      let l:src = matchstr(l:line, '\C^Source: \[\[/\zs[^]|]\+') . '.md'
    endif
  endfor
  let l:box = match(l:head, s:checkbox_pat)
  let l:title = matchstr(get(a:lines, 0, ''), '\C^#\s\+\zs.\{-}\ze\s*$')
  let l:out = {'title': l:title ==# '' ? fnamemodify(a:rel, ':t:r') : l:title, 'src': l:src,
        \ 'state': l:box < 0 ? ' ' : matchstr(l:head[l:box], '\C\[\zs.\ze\]'),
        \ 'blocked': s:HeaderValue(a:lines, 'Blocked'), 'body': [], 'sessions': s:LogSessions(a:lines)}
  if l:out.blocked !=# ''
    call add(l:out.body, 'Blocked: ' . l:out.blocked)
  endif
  let l:i = l:first
  while l:i >= 0 && l:i < len(a:lines)
    let l:e = s:SectionEnd(a:lines, l:i)
    let l:name = matchstr(a:lines[l:i], '\C^##\s\+\zs.\{-}\ze\s*$')
    let l:sect = filter(a:lines[l:i + 1 : l:e - 1], 'v:val !~# s:rule_pat')
    while !empty(l:sect) && l:sect[0] =~# '^\s*$'
      call remove(l:sect, 0)
    endwhile
    while !empty(l:sect) && l:sect[-1] =~# '^\s*$'
      call remove(l:sect, -1)
    endwhile
    " Sub-headings one level down, under the task's ##.
    call map(l:sect, {_, v -> v =~# '\C^#\{2,5}\s' ? '#' . v : v})
    if l:name ==# 'Time Log' || l:name ==# 'Files' || empty(l:sect)
      " (time: the central log; files stay in the folder)
    elseif l:name ==# 'Subtasks' || l:name ==# 'Notes' || l:name ==# 'Links'
      call extend(l:out.body, (empty(l:out.body) ? [] : ['']) + l:sect)
    else
      call extend(l:out.body, (empty(l:out.body) ? [] : ['']) + ['### ' . l:name] + l:sect)
    endif
    let l:i = l:e < len(a:lines) ? l:e : -1
  endwhile
  return l:out
endfunction

function! s:MigrateTasks() abort
  call s:CountTodos()
  let l:rootlen = len(s:Root()) + 1
  let l:pages = map(globpath(s:Root(), '*/*/tasks/*.md', 0, 1) + globpath(s:Root(), 'tasks/*.md', 0, 1),
        \ 'strpart(s:Slash(v:val), l:rootlen)')
  let l:meetings = []
  for l:c in values(s:cache)
    if !empty(get(l:c, 31, [])) && l:c[3] !~# '\C^areas/inbox/'
      call add(l:meetings, l:c[3])
    endif
  endfor
  call sort(l:meetings)
  if empty(l:pages) && empty(l:meetings)
    echom 'worknotes: nothing to migrate (no task pages, no unsorted meeting actions)'
    return
  endif
  for l:b in getbufinfo({'bufmodified': 1})
    if s:InWiki(fnamemodify(l:b.name, ':p'))
      return s:Err('save your pages first (' . fnamemodify(l:b.name, ':t') . ' has changes)')
    endif
  endfor
  let l:nact = 0
  for l:m in l:meetings
    let l:nact += len(filter(copy(s:cache[s:Key(s:Path(l:m))][31]), 'v:val !~# s:tasklink_pat'))
  endfor
  echo 'Move ' . len(l:pages) . ' task pages and ' . l:nact . ' meeting actions (in ' . len(l:meetings)
        \ . ' meetings) into notes, then delete the task pages? (y/N) '
  let l:c = nr2char(getchar())
  redraw | echo ''
  if l:c !=? 'y'
    return
  endif
  let l:files = {}   " rel -> lines (written at the end)
  let l:Lines = {rel -> has_key(l:files, rel) ? l:files[rel] : extend(l:files, {rel : s:ReadLines(s:Path(rel))[0]})[rel]}
  let l:log = copy(s:TimeLog())
  let l:done = []
  let l:dates = s:DoneDates()
  let l:report = []
  let l:capture = []
  let l:moved = {}   " task page rel -> the note its heading went to
  for l:rel in l:pages
    let l:p = s:OldTaskParts(s:ReadLines(s:Path(l:rel))[0], l:rel)
    let l:hub = matchstr(l:rel, '\C^\%(projects\|areas\|resources\)/[^/]\+\ze/')
    let l:me = '[[/' . fnamemodify(l:rel, ':r') . '|'
    let l:src = l:p.src !=# '' && filereadable(s:Path(l:p.src)) ? l:p.src : ''
    " The task's line in its source: its lead, due date and state.
    let l:it = l:src ==# '' ? [] : s:ItemWith(l:Lines(l:src), l:me)
    let l:text = l:p.title
    let l:state = l:p.state
    if !empty(l:it)
      let l:srctext = substitute(l:it[2], s:checkbox_pat, '', '')
      let l:text = matchstr(l:srctext, '\C^\%(!\s*\|@\a[[:alnum:]._-]*\s\+\)*') . l:p.title
            \ . (s:DueOf(l:srctext) ==# '' ? '' : ' (due ' . s:DueOf(l:srctext) . ')')
      let l:state = matchstr(l:it[2], '\C\[\zs.\ze\]')
    endif
    let l:open = l:state =~# '[ .oO]'
    if l:hub ==# ''
      " A task outside any project: back to Capture, to file.
      if l:open
        call add(l:capture, '- [ ] ' . l:text)
      endif
      call add(l:report, '- ' . l:p.title . ': ' . (l:open ? 'to [[capture|Capture]]' : 'done, dropped'))
      continue
    endif
    let l:target = s:PageKind(l:src) ==# 'note' && l:src =~# '\C^' . l:hub . '/' ? l:src
          \ : l:hub . '/notes/quick-capture.md'
    if l:target =~# '/quick-capture\.md$' && !has_key(l:files, l:target)
      call s:QuickCaptureFile(l:hub . '.md')
    endif
    let l:body = copy(l:p.body)
    if l:src !=# '' && s:PageKind(l:src) ==# 'meeting'
      call insert(l:body, '- From [[/' . fnamemodify(l:src, ':r') . '|' . s:PageHeading(s:Path(l:src), fnamemodify(l:src, ':t:r')) . ']]')
    endif
    let l:headline = l:open ? s:HeadLine(l:text, 2) : '## ' . l:text
    " The source line: a link to the heading, or gone in the note that has it.
    if !empty(l:it)
      let l:sl = l:Lines(l:src)
      let l:ind = matchstr(l:sl[l:it[0]], '^\s*')
      call remove(l:sl, l:it[0], l:it[1])
      if l:src !=# l:target
        call insert(l:sl, l:ind . '- [[/' . fnamemodify(l:target, ':r') . '|' . substitute(s:Visible(l:p.title), '[][|]', '', 'g') . ']]', l:it[0])
      endif
    endif
    let s:pending = [l:headline] + l:body
    let l:files[l:target] = s:TaskInsert(l:Lines(l:target))
    let l:moved[l:rel] = l:target
    let l:tid = l:target . "\t" . s:TaskKey(l:text)
    for l:sess in l:p.sessions
      call add(l:log, [l:sess, l:tid])
    endfor
    for [l:key, l:d] in items(l:dates)
      if stridx(l:key, l:me) >= 0
        call add(l:done, l:d . "\t" . l:target . "\t" . s:TaskKey(l:text))
      endif
    endfor
    call add(l:report, '- ' . (l:open ? '' : '(done) ') . l:p.title . ': to [[/' . fnamemodify(l:target, ':r') . '|'
          \ . s:PageHeading(s:Path(l:target), fnamemodify(l:target, ':t:r')) . ']]')
  endfor
  " Meetings' own actions: into their hub's Quick Capture note.
  for l:m in l:meetings
    let l:hub = matchstr(l:m, '\C^\%(projects\|areas\|resources\)/[^/]\+\ze/')
    let l:target = l:hub . '/notes/quick-capture.md'
    if !has_key(l:files, l:target)
      call s:QuickCaptureFile(l:hub . '.md')
    endif
    let l:from = '- From [[/' . fnamemodify(l:m, ':r') . '|' . s:PageHeading(s:Path(l:m), fnamemodify(l:m, ':t:r')) . ']]'
    let l:items = s:UnsortedItems(l:Lines(l:m))
    " A line linking a task page (the task also linked from a meeting that
    " was not its Source) is not a new action: it becomes a link to where
    " that task went. A link to a task page that is gone: its title.
    for l:it in l:items
      let l:tl = matchlist(l:it.text, s:tasklink_pat)
      if !empty(l:tl)
        let l:it.went = get(l:moved, l:tl[1] . '.md', '')
        let l:it.text = matchstr(l:it.text, '\C^\%(!\s*\|@\a[[:alnum:]._-]*\s\+\)*') . l:tl[2]
              \ . strpart(l:it.text, matchend(l:it.text, s:tasklink_pat))
      endif
    endfor
    if empty(l:items)
      continue
    endif
    for l:it in reverse(copy(l:items))
      let l:ml = l:Lines(l:m)
      let l:ind = matchstr(l:ml[l:it.idx], '^\s*')
      call remove(l:ml, l:it.idx, l:it.last)
      call insert(l:ml, l:ind . '- [[/' . fnamemodify(get(l:it, 'went', '') !=# '' ? l:it.went : l:target, ':r') . '|'
            \ . substitute(s:Visible(s:TaskKey(l:it.text)), '[][|]', '', 'g') . ']]', l:it.idx)
    endfor
    call filter(l:items, 'get(v:val, "went", "") ==# ""')
    if empty(l:items)
      continue
    endif
    for l:it in l:items
      let s:pending = [s:HeadLine(l:it.text, 2), l:from]
      let l:files[l:target] = s:TaskInsert(l:Lines(l:target))
    endfor
    call add(l:report, '- ' . len(l:items) . (len(l:items) == 1 ? ' action' : ' actions') . ' from [[/'
          \ . fnamemodify(l:m, ':r') . '|' . s:PageHeading(s:Path(l:m), fnamemodify(l:m, ':t:r')) . ']]: to Quick Capture')
  endfor
  " Write it all, then the logs; delete the task pages.
  for [l:rel, l:lines] in items(l:files)
    call s:WriteFile(s:SetRules(l:lines, l:rel), s:Path(l:rel))
    call s:Forget(l:rel)
  endfor
  for l:line in l:capture
    let s:pending = l:line
    call s:EditFile(s:CaptureFile(), function('s:CaptureInsert'))
  endfor
  call s:TimeSave(l:log)
  if !empty(l:done)
    call writefile(l:done, s:DoneFile(), 'a')
  endif
  for l:rel in l:pages
    let l:bn = s:BufFor(s:Path(l:rel))
    if l:bn > 0
      silent! execute 'bwipeout! ' . l:bn
    endif
    call delete(s:Path(l:rel))
    call s:Forget(l:rel)
  endfor
  for l:d in globpath(s:Root(), '*/*/tasks', 0, 1) + [s:Path('tasks')]
    if isdirectory(l:d) && empty(glob(l:d . '/*', 1, 1))
      call delete(l:d, 'd')
    endif
  endfor
  silent! checktime
  let s:gen += 1
  call s:Dirty()
  let l:out = ['# Task Migration', '', 'Done ' . s:Today() . ': ' . len(l:pages) . ' task pages and ' . l:nact
        \ . ' meeting actions are now task headings in notes. Check them, then delete this page.', '', '## Moved'] + l:report
  call mkdir(s:Path('reports'), 'p')
  call s:WriteFile(l:out, s:Path('reports/task-migration.md'))
  call s:OpenPage(s:Path('reports/task-migration.md'))
  echom 'worknotes: migrated ' . len(l:pages) . ' task pages and ' . l:nact . ' meeting actions'
endfunction

" --- :WorknotesDuplicateTasks: the same open task in two notes of one hub --------

" Open task headings with the same text (case and links aside) twice in a
" project / area / resource - left by the migration before 0.70.0: a task
" page linked from a second meeting was filed again into Quick Capture
" (its heading a link to the deleted task page).
" Lists each copy (time logged, what its body holds) on
" reports/duplicate-tasks.md; deletes nothing.
function! s:DuplicateTasks() abort
  call s:CountTodos()
  let l:seen = {}   " hub<Tab>lower key -> [[rel, title, heading index, text], ...]
  for l:c in values(s:cache)
    let l:hub = matchstr(l:c[3], '\C^\%(projects\|areas\|resources\)/[^/]\+\ze/')
    if l:hub ==# '' || empty(get(l:c, 30, []))
      continue
    endif
    for l:t in l:c[30]
      let l:k = l:hub . "\t" . tolower(s:Visible(s:TaskKey(l:t[2])))
      let l:seen[l:k] = get(l:seen, l:k, []) + [[l:c[3], matchstr(l:c[4], '\C^#\s\+\zs.*'), l:t[0], l:t[2]]]
    endfor
  endfor
  call filter(l:seen, 'len(v:val) > 1')
  if empty(l:seen)
    echom 'worknotes: no duplicate tasks (no open task is in one project or area twice)'
    return
  endif
  let l:sessions = {}
  for [l:sess, l:tid] in s:TimeLog()
    let l:sessions[l:tid] = get(l:sessions, l:tid, 0) + 1
  endfor
  let l:out = ['# Duplicate Tasks', '', 'Open tasks that are in the same project or area twice'
        \ . ' (left by the task migration). Keep one copy and delete the other''s section. This page is'
        \ . ' not kept up to date: run `:WorknotesDuplicateTasks` again to check.']
  let l:hubs = {}
  for l:k in keys(l:seen)
    let l:hub = matchstr(l:k, '\C^[^\t]*')
    let l:hubs[l:hub] = get(l:hubs, l:hub, []) + [l:k]
  endfor
  let l:n = 0
  for l:hub in sort(keys(l:hubs))
    let l:out += ['', '## ' . s:PageHeading(s:Path(l:hub . '.md'), fnamemodify(l:hub, ':t'))]
    for l:k in sort(l:hubs[l:hub])
      let l:copies = sort(l:seen[l:k])
      let l:n += 1
      let l:out += ['', '### ' . s:Visible(s:TaskKey(l:copies[0][3]))]
      let l:taken = {}   " rel -> file lines of copies already listed
      for [l:rel, l:title, l:li, l:text] in l:copies
        " (the scan's index counts wrapped items as one line: find the
        " heading in the file, the next one with this text in that note)
        let l:lines = s:ReadLines(s:Path(l:rel))[0]
        let l:key = matchstr(l:k, '\C\t\zs.*')
        let l:i = -1
        for l:j in range(len(l:lines))
          if l:lines[l:j] =~# s:head_pat && index(get(l:taken, l:rel, []), l:j) < 0
                \ && tolower(s:Visible(s:TaskKey(substitute(substitute(l:lines[l:j], s:head_strip, '', ''), '\s\+$', '', '')))) ==# l:key
            let l:i = l:j
            break
          endif
        endfor
        if l:i < 0
          continue
        endif
        let l:taken[l:rel] = get(l:taken, l:rel, []) + [l:i]
        let l:body = filter(l:lines[l:i + 1 : s:HeadEnd(l:lines, l:i) - 1],
              \ 'v:val !~# ''^\s*$'' && v:val !~# s:rule_pat')
        let l:from = len(filter(copy(l:body), 'v:val =~# ''\C^- From \[\['''))
        let l:rest = len(l:body) - l:from
        let l:what = empty(l:body) ? 'empty' : l:rest == 0 ? 'only a From line'
              \ : l:rest . ' line' . (l:rest == 1 ? '' : 's') . ' of notes'
        let l:ns = get(l:sessions, s:Tid(l:rel, l:text), 0)
        call add(l:out, '- [[/' . fnamemodify(l:rel, ':r') . '|' . substitute(s:Visible(s:TaskKey(l:text)), '[][|]', '', 'g')
              \ . ']] in ' . l:title . ' (line ' . (l:i + 1) . '): ' . l:what . ', '
              \ . (l:ns ? l:ns . ' session' . (l:ns == 1 ? '' : 's') . ' logged' : 'no time logged'))
      endfor
    endfor
  endfor
  call mkdir(s:Path('reports'), 'p')
  call s:WriteFile(l:out + s:GenMarker(), s:Path('reports/duplicate-tasks.md'))
  call s:OpenPage(s:Path('reports/duplicate-tasks.md'))
  echom 'worknotes: ' . l:n . ' task' . (l:n == 1 ? '' : 's') . ' twice in one project or area'
endfunction

" ============================================================================
" === Commands, mappings, autocommands ===
" ============================================================================

command! WorknotesInit    call s:Init()
command! WorknotesMigrateTasks call s:MigrateTasks()
command! WorknotesDuplicateTasks call s:DuplicateTasks()
command! WorknotesTimeLog execute 'edit ' . fnameescape(s:TimeFile())
command! WorknotesArchive call s:Move(1)
command! WorknotesRestore call s:Move(0)
command! -nargs=* -complete=customlist,s:CompleteNew WorknotesNew call s:New(<f-args>)
command! -nargs=* WorknotesMeeting call s:SubPage('meeting', <f-args>)
command! -nargs=* WorknotesNote    call s:SubPage('note', <f-args>)
command! -nargs=* WorknotesStandard call s:SubPage('standard', <f-args>)
command! WorknotesFiles call s:OpenFolder()
command! WorknotesLink call s:Link()
command! WorknotesImport call s:Import()
command! WorknotesGroup call s:NewGroup()
command! WorknotesKeys call s:KeyHelp()
command! WorknotesSchedule call s:ScheduleTask()
command! -nargs=? WorknotesTimeReport call s:TimeReport(<q-args>)
command! -nargs=* -complete=customlist,s:CompleteSummary WorknotesSummary call s:Summary(<f-args>)
command! WorknotesPTO call s:OpenPage(s:EnsureHolidays())
command! WorknotesOnCall call s:OpenPage(s:EnsureOnCall())
command! WorknotesToolbar call s:ToggleBar()
command! WorknotesQuestions call s:GoQuestions()
command! WorknotesAgenda call s:GoAgenda()
command! WorknotesShared call s:SyncShared()
command! WorknotesRename call s:Rename()
command! WorknotesDelete call s:Delete()
command! -nargs=* WorknotesSearch call s:Search(<f-args>)
command! -nargs=* WorknotesTable call s:NewTable(<f-args>)
command! -bang -nargs=? WorknotesSortTable call s:SortTable(<bang>0 ? -1 : 0, <q-args>)
command! -nargs=1 -complete=customlist,s:AlignNames WorknotesAlignColumn call s:AlignTableColumn(<q-args>)
command! WorknotesShare call s:Share()
command! -range=% WorknotesRewrap call s:Rewrap(<line1>, <line2>)
command! WorknotesLinkArea call s:Link()

function! s:Toggle() abort
  call s:Move(!s:IsWikiFile('archive.md', expand('%:p')))
endfunction

nnoremap <silent> <Plug>(WorknotesArchiveToggle) :<C-u>call <SID>Toggle()<CR>
nnoremap <silent> <Plug>(WorknotesNew)           :<C-u>call <SID>New()<CR>
nnoremap <silent> <Plug>(WorknotesMeeting)       :<C-u>call <SID>SubPage('meeting')<CR>
nnoremap <silent> <Plug>(WorknotesNote)          :<C-u>call <SID>SubPage('note')<CR>
nnoremap <silent> <Plug>(WorknotesSeries)        :<C-u>call <SID>NewSeries()<CR>
nnoremap <silent> <Plug>(WorknotesDue)           :<C-u>call <SID>SetDue()<CR>
nnoremap <silent> <Plug>(WorknotesAction)        :<C-u>call <SID>NewAction()<CR>
nnoremap <silent> <Plug>(WorknotesCopyAI)        :<C-u>call <SID>CopyFor(0, 'a')<CR>
xnoremap <silent> <Plug>(WorknotesCopyAI)        :<C-u>call <SID>CopyFor(1, 'a')<CR>
nnoremap <silent> <Plug>(WorknotesCopyFormatted) :<C-u>call <SID>CopyFor(0, 't')<CR>
xnoremap <silent> <Plug>(WorknotesCopyFormatted) :<C-u>call <SID>CopyFor(1, 't')<CR>
nnoremap <silent> <Plug>(WorknotesCopyTable)     :<C-u>call <SID>CopyTable()<CR>
nnoremap <silent> <Plug>(WorknotesSortTable)     :<C-u>call <SID>SortTable(0, '')<CR>
nnoremap <silent> <Plug>(WorknotesAlignLeft)     :<C-u>call <SID>AlignTableColumn('left')<CR>
nnoremap <silent> <Plug>(WorknotesAlignCenter)   :<C-u>call <SID>AlignTableColumn('center')<CR>
nnoremap <silent> <Plug>(WorknotesAlignRight)    :<C-u>call <SID>AlignTableColumn('right')<CR>
nnoremap <silent> <Plug>(WorknotesNamesBack)     :<C-u>call <SID>PutNamesBack(1, line('$'))<CR>
xnoremap <silent> <Plug>(WorknotesNamesBack)     :<C-u>call <SID>PutNamesBack(line("'<"), line("'>"))<CR>
xnoremap <silent> <Plug>(WorknotesNote)          :<C-u>call <SID>NoteFromSelection()<CR>
nnoremap <silent> <Plug>(WorknotesFollow)        :<C-u>call <SID>Follow()<CR>
nnoremap <silent> <Plug>(WorknotesFiles)         :<C-u>call <SID>OpenFolder()<CR>
nnoremap <silent> <Plug>(WorknotesFollowAny)     :<C-u>call <SID>FollowAny()<CR>
nnoremap <silent> <Plug>(WorknotesFollowTodos)   :<C-u>call <SID>FollowTodos()<CR>
nnoremap <silent> <Plug>(WorknotesFollowTask)    :<C-u>call <SID>FollowTask()<CR>
nnoremap <silent> <Plug>(WorknotesFollowLine)    :<C-u>call <SID>FollowLine()<CR>
nnoremap <silent> <Plug>(WorknotesLinkArea)      :<C-u>call <SID>Link()<CR>
nnoremap <silent> <Plug>(WorknotesStandard)      :<C-u>call <SID>SubPage('standard')<CR>
nnoremap <silent> <Plug>(WorknotesImport)        :<C-u>call <SID>Import()<CR>
nnoremap <silent> <Plug>(WorknotesGroup)         :<C-u>call <SID>NewGroup()<CR>
nnoremap <silent> <Plug>(WorknotesKeys)          :<C-u>call <SID>KeyHelp()<CR>
nnoremap <silent> <Plug>(WorknotesSchedule)      :<C-u>call <SID>ScheduleTask()<CR>
nnoremap <silent> <Plug>(WorknotesUp)            :<C-u>call <SID>GoUp()<CR>
nnoremap <silent> <Plug>(WorknotesHome)          :<C-u>call <SID>GoPage('index.md')<CR>
nnoremap <silent> <Plug>(WorknotesTodos)         :<C-u>call <SID>GoPage('todos.md')<CR>
nnoremap <silent> <Plug>(WorknotesTimeReport)    :<C-u>call <SID>TimeReport()<CR>
nnoremap <silent> <Plug>(WorknotesSummary)       :<C-u>call <SID>Summary()<CR>
nnoremap <silent> <Plug>(WorknotesQuestions)     :<C-u>call <SID>GoQuestions()<CR>
nnoremap <silent> <Plug>(WorknotesPutLink)       :<C-u>call <SID>PutLink()<CR>
nnoremap <silent> <Plug>(WorknotesShared)        :<C-u>call <SID>SyncShared()<CR>
nnoremap <silent> <Plug>(WorknotesAgenda)        :<C-u>call <SID>GoAgenda()<CR>
nnoremap <silent> <Plug>(WorknotesPeople)        :<C-u>call <SID>GoPage('people.md')<CR>
nnoremap <silent> <Plug>(WorknotesJump)          :<C-u>call <SID>Jump()<CR>
nnoremap <silent> <Plug>(WorknotesNow)           :<C-u>call <SID>GoNow()<CR>
nnoremap <silent> <Plug>(WorknotesPasswords)     :<C-u>call <SID>Passwords()<CR>
nnoremap <silent> <Plug>(WorknotesGoArchive)     :<C-u>call <SID>GoFixed('archive.md', 'Archive')<CR>
nnoremap <silent> <Plug>(WorknotesGoSchedule)    :<C-u>call <SID>GoFixed('schedule.md', 'Schedule')<CR>
nnoremap <silent> <Plug>(WorknotesOnCall)        :<C-u>call <SID>OpenPage(<SID>EnsureOnCall())<CR>
nnoremap <silent> <Plug>(WorknotesPTO)           :<C-u>call <SID>OpenPage(<SID>EnsureHolidays())<CR>
nnoremap <silent> <Plug>(WorknotesCapture)       :<C-u>call <SID>Capture()<CR>
nnoremap <silent> <Plug>(WorknotesGoCapture)     :<C-u>call <SID>GoCapture()<CR>
nnoremap <silent> <Plug>(WorknotesReply)         :<C-u>call <SID>Reply()<CR>
nnoremap <silent> <Plug>(WorknotesRename)        :<C-u>call <SID>Rename()<CR>
nnoremap <silent> <Plug>(WorknotesChangeTime)    :<C-u>call <SID>ChangeTime()<CR>
nnoremap <silent> <Plug>(WorknotesDelete)        :<C-u>call <SID>Delete()<CR>
nnoremap <silent> <Plug>(WorknotesSearch)        :<C-u>call <SID>Search()<CR>
nnoremap <silent> <Plug>(WorknotesTable)         :<C-u>call <SID>NewTable()<CR>
nnoremap <silent> <Plug>(WorknotesFence)         :<C-u>call <SID>NewFence(0, 0)<CR>
xnoremap <silent> <Plug>(WorknotesFence)         :<C-u>call <SID>NewFence(line("'<"), line("'>"))<CR>
xnoremap <silent> <Plug>(WorknotesTable)         :<C-u>call <SID>TableFromSelection(line("'<"), line("'>"))<CR>
nnoremap <silent> <Plug>(WorknotesHints)         :<C-u>call <SID>Hints()<CR>
nnoremap <silent> <Plug>(WorknotesWriteIn)       :<C-u>call <SID>SectionHints()<CR>
nnoremap <silent> <Plug>(WorknotesSubsection)    :<C-u>call <SID>NewSubsection()<CR>
nnoremap <silent> <Plug>(WorknotesRewrap)        :<C-u>call <SID>Rewrap(1, line('$'))<CR>
xnoremap <silent> <Plug>(WorknotesRewrap)        :<C-u>call <SID>Rewrap(line("'<"), line("'>"))<CR>
nnoremap <silent> <Plug>(WorknotesShare)         :<C-u>call <SID>Share()<CR>
xnoremap <silent> <Plug>(WorknotesShare)         :<C-u>call <SID>Share(line("'<"), line("'>"))<CR>
nnoremap <silent> <Plug>(WorknotesNextMeeting)   :<C-u>call <SID>MeetingStep(1)<CR>
nnoremap <silent> <Plug>(WorknotesPrevMeeting)   :<C-u>call <SID>MeetingStep(-1)<CR>

" ============================================================================
" === Step 21: getting around (up, jump, now, next/previous meeting, capture) ===
" ============================================================================

" Title Case: every word capitalised except short joining words (not
" first or last); words that already have capitals inside (VPN, iPhone)
" and @names are kept as written.
let s:small_words = {'a': 1, 'an': 1, 'and': 1, 'as': 1, 'at': 1, 'but': 1, 'by': 1, 'for': 1,
      \ 'from': 1, 'in': 1, 'into': 1, 'nor': 1, 'of': 1, 'on': 1, 'or': 1, 'the': 1, 'to': 1,
      \ 'vs': 1, 'via': 1, 'with': 1}
function! s:TitleCase(text) abort
  let l:words = split(a:text, ' ', 1)
  let l:last = len(l:words) - 1
  for l:i in range(len(l:words))
    let l:w = l:words[l:i]
    if l:w =~# '^@' || l:w =~# '\C^.\+[A-Z]'
      continue
    elseif l:i > 0 && l:i < l:last && has_key(s:small_words, tolower(l:w))
      let l:words[l:i] = tolower(l:w)
    else
      let l:words[l:i] = substitute(l:w, '^\A*\zs\a', '\u&', '')
    endif
  endfor
  return join(l:words, ' ')
endfunction

" The page one level up from a wiki-relative path.
function! s:UpTarget(rel) abort
  let l:hub = matchstr(a:rel, '\C^\%(projects\|areas\|resources\)/[^/]\+\ze/')
  if l:hub !=# ''
    return l:hub . '.md'
  elseif a:rel =~# '\C^people/'
    return 'people.md'
  elseif a:rel =~# '\C^schedule/'
    return 'schedule.md'
  endif
  return a:rel ==# 'index.md' ? '' : 'index.md'
endfunction

" <Leader>gu: meeting/note/task -> its project or area -> dashboard.
function! s:GoUp() abort
  let l:file = expand('%:p')
  let l:target = s:UpTarget(s:InWiki(l:file) ? s:RelOf(l:file) : '')
  if l:target ==# ''
    echom 'worknotes: already at the dashboard'
    return
  endif
  call s:OpenPage(s:Path(l:target))
endfunction

" <Leader>gh / gt / gp: dashboard, All Todos, People.
function! s:GoPage(rel) abort
  if a:rel ==# 'todos.md'
    call s:RefreshTodos(1)
  endif
  call s:OpenPage(s:Path(a:rel))
endfunction

" ]m / [m on a meeting page: the next / previous meeting of its series, or
" of its project or area for a one-off meeting (by date).
function! s:MeetingStep(dir) abort
  let l:rel = s:RelOf(expand('%:p'))
  if s:PageKind(l:rel) !=# 'meeting'
    return s:Err('open a meeting page first')
  endif
  let l:series = s:MeetingMeta(getline(1, '$'))[1]
  if l:series !=# ''
    let l:list = map(s:Occurrences(l:series . '.md'), 'v:val[1]')
  else
    let l:hub = matchstr(l:rel, '\C^[^/]\+/[^/]\+')
    let l:list = sort(map(globpath(s:Path(l:hub), 'meetings/*.md', 0, 1),
          \ 'l:hub . "/meetings/" . fnamemodify(v:val, ":t")'))
  endif
  let l:i = index(l:list, l:rel)
  let l:j = l:i < 0 ? -1 : l:i + a:dir
  if l:j < 0 || l:j >= len(l:list)
    echom 'worknotes: no ' . (a:dir > 0 ? 'later' : 'earlier') . ' meeting'
        \ . (l:series !=# '' ? ' in this series' : '')
    return
  endif
  call s:OpenPage(s:Path(l:list[l:j]))
endfunction

" Every page to jump to: [[label, rel], ...] - projects, areas, resources,
" @people, the generated lists, then series, notes, tasks (Title . Hub) and
" meetings newest first. Rebuilt once per scan generation.
let s:jumpmemo = [-1, []]
function! s:JumpCandidates() abort
  call s:CountTodos()
  if s:jumpmemo[0] == s:gen
    return s:jumpmemo[1]
  endif
  let l:fixed = {'index.md': 'Dashboard', 'todos.md': 'All Todos', 'people.md': 'People',
        \ 'schedule.md': 'Schedule', 'archive.md': 'Archive', 'agenda.md': 'Agenda',
        \ 'capture.md': 'Capture', 'questions.md': 'All Questions', 'pto.md': 'PTO', 'oncall.md': 'On Call'}
  let l:rows = []
  for [l:rel, l:label] in items(l:fixed)
    if filereadable(s:Path(l:rel))
      call add(l:rows, ['0', l:label, l:rel])
    endif
  endfor
  let l:hubs = {}
  for l:c in values(s:cache)
    let l:rel = l:c[3]
    let l:kind = s:PageKind(l:rel)
    let l:title = matchstr(l:c[4], '\C^#\s\+\zs.*')
    let l:title = l:title ==# '' ? fnamemodify(l:rel, ':t:r') : l:title
    if has_key(l:fixed, l:rel)
      continue
    elseif l:kind =~# '\C^\%(project\|area\|resource\)$' || l:rel ==# 'resources/worknotes-guide.md'
      let l:hubs[fnamemodify(l:rel, ':r')] = l:title
      call add(l:rows, ['1', l:title, l:rel])
    elseif l:kind ==# 'person'
      call add(l:rows, ['2', '@' . l:title, l:rel])
    elseif l:kind =~# '\C^\%(series\|note\|task\)$'
      call add(l:rows, ['3', l:title, l:rel])
    elseif l:kind ==# 'meeting'
      call add(l:rows, ['4', l:title, l:rel, s:PageDate(l:c)])
    endif
  endfor
  let l:out = []
  let l:seen = {}
  for l:r in sort(l:rows, {a, b -> a[0] !=# b[0] ? (a[0] ># b[0] ? 1 : -1)
        \ : a[0] ==# '4' && a[3] !=# b[3] ? (a[3] <# b[3] ? 1 : -1)
        \ : tolower(a[1]) ==# tolower(b[1]) ? 0 : tolower(a[1]) ># tolower(b[1]) ? 1 : -1})
    let l:label = l:r[1]
    let l:hub = matchstr(l:r[2], '\C^[^/]\+/[^/]\+\ze/')
    if l:r[0] >=# '3' && l:hub !=# ''
      let l:label .= s:dot . get(l:hubs, l:hub, fnamemodify(l:hub, ':t'))
    endif
    if has_key(l:seen, l:label)
      let l:label .= ' (' . fnamemodify(l:r[2], ':r') . ')'
    endif
    let l:seen[l:label] = 1
    call add(l:out, [l:label, l:r[2]])
  endfor
  let s:jumpmemo = [s:gen, l:out]
  return l:out
endfunction

" Candidates whose label holds every typed word (any order, any case).
function! s:JumpMatches(text) abort
  let l:words = split(tolower(a:text))
  let l:out = []
  for l:c in s:JumpCandidates()
    let l:low = tolower(l:c[0])
    if empty(filter(copy(l:words), 'stridx(l:low, v:val) < 0'))
      call add(l:out, l:c)
    endif
  endfor
  return l:out
endfunction

function! s:JumpComplete(lead, line, pos) abort
  return map(s:JumpMatches(a:lead), 'v:val[0]')
endfunction

" The pages a typed text names: an exact label (any case) wins; else every
" match - but a single project, area or resource among them wins over its
" own meetings, notes and tasks (their labels all carry its name).
function! s:JumpResolve(text) abort
  let l:exact = filter(copy(s:JumpCandidates()), 'v:val[0] ==? a:text')
  let l:rels = map(empty(l:exact) ? s:JumpMatches(a:text) : l:exact, 'v:val[1]')
  if len(l:rels) > 1
    let l:hubs = filter(copy(l:rels), 'v:val =~# ''\C^\%(projects\|areas\|resources\)/[^/]\+\.md$''')
    if len(l:hubs) == 1
      return l:hubs
    endif
  endif
  return l:rels
endfunction

" <Leader>e: jump to any page by name (Tab completes).
function! s:Jump() abort
  call inputsave()
  let l:text = input('Go to page (Tab completes): ', '', 'customlist,' . s:sid . 'JumpComplete')
  call inputrestore()
  redraw
  let l:text = substitute(l:text, '^\s\+\|\s\+$', '', 'g')
  if l:text ==# ''
    return
  endif
  let l:rels = s:JumpResolve(l:text)
  if empty(l:rels)
    return s:Err('no page matches "' . l:text . '"')
  endif
  if len(l:rels) > 1
    let l:labels = map(filter(copy(s:JumpCandidates()), 'index(l:rels, v:val[1]) >= 0'), 'v:val[0]')[: 29]
    let l:n = inputlist(['Pages matching "' . l:text . '":']
          \ + map(copy(l:labels), '(v:key + 1) . ". " . v:val'))
    redraw
    if l:n < 1 || l:n > len(l:labels)
      return
    endif
    let l:rels = [s:JumpResolve(l:labels[l:n - 1])[0]]
  endif
  call s:OpenPage(s:Path(l:rels[0]))
endfunction

" The time now, HH:MM (g:worknotes_now fakes it for tests).
function! s:Now() abort
  return exists('g:worknotes_now') ? g:worknotes_now : strftime('%H:%M')
endfunction

" The meeting or open task of a:rows (Today rows) that is on at a:now (the
" one that started last; same start: a meeting, else the first by title),
" unless the next starts within 10 minutes. '' if neither.
function! s:NowMeeting(rows, now) abort
  let l:timed = filter(copy(a:rows), 'v:val[0] !=# "" && (len(v:val) <= 4 || v:val[1][1] =~# "[ .oO]")')
  call map(l:timed, '[v:val[0][0 : 4] . (len(v:val) > 4) . tolower(s:Visible(v:val[1])), v:val[0], v:val[2]]')
  call sort(l:timed, {a, b -> a[0] ==# b[0] ? 0 : a[0] ># b[0] ? 1 : -1})
  let l:mins = s:Minutes(a:now)
  let l:on = ''
  let l:last = -1
  for [l:key, l:span, l:rel] in l:timed
    let [l:a, l:b] = s:SpanMins(l:span)
    if l:a <= l:mins
      if l:b > l:mins && l:a > l:last
        let [l:on, l:last] = [l:rel, l:a]
      endif
    elseif l:a - l:mins <= 10
      return l:rel
    else
      break
    endif
  endfor
  return l:on
endfunction

" Free time from a:now: [start, end, what comes next ('' = end of day)].
" Start: now to the quarter hour, not before something that ended since.
" End: the next thing today, else the end of the day (2 hours on when the
" day is over).
function! s:FreeTime(rows, now) abort
  let l:mins = s:Minutes(a:now)
  let l:start = l:mins / 15 * 15
  let [l:next, l:what] = [-1, '']
  for l:r in a:rows
    if l:r[0] ==# ''
      continue
    endif
    let [l:a, l:b] = s:SpanMins(l:r[0])
    if l:b > l:start && l:b <= l:mins
      let l:start = l:b
    endif
    if l:a > l:mins && (l:next < 0 || l:a < l:next)
      let [l:next, l:what] = [l:a, s:Visible(substitute(l:r[1], '\C^\[.\] ', '', ''))]
    endif
  endfor
  if l:next < 0
    let l:dayend = s:Minutes(get(g:, 'worknotes_day', ['08:00', '17:00'])[1])
    let l:next = l:mins < l:dayend ? l:dayend : min([l:start + 120, 1439])
  endif
  return [l:start, l:next, l:what]
endfunction

function! s:HHMM(mins) abort
  return printf('%02d:%02d', a:mins / 60, a:mins % 60)
endfunction

" <Leader>gn: open the meeting or task on now (or next); with nothing on,
" pick task(s) to work on now (s:NowPick).
function! s:GoNow() abort
  call s:CountTodos()
  let l:rows = s:TodayRows()
  let l:rel = s:NowMeeting(l:rows, s:Now())
  if l:rel ==# ''
    return s:NowPick(l:rows)
  elseif stridx(l:rel, "\t") >= 0
    " A task's session: its id is 'note rel<Tab>key' - go to the heading.
    return s:GoToTask(s:Path(s:TidRel(l:rel)), s:TidKey(l:rel))
  endif
  call mkdir(fnamemodify(s:Path(l:rel), ':h'), 'p')
  call s:OpenPage(s:Path(l:rel))
  if s:PageKind(l:rel) ==# 'meeting'
    call s:NotesEnd()
  endif
endfunction

" --- the "nothing on now" picker ------------------------------------------------

" Your open top-level tasks from All Todos (My Tasks), in its order:
" {'head': text} for group / project lines, else {'show', 'text', 'src',
" 'hub'} (text as in its note, src the note without .md).
function! s:PickTasks() abort
  let l:out = []
  let [l:group, l:hub, l:hubrel, l:in, l:shown] = ['', '', '', 0, {}]
  " All Todos' lines, rebuilt only when a page changed since.
  let l:titles = s:DashboardTitles()
  let l:sig = s:gen . string(l:titles)
  if l:sig ==# s:todos_sig[0] && exists('s:page')
    let s:pick_page = [l:sig, s:page]
  elseif l:sig !=# get(s:, 'pick_page', [''])[0]
    let s:pick_page = [l:sig, s:TodosPage(l:titles)]
  endif
  for l:line in s:pick_page[1]
    if l:line =~# '\C^## '
      let [l:group, l:in] = [toupper(matchstr(l:line, '\C^##\s\+\zs.*')), 0]
    elseif l:line =~# '\C^### '
      let l:hubrel = matchstr(l:line, '\C^### \[\[\zs[^]|]\+')
      let l:hub = matchstr(l:line, '\C^### \[\[[^]|]*|\zs[^]]*')
      let l:in = 0
    elseif l:line =~# '\C^#### '
      let l:in = l:line =~# '\C^#### My Tasks'
    elseif l:in && l:line =~# '\C^- \[[ .oO]\] ' && l:hubrel !=# fnamemodify(s:capture_rel, ':r')
      let l:m = matchlist(l:line, '\C^- \[.\] \(.\{-}\) \[\[/\([^]|]\+\)|[^]]*\]\]$')
      let l:text = empty(l:m) ? substitute(l:line, s:checkbox_pat, '', '') : l:m[1]
      for l:h in [l:group, l:hub]
        if !has_key(l:shown, l:group . '/' . l:h)
          let l:shown[l:group . '/' . l:h] = 1
          call add(l:out, {'head': l:h, 'top': l:h ==# l:group})
        endif
      endfor
      call add(l:out, {'show': s:Visible(l:text), 'text': s:StripProgress(l:text),
            \ 'src': empty(l:m) ? l:hubrel : l:m[2], 'hub': l:hub})
    endif
  endfor
  return l:out
endfunction

" With nothing on now: a popup to pick task(s) - type labels to mark
" (again to unmark), Space marks the chosen line, / filters, Enter goes on
" with the marked ones (or the chosen one) - then the time popup
" (s:TimePop: start, how long). Each task logs the session; the first opens.
function! s:NowPick(rows) abort
  if !exists('*popup_create')
    return s:Err('nothing on now (picking a task needs Vim 8.2 or newer)')
  endif
  let l:free = s:FreeTime(a:rows, s:Now())
  let l:items = s:PickTasks()
  let l:tasks = filter(range(len(l:items)), '!has_key(l:items[v:val], "head")')
  if empty(l:tasks)
    return s:Err('nothing on now, and no open tasks to pick')
  endif
  let l:labels = s:HintLabels(len(l:tasks))
  for l:i in range(len(l:tasks))
    let l:items[l:tasks[l:i]].label = l:labels[l:i]
  endfor
  for [l:t, l:h] in [['WorknotesKeyLetter', 'WorknotesKeyLetter'], ['WorknotesKeyHead', 'WorknotesKeyHead'],
        \ ['WorknotesPickWarn', 'WorknotesLunch']]
    if empty(prop_type_get(l:t))
      call prop_type_add(l:t, {'highlight': l:h})
    endif
  endfor
  highlight default WorknotesKeyLetter cterm=bold,underline gui=bold,underline
  highlight default WorknotesKeyHead cterm=bold gui=bold
  highlight default link WorknotesLunch markdownH2
  let s:np = {'stage': 'task', 'items': l:items, 'marks': {}, 'typed': '', 'filter': '', 'filtering': 0,
        \ 'sel': 0, 'free': l:free, 'vis': []}
  call s:NowPickOpen()
endfunction

" (Again after BS on the time popup's Start: marks and filter kept.)
function! s:NowPickOpen() abort
  let s:np.typed = ''
  let s:np.id = popup_create([''], {'border': [], 'padding': [0, 1, 0, 1], 'pos': 'center', 'mapping': 0,
        \ 'cursorline': 1, 'highlight': 'Normal', 'borderhighlight': ['Normal'], 'minwidth': 60,
        \ 'maxheight': max([8, &lines - 4]), 'filter': function('s:NowPickFilter')})
  call s:NowPickDraw()
endfunction

function! s:NowPickTitle() abort
  let [l:a, l:b, l:what] = s:np.free
  let l:n = len(s:np.marks)
  return ' Nothing on now - ' . s:Now() . '. Free ' . s:HHMM(l:a) . '-' . s:HHMM(l:b)
        \ . (l:what ==# '' ? '' : ' (' . l:what . ' next)') . (l:n ? ' - ' . l:n . ' marked' : '') . ' '
endfunction

function! s:NowPickDraw() abort
  let l:buf = winbufnr(s:np.id)
  let l:lines = []
  let l:props = []
  call popup_setoptions(s:np.id, {'title': s:NowPickTitle()})
  let l:words = split(tolower(s:np.filter))
  let l:keep = []
  for l:it in s:np.items
    if has_key(l:it, 'head')
      call add(l:keep, 0)
    else
      let l:hay = tolower(l:it.show . ' ' . l:it.hub)
      call add(l:keep, empty(filter(copy(l:words), 'stridx(l:hay, v:val) < 0')))
    endif
  endfor
  if s:np.filtering || s:np.filter !=# ''
    call extend(l:lines, ['  Filter: /' . s:np.filter . (s:np.filtering ? '_' : ''), ''])
  endif
  let s:np.vis = []
  for l:i in range(len(s:np.items))
    let l:it = s:np.items[l:i]
    if has_key(l:it, 'head')
      " A heading only when something under it is shown.
      let l:any = 0
      let l:k = l:i + 1
      while l:k < len(s:np.items) && !(has_key(s:np.items[l:k], 'head') && (s:np.items[l:k].top || !l:it.top))
        let l:any = l:any || l:keep[l:k]
        let l:k += 1
      endwhile
      if l:any
        call add(l:lines, (l:it.top ? '' : '  ') . l:it.head)
        call add(l:props, [len(l:lines), 1, len(l:lines[-1]), 'WorknotesKeyHead'])
      endif
    elseif l:keep[l:i]
      call add(l:lines, '  ' . (has_key(s:np.marks, l:i) ? '*' : ' ') . ' ' . printf('%-2s', l:it.label) . '  ' . l:it.show)
      call add(l:props, [len(l:lines), 5, len(l:it.label), 'WorknotesKeyLetter'])
      call add(s:np.vis, [l:i, len(l:lines)])
    endif
  endfor
  if empty(s:np.vis)
    call add(l:lines, '  (no task matches "' . s:np.filter . '")')
  endif
  let s:np.sel = empty(s:np.vis) ? 0 : min([max([0, s:np.sel]), len(s:np.vis) - 1])
  let l:row = empty(s:np.vis) ? 1 : s:np.vis[s:np.sel][1]
  call popup_settext(s:np.id, l:lines)
  for [l:lnum, l:col, l:len, l:type] in l:props
    if l:len > 0
      call prop_add(l:lnum, l:col, {'type': l:type, 'length': l:len, 'bufnr': l:buf})
    endif
  endfor
  call win_execute(s:np.id, 'call cursor(' . l:row . ', 1)')
endfunction

function! s:NowPickFilter(id, key) abort
  let l:k = a:key
  if l:k[0] ==# "\x80" && l:k !=# "\<BS>" && l:k !=# "\<Up>" && l:k !=# "\<Down>" && l:k !=# "\<S-Tab>"
    return 0   " Vim's own internal keys (mouse, focus, ...)
  endif
  let l:n = len(s:np.vis)
  if l:k ==# "\<Down>" || l:k ==# "\<C-n>" || l:k ==# "\<Tab>"
    let s:np.sel = (s:np.sel + 1) % max([1, l:n])
  elseif l:k ==# "\<Up>" || l:k ==# "\<C-p>" || l:k ==# "\<S-Tab>"
    let s:np.sel = (s:np.sel - 1 + max([1, l:n])) % max([1, l:n])
  elseif s:np.filtering
    if l:k ==# "\<Esc>" || l:k ==# "\<C-c>"
      let [s:np.filter, s:np.filtering] = ['', 0]
    elseif l:k ==# "\<CR>"
      let s:np.filtering = 0
    elseif l:k ==# "\<BS>" || l:k ==# "\<C-h>"
      if s:np.filter ==# ''
        let s:np.filtering = 0
      endif
      let s:np.filter = strcharpart(s:np.filter, 0, strchars(s:np.filter) - 1)
    elseif l:k ==# "\<C-u>"
      let s:np.filter = ''
    elseif l:k =~# '^\p$'
      let s:np.filter .= l:k
      let s:np.sel = 0
    endif
  elseif l:k ==# "\<Esc>" || l:k ==# "\<C-c>"
    call popup_close(a:id)
    return 1
  else
    if l:k ==# '/'
      let [s:np.filtering, s:np.typed] = [1, '']
    elseif l:k ==# ' ' && !empty(s:np.vis)
      call s:NowPickMark(s:np.vis[s:np.sel][0])
    elseif l:k ==# "\<CR>" && !empty(s:np.vis)
      let l:chosen = empty(s:np.marks) ? [s:np.vis[s:np.sel][0]] : sort(map(keys(s:np.marks), 'str2nr(v:val)'), 'n')
      call popup_close(a:id)
      let l:tids = map(copy(l:chosen), 's:Tid(s:np.items[v:val].src . ".md", s:np.items[v:val].text)')
      call s:TimePop(l:tids, s:np.items[l:chosen[0]].show, '', {'back': function('s:NowPickOpen'), 'go': 1})
      return 1
    elseif l:k =~# '^\l$'
      let s:np.typed .= l:k
      let l:hit = filter(copy(s:np.vis), 's:np.items[v:val[0]].label ==# s:np.typed')
      if !empty(l:hit)
        call s:NowPickMark(l:hit[0][0])
        let s:np.typed = ''
      elseif empty(filter(copy(s:np.vis), 'stridx(s:np.items[v:val[0]].label, s:np.typed) == 0'))
        let s:np.typed = ''
      endif
    endif
  endif
  call s:NowPickDraw()
  return 1
endfunction

function! s:NowPickMark(i) abort
  if has_key(s:np.marks, a:i)
    call remove(s:np.marks, a:i)
  else
    let s:np.marks[a:i] = 1
  endif
endfunction

" --- the time popup: when a task's session starts, and how long it is -----------
" One popup for a new session (<Leader>nt, the gn picker) and for changing
" one (<Leader>ct): Start (from the end of the last thing today up to now,
" every quarter hour), then Length (every quarter hour up to the next thing).
" Labels or Enter pick, a digit types a time (14:30, 14:30-15:30, 14:30
" 45m), BS goes back a step, Esc cancels. A clash is shown and it stays open.

" Today's rows without the session being changed and its bundle mates (the
" tasks logging exactly span a:old; '' = none).
function! s:RowsBut(rows, old) abort
  return a:old ==# '' ? a:rows : filter(copy(a:rows), '!(len(v:val) > 4 && s:FullSpan(v:val[0]) ==# a:old)')
endfunction

" Start choices (minutes): the end of the last thing in a:rows that ended by
" a:by (none: the start of the workday, not after a:by), every quarter hour
" after it, and a:upto; none inside a meeting. Never empty.
function! s:StartChoices(rows, by, upto) abort
  let l:from = min([s:Minutes(get(g:, 'worknotes_day', ['08:00', '17:00'])[0]), a:by])
  let [l:last, l:meet] = [-1, []]
  for l:r in a:rows
    if l:r[0] ==# ''
      continue
    endif
    let l:m = s:SpanMins(l:r[0])
    if l:m[1] <= a:by && l:m[1] > l:last
      let l:last = l:m[1]
    endif
    if len(l:r) <= 4
      call add(l:meet, l:m)
    endif
  endfor
  let l:from = l:last >= 0 ? l:last : l:from
  let l:all = [l:from] + (a:upto - 1 >= (l:from / 15 + 1) * 15 ? range((l:from / 15 + 1) * 15, a:upto - 1, 15) : [])
        \ + (a:upto > l:from ? [a:upto] : [])
  let l:out = []
  for l:t in l:all
    if empty(filter(copy(l:meet), 'v:val[0] <= l:t && l:t < v:val[1]'))
      call add(l:out, l:t)
    endif
  endfor
  return empty(l:out) ? [a:upto] : l:out
endfunction

" End choices from start a:a: [[every quarter hour from 5 minutes after it
" up to the next thing in a:rows (else the end of the day; 2 hours on when
" it is over)],
" what comes next ('' = the end of the day)].
function! s:EndChoices(rows, a) abort
  let [l:next, l:what] = [-1, '']
  for l:r in a:rows
    if l:r[0] !=# ''
      let l:s = s:SpanMins(l:r[0])[0]
      if l:s > a:a && (l:next < 0 || l:s < l:next)
        let [l:next, l:what] = [l:s, s:Visible(substitute(l:r[1], '\C^\[.\] ', '', ''))]
      endif
    endif
  endfor
  if l:next < 0
    let l:dayend = s:Minutes(get(g:, 'worknotes_day', ['08:00', '17:00'])[1])
    let l:next = a:a < l:dayend ? l:dayend : min([a:a + 120, 1439])
  endif
  let l:first = (a:a + 19) / 15 * 15   " the first quarter hour 5 minutes on
  return [(l:next - 1 >= l:first ? range(l:first, l:next - 1, 15) : []) + [l:next], l:what]
endfunction

" What span a:span (today) of the tasks a:tids would clash with, in a:rows:
" 'Title HH:MM-HH:MM', '' if nothing (as s:Clash). With a:trim a task
" session running across the start does not count: it ends there.
function! s:ClashIn(rows, span, tids, trim) abort
  let [l:a, l:b] = s:SpanMins(a:span)
  for l:r in a:rows
    if l:r[0] ==# ''
      continue
    endif
    let l:own = index(a:tids, l:r[2]) >= 0
    if l:own && s:FullSpan(l:r[0]) ==# a:span
      return 'itself (already logged)'
    endif
    let [l:c, l:d] = s:SpanMins(l:r[0])
    if len(l:r) > 4 && !l:own && (s:FullSpan(l:r[0]) ==# a:span || (a:trim && l:c < l:a && l:a < l:d))
      continue
    endif
    if l:a < l:d && l:c < l:b
      return s:Visible(substitute(l:r[1], '\C^\[.\] ', '', '')) . ' ' . s:FullSpan(l:r[0])
    endif
  endfor
  return ''
endfunction

" Open the popup for tasks a:tids (shown as a:title). a:old: the session
" being changed ('HH:MM-HH:MM'), '' for a new one. a:opts: 'back' (a
" Funcref BS calls on the Start step), 'go' (1: open the first task after).
function! s:TimePop(tids, title, old, opts) abort
  call s:CountTodos()
  let l:rows = s:RowsBut(s:TodayRows(), a:old)
  let l:now = s:Minutes(s:Now()) / 5 * 5
  if a:old ==# ''
    let l:starts = s:StartChoices(l:rows, l:now, l:now)
    let l:sel = len(l:starts) - 1
  else
    let l:os = s:SpanMins(a:old)[0]
    let l:starts = s:StartChoices(l:rows, l:os, max([l:now, l:os]))
    let l:starts = uniq(sort(l:starts + [l:os], 'n'))
    let l:sel = index(l:starts, l:os)
  endif
  for [l:t, l:h] in [['WorknotesKeyLetter', 'WorknotesKeyLetter'], ['WorknotesPickWarn', 'WorknotesLunch']]
    if empty(prop_type_get(l:t))
      call prop_type_add(l:t, {'highlight': l:h})
    endif
  endfor
  highlight default WorknotesKeyLetter cterm=bold,underline gui=bold,underline
  highlight default link WorknotesLunch markdownH2
  let s:tp = {'tids': a:tids, 'title': a:title, 'old': a:old, 'rows': l:rows, 'now': l:now,
        \ 'stage': 'start', 'starts': l:starts, 'ends': [], 'what': '', 'start': -1, 'sel': l:sel,
        \ 'typed': '', 'typing': 0, 'field': '', 'err': '', 'back': get(a:opts, 'back', 0), 'go': get(a:opts, 'go', 0)}
  let s:tp.id = popup_create([''], {'border': [], 'padding': [0, 1, 0, 1], 'pos': 'center', 'mapping': 0,
        \ 'cursorline': 1, 'highlight': 'Normal', 'borderhighlight': ['Normal'], 'minwidth': 60,
        \ 'maxheight': max([8, &lines - 4]), 'filter': function('s:TimePopFilter')})
  call s:TimePopDraw()
endfunction

function! s:TimePopDraw() abort
  let l:buf = winbufnr(s:tp.id)
  let [l:lines, l:props] = [[], []]
  let l:n = len(s:tp.tids)
  let l:what = (l:n == 1 ? s:tp.title : l:n . ' tasks') . (s:tp.old ==# '' ? '' : ' (was ' . s:tp.old . ')')
  if s:tp.err !=# ''
    call extend(l:lines, ['  ' . s:tp.err, ''])
    call add(l:props, [1, 3, len(s:tp.err), 'WorknotesPickWarn'])
  endif
  let l:lunch = s:Lunch()
  if s:tp.typing
    call popup_setoptions(s:tp.id, {'title': ' ' . l:what . ' - type the time, Enter logs it, Esc back '})
    call extend(l:lines, ['  Time: ' . s:tp.field . '_', '', '  14:30, 14:30-15:30 or 14:30 45m'])
    let l:row = len(l:lines) - 2
  elseif s:tp.stage ==# 'start'
    call popup_setoptions(s:tp.id, {'title': ' ' . l:what . ' - start at? Enter = '
          \ . s:HHMM(s:tp.starts[s:tp.sel]) . ', a digit types a time, Esc cancels '})
    let l:labels = s:HintLabels(len(s:tp.starts))
    let l:top = len(l:lines)
    for l:i in range(len(s:tp.starts))
      let l:t = s:tp.starts[l:i]
      let l:notes = (l:t == s:tp.now ? '  (now)' : '') . (s:tp.old !=# '' && l:t == s:SpanMins(s:tp.old)[0] ? '  (was)' : '')
      let l:warn = l:t >= l:lunch[0] && l:t < l:lunch[1]
      call add(l:lines, printf('  %-2s  %s', l:labels[l:i], s:HHMM(l:t)) . (l:warn ? '  (lunch)' : '') . l:notes)
      call add(l:props, [len(l:lines), 3, len(l:labels[l:i]), 'WorknotesKeyLetter'])
      if l:warn
        call add(l:props, [len(l:lines), 11, 9, 'WorknotesPickWarn'])
      endif
    endfor
    let l:row = l:top + s:tp.sel + 1
  else
    let l:a = s:tp.start
    call popup_setoptions(s:tp.id, {'title': ' ' . l:what . ' - from ' . s:HHMM(l:a)
          \ . ' - Enter = ' . s:FmtMins(s:tp.ends[s:tp.sel] - l:a) . ', BS back, Esc cancels '})
    let l:labels = s:HintLabels(len(s:tp.ends))
    let l:top = len(l:lines)
    for l:i in range(len(s:tp.ends))
      let l:e = s:tp.ends[l:i]
      let [l:notes, l:warn] = ['', 0]
      if l:e > l:lunch[0] && l:a < l:lunch[1]
        let [l:notes, l:warn] = [l:notes . ' (lunch)', 1]
      endif
      if l:n > 1 && (l:e - l:a) * 1.0 / l:n < 5
        let [l:notes, l:warn] = [l:notes . ' (under 5m each)', 1]
      endif
      let l:tail = (s:tp.old !=# '' && s:HHMM(l:a) . '-' . s:HHMM(l:e) ==# s:tp.old ? '   (was)' : '')
            \ . (l:i == len(s:tp.ends) - 1 && s:tp.what !=# '' ? '   (' . s:tp.what . ' next)' : '')
      call add(l:lines, printf('  %-2s  %-7s to %s', l:labels[l:i], s:FmtMins(l:e - l:a), s:HHMM(l:e)) . l:notes . l:tail)
      call add(l:props, [len(l:lines), 3, len(l:labels[l:i]), 'WorknotesKeyLetter'])
      if l:warn
        call add(l:props, [len(l:lines), 7, len(l:lines[-1]) - 6 - len(l:tail), 'WorknotesPickWarn'])
      endif
    endfor
    let l:row = l:top + s:tp.sel + 1
  endif
  call popup_settext(s:tp.id, l:lines)
  for [l:lnum, l:col, l:len, l:type] in l:props
    if l:len > 0
      call prop_add(l:lnum, l:col, {'type': l:type, 'length': l:len, 'bufnr': l:buf})
    endif
  endfor
  call win_execute(s:tp.id, 'call cursor(' . l:row . ', 1)')
endfunction

" Start a:i picked: on to Length (the old end chosen when changing).
function! s:TimePopStart(i) abort
  let s:tp.start = s:tp.starts[a:i]
  let [s:tp.ends, s:tp.what] = s:EndChoices(s:tp.rows, s:tp.start)
  let l:oe = s:tp.old ==# '' ? -1 : s:SpanMins(s:tp.old)[1]
  if l:oe > s:tp.start && l:oe <= s:tp.ends[-1]
    let s:tp.ends = uniq(sort(s:tp.ends + [l:oe], 'n'))
  endif
  let l:was = index(s:tp.ends, l:oe)
  let [s:tp.stage, s:tp.sel, s:tp.typed, s:tp.err] = ['len', l:was >= 0 ? l:was : len(s:tp.ends) - 1, '', '']
endfunction

" Log span a:span unless it clashes (then say so and stay open).
function! s:TimePopTry(span) abort
  if s:tp.old ==# a:span
    call popup_close(s:tp.id)
    return 1
  endif
  let l:clash = s:ClashIn(s:tp.rows, a:span, s:tp.tids, s:tp.old ==# '')
  if l:clash !=# ''
    let s:tp.err = 'clashes with ' . l:clash
    call s:TimePopDraw()
    return 1
  endif
  call popup_close(s:tp.id)
  let s:tp.span = a:span
  call timer_start(0, {-> s:TimePopDone()})
  return 1
endfunction

function! s:TimePopFilter(id, key) abort
  let l:k = a:key
  if l:k[0] ==# "\x80" && l:k !=# "\<BS>" && l:k !=# "\<Up>" && l:k !=# "\<Down>" && l:k !=# "\<S-Tab>"
    return 0   " Vim's own internal keys (mouse, focus, ...)
  endif
  if s:tp.typing
    if l:k ==# "\<Esc>" || l:k ==# "\<C-c>"
      let [s:tp.typing, s:tp.err] = [0, '']
    elseif l:k ==# "\<CR>"
      let l:span = s:NormSpan(s:tp.field)
      if l:span ==# ''
        let s:tp.err = 'not a time: ' . s:tp.field
      else
        return s:TimePopTry(s:FullSpan(l:span))
      endif
    elseif l:k ==# "\<BS>" || l:k ==# "\<C-h>"
      let s:tp.field = strcharpart(s:tp.field, 0, strchars(s:tp.field) - 1)
      let s:tp.typing = s:tp.field !=# ''
    elseif l:k ==# "\<C-u>"
      let s:tp.field = ''
    elseif l:k =~# '^[0-9:hmto +-]$'
      let s:tp.field .= l:k
    endif
    call s:TimePopDraw()
    return 1
  endif
  let l:list = s:tp.stage ==# 'start' ? s:tp.starts : s:tp.ends
  let l:n = max([1, len(l:list)])
  if l:k ==# "\<Down>" || l:k ==# "\<C-n>" || l:k ==# "\<Tab>"
    let s:tp.sel = (s:tp.sel + 1) % l:n
  elseif l:k ==# "\<Up>" || l:k ==# "\<C-p>" || l:k ==# "\<S-Tab>"
    let s:tp.sel = (s:tp.sel - 1 + l:n) % l:n
  elseif l:k ==# "\<Esc>" || l:k ==# "\<C-c>"
    call popup_close(a:id)
    return 1
  elseif l:k =~# '^\d$'
    let [s:tp.typing, s:tp.field, s:tp.err] = [1, l:k, '']
  elseif l:k ==# "\<BS>"
    if s:tp.stage ==# 'len'
      let [s:tp.stage, s:tp.sel, s:tp.typed, s:tp.err] = ['start', index(s:tp.starts, s:tp.start), '', '']
    elseif type(s:tp.back) == v:t_func
      call popup_close(a:id)
      call call(s:tp.back, [])
      return 1
    endif
  elseif l:k ==# "\<CR>" || l:k =~# '^\l$'
    let l:i = s:tp.sel
    if l:k !=# "\<CR>"
      let s:tp.typed .= l:k
      let l:labels = s:HintLabels(len(l:list))
      let l:i = index(l:labels, s:tp.typed)
      if l:i < 0
        if empty(filter(copy(l:labels), 'stridx(v:val, s:tp.typed) == 0'))
          let s:tp.typed = ''
        endif
        call s:TimePopDraw()
        return 1
      endif
    endif
    let s:tp.typed = ''
    if s:tp.stage ==# 'start'
      call s:TimePopStart(l:i)
    else
      return s:TimePopTry(s:HHMM(s:tp.start) . '-' . s:HHMM(s:tp.ends[l:i]))
    endif
  endif
  call s:TimePopDraw()
  return 1
endfunction

" After the popup has gone (pages can be written and opened): log the new
" session on each task (a session running across its start ends there),
" or move the changed one.
function! s:TimePopDone() abort
  let l:sess = s:Today() . ' ' . s:tp.span
  if s:tp.old ==# ''
    call s:TrimRunning(s:tp.span, len(s:tp.tids) == 1 ? s:tp.tids[0] : '')
    for l:tid in s:tp.tids
      call s:TimeAdd(l:sess, l:tid)
    endfor
  else
    let l:old = s:Today() . ' ' . s:tp.old
    call s:TimeRetime(l:old, l:sess, s:tp.tids[0])
    if has_key(s:bundlemem, l:old)
      call filter(s:bundlemem[l:old], 'v:val !=# s:tp.tids[0]')
    endif
  endif
  call s:FixBundle(l:sess)
  if s:tp.go
    call s:GoToTask(s:Path(s:TidRel(s:tp.tids[0])), s:TidKey(s:tp.tids[0]))
  elseif s:RelOf(expand('%:p')) ==# 'index.md'
    call s:RefreshIndex(1)
  endif
  echom 'worknotes: ' . (s:tp.old ==# '' ? '' : s:tp.old . ' -> ') . s:tp.span . ' today: '
        \ . join(map(copy(s:tp.tids), 's:TidKey(v:val)'), ', ')
endfunction

" <Leader>ct: change the time of a task's session today - the Today row
" under the cursor on the dashboard, else the task under the cursor (its
" session today; with several, the one on now, else asks which).
function! s:ChangeTime() abort
  if !exists('*popup_create')
    return s:Err('changing a time needs Vim 8.2 or newer (or edit :WorknotesTimeLog)')
  endif
  let l:row = s:RelOf(expand('%:p')) ==# 'index.md' ? s:TodayRowAt() : ''
  if type(l:row) == v:t_list
    if len(l:row) <= 4
      return s:Err('that is a meeting: its time is on its page (Time:) or comes from Outlook')
    endif
    return s:TimePop([l:row[2]], s:Visible(s:TidKey(l:row[2])), s:FullSpan(l:row[0]), {})
  endif
  let l:tid = s:TaskUnderCursor()
  if l:tid ==# ''
    return s:Err('put the cursor on a task (a ## [ ] heading of a note, its line in a list, or its row in Today)')
  endif
  let l:spans = map(filter(s:SessionsOf(l:tid), 'v:val[: 9] ==# s:Today()'), 'v:val[11:]')
  if empty(l:spans)
    return s:Err('no time logged on it today (' . s:KeyText('<Leader>nt') . ' logs some)')
  endif
  let l:i = 0
  if len(l:spans) > 1
    let l:now = s:Minutes(s:Now())
    let l:on = filter(range(len(l:spans)), 's:SpanMins(l:spans[v:val])[0] <= l:now && l:now < s:SpanMins(l:spans[v:val])[1]')
    if !empty(l:on)
      let l:i = l:on[0]
    else
      let l:i = inputlist(['Which session today?'] + map(copy(l:spans), '(v:key + 1) . ". " . v:val')) - 1
      redraw
      if l:i < 0 || l:i >= len(l:spans)
        return
      endif
    endif
  endif
  call s:TimePop([l:tid], s:Visible(s:TidKey(l:tid)), l:spans[l:i], {})
endfunction

function! s:Minutes(hhmm) abort
  return str2nr(a:hhmm[0:1]) * 60 + str2nr(a:hhmm[3:4])
endfunction

" <Leader>nr: answer the question under the cursor. On a generated line
" (Carried Over, Open Questions, series, All Items) the answer goes under the
" question in its source page; on the question itself, right under it.
function! s:Reply() abort
  let l:line = getline('.')
  let l:m = matchlist(l:line, '\C^- \%((\%(today\|\d\+ days\=\)) \)\=\(.\{-}?\)\s\+\[\[/\=\([^]|]\+\)|[^]]*\]\]$')
  if !empty(l:m)
    let [l:text, l:src, l:lnum] = [l:m[1], s:Path(s:SrcTarget(l:line, l:m[2]) . '.md'), 0]
  elseif join(getline(s:SpanAt(line('.'))[0] + 1, s:SpanAt(line('.'))[1] + 1)) =~# '\C^\s*[-*+]\s\+.*?\s*$'
    let [l:text, l:src, l:lnum] = ['', expand('%:p'), s:SpanAt(line('.'))[0] + 1]
  else
    return s:Err('put the cursor on a question (a line ending in ?)')
  endif
  call inputsave()
  let l:answer = input('Answer: ')
  call inputrestore()
  redraw
  let l:answer = substitute(l:answer, '^\s\+\|\s\+$', '', 'g')
  if l:answer ==# ''
    return
  endif
  if l:lnum > 0
    let l:lines = s:InsertAnswer(getline(1, '$'), l:lnum - 1, l:answer)
    call s:SetBuffer(getline(1, '$'), l:lines)
    silent update
  else
    let s:pending = [l:text, l:answer]
    if !s:EditFile(l:src, function('s:AnswerInFile'))
      return
    endif
    if !s:answered
      return s:Err('that question is no longer in ' . fnamemodify(l:src, ':t'))
    endif
    call s:OnEnter(expand('%:p'))   " refresh: the question leaves the open lists
  endif
  echom 'worknotes: answered'
endfunction

let s:answered = 0
function! s:AnswerInFile(lines) abort
  let s:answered = 0
  let [l:log, l:map] = s:Logical(a:lines)
  for l:k in range(len(l:log))
    if substitute(l:log[l:k], '\C^\s*[-*+]\s\+\|\s\+$', '', 'g') ==# s:pending[0]
      let s:answered = 1
      return s:InsertAnswer(a:lines, l:map[l:k], s:pending[1])
    endif
  endfor
  return a:lines
endfunction

" a:answer as '- ...' indented under line a:idx, after what is already there.
function! s:InsertAnswer(lines, idx, answer) abort
  let l:ind = len(matchstr(a:lines[a:idx], '^\s*'))
  let l:j = a:idx + 1
  while l:j < len(a:lines) && a:lines[l:j] =~# '^\s\{' . (l:ind + 1) . ',}\S'
    let l:j += 1
  endwhile
  call insert(a:lines, repeat(' ', l:ind + 2) . '- ' . a:answer, l:j)
  return a:lines
endfunction

let s:capture_rel = 'capture.md'
let s:old_capture = 'areas/inbox/notes/quick-capture.md'

" Before 0.38 captures went to the Inbox area's Quick Capture note: its
" items move to capture.md (once), and the Inbox goes when it is empty.
function! s:MigrateCapture() abort
  let l:old = s:Path(s:old_capture)
  if !filereadable(l:old)
    return
  endif
  let l:items = filter(s:SectionBody(s:ReadLines(l:old)[0], 'Notes'), 'v:val !~# s:rule_pat')
  if !empty(l:items)
    call s:CaptureFile()
    let s:pending = l:items
    if !s:EditFile(s:Path(s:capture_rel), function('s:CaptureInsert'))
      return
    endif
  endif
  call s:ToTrash(l:old, s:Path('.trash/' . s:Today() . '/' . s:old_capture))
  call s:Dirty()
  call s:RetireInbox(0)
endfunction

" The old Inbox area, once nothing is left under it, goes to the trash
" (its dashboard line too). a:open: show the dashboard after.
function! s:RetireInbox(open) abort
  let l:dir = s:Path('areas/inbox')
  if !filereadable(s:Path('areas/inbox.md')) || !empty(globpath(l:dir, '**/*.md', 0, 1))
    return 0
  endif
  let l:bn = s:BufFor(s:Path('areas/inbox.md'))
  if l:bn > 0 && l:bn != bufnr('%')
    silent! execute 'bwipeout ' . l:bn
  endif
  call s:ToTrash(s:Path('areas/inbox.md'), s:Path('.trash/' . s:Today() . '/areas/inbox.md'))
  call delete(l:dir, 'rf')
  let s:pending = ['areas/inbox']
  for l:f in [s:Path('index.md'), s:Path('archive.md')]
    if filereadable(l:f)
      call s:EditFile(l:f, function('s:UnlinkPending'))
    endif
  endfor
  let s:cache = {}
  let s:gen += 1
  call s:Dirty()
  if a:open
    call s:OpenPage(s:Path('index.md'))
  endif
  echom 'worknotes: the Inbox is empty and has gone (kept in .trash)'
  return 1
endfunction

function! s:CaptureFile() abort
  let l:file = s:Path(s:capture_rel)
  if !filereadable(l:file)
    call s:WriteFile(['# Capture', '', '## Notes'], l:file)
  endif
  return l:file
endfunction

" <Leader>gc: open capture.md.
function! s:GoCapture() abort
  call s:MigrateCapture()
  call s:OpenPage(s:CaptureFile())
endfunction

" How many items wait in capture.md (the dashboard's Capture line).
function! s:CaptureCount() abort
  let l:f = s:Path(s:capture_rel)
  return filereadable(l:f) ? len(filter(readfile(l:f), 'v:val =~# ''\C^[-*+]\s\+\S''')) : 0
endfunction

" <Leader>nc: one line into capture.md (not a project or area): a task, or a
" question when it ends with '?'.
function! s:Capture() abort
  call inputsave()
  let l:text = input('Capture (a task; ending in ? = a question): ')
  call inputrestore()
  redraw
  let l:text = substitute(l:text, '^\s\+\|\s\+$', '', 'g')
  if l:text ==# ''
    return
  endif
  call s:CaptureLine(l:text)
endfunction

function! s:CaptureLine(text) abort
  call s:MigrateCapture()
  let l:file = s:CaptureFile()
  let s:pending = (a:text =~# '?$' ? '- ' : '- [ ] ') . a:text
  if s:EditFile(l:file, function('s:CaptureInsert'))
    echom 'worknotes: captured (file it from Capture with ' . s:KeyText('<Leader>m') . '): ' . a:text
  endif
endfunction

" Add s:pending at the end of the '## Notes' list.
function! s:CaptureInsert(lines) abort
  let l:h = match(a:lines, '\C^## Notes\s*$')
  if l:h < 0
    return a:lines + ['', '## Notes', s:pending]
  endif
  let l:e = s:SectionEnd(a:lines, l:h)
  while l:e > l:h + 1 && (a:lines[l:e - 1] ==# '' || a:lines[l:e - 1] =~# s:rule_pat)
    let l:e -= 1
  endwhile
  call extend(a:lines, type(s:pending) == v:t_list ? s:pending : [s:pending], l:e)
  return s:TidySpacing(a:lines)
endfunction

" A hub's own Quick Capture note (made when missing): where its filed
" captures and its <Leader>na actions live.
function! s:QuickCaptureFile(hub) abort
  let l:hubr = fnamemodify(a:hub, ':r')
  let l:file = s:Path(l:hubr . '/notes/quick-capture.md')
  if !filereadable(l:file)
    call mkdir(fnamemodify(l:file, ':h'), 'p')
    call s:WriteFile(['# Quick Capture', '', s:HubLabel(l:hubr) . ': [[/' . l:hubr . '|'
          \ . s:PageHeading(s:Path(a:hub), fnamemodify(l:hubr, ':t')) . ']]', '', '## Notes', '', '## Links'], l:file)
  endif
  return l:file
endfunction

" <Leader>m on an open '- [ ]' line in a meeting or note: the action belongs
" to another project or area. It becomes a task heading in that one's Quick
" Capture note (with a line saying where it came from) and this page keeps
" a plain bullet as the record: '- Moved to [[/projects/x|X]]: text'.
function! s:MoveAction() abort
  let [l:a, l:b] = s:SpanAt(line('.'))
  let l:item = join(map(getline(l:a + 1, l:b + 1), 'substitute(v:val, ''^\s\+\|\s\+$'', "", "g")'))
  let l:text = substitute(l:item, s:checkbox_pat, '', '')
  let l:rel = s:RelOf(expand('%:p'))
  let l:own = matchstr(l:rel, '\C^\%(projects\|areas\|resources\)/[^/]\+\ze/')
  let l:hub = s:AskHub('Move "' . s:Visible(l:text)[: 39] . '" to (Tab completes): ', '', '', 1)
  if l:hub ==# ''
    return
  elseif fnamemodify(l:hub, ':r') ==# l:own
    return s:Err('it is in ' . s:PageHeading(s:Path(l:hub), '') . ' already')
  endif
  let l:name = s:PageHeading(s:Path(l:hub), fnamemodify(l:hub, ':t:r'))
  silent! update
  let s:pending = [s:HeadLine(l:text, 2),
        \ '- From [[/' . fnamemodify(l:rel, ':r') . '|' . s:PageHeading(expand('%:p'), fnamemodify(l:rel, ':t:r')) . ']]']
  if !s:EditFile(s:QuickCaptureFile(l:hub), function('s:TaskInsert'))
    return
  endif
  let l:ind = matchstr(getline(l:a + 1), '^\s*')
  silent execute (l:a + 1) . ',' . (l:b + 1) . 'delete _'
  call append(l:a, l:ind . '- Moved to [[/' . fnamemodify(l:hub, ':r') . '|' . l:name . ']]: '
        \ . substitute(substitute(l:text, s:due_pat, '', ''), '\s\+$', '', ''))
  call cursor(l:a + 1, 1)
  call s:ReflowAt(l:a + 1, 0)
  silent update
  echom 'worknotes: action moved to ' . l:name
endfunction

" <Leader>m in capture.md: move the item under the cursor
" (with its indented lines) to a project's or area's own Quick Capture note.
function! s:FileCapture() abort
  let l:i = line('.')
  if getline(l:i) !~# '\C^[-*+]\s'
    return s:Err('put the cursor on a captured item (a "- " line)')
  endif
  let l:e = l:i
  while l:e < line('$') && getline(l:e + 1) =~# '^\s\+\S'
    let l:e += 1
  endwhile
  let l:item = getline(l:i, l:e)
  let l:hub = s:AskHub('File "' . s:Visible(substitute(l:item[0], '\C^[-*+]\s\+\%(\[.\]\s\+\)\=', '', '')) . '" to (Tab completes): ', '')
  if l:hub ==# '' || l:hub ==# 'areas/inbox.md'
    return
  endif
  let l:hubr = fnamemodify(l:hub, ':r')
  let l:file = s:QuickCaptureFile(l:hub)
  if l:item[0] =~# s:todo_pat
    " A task: a heading there, its indented lines its body.
    let s:pending = [s:HeadLine(substitute(l:item[0], s:checkbox_pat, '', ''), 2)]
          \ + map(l:item[1 :], 'substitute(v:val, ''^\s\{2}'', "", "")')
    let l:ok = s:EditFile(l:file, function('s:TaskInsert'))
  else
    let s:pending = l:item
    let l:ok = s:EditFile(l:file, function('s:CaptureInsert'))
  endif
  if !l:ok
    return
  endif
  call s:Forget(l:hubr . '/notes/quick-capture.md')
  silent execute l:i . ',' . l:e . 'delete _'
  silent update
  echom 'worknotes: filed in ' . s:PageHeading(s:Path(l:hub), l:hubr) . ' / Quick Capture'
endfunction

" ============================================================================
" === Step 22: rename, delete, search, tables (no vimwiki needed) ===
" ============================================================================

" --- hints: <Leader>f labels everything Enter can open --------------------------

" [[lnum, col (byte, 1-based)], ...] of what Enter acts on in the visible
" lines: each link (not the hidden source at the end of a generated line),
" each @Name, each task line and each generated line.
function! s:HintTargets() abort
  let l:out = []
  let l:link_pat = '\[\[[^]]*\]\]\|\[[^]]*\]([^)]*)\|\a\a\+://\S\+'
  let l:src_pat = '\C\%(^\s*[-*+]\s\+\%(\[.\]\s\+\)\=\S.\{-}\)\@<=\s\+\[\[/[^]]\+\]\]$\|\s\s\[\[[^]]\+\]\]$'
  let l:fence = 0
  for l:lnum in range(line('w0'), line('w$'))
    let l:line = getline(l:lnum)
    if l:line =~# '^\s*```'
      let l:fence = !l:fence
      continue
    elseif l:fence || l:line =~# '^\s*$' || l:line =~# s:rule_pat || foldclosed(l:lnum) > 0 && foldclosed(l:lnum) != l:lnum
      continue
    endif
    let l:srccol = match(l:line, l:src_pat)
    let l:srccol = l:srccol < 0 ? -1 : match(l:line, '\[\[', l:srccol)
    " The whole line: a task (opens its page) or a generated line (its source).
    if (l:line =~# s:checkbox_pat && l:line !~# s:milestone_pat) || (l:srccol >= 0 && s:InGeneratedSection(l:lnum))
      call add(l:out, [l:lnum, match(l:line, '\S\zs\s\+\S') + 2])
    endif
    let l:pos = 0
    while 1
      let [l:m, l:start, l:end] = matchstrpos(l:line, l:link_pat, l:pos)
      if l:start < 0
        break
      endif
      if l:start != l:srccol
        call add(l:out, [l:lnum, l:start + 1])
      endif
      let l:pos = l:end
    endwhile
    let l:pos = 0
    while 1
      let [l:m, l:start, l:end] = matchstrpos(l:line, s:mention_pat, l:pos)
      if l:start < 0
        break
      endif
      call add(l:out, [l:lnum, l:start + 1 + (l:m[0] ==# '@' ? 0 : 1)])
      let l:pos = l:end
    endwhile
  endfor
  " One label per spot, in reading order.
  let l:seen = {}
  let l:uniq = []
  for l:t in sort(l:out, {a, b -> a[0] != b[0] ? a[0] - b[0] : a[1] - b[1]})
    if !has_key(l:seen, l:t[0] . ':' . l:t[1])
      let l:seen[l:t[0] . ':' . l:t[1]] = 1
      call add(l:uniq, l:t)
    endif
  endfor
  return l:uniq
endfunction

" Labels: home-row letters first; two letters each when there are more.
function! s:HintLabels(n, ...) abort
  let l:keys = split('asdfjklghqweruiopzxcvbnmty', '\zs')
  if a:0
    call filter(l:keys, 'stridx(a:1, v:val) < 0')
  endif
  if a:n <= len(l:keys)
    return l:keys[: a:n - 1]
  endif
  let l:out = []
  for l:a in l:keys
    for l:b in l:keys
      call add(l:out, l:a . l:b)
    endfor
  endfor
  return l:out[: a:n - 1]
endfunction

" Show labels at a:targets ([lnum, col] each) and let the user type one;
" returns the chosen index, or -1 (Esc, or a label that does not exist).
" a:1: the prompt; with it, Enter returns -2.
function! s:PickLabel(targets, ...) abort
  if !has('textprop') || !has('patch-9.0.1067')
    call s:Err('labels need Vim 9.0.1067 or newer')
    return -1
  endif
  " (s:pick_labels: the caller's own labels for this one call)
  let l:labels = len(get(s:, 'pick_labels', [])) == len(a:targets) ? s:pick_labels : s:HintLabels(len(a:targets))
  let s:pick_labels = []
  highlight default WorknotesHint ctermfg=0 ctermbg=11 guifg=#000000 guibg=#ffd75f cterm=bold gui=bold
  if empty(prop_type_get('WorknotesHint'))
    call prop_type_add('WorknotesHint', {'highlight': 'WorknotesHint'})
  endif
  let l:typed = ''
  try
    while 1
      call prop_remove({'type': 'WorknotesHint', 'all': 1, 'bufnr': bufnr('%')})
      for l:i in range(len(a:targets))
        if stridx(l:labels[l:i], l:typed) == 0
          call prop_add(a:targets[l:i][0], a:targets[l:i][1], {'type': 'WorknotesHint', 'text': l:labels[l:i][len(l:typed) :]})
        endif
      endfor
      redraw
      echo 'worknotes: ' . (a:0 ? a:1 : 'type a label') . ' (Esc cancels)' . (l:typed ==# '' ? '' : ': ' . l:typed)
      let l:c = getcharstr()
      if l:c ==# "\<Esc>" || l:c ==# "\<C-c>"
        return -1
      endif
      " With a prompt of its own: Enter picks 'none of them' (-2).
      if a:0 && l:typed ==# '' && l:c ==# "\r"
        return -2
      endif
      let l:typed .= l:c
      let l:hit = index(l:labels, l:typed)
      if l:hit >= 0
        return l:hit
      endif
      if empty(filter(copy(l:labels), 'stridx(v:val, l:typed) == 0'))
        return -1
      endif
    endwhile
  finally
    call prop_remove({'type': 'WorknotesHint', 'all': 1, 'bufnr': bufnr('%')})
    redraw
    echo ''
  endtry
endfunction

" <Leader>f: label everything Enter can open; type a label to press Enter
" there (Esc cancels).
function! s:Hints() abort
  let l:targets = s:HintTargets()
  if empty(l:targets)
    return s:Err('nothing to open on screen')
  endif
  let l:i = s:PickLabel(l:targets)
  if l:i >= 0
    call cursor(l:targets[l:i][0], l:targets[l:i][1])
    " Exactly what Enter does there (the page's own Enter mapping).
    call feedkeys("\<CR>", 'm')
  endif
endfunction

" --- writing in sections: <Leader>i (jump in) and <Leader>nS (new subsection) ---

" Is the ## / ### heading at index a:i of a:lines one you write in (not
" generated)? A ### counts when its ## does.
function! s:ManualHeading(lines, i) abort
  let l:rel = s:RelOf(expand('%:p'))
  let l:kind = s:PageKind(l:rel)
  if l:rel =~# '\C^\%(todos\|people\|schedule\|archive\)\.md$\|^schedule/' || l:kind =~# '\C^\%(links\|allitems\)$'
    return 0
  endif
  let l:h = a:i
  if a:lines[l:h] =~# '\C^###\s'
    while l:h > 0 && a:lines[l:h] !~# '\C^#\{1,2}\s'
      let l:h -= 1
    endwhile
    if a:lines[l:h] !~# '\C^##\s'
      return 1   " a ### before any ## heading
    endif
  endif
  let l:head = a:lines[l:h]
  if l:rel ==# 'index.md'
    return l:head =~# '\C^## On Call\s*$' && empty(s:OnCallConf().weeks)
  endif
  if l:kind =~# '\C^\%(project\|area\|resource\|series\|person\)$'
    return l:head =~# s:typed_sections
  endif
  if l:head =~# '\C^## \%(Files\|Links and Files\)\s*$'
    return 0
  endif
  for [l:pat, l:type] in s:gen_sections
    if l:head =~# l:pat
      return 0
    endif
  endfor
  return 1
endfunction

" The line after the last written line of the section whose heading is at
" index a:i (stopping at the next heading of any level), as a 1-based lnum.
function! s:SectionAppendAt(lines, i) abort
  let l:e = a:i + 1
  while l:e < len(a:lines) && a:lines[l:e] !~# '^#\{1,6}\s'
    let l:e += 1
  endwhile
  while l:e > a:i + 1 && (a:lines[l:e - 1] =~# '^\s*$' || a:lines[l:e - 1] =~# s:rule_pat)
    let l:e -= 1
  endwhile
  return l:e + 1
endfunction

" What a new line in the section at a:i starts with: the next list item
" after its last line, else a fitting start for an empty section.
function! s:SectionLead(lines, i, at) abort
  " The section's last top-level list item sets the kind (- / - [ ] / 2.).
  for l:j in range(a:at - 2, a:i + 1, -1)
    let l:p = s:ListParts(a:lines[l:j])
    if !empty(l:p) && l:p[0] ==# ''
      return s:NextItem(l:p)
    endif
  endfor
  if a:at - 2 > a:i
    return ''   " the section has text but no list: a plain line
  endif
  let l:name = matchstr(a:lines[a:i], '\C^#\+\s\+\zs.\{-}\ze\s*$')
  return l:name =~# '\C^\%(Action Items\|Subtasks\)$' ? '- [ ] '
        \ : l:name =~# '\C^\%(Attendees\|Description\|Key Points\)$' ? '' : '- '
endfunction

" Start writing on a new line at a:at (1-based) with a:lead, in insert mode.
function! s:WriteAt(at, lead) abort
  call append(a:at - 1, a:lead)
  call cursor(a:at, len(a:lead) + 1)
  startinsert!
endfunction

let s:section_keys = {'Notes': 'n', 'Attendees': 'a', 'Agenda': 'g', 'Standing Agenda': 'g', 'Action Items': 't',
      \ 'Subtasks': 's', 'Links': 'l', 'Description': 'd', 'Key Points': 'k', 'People': 'p'}

" The cursor on the last written line of '## Notes' (its heading while it
" is empty): where a meeting's notes go on.
function! s:NotesEnd() abort
  let l:lines = getline(1, '$')
  let l:h = match(l:lines, '\C^## Notes\s*$')
  if l:h >= 0
    call cursor(s:SectionAppendAt(l:lines, l:h) - 1, 1)
  endif
endfunction

" Start a new line at the end of '## Notes', in insert mode (a new note).
function! s:WriteInNotes() abort
  let l:lines = getline(1, '$')
  let l:h = match(l:lines, '\C^## Notes\s*$')
  if l:h >= 0
    let l:at = s:SectionAppendAt(l:lines, l:h)
    call s:WriteAt(l:at, s:SectionLead(l:lines, l:h, l:at))
  endif
endfunction

" <Leader>i: label the sections you write in; type a label to start a new
" line at the end of that section, in insert mode.
function! s:SectionHints() abort
  let l:lines = getline(1, '$')
  let l:targets = []
  for l:lnum in range(line('w0'), line('w$'))
    if l:lines[l:lnum - 1] =~# '\C^#\{2,3}\s' && s:ManualHeading(l:lines, l:lnum - 1)
      call add(l:targets, [l:lnum, 1])
    endif
  endfor
  if empty(l:targets)
    return s:Err('no section to write in on screen')
  endif
  " The same letter for a section on every kind of page (n = Notes); other
  " headings take the letters left over.
  let l:free = split('fjhqweruiozxcvbmy', '\zs')
  let s:pick_labels = []
  let l:used = {}
  for l:t in l:targets
    let l:c = get(s:section_keys, matchstr(l:lines[l:t[0] - 1], '\C^##\s\+\zs.\{-}\ze\s*$'), '')
    if l:c ==# '' || has_key(l:used, l:c)
      let l:c = empty(l:free) ? '' : remove(l:free, 0)
    endif
    let l:used[l:c] = 1
    call add(s:pick_labels, l:c)
  endfor
  if index(s:pick_labels, '') >= 0
    let s:pick_labels = []   " more headings than letters: plain labels
  endif
  let l:k = s:PickLabel(l:targets)
  if l:k < 0
    return
  endif
  let l:i = l:targets[l:k][0] - 1
  let l:at = s:SectionAppendAt(l:lines, l:i)
  call s:WriteAt(l:at, s:SectionLead(l:lines, l:i, l:at))
endfunction

" <Leader>nS: a new ### subsection at the end of the ## section the cursor is
" in (after its other subsections), ready to write in.
function! s:NewSubsection() abort
  let l:lines = getline(1, '$')
  let l:h = line('.') - 1
  while l:h >= 0 && l:lines[l:h] !~# '\C^#\{1,2}\s'
    let l:h -= 1
  endwhile
  if l:h < 0 || l:lines[l:h] !~# '\C^##\s'
    return s:Err('put the cursor in a ## section first')
  endif
  if !s:ManualHeading(l:lines, l:h)
    return s:Err('"' . matchstr(l:lines[l:h], '\C^##\s\+\zs.*') . '" is generated - nowhere to write a subsection')
  endif
  call inputsave()
  let l:title = input('Subsection title: ')
  call inputrestore()
  redraw
  let l:title = substitute(l:title, '^\s\+\|\s\+$', '', 'g')
  if l:title ==# ''
    return
  endif
  " The end of the whole ## section (its ### subsections included).
  let l:e = l:h + 1
  while l:e < len(l:lines) && l:lines[l:e] !~# '\C^#\{1,2}\s'
    let l:e += 1
  endwhile
  while l:e > l:h + 1 && (l:lines[l:e - 1] =~# '^\s*$' || l:lines[l:e - 1] =~# s:rule_pat)
    let l:e -= 1
  endwhile
  call append(l:e, ['', '### ' . s:TitleCase(l:title)])
  call s:WriteAt(l:e + 3, '')
endfunction

" --- rename ------------------------------------------------------------------

" Pages that can be renamed / deleted.
function! s:Manageable(rel) abort
  return s:PageKind(a:rel) =~# '\C^\%(project\|area\|resource\|meeting\|note\|task\|series\|person\)$'
endfunction

" Rewrite every wiki page with s:pending [from, to] string pairs.
function! s:RewriteAll(pairs) abort
  for l:f in globpath(s:Root(), '**/*.md', 0, 1)
    let l:text = join(readfile(l:f), "\n")
    let s:pending = filter(copy(a:pairs), 'stridx(l:text, v:val[0]) >= 0')
    if !empty(s:pending)
      call s:EditFile(l:f, function('s:ReplacePending'))
    endif
  endfor
endfunction

" Link spellings of a page (no .md): [[/x|, [[/x]], [[x|, [[x]], and of
" pages below it: [[/x/, [[x/.
function! s:LinkPairs(old, new) abort
  let l:out = []
  for l:pre in ['[[/', '[[']
    call extend(l:out, [[l:pre . a:old . '|', l:pre . a:new . '|'], [l:pre . a:old . ']]', l:pre . a:new . ']]'],
          \ [l:pre . a:old . '/', l:pre . a:new . '/']])
  endfor
  return l:out
endfunction

" <Leader>cc: rename the page (file, folder, files folder), fixing every
" link to it. A person keeps their old @handle as 'Also:'.
function! s:Rename() abort
  let l:rel = s:RelOf(expand('%:p'))
  let l:kind = s:PageKind(l:rel)
  if !s:Manageable(l:rel)
    return s:Err('open a project, area, resource, meeting, note, task, series or person page first')
  endif
  let l:old = s:PageHeading(expand('%:p'), fnamemodify(l:rel, ':t:r'))
  let l:date = l:kind ==# 'meeting' ? matchstr(l:old, '^\d\{4}-\d\d-\d\d\ze ') : ''
  let l:oldname = l:date ==# '' ? l:old : strpart(l:old, len(l:date) + 1)
  call inputsave()
  let l:name = input('Rename to: ', l:oldname)
  call inputrestore()
  redraw
  call s:RenameTo(l:name)
endfunction

" Rename the current page to a:name (see s:Rename).
function! s:RenameTo(name) abort
  let l:rel = s:RelOf(expand('%:p'))
  let l:kind = s:PageKind(l:rel)
  let l:old = s:PageHeading(expand('%:p'), fnamemodify(l:rel, ':t:r'))
  let l:date = l:kind ==# 'meeting' ? matchstr(l:old, '^\d\{4}-\d\d-\d\d\ze ') : ''
  let l:oldname = l:date ==# '' ? l:old : strpart(l:old, len(l:date) + 1)
  let l:name = substitute(a:name, '^\s\+\|\s\+$', '', 'g')
  if l:name ==# '' || l:name ==# l:oldname
    return
  elseif l:name =~# '[][|]'
    return s:Err('a name cannot contain [ ] or |')
  elseif s:Slug(l:name) ==# ''
    return s:Err('a name needs at least one letter or digit')
  elseif l:kind ==# 'person' && l:name !~# '^\a[[:alnum:]._-]*$'
    return s:Err('a person''s name is one word (letters, digits, . _ -), like @Name')
  endif
  let l:new = l:date ==# '' ? l:name : l:date . ' ' . l:name
  let l:dir = fnamemodify(l:rel, ':h')
  let l:newrel = (l:dir ==# '.' ? '' : l:dir . '/') . (l:kind ==# 'person' ? tolower(s:CleanName(l:name)) : s:Slug(l:new)) . '.md'
  " [old rel, new rel, old title, new title] of every page that moves.
  let l:moves = [[l:rel, l:newrel, l:old, l:new]]
  if l:kind ==# 'series'
    let l:oslug = fnamemodify(l:rel, ':t:r')
    for [l:d, l:orel, l:c] in s:Occurrences(l:rel)
      let l:ot = matchstr(l:c[4], '\C^#\s\+\zs.*')
      let l:nt = l:ot ==# l:d . ' ' . l:old ? l:d . ' ' . l:new : l:ot
      let l:nrel = substitute(l:orel, '\C/' . l:d . '-' . l:oslug . '\.md$', '/' . l:d . '-' . s:Slug(l:new) . '.md', '')
      call add(l:moves, [l:orel, l:nrel, l:ot, l:nt])
    endfor
  endif
  for [l:a, l:b, l:t1, l:t2] in l:moves
    if l:a !=# l:b && (filereadable(s:Path(l:b)) || isdirectory(s:Path(fnamemodify(l:b, ':r'))))
      return s:Err(l:b . ' already exists - nothing renamed')
    endif
  endfor
  silent! update
  let l:pairs = []
  let l:titles = []
  for [l:a, l:b, l:t1, l:t2] in l:moves
    let [l:ar, l:br] = [fnamemodify(l:a, ':r'), fnamemodify(l:b, ':r')]
    if l:a !=# l:b
      call s:Dirty()
      call rename(s:Path(l:a), s:Path(l:b))
      if isdirectory(s:Path(l:ar))
        call rename(s:Path(l:ar), s:Path(l:br))
      endif
      if s:FilesDir() !=# '' && isdirectory(s:PageFolder(l:a))
        call rename(s:PageFolder(l:a), s:PageFolder(l:b))
      endif
      call extend(l:pairs, s:LinkPairs(l:ar, l:br))
      if s:FilesDir() !=# ''
        call add(l:pairs, [s:FilesDir() . '/' . l:ar . '/', s:FilesDir() . '/' . l:br . '/'])
      endif
      if l:kind =~# '\C^\%(meeting\|series\)$'
        " Carried Over's short links, relative to the meetings folder.
        call add(l:pairs, ['[[' . fnamemodify(l:a, ':t:r') . '|', '[[' . fnamemodify(l:b, ':t:r') . '|'])
      endif
    endif
    for l:pre in ['[[/', '[[']
      call add(l:titles, [l:pre . l:br . '|' . l:t1 . ']]', l:pre . l:br . '|' . l:t2 . ']]'])
    endfor
  endfor
  " The time log and done list follow the notes (a hub: all under it).
  for [l:a, l:b, l:t1, l:t2] in l:moves
    call s:TimeRekey(l:a . "\t", l:b . "\t")
    call s:TimeRekey(fnamemodify(l:a, ':r') . '/', fnamemodify(l:b, ':r') . '/')
  endfor
  " The pages' own headings: '# Old' (first line) -> '# New'.
  for [l:a, l:b, l:t1, l:t2] in l:moves
    let s:pending = [l:t1, l:t2]
    call s:EditFile(s:Path(l:b), function('s:RenameHeading'))
  endfor
  " Paths first, then the titles of links that now point at the new paths.
  call s:RewriteAll(l:pairs)
  call s:RewriteAll(l:titles)
  if l:kind ==# 'person'
    let s:pending = [s:CleanName(l:oldname)]
    call s:EditFile(s:Path(l:newrel), function('s:AddAlso'))
  endif
  call s:AfterFileChanges(map(copy(l:moves), 'v:val[0]'), l:newrel)
  echom 'worknotes: renamed to ' . l:new . (len(l:moves) > 1 ? ' (and ' . (len(l:moves) - 1) . ' meetings)' : '')
endfunction

function! s:RenameHeading(lines) abort
  if !empty(a:lines) && a:lines[0] ==# '# ' . s:pending[0]
    let a:lines[0] = '# ' . s:pending[1]
  endif
  return a:lines
endfunction

" A renamed person: the old handle goes on 'Also:' so old @mentions still count.
function! s:AddAlso(lines) abort
  let l:i = match(a:lines, '\C^Also:')
  let l:first = match(a:lines, '\C^## ')
  if l:i >= 0 && (l:first < 0 || l:i < l:first)
    if a:lines[l:i] !~? '@' . s:pending[0] . '\>'
      let a:lines[l:i] .= ' @' . s:pending[0]
    endif
  else
    call s:SetHeader(a:lines, 'Also', '@' . s:pending[0])
  endif
  return a:lines
endfunction

" After pages moved or went away: forget cached pages, close their buffers
" and open a:open (wiki-relative).
function! s:AfterFileChanges(oldrels, open) abort
  let l:oldbuf = bufnr('%')
  for l:r in a:oldrels
    let l:bn = s:BufFor(s:Path(l:r))
    if l:bn > 0 && l:bn != l:oldbuf
      silent! execute 'bwipeout! ' . l:bn
    endif
  endfor
  let s:cache = {}
  let s:relowner = {}
  let s:gen += 1
  call s:OpenPage(s:Path(a:open))
  if l:oldbuf != bufnr('%') && index(map(copy(a:oldrels), 's:Key(s:Path(v:val))'), s:Key(fnamemodify(bufname(l:oldbuf), ':p'))) >= 0
    silent! execute 'bwipeout! ' . l:oldbuf
  endif
endfunction

" --- cancel a row of the dashboard's Today --------------------------------------

" The Today row (as s:TodayRows) under the cursor on the dashboard; '' when
" the cursor is not on one, a message when it is no longer on the schedule.
" The same task twice today: the row whose slot the line is in.
function! s:TodayRowAt() abort
  let l:lines = getline(1, '$')
  let l:h = match(l:lines, '\C^## Today\s*$')
  let l:i = line('.') - 1
  let l:targets = s:LinkTargets(getline('.'))
  if l:h < 0 || l:i <= l:h || l:i >= s:SectionEnd(l:lines, l:h) || empty(l:targets)
    return ''
  endif
  let l:rel = l:targets[0]
  let l:ltitle = matchstr(getline('.'), '\[\[[^]|]*|\zs[^]]*')
  call s:CountTodos()
  let l:rows = filter(s:TodayRows(), 'v:val[2] ==# l:rel || (len(v:val) > 4 && v:val[2] ==# l:rel . "\t" . l:ltitle)')
  if empty(l:rows)
    return 'that row is not on today''s schedule any more'
  endif
  if len(l:rows[0]) > 4 && len(l:rows) > 1
    let l:slot = max([5, get(g:, 'worknotes_slot', 30)])
    let l:at = filter(s:TodaySlots(l:lines), 'v:val[0] == line(".")')
    let l:cur = empty(l:at) ? -1 : l:at[0][1]
    let l:rows = filter(copy(l:rows), 's:SpanMins(v:val[0])[0] / l:slot * l:slot == l:cur') + l:rows
  endif
  return l:rows[0]
endfunction

" <Leader>dd on the dashboard: the Today row under the cursor is off. A
" meeting gets 'Status: Cancelled' (a series occurrence not started yet is
" made already cancelled); a task's session leaves the time log.
function! s:CancelRow() abort
  let l:row = s:TodayRowAt()
  if type(l:row) != v:t_list
    return s:Err(l:row ==# '' ? 'put the cursor on a meeting or task in Today to cancel it' : l:row)
  endif
  let l:task = len(l:row) > 4
  let l:rel = l:row[2]
  let l:title = l:task ? matchstr(l:row[1], '\C|\zs[^]]*') : l:row[1]
  echo 'Cancel "' . l:title . '"' . (l:row[0] ==# '' ? '' : ' ' . l:row[0]) . '? (y/N) '
  let l:c = getchar()
  redraw | echo ''
  if nr2char(l:c) !=? 'y'
    return
  endif
  if l:task
    call s:TimeRetime(s:Today() . ' ' . s:FullSpan(l:row[0]), '', l:row[2])
    call s:FixBundle(s:Today() . ' ' . s:FullSpan(l:row[0]))
  elseif filereadable(s:Path(l:rel))
    call s:SetCancelled(l:rel, 'Cancelled')
  else
    " A series due today that has not been started: start it cancelled.
    for l:f in globpath(s:Root(), '*/*/series/*.md', 0, 1)
      let l:srel = strpart(s:Slash(l:f), len(s:Root()) + 1)
      if s:OccurrencePath(l:srel, s:Today()) ==# l:rel
        let l:new = s:OccurrenceLines(l:srel, s:Today())
        call s:SetHeader(l:new, 'Status', 'Cancelled')
        call mkdir(fnamemodify(s:Path(l:rel), ':h'), 'p')
        call s:WriteFile(l:new, s:Path(l:rel))
        break
      endif
    endfor
  endif
  call s:Dirty()
  call s:RefreshIndex(1)
  echom 'worknotes: cancelled "' . l:title . '"' . (l:task ? ' (session removed from the time log)' : '')
endfunction

" --- delete (to the trash) ---------------------------------------------------

" <Leader>dd: delete the page (and for a project/area/resource everything
" under it; for a series its meetings; for a meeting its task pages) into
" <wiki>/.trash/<date>/. Links to it elsewhere become plain text.
function! s:Delete() abort
  let l:rel = s:RelOf(expand('%:p'))
  if l:rel ==# 'index.md'
    return s:CancelRow()
  endif
  let l:kind = s:PageKind(l:rel)
  if !s:Manageable(l:rel)
    return s:Err('open a project, area, resource, meeting, note, task, series or person page first')
  endif
  let l:title = s:PageHeading(expand('%:p'), fnamemodify(l:rel, ':t:r'))
  let l:r = fnamemodify(l:rel, ':r')
  let l:pages = [l:rel]
  if isdirectory(s:Path(l:r))
    call extend(l:pages, map(globpath(s:Path(l:r), '**/*.md', 0, 1), 'strpart(s:Slash(v:val), len(s:Root()) + 1)'))
  endif
  if l:kind ==# 'series'
    call extend(l:pages, map(s:Occurrences(l:rel), 'v:val[1]'))
  endif
  if l:kind =~# '\C^\%(meeting\|series\)$'
    let l:srcs = map(copy(l:pages), '"[[/" . fnamemodify(v:val, ":r") . "|"')
    for l:f in globpath(s:Path(matchstr(l:rel, '\C^[^/]\+/[^/]\+')), 'tasks/*.md', 0, 1)
      if index(l:srcs, matchstr(join(readfile(l:f, '', 8), "\n"), '\nSource: \zs\[\[/[^|]*|')) >= 0
        call add(l:pages, strpart(s:Slash(l:f), len(s:Root()) + 1))
      endif
    endfor
  endif
  let l:pages = [l:rel] + filter(uniq(sort(l:pages)), 'v:val !=# l:rel')
  let l:count = {}
  for l:p in l:pages[1:]
    let l:k = matchstr(l:p, '\C/\zs\%(meetings\|notes\|tasks\|series\|standards\)\ze/')
    let l:k = l:k ==# '' ? 'pages' : l:k
    let l:count[l:k] = get(l:count, l:k, 0) + 1
  endfor
  let l:what = map(sort(keys(l:count)), 'l:count[v:val] . " " . (l:count[v:val] == 1 ? substitute(v:val, "s$", "", "") : v:val)')
  let l:files = filter(map(copy(l:pages), 's:FilesDir() ==# "" ? "" : s:PageFolder(v:val)'), 'v:val !=# "" && isdirectory(v:val)')
  if !empty(l:files)
    call add(l:what, 'files folder' . (len(l:files) == 1 ? '' : 's'))
  endif
  echo 'Delete "' . l:title . '"' . (empty(l:what) ? '' : ' with ' . join(l:what, ', ')) . '? (y/N) '
  let l:c = getchar()
  redraw | echo ''
  if nr2char(l:c) !=? 'y'
    return
  endif
  call s:DeleteNow(l:rel, l:pages, l:title)
endfunction

" Delete a:pages (the first is the current page a:rel) into the trash.
function! s:DeleteNow(rel, pages, title) abort
  let [l:rel, l:pages, l:title] = [a:rel, a:pages, a:title]
  let l:r = fnamemodify(l:rel, ':r')
  silent! update
  let l:trash = '.trash/' . s:Today()
  for l:p in l:pages
    call s:ToTrash(s:Path(l:p), s:Path(l:trash . '/' . l:p))
  endfor
  for l:p in l:pages
    if s:FilesDir() !=# '' && isdirectory(s:PageFolder(l:p))
      call s:ToTrash(s:PageFolder(l:p), s:FilesDir() . '/' . l:trash . '/' . fnamemodify(l:p, ':r'))
    endif
  endfor
  if isdirectory(s:Path(l:r)) && empty(filter(globpath(s:Path(l:r), '**/*', 0, 1), '!isdirectory(v:val)'))
    call delete(s:Path(l:r), 'rf')
  endif
  " Dashboard/archive lines go; other links to the pages become their titles.
  let s:pending = map(copy(l:pages), 'fnamemodify(v:val, ":r")')
  for l:f in globpath(s:Root(), '**/*.md', 0, 1)
    let l:text = join(readfile(l:f), "\n")
    if !empty(filter(copy(s:pending), 'stridx(l:text, "[[" . v:val) >= 0 || stridx(l:text, "[[/" . v:val) >= 0'))
      call s:EditFile(l:f, function('s:UnlinkPending'))
    endif
  endfor
  call s:Dirty()
  call s:AfterFileChanges(l:pages, s:UpTarget(l:rel) ==# '' ? 'index.md' : s:UpTarget(l:rel))
  echom 'worknotes: deleted "' . l:title . '" (kept in ' . l:trash . ')'
endfunction

" Move a file or folder into the trash, never over something already there.
function! s:ToTrash(from, to) abort
  if !filereadable(a:from) && !isdirectory(a:from)
    return
  endif
  let l:to = a:to
  let l:n = 2
  while filereadable(l:to) || isdirectory(l:to)
    let l:to = fnamemodify(a:to, ':r') . '-' . l:n . (fnamemodify(a:to, ':e') ==# '' ? '' : '.' . fnamemodify(a:to, ':e'))
    let l:n += 1
  endwhile
  call mkdir(fnamemodify(l:to, ':h'), 'p')
  call rename(a:from, l:to)
endfunction

function! s:UnlinkPending(lines) abort
  let l:out = []
  for l:line in a:lines
    let l:drop = 0
    for l:r in s:pending
      let l:pat = '\C\[\[/\=' . escape(l:r, '\.*[]~^$/') . '\%(|\([^]]*\)\)\=\]\]'
      if l:line =~# l:pat
        " A dashboard / archive line for the page itself goes entirely.
        if l:line =~# '\C^[-*+]\s\+\[\[' . escape(l:r, '\.*[]~^$/') . '|' && l:r =~# '\C^\%(projects\|areas\|resources\)/[^/]\+$'
          let l:drop = 1
          break
        endif
        let l:line = substitute(l:line, l:pat, '\=submatch(1) !=# "" ? submatch(1) : fnamemodify(l:r, ":t")', 'g')
      endif
    endfor
    if !l:drop
      call add(l:out, l:line)
    endif
  endfor
  return l:out
endfunction

" --- search ------------------------------------------------------------------

" <Leader>/ and :WorknotesSearch words: every line holding all the words
" (any case, any order) into the quickfix list. Generated pages and the
" generated sections of hub, series and person pages are skipped, so each
" hit is shown once, where it was written.
function! s:Search(...) abort
  let l:text = join(a:000, ' ')
  if l:text ==# ''
    call inputsave()
    let l:text = input('Search the wiki for: ')
    call inputrestore()
    redraw
  endif
  let l:words = split(tolower(l:text))
  if empty(l:words)
    return
  endif
  silent! update
  let l:hits = s:SearchHits(l:words)
  call setqflist([], 'r', {'title': 'worknotes: ' . l:text, 'items': l:hits})
  if empty(l:hits)
    return s:Err('nothing found for "' . l:text . '"')
  endif
  copen
  echom 'worknotes: ' . len(l:hits) . ' line' . (len(l:hits) == 1 ? '' : 's') . ' found'
endfunction

function! s:SearchHits(words) abort
  let l:hits = []
  for l:f in sort(globpath(s:Root(), '**/*.md', 0, 1))
    let l:rel = strpart(s:Slash(l:f), len(s:Root()) + 1)
    let l:kind = s:PageKind(l:rel)
    if l:rel =~# '\C^\%(index\|todos\|people\|schedule\|questions\|agenda\)\.md$\|^\%(schedule\|reports\)/' || l:kind =~# '\C^\%(links\|allitems\)$'
      continue
    endif
    let l:raw = readfile(l:f)
    if match(l:raw, '\c\V' . escape(a:words[0], '\')) < 0
      continue
    endif
    " Whole items (wrapped lines joined); hits point at the item's first line.
    let [l:lines, l:map] = s:Logical(l:raw)
    let l:typed = 1
    let l:hub = l:kind =~# '\C^\%(project\|area\|resource\|series\|person\)$'
    for l:i in range(len(l:lines))
      let l:line = l:lines[l:i]
      if l:hub && l:line =~# '\C^#\{1,2}\s'
        let l:typed = l:line =~# '\C^# ' || l:line =~# s:typed_sections
      elseif l:kind ==# 'meeting' && l:line =~# '\C^#\{1,2}\s'
        let l:typed = l:line !~# '\C^## Carried Over\s*$'
      endif
      if !l:typed
        continue
      endif
      let l:low = tolower(l:line)
      if empty(filter(copy(a:words), 'stridx(l:low, v:val) < 0'))
        call add(l:hits, {'filename': l:f, 'lnum': l:map[l:i] + 1, 'text': s:Visible(substitute(l:line, '^\s\+', '', ''))})
      endif
    endfor
  endfor
  return l:hits
endfunction

" --- tables ------------------------------------------------------------------

let s:row_pat = '^\s*|.*|\s*$'
let s:sep_pat = '^\s*|\%(\s*:\=-\+:\=\s*|\)\+\s*$'

function! s:InTable(lnum) abort
  return getline(a:lnum) =~# s:row_pat
endfunction

" [first, last] lines of the table around a:lnum.
function! s:TableRange(lnum) abort
  let [l:a, l:b] = [a:lnum, a:lnum]
  while l:a > 1 && getline(l:a - 1) =~# s:row_pat
    let l:a -= 1
  endwhile
  while l:b < line('$') && getline(l:b + 1) =~# s:row_pat
    let l:b += 1
  endwhile
  return [l:a, l:b]
endfunction

" The cells of a row, trimmed ('\|' stays inside a cell).
function! s:Cells(line) abort
  let l:inner = substitute(a:line, '^\s*|\|\%(\\\)\@<!|\s*$', '', 'g')
  return map(split(l:inner, '\%(\\\)\@<!|', 1), 'substitute(v:val, ''^\s\+\|\s\+$'', "", "g")')
endfunction

" The cell index of byte column a:col (0-based) in a:line.
function! s:CellAt(line, col) abort
  let l:before = strpart(a:line, 0, a:col)
  return max([0, len(split(l:before, '\%(\\\)\@<!|', 1)) - 2])
endfunction

" Re-align the table at a:lnum (columns padded to the widest cell); returns
" [first, last, ncols].
function! s:AlignTable(lnum) abort
  let [l:a, l:b] = s:TableRange(a:lnum)
  let l:out = s:AlignedTable(getline(l:a, l:b))
  if l:out !=# getline(l:a, l:b)
    call setline(l:a, l:out)
  endif
  return [l:a, l:b, len(s:Cells(l:out[0]))]
endfunction

" The lines of one table, columns padded to the widest cell.
function! s:AlignedTable(lines) abort
  let l:ind = matchstr(a:lines[0], '^\s*')
  let l:rows = map(copy(a:lines), '[v:val =~# s:sep_pat, s:Cells(v:val)]')
  let l:n = max(map(copy(l:rows), 'len(v:val[1])'))
  let l:w = repeat([1], l:n)
  for [l:sep, l:cells] in l:rows
    if !l:sep
      for l:i in range(len(l:cells))
        let l:w[l:i] = max([l:w[l:i], strdisplaywidth(l:cells[l:i])])
      endfor
    endif
  endfor
  " Columns whose |---:| ends in a colon are right-aligned (1), |:---:|
  " centred (2).
  let l:right = repeat([0], l:n)
  for [l:sep, l:cells] in l:rows
    if l:sep
      for l:i in range(min([l:n, len(l:cells)]))
        let l:right[l:i] = l:cells[l:i] =~# '\C^:-*:$' ? 2 : l:cells[l:i] =~# '-:$'
      endfor
      break
    endif
  endfor
  let l:out = []
  for [l:sep, l:cells] in l:rows
    let l:cells += repeat([''], l:n - len(l:cells))
    if l:sep
      let l:parts = []
      for l:i in range(l:n)
        let l:c = l:cells[l:i]
        let l:dash = repeat('-', max([3, l:w[l:i] + 2]) - (l:c =~# '^:' ? 1 : 0) - (l:c =~# '.:$' ? 1 : 0))
        call add(l:parts, (l:c =~# '^:' ? ':' : '') . l:dash . (l:c =~# '.:$' ? ':' : ''))
      endfor
      call add(l:out, l:ind . '|' . join(l:parts, '|') . '|')
    else
      let l:parts = []
      for l:i in range(l:n)
        let l:np = max([1, l:w[l:i]]) - strdisplaywidth(l:cells[l:i])
        let l:pad = repeat(' ', l:np)
        call add(l:parts, l:right[l:i] == 2 ? repeat(' ', l:np / 2) . l:cells[l:i] . repeat(' ', l:np - l:np / 2)
              \ : l:right[l:i] ? l:pad . l:cells[l:i] : l:cells[l:i] . l:pad)
      endfor
      call add(l:out, l:ind . '| ' . join(l:parts, ' | ') . ' |')
    endif
  endfor
  return l:out
endfunction

" a:lines with every table lined up (changed in place, and returned).
function! s:AlignTables(lines) abort
  let l:i = match(a:lines, s:row_pat)
  while l:i >= 0
    let l:e = l:i
    while l:e + 1 < len(a:lines) && a:lines[l:e + 1] =~# s:row_pat
      let l:e += 1
    endwhile
    let a:lines[l:i : l:e] = s:AlignedTable(a:lines[l:i : l:e])
    let l:i = match(a:lines, s:row_pat, l:e + 1)
  endwhile
  return a:lines
endfunction

" Cursor to the start of cell a:cell's text on line a:lnum.
function! s:ToCell(lnum, cell) abort
  let l:line = getline(a:lnum)
  let l:pos = matchend(l:line, '^\s*|')
  for l:i in range(a:cell)
    let l:pos = matchend(l:line, '\%(\\\)\@<!|', l:pos)
  endfor
  " At the cell's text (right-aligned cells start with spaces).
  let l:text = matchend(l:line, '^ *\ze[^ |]', l:pos)
  call cursor(a:lnum, (l:text > 0 ? l:text : l:pos + 1) + 1)
endfunction

" A new empty row after a:lnum with a:n cells.
function! s:AddRow(lnum, n) abort
  call append(a:lnum, matchstr(getline(a:lnum), '^\s*') . '|' . repeat('   |', a:n))
endfunction

" Tab (1) / Shift-Tab (-1) / Enter (0) / Shift-Enter (2) in a table, in insert mode.
function! s:TableMove(how) abort
  let l:lnum = line('.')
  let l:cell = s:CellAt(getline('.'), col('.') - 1)
  let [l:a, l:b, l:n] = s:AlignTable(l:lnum)
  let l:cell = min([l:cell, l:n - 1])
  if a:how == 1
    if l:cell + 1 < l:n
      return s:ToCell(l:lnum, l:cell + 1)
    endif
    let l:next = s:NextRow(l:lnum, l:b, 1)
    if l:next == 0
      call s:AddRow(l:b, l:n)
      call s:AlignTable(l:b + 1)
      let l:next = l:b + 1
    endif
    return s:ToCell(l:next, 0)
  elseif a:how == -1
    if l:cell > 0
      return s:ToCell(l:lnum, l:cell - 1)
    endif
    let l:prev = s:NextRow(l:lnum, l:a, -1)
    return l:prev == 0 ? s:ToCell(l:lnum, 0) : s:ToCell(l:prev, l:n - 1)
  endif
  if a:how == 2
    " Up: the same column in the row above (skipping |---|); stays at the top.
    let l:prev = s:NextRow(l:lnum, l:a, -1)
    return s:ToCell(l:prev == 0 ? l:lnum : l:prev, l:cell)
  endif
  let l:next = s:NextRow(l:lnum, l:b, 1)
  if l:next == 0
    call s:AddRow(l:b, l:n)
    call s:AlignTable(l:b + 1)
    let l:next = l:b + 1
  endif
  call s:ToCell(l:next, l:cell)
endfunction

" The next (a:dir 1) / previous (-1) row that is not a |---| line, within
" the table ending / starting at a:limit; 0 if none.
function! s:NextRow(lnum, limit, dir) abort
  let l:l = a:lnum + a:dir
  while a:dir > 0 ? l:l <= a:limit : l:l >= a:limit
    if getline(l:l) !~# s:sep_pat
      return l:l
    endif
    let l:l += a:dir
  endwhile
  return 0
endfunction

" Insert-mode Tab / Shift-Tab: table moves in a table, else what they did.
function! s:TableTab(dir) abort
  if !s:InTable(line('.'))
    " On a list item, before its text (a fresh bullet): indent / outdent
    " the whole item by 2.
    let l:p = s:ListParts(getline('.'))
    if !empty(l:p) && col('.') > len(l:p[0]) && col('.') <= len(l:p[0] . l:p[1] . l:p[2]) + 1
          \ && (a:dir > 0 || l:p[0] !=# '')
      return "\<Cmd>call " . s:sid . "ShiftItem(" . a:dir . ")\<CR>"
    endif
    return a:dir > 0 ? "\<Tab>" : "\<S-Tab>"
  endif
  return "\<Cmd>call " . s:sid . "TableMove(" . a:dir . ")\<CR>"
endfunction

function! s:TableShiftCR() abort
  return s:InTable(line('.')) ? "\<Cmd>call " . s:sid . "TableMove(2)\<CR>" : "\<CR>"
endfunction

" Leaving insert mode in a table: line it up, cursor staying in its cell.
function! s:TableLeave() abort
  if !s:InTable(line('.'))
    return
  endif
  let l:cell = s:CellAt(getline('.'), col('.') - 1)
  call s:AlignTable(line('.'))
  call s:ToCell(line('.'), l:cell)
endfunction

" --- sort a table, align a column ---

" A cell's sort key [kind, number, text]: kind 0 a number ($5, 1,234, 12%,
" -3.5, 2h), 1 text (as shown: links as their titles, any case), 2 empty.
function! s:CellSortKey(cell) abort
  let l:t = tolower(s:Visible(substitute(a:cell, '\C\\|', '|', 'g')))
  let l:t = substitute(l:t, '\C\*\*\|`\|^\s\+\|\s\+$', '', 'g')
  if l:t ==# ''
    return [2, 0.0, '']
  endif
  let l:m = matchlist(l:t, '\C^\([-+]\=\)\$\=\(\d[0-9,]*\%(\.\d*\)\=\|\.\d\+\)\s*\%(%\|\a\{1,3}\)\=$')
  if !empty(l:m)
    return [0, str2float(l:m[1] . substitute(l:m[2], ',', '', 'g')), l:t]
  endif
  return [1, 0.0, l:t]
endfunction

" -1 / 0 / 1: a:a before / same as / after a:b, a:dir 1 up, -1 down;
" empty cells last either way.
function! s:SortKeyCmp(a, b, dir) abort
  if a:a[0] != a:b[0]
    return a:a[0] == 2 ? 1 : a:b[0] == 2 ? -1 : a:dir * (a:a[0] - a:b[0])
  endif
  let l:x = a:a[0] == 0 ? a:a[1] : a:a[2]
  let l:y = a:b[0] == 0 ? a:b[1] : a:b[2]
  return l:x == l:y ? 0 : (l:x > l:y ? a:dir : -a:dir)
endfunction

" The table under the cursor: [first, last, separator line or 0, column
" under the cursor], or [] (with a message) when it can't be changed.
function! s:TableHere() abort
  if !s:InTable(line('.'))
    call s:Err('not in a table')
    return []
  endif
  if search('\C^<!-- worknotes: generated page', 'nw') > 0
    call s:Err('a generated page - it is rebuilt on save')
    return []
  endif
  let [l:a, l:b] = s:TableRange(line('.'))
  let l:sep = 0
  for l:l in range(l:a, l:b)
    if getline(l:l) =~# s:sep_pat
      let l:sep = l:l
      break
    endif
  endfor
  return [l:a, l:b, l:sep, s:CellAt(getline('.'), col('.') - 1)]
endfunction

" <Leader>ts / :WorknotesSortTable[!] [column]: sort the rows under the
" header (all rows without a |---| line) by a column: a number or a header
" (else the cursor's). a:dir 1 up, -1 down, 0 up unless that is how it is
" sorted already (then down: pressing again turns it round).
function! s:SortTable(dir, col) abort
  let l:t = s:TableHere()
  if empty(l:t)
    return
  endif
  let [l:a, l:b, l:sep, l:cell] = l:t
  let l:first = l:sep > 0 ? l:sep + 1 : l:a
  if a:col =~# '\C^\d\+$'
    let l:cell = str2nr(a:col) - 1
  elseif a:col !=# ''
    let l:heads = map(s:Cells(getline(l:a)), 'tolower(s:Visible(v:val))')
    let l:cell = index(l:heads, tolower(trim(a:col)))
    if l:cell < 0
      return s:Err('no column "' . a:col . '" in this table')
    endif
  endif
  if l:cell < 0 || l:cell >= len(s:Cells(getline(l:a)))
    return s:Err('no column ' . (l:cell + 1) . ' in this table')
  endif
  if l:first > l:b
    return s:Err('no rows to sort')
  endif
  let l:rows = map(getline(l:first, l:b), '[s:CellSortKey(get(s:Cells(v:val), l:cell, "")), v:val]')
  let l:dir = a:dir
  if l:dir == 0
    " Up, unless it is sorted up already (and not all the same): then down.
    let l:dir = 1
    let [l:up, l:same] = [1, 1]
    for l:i in range(1, len(l:rows) - 1)
      let l:c = s:SortKeyCmp(l:rows[l:i - 1][0], l:rows[l:i][0], 1)
      let l:up = l:up && l:c <= 0
      let l:same = l:same && l:c == 0
    endfor
    if l:up && !l:same
      let l:dir = -1
    endif
  endif
  let l:new = map(sort(l:rows, {x, y -> s:SortKeyCmp(x[0], y[0], l:dir)}), 'v:val[1]')
  let l:lnum = line('.')
  if l:new !=# getline(l:first, l:b)
    call setline(l:first, l:new)
  endif
  call s:AlignTable(l:a)
  call s:ToCell(l:lnum, l:cell)
  let l:name = l:sep == 0 ? '' : s:Visible(get(s:Cells(getline(l:a)), l:cell, ''))
  echo 'worknotes: sorted by ' . (l:name ==# '' ? 'column ' . (l:cell + 1) : l:name) . (l:dir > 0 ? ', up' : ', down')
endfunction

function! s:AlignNames(lead, line, pos) abort
  return filter(['left', 'center', 'right'], 'v:val =~# "^" . a:lead')
endfunction

" <Leader>tl / tc / tr: the column under the cursor left / center / right
" (its |---| cell); a table without a |---| line gets one under its first row.
function! s:AlignTableColumn(how) abort
  let l:how = tolower(a:how)
  let l:i = index(['left', 'center', 'centre', 'right'], l:how)
  if l:i < 0
    return s:Err('align left, center or right')
  endif
  let l:t = s:TableHere()
  if empty(l:t)
    return
  endif
  let [l:a, l:b, l:sep, l:cell] = l:t
  let l:lnum = line('.')
  let l:n = len(s:Cells(getline(l:a)))
  if l:sep == 0
    call append(l:a, matchstr(getline(l:a), '^\s*') . '|' . repeat('---|', l:n))
    let l:sep = l:a + 1
    let l:lnum += l:lnum > l:a
  endif
  let l:cells = s:Cells(getline(l:sep))
  let l:cells += repeat(['---'], max([0, l:cell + 1 - len(l:cells)]))
  let l:cells[l:cell] = ['---', ':---:', ':---:', '---:'][l:i]
  call setline(l:sep, matchstr(getline(l:sep), '^\s*') . '|' . join(l:cells, '|') . '|')
  call s:AlignTable(l:a)
  call s:ToCell(l:lnum == l:sep ? l:lnum + 1 : l:lnum, l:cell)
  echo 'worknotes: column ' . (l:cell + 1) . ' ' . (l:i == 2 ? 'center' : l:how)
endfunction

" <Leader>nT / :WorknotesTable [cols [rows]]: a new table below the cursor.
function! s:NewTable(...) abort
  if a:0 == 0 && s:InTable(line('.'))
    return s:Err('already in a table (' . s:KeyText('<Leader>yt') . ' copies it)')
  endif
  let [l:c, l:r] = [get(a:000, 0, ''), get(a:000, 1, '')]
  if l:c ==# ''
    call inputsave()
    let l:ans = input('Table size, columns and rows incl. header (Enter = 3 2): ')
    call inputrestore()
    redraw
    let [l:c, l:r] = (split(l:ans) + ['', ''])[: 1]
  endif
  let l:c = str2nr(l:c) > 0 ? str2nr(l:c) : 3
  " Rows count the header row, as in vimwiki's :VimwikiTable.
  let l:r = str2nr(l:r) > 0 ? str2nr(l:r) : 2
  let l:lines = ['|' . repeat('   |', l:c), '|' . repeat('---|', l:c)] + repeat(['|' . repeat('   |', l:c)], max([1, l:r - 1]))
  let l:at = line('.')
  if getline(l:at) !=# ''
    call append(l:at, '')
    let l:at += 1
  endif
  call append(l:at, l:lines)
  call s:AlignTable(l:at + 1)
  call s:ToCell(l:at + 1, 0)
  startinsert
endfunction

" <Leader>yt in a table: copy it to paste into Word, Outlook or Teams (a
" formatted table) or Excel (cells).
function! s:CopyTable() abort
  if !s:InTable(line('.'))
    return s:Err('not in a table')
  endif
  let [l:a, l:b] = s:TableRange(line('.'))
  let s:inline_copy = 1
  try
    let [l:html, l:rows] = s:TableHtml(getline(l:a, l:b), 'font-family:Arial,Helvetica,sans-serif;')
  finally
    let s:inline_copy = 0
  endtry
  let l:n = max(map(copy(l:rows), 'len(v:val)'))
  call s:ClipHtml(l:html, map(copy(l:rows), 'join(v:val, "\t")'),
        \ printf('table copied (%d columns, %d rows)', l:n, len(l:rows)))
endfunction

" --- tables from a paste (Excel, Word, web pages: cells split by Tab) ------

" Rows of cells in a:text (lines joined by "\n"), cells split by the pattern
" a:sep ('\t', or ' \{2,}'). Excel's "quoted" cells may hold the separator,
" newlines and "" for a quote.
function! s:SplitCells(text, sep) abort
  let l:t = a:text
  let [l:rows, l:p, l:n] = [[[]], 0, len(a:text)]
  let l:plain = '\C^\%(\%(' . a:sep . '\)\@![^\n]\)*'
  let l:quoted = '\C^"\%(\_[^"]\|""\)*"\ze\%(' . a:sep . '\|\n\|$\)'
  while 1
    let l:e = l:t[l:p] ==# '"' ? matchend(l:t, l:quoted, l:p) : -1
    if l:e > 0
      call add(l:rows[-1], substitute(strpart(l:t, l:p + 1, l:e - l:p - 2), '""', '"', 'g'))
    else
      let l:e = max([l:p, matchend(l:t, l:plain, l:p)])
      call add(l:rows[-1], strpart(l:t, l:p, l:e - l:p))
    endif
    let l:p = l:e
    if l:p >= l:n
      break
    elseif l:t[l:p] ==# "\n"
      call add(l:rows, [])
      let l:p += 1
    else
      let l:e = matchend(l:t, '\C^\%(' . a:sep . '\)', l:p)
      if l:e <= l:p
        break
      endif
      let l:p = l:e
    endif
  endwhile
  return l:rows
endfunction

" One cell as table text: on one line, spaces trimmed, | escaped.
function! s:CleanCell(cell) abort
  let l:c = substitute(a:cell, '[\r\n\t' . nr2char(160) . ']', ' ', 'g')
  let l:c = substitute(substitute(l:c, ' \{2,}', ' ', 'g'), '^ \| $', '', 'g')
  return substitute(l:c, '\\\@<!|', '\\|', 'g')
endfunction

" Markdown table lines (not yet lined up) for rows of cells: the first row is
" the header; empty rows and empty columns at the end are dropped; columns
" of numbers are right-aligned.
function! s:TableLines(rows, ind) abort
  let l:rows = filter(map(copy(a:rows), 'map(copy(v:val), "s:CleanCell(v:val)")'), 'join(v:val, "") !=# ""')
  if empty(l:rows)
    return []
  endif
  let l:n = max(map(copy(l:rows), 'len(v:val)'))
  call map(l:rows, 'v:val + repeat([""], l:n - len(v:val))')
  while l:n > 1 && empty(filter(map(copy(l:rows), 'v:val[l:n - 1]'), 'v:val !=# ""'))
    let l:n -= 1
    call map(l:rows, 'v:val[: l:n - 1]')
  endwhile
  let l:num = '\C^[-+(]\=\$\=\%(\d\{1,3}\%(,\d\{3}\)\+\|\d*\)\%(\.\d\+\)\=%\=)\=$'
  let l:seps = []
  for l:i in range(l:n)
    let l:col = filter(map(l:rows[1 :], 'v:val[l:i]'), 'v:val !=# ""')
    let l:right = !empty(l:col) && empty(filter(copy(l:col), 'v:val !~# l:num || v:val !~# ''\d'''))
    call add(l:seps, l:right ? '---:' : '---')
  endfor
  let l:out = [a:ind . '| ' . join(l:rows[0], ' | ') . ' |', a:ind . '|' . join(l:seps, '|') . '|']
  return l:out + map(l:rows[1 :], 'a:ind . "| " . join(v:val, " | ") . " |"')
endfunction

" The byte index just after the character at byte column a:col of line
" a:lnum; -1 when that is the end of the line.
function! s:PasteEnd(lnum, col) abort
  let l:line = getline(a:lnum)
  let l:e = a:col - 1 + len(matchstr(l:line, '\%' . a:col . 'c.'))
  return l:e >= len(l:line) ? -1 : l:e
endfunction

" Lines a:first..a:last just arrived (a paste; on the first line after byte
" a:before, on the last line up to byte a:after, -1 = its end). If they are
" cells split by Tab (copied from Excel, Word, a web page), they become a
" Markdown table (its own undo step: u gives the pasted text back). With
" a:manual (Visual nT) any lines do, split by Tab or else by 2+ spaces.
" Returns 1 when a table was made.
function! s:PasteTable(first, last, before, after, manual) abort
  let l:lines = getline(a:first, a:last)
  if empty(l:lines) || (!a:manual && (a:last <= a:first || match(l:lines, "\t") < 0))
    return 0
  endif
  let l:post = a:after < 0 ? '' : strpart(l:lines[-1], a:after)
  if a:after >= 0
    let l:lines[-1] = strpart(l:lines[-1], 0, a:after)
  endif
  " The paste ended with a line break (the cursor is on a new line).
  let l:newline = a:last > a:first && l:lines[-1] =~# '^\s*$'
  let l:pre = strpart(l:lines[0], 0, a:before)
  let l:lines[0] = strpart(l:lines[0], a:before)
  let l:text = substitute(join(l:lines, "\n"), '\r', '', 'g')
  " (an on-call sheet may land right under the Schedule table: still a table)
  let l:sheet = l:text =~? '^\s*role\t' && s:RelOf(expand('%:p')) ==# 'oncall.md'
  if !a:manual && (l:text !~# '[^ \t\n]\t' || s:InFence(a:first)
        \ || (!l:sheet && (s:InTable(a:first - 1) || s:InTable(a:last + 1))) || s:InGeneratedSection(a:first)
        \ || match(getline(max([1, line('$') - 2]), '$'), '\C^<!-- worknotes: generated page') >= 0)
    return 0
  endif
  let l:sep = '\t'
  if stridx(l:text, "\t") < 0
    let l:sep = ' \{2,}'
    let l:text = substitute(l:text, '\%(^\|\n\)\zs \+\| \+\ze\%(\n\|$\)', '', 'g')
  endif
  let l:rows = filter(s:SplitCells(l:text, l:sep), 'join(v:val, "") !~# ''^\s*$''')
  if !a:manual && (len(l:rows) < 2 || !empty(filter(copy(l:rows), 'len(v:val) < 2')))
    return 0
  endif
  let l:table = s:TableLines(l:rows, l:pre =~# '^\s*$' ? l:pre : '')
  if empty(l:table)
    return 0
  endif
  " A blank line between the table and any text around it.
  let l:out = []
  if l:pre !~# '^\s*$'
    let l:out = [substitute(l:pre, '\s\+$', '', ''), '']
  elseif a:first > 1 && getline(a:first - 1) !~# '^\s*$'
    let l:out = ['']
  endif
  let l:top = a:first + len(l:out)
  let l:out += l:table
  if l:post !~# '^\s*$'
    let l:out += ['', substitute(l:post, '^\s\+', '', '')]
  elseif a:last < line('$') && getline(a:last + 1) !~# '^\s*$'
    let l:out += ['']
  endif
  " Its own undo step.
  let &g:undolevels = &g:undolevels
  let l:old = a:last - a:first + 1
  call setline(a:first, l:out[: l:old - 1])
  if len(l:out) > l:old
    call append(a:last, l:out[l:old :])
  elseif len(l:out) < l:old
    silent call deletebufline('%', a:first + len(l:out), a:last)
  endif
  let l:bottom = s:AlignTable(l:top)[1]
  if mode() =~# '^i' && l:post !~# '^\s*$'
    call cursor(l:bottom + 2, 1)
  elseif mode() =~# '^i'
    " Typing goes on below the table.
    if l:newline || l:bottom == line('$') || getline(l:bottom + 1) !~# '^\s*$'
      call append(l:bottom, '')
    endif
    call cursor(l:bottom + 1, 1)
  else
    call s:ToCell(l:top, 0)
  endif
  if s:InWiki(expand('%:p')) && s:RelOf(expand('%:p')) ==# 'oncall.md'
    call s:OnCallBuffer()
  endif
  let b:worknotes_lines = line('$')
  return 1
endfunction

" --- code blocks: <Leader>nf, and code or logs from a paste -------------------

" Do a:lines (a paste) read like code or a log? Three or more lines with no
" Markdown in them (list items, headings, table rows), at least half of
" them indented 4+, a stack-trace or timestamped log line, a "key": line, a
" shell prompt, or ending in ; { }.
function! s:LooksLikeCode(lines) abort
  let l:text = filter(copy(a:lines), 'v:val =~# ''\S''')
  if len(l:text) < 3 || match(l:text, '\C^\s*\%([-*+]\s\|\d\+[.)]\s\|#\+\s\||\|```\)') >= 0
    return 0
  endif
  let l:pat = '\C^\%(\t\| \{4,}\)\s*\S\|^\s*at \S\+(\|^\%(Caused by\|Traceback\|Exception\)\>\|^\s*File "'
        \ . '\|^\[\=\d\{4}-\d\d-\d\d[T ]\d\d:\d\d\|^\[\=\d\d:\d\d:\d\d[.,]\d\|[;{}]\s*$\|^\s*"[^"]*":\s\|^\$ \S'
  return len(filter(copy(l:text), 'v:val =~# l:pat')) * 2 >= len(l:text)
endfunction

" Lines a:first..a:last just arrived (a paste, as for s:PasteTable). Code or
" a log goes into a ``` block as it is, instead of being re-wrapped as prose
" (its own undo step: u gives the pasted text back). Returns 1 when it did.
function! s:PasteCode(first, last, before, after) abort
  if a:last - a:first < 2 || !s:InWiki(expand('%:p')) || get(b:, 'worknotes_wrap', 0) <= 0
        \ || s:InFence(a:first) || s:InGeneratedSection(a:first)
    return 0
  endif
  let l:lines = getline(a:first, a:last)
  let l:post = a:after < 0 ? '' : strpart(l:lines[-1], a:after)
  if a:after >= 0
    let l:lines[-1] = strpart(l:lines[-1], 0, a:after)
  endif
  " (where it began is not known: a bullet at the start was there before)
  let l:before = a:before > 0 ? a:before : len(s:ItemPrefix(l:lines[0]))
  let l:pre = strpart(l:lines[0], 0, l:before)
  let l:lines[0] = strpart(l:lines[0], l:before)
  call map(l:lines, 'substitute(v:val, ''\r$'', "", "")')
  while !empty(l:lines) && l:lines[-1] =~# '^\s*$'
    call remove(l:lines, -1)
  endwhile
  if !s:LooksLikeCode(l:lines)
    return 0
  endif
  " Text before it on the line stays above; an empty bullet goes.
  let l:out = l:pre =~# '\C^\s*\%(\%([-*+]\|\d\+[.)]\)\s\+\%(\[.\]\s*\)\=\)\=$' ? [] : [substitute(l:pre, '\s\+$', '', '')]
  let l:top = a:first + len(l:out)
  let l:out += ['```'] + l:lines + ['```']
  let l:bottom = a:first + len(l:out) - 1
  if l:post !~# '^\s*$'
    call add(l:out, substitute(l:post, '^\s\+', '', ''))
  endif
  " Its own undo step.
  let &g:undolevels = &g:undolevels
  let l:old = a:last - a:first + 1
  call setline(a:first, l:out[: l:old - 1])
  if len(l:out) > l:old
    call append(a:last, l:out[l:old :])
  elseif len(l:out) < l:old
    silent call deletebufline('%', a:first + len(l:out), a:last)
  endif
  if mode() =~# '^i'
    " Typing goes on below the block: the list's next item, if it was in one.
    if l:post =~# '^\s*$'
      let l:p = s:ListParts(l:pre)
      call append(l:bottom, empty(l:p) ? '' : s:NextItem(l:p))
    endif
    call cursor(l:bottom + 1, col([l:bottom + 1, '$']))
  else
    call cursor(l:top + 1, 1)
  endif
  let b:worknotes_lines = line('$')
  redraw   " (over Vim's own 'N more lines': no hit-Enter prompt)
  echo 'worknotes: pasted as a code block (u gives the plain paste back)'
  return 1
endfunction

" <Leader>nf: a ``` code block. Normal mode: an empty one at the cursor line
" (below it when the line has text), ready to type or paste in. Visual:
" around the selected lines.
function! s:NewFence(first, last) abort
  if a:first > 0
    call append(a:last, '```')
    call append(a:first - 1, '```')
    call cursor(a:first + 1, 1)
  else
    let l:at = line('.')
    if getline(l:at) =~# '\C^\s*\%(\%([-*+]\|\d\+[.)]\)\s*\)\=$'
      call setline(l:at, '```')
      call append(l:at, ['', '```'])
    else
      let l:at = s:SpanAt(l:at)[1] + 1
      call append(l:at, ['```', '', '```'])
      let l:at += 1
    endif
    call cursor(l:at + 1, 1)
    startinsert
  endif
  let b:worknotes_lines = line('$')
endfunction

" Visual <Leader>nT: the selected lines become a table (cells split by Tab,
" or else by 2 or more spaces).
function! s:TableFromSelection(first, last) abort
  if !s:PasteTable(a:first, a:last, 0, -1, 1)
    echo 'worknotes: nothing to make a table of'
  endif
endfunction

" ============================================================================
" === Step 23: sharing a page as an Outlook email draft (<Leader>yO) ===
" ============================================================================

let s:letter = {'navy': '#142c41', 'accent': '#f0512c', 'link': '#0079c1'}

function! s:Letter(key) abort
  return get(get(g:, 'worknotes_letterhead', {}), a:key, s:letter[a:key])
endfunction

function! s:Esc(text) abort
  return substitute(substitute(substitute(substitute(a:text, '&', '\&amp;', 'g'), '<', '\&lt;', 'g'), '>', '\&gt;', 'g'), '"', '\&quot;', 'g')
endfunction

" Inline Markdown -> [html, text]: web links clickable, wiki links become
" their title, file links the file name '(attached)', @Name -> Name.
function! s:Inline(text) abort
  let l:keep = []   " protected pieces: [html, text]
  let l:t = a:text
  " [[target|Title]] and [[target]]
  let l:t = substitute(l:t, '\[\[\([^]|]*\)\%(|\([^]]*\)\)\=\]\]', '\=s:Keep(l:keep, s:WikiInline(submatch(1), submatch(2)))', 'g')
  " [text](address)
  let l:t = substitute(l:t, '\[\([^]]*\)\](\([^)]*\))', '\=s:Keep(l:keep, s:MdInline(submatch(1), submatch(2)))', 'g')
  " bare web addresses
  let l:t = substitute(l:t, '\<\%(https\=\|ftp\)://[^ <>"]*[^ <>".,;:!?)]', '\=s:Keep(l:keep, s:UrlInline(submatch(0), submatch(0)))', 'g')
  " @TysonMorris -> Tyson Morris, @ITTeam -> IT Team
  let l:t = substitute(l:t, '\C\%(^\|[^[:alnum:]_@./-]\)\zs@\(\a[[:alnum:]]*\)', '\=s:HandleWords(submatch(1))', 'g')
  let l:html = s:Esc(l:t)
  let l:html = substitute(l:html, '`\([^`]\+\)`', '<code style="font-family:Consolas,monospace;background:#f3f3f3;">\1</code>', 'g')
  let l:html = substitute(l:html, '\*\*\([^*]\+\)\*\*', '<b>\1</b>', 'g')
  let l:html = substitute(l:html, '\%(^\|\W\)\zs\*\([^* ][^*]*\)\*', '<i>\1</i>', 'g')
  let l:text = substitute(substitute(l:t, '\*\*\([^*]\+\)\*\*', '\1', 'g'), '`\([^`]\+\)`', '\1', 'g')
  for l:i in range(len(l:keep))
    let l:html = substitute(l:html, "\x01" . l:i . "\x01", escape(l:keep[l:i][0], '\&~'), '')
    let l:text = substitute(l:text, "\x01" . l:i . "\x01", escape(l:keep[l:i][1], '\&~'), '')
  endfor
  return [l:html, l:text]
endfunction

" A handle's words: a space before each capital that starts a new word.
function! s:HandleWords(handle) abort
  return substitute(substitute(a:handle, '\C\l\zs\ze\u', ' ', 'g'), '\C\u\zs\ze\u\l', ' ', 'g')
endfunction

function! s:Keep(list, pair) abort
  call add(a:list, a:pair)
  return "\x01" . (len(a:list) - 1) . "\x01"
endfunction

function! s:WikiInline(target, title) abort
  if a:target =~# '\C^\%(file\|local\):'
    let l:name = a:title !=# '' ? a:title : fnamemodify(a:target, ':t')
    if get(s:, 'inline_copy', 0)
      return [s:Esc(l:name), l:name]
    endif
    return [s:Esc(l:name) . ' <span style="color:#777;">(attached)</span>', l:name . ' (attached)']
  endif
  if a:target =~# '^\a\a\+://'
    return s:UrlInline(a:target, a:title !=# '' ? a:title : a:target)
  endif
  let l:name = a:title !=# '' ? a:title : fnamemodify(a:target, ':t')
  return [s:Esc(l:name), l:name]
endfunction

function! s:MdInline(text, target) abort
  let l:url = substitute(a:target, '\s\+".*"$', '', '')
  if l:url =~# '\C^\%(\a\a\+://\|mailto:\)'
    return s:UrlInline(l:url, a:text)
  endif
  if l:url =~# '\C^\%(file\|local\):'
    return s:WikiInline(l:url, a:text)
  endif
  return [s:Esc(a:text), a:text]
endfunction

function! s:UrlInline(url, text) abort
  return ['<a href="' . s:Esc(a:url) . '" style="color:' . s:Letter('link') . ';">' . s:Esc(a:text) . '</a>',
        \ a:text ==# a:url ? a:url : a:text . ' (' . a:url . ')']
endfunction

" A Markdown table's lines -> [html lines, rows of cell text]: the first row
" is the header, |---:| columns are right-aligned. a:style is added to the
" <table> style.
function! s:TableHtml(lines, style) abort
  let l:right = []
  for l:r in a:lines
    if l:r =~# s:sep_pat
      let l:right = map(s:Cells(l:r), 'v:val =~# ''\C^:-*:$'' ? 2 : v:val =~# ''-:$''')
      break
    endif
  endfor
  let l:html = ['<table cellpadding="4" cellspacing="0" border="1" style="border-collapse:collapse;border-color:#cccccc;margin:0 0 10px 0;font-size:13px;' . a:style . '">']
  let l:text = []
  let l:head = 1
  for l:r in a:lines
    if l:r =~# s:sep_pat
      continue
    endif
    let l:cells = map(s:Cells(l:r), 's:Inline(substitute(v:val, ''\\|'', "|", "g"))')
    let l:tag = l:head ? 'th' : 'td'
    let l:tds = []
    for l:i in range(len(l:cells))
      call add(l:tds, '<' . l:tag . ' style="text-align:' . ['left', 'right', 'center'][get(l:right, l:i, 0)] . ';'
            \ . (l:head ? 'background:#f3f3f3;' : '') . '">' . l:cells[l:i][0] . '</' . l:tag . '>')
    endfor
    call add(l:html, '<tr>' . join(l:tds, '') . '</tr>')
    call add(l:text, map(copy(l:cells), 'v:val[1]'))
    let l:head = 0
  endfor
  return [l:html + ['</table>'], l:text]
endfunction

" The page's lines -> [meta [[key, html, text]], body html lines, body text
" lines]. Dividers, hidden markers, generated sources and the Files section
" are left out; wrapped items and paragraphs are joined. With a:1 (a copy
" for Teams / Word / email, not the share) the title and header lines stay
" in the body and headings have the text's own colour. With a:2 (an
" excerpt: selected lines) header lines stay in the body too.
function! s:Convert(lines, rel, ...) abort
  let l:copy = get(a:000, 0, 0)
  let l:excerpt = get(a:000, 1, 0)
  let l:lines = s:Logical(a:lines)[0]
  let l:kind = s:PageKind(a:rel)
  let l:visible_src = a:rel ==# 'todos.md' || l:kind ==# 'person'
  let l:meta = []
  let l:html = []
  let l:text = []
  let l:first = match(l:lines, '\C^##\s')
  let l:para = []
  let l:stack = []   " open <ul> indents
  let l:sect = ''
  let l:gen = 0
  let l:i = 0
  let l:n = len(l:lines)
  while l:i < l:n
    let l:line = l:lines[l:i]
    let l:i += 1
    " Lines that end a paragraph or list.
    let l:item = s:ItemPrefix(l:line)
    let l:plain = !(l:line =~# '^\s*$' || l:line =~# '^\s*#' || l:item !=# '' || l:line =~# '^\s*|'
          \ || l:line =~# '^\s*```' || l:line =~# s:rule_pat || l:line =~# '^<!--')
    if !empty(l:para) && !l:plain
      let l:p = s:Inline(join(l:para, ' '))
      call add(l:html, '<p style="margin:0 0 10px 0;">' . l:p[0] . '</p>')
      call extend(l:text, [l:p[1], ''])
      let l:para = []
    endif
    if !empty(l:stack) && l:item ==# '' && !(l:line =~# '^\s\+\S' && l:plain)
      call extend(l:html, repeat(['</ul>'], len(l:stack)))
      let l:stack = []
      call add(l:text, '')
    endif
    if l:i == 1 && l:line =~# '^#\s'
      " The share has the title in the letterhead.
      if l:copy
        let l:t = s:Inline(matchstr(l:line, '^#\s\+\zs.\{-}\ze\s*$'))
        call add(l:html, '<h1 style="font-size:22px;margin:0 0 10px 0;">' . l:t[0] . '</h1>')
        call extend(l:text, [l:t[1], ''])
      endif
      continue
    elseif l:line =~# '^\s*$' || l:line =~# s:rule_pat || l:line =~# '^<!--'
      continue
    elseif (l:first < 0 || l:i - 1 < l:first) && l:line =~# s:header_pat
      let l:k = matchstr(l:line, '^[^:]*')
      let l:v = s:Inline(substitute(l:line, '^[^:]*:\s*', '', ''))
      if l:copy || l:excerpt
        call add(l:html, '<p style="margin:0 0 4px 0;"><b>' . s:Esc(l:k) . ':</b> ' . l:v[0] . '</p>')
        call add(l:text, l:k . ': ' . l:v[1])
      else
        call add(l:meta, [l:k, l:v[0], l:v[1]])
      endif
      continue
    elseif l:line =~# '^##\{1,3}\s'
      let l:sect = matchstr(l:line, '^#\+\s\+\zs.\{-}\ze\s*$')
      let l:level = len(matchstr(l:line, '^#\+'))
      let l:gen = 0
      for [l:pat, l:type] in s:gen_sections
        let l:gen = l:gen || l:line =~# l:pat
      endfor
      " An empty section (only blanks / dividers before the next heading) is left out.
      let l:j = l:i
      while l:j < l:n && (l:lines[l:j] =~# '^\s*$' || l:lines[l:j] =~# s:rule_pat || l:lines[l:j] =~# '^<!--')
        let l:j += 1
      endwhile
      let l:skip = l:sect =~# '\C^\%(Files\|Links and Files\)$' || l:j >= l:n || (l:lines[l:j] =~# '^#\{1,' . l:level . '}\s')
      if l:skip
        " The Files section: its files go as attachments instead.
        while l:i < l:n && l:lines[l:i] !~# '^##\=\s'
          let l:i += 1
        endwhile
        continue
      endif
      let l:sz = l:level == 2 ? 18 : 15
      call add(l:html, '<h' . l:level . ' style="font-size:' . l:sz . 'px;' . (l:copy ? '' : 'color:' . s:Letter('navy') . ';') . 'margin:18px 0 8px 0;'
            \ . (l:level == 2 && !l:copy ? 'border-bottom:1px solid #dddddd;padding-bottom:3px;' : '') . '">' . s:Inline(l:sect)[0] . '</h' . l:level . '>')
      call extend(l:text, [s:Inline(l:sect)[1], repeat(l:level == 2 ? '=' : '-', strchars(l:sect)), ''])
    elseif l:line =~# '^\s*```'
      let l:code = []
      while l:i < l:n && l:lines[l:i] !~# '^\s*```'
        call add(l:code, l:lines[l:i])
        let l:i += 1
      endwhile
      let l:i += 1
      call add(l:html, '<pre style="font-family:Consolas,monospace;font-size:12px;background:#f3f3f3;padding:8px;margin:0 0 10px 0;">'
            \ . join(map(copy(l:code), 's:Esc(v:val)'), '<br>') . '</pre>')
      call extend(l:text, l:code + [''])
    elseif l:line =~# '^\s*|'
      let l:rows = [l:line]
      while l:i < l:n && l:lines[l:i] =~# '^\s*|'
        call add(l:rows, l:lines[l:i])
        let l:i += 1
      endwhile
      let [l:th, l:tt] = s:TableHtml(l:rows, '')
      call extend(l:html, l:th)
      call extend(l:text, map(l:tt, 'join(v:val, " | ")') + [''])
    elseif l:item !=# ''
      let l:ind = strdisplaywidth(matchstr(l:line, '^\s*'))
      while !empty(l:stack) && l:stack[-1] > l:ind
        call remove(l:stack, -1)
        call add(l:html, '</ul>')
      endwhile
      if empty(l:stack) || l:stack[-1] < l:ind
        call add(l:stack, l:ind)
        call add(l:html, '<ul style="margin:0 0 6px 0;padding-left:22px;">')
      endif
      let l:body = strpart(l:line, len(l:item))
      if l:item =~# '\C^\s*[-*+]\s\+$' && l:body =~# '^!\s*\S'
        let [l:item, l:body] = ['!', substitute(l:body, '^!\s*', '', '')]
      endif
      " Generated lines: their source (hidden in Vim) goes, or stays as text.
      if l:gen || l:kind =~# '\C^\%(project\|area\|resource\|series\|links\|allitems\)$' || l:visible_src
        let l:src = matchstr(l:body, '\s\+\zs\[\[/[^]]\+\]\]$')
        if l:src !=# '' && l:body !~# '^\s*\[\[/[^]]\+\]\]$'
          let l:body = substitute(l:body, '\s\+\[\[/[^]]\+\]\]$', '', '')
          if l:visible_src
            let l:body .= ' (' . s:Inline(l:src)[1] . ')'
          endif
        endif
      endif
      let l:body = substitute(l:body, '\s\s\[\[[^]]\+\]\]$', '', '')   " Carried Over's short links
      let l:in = s:Inline(l:body)
      let l:box = matchstr(l:item, '\[\zs.\ze\]')
      let l:pad = repeat('  ', len(l:stack) - 1)
      if l:item =~# '^\s*!'
        call add(l:html, '<li style="list-style:none;margin:0 0 3px -18px;"><b>Decision:</b> ' . l:in[0] . '</li>')
        call add(l:text, l:pad . 'Decision: ' . l:in[1])
      elseif l:box ==# ''
        call add(l:html, '<li style="margin:0 0 3px 0;">' . l:in[0] . '</li>')
        call add(l:text, l:pad . '- ' . l:in[1])
      elseif l:box ==# '-'
        call add(l:html, '<li style="list-style:none;margin:0 0 3px -18px;">&#9746;&#65038; <s>' . l:in[0] . '</s></li>')
        call add(l:text, l:pad . '[-] ' . l:in[1])
      else
        let l:done = l:box =~# '[xX]'
        call add(l:html, '<li style="list-style:none;margin:0 0 3px -18px;">' . (l:done ? '&#9745;&#65038;' : '&#9744;&#65038;') . ' ' . l:in[0] . '</li>')
        call add(l:text, l:pad . (l:done ? '[x] ' : '[ ] ') . l:in[1])
      endif
    else
      call add(l:para, substitute(l:line, '^\s\+\|\s\+$', '', 'g'))
    endif
  endwhile
  if !empty(l:para)
    let l:p = s:Inline(join(l:para, ' '))
    call add(l:html, '<p style="margin:0 0 10px 0;">' . l:p[0] . '</p>')
    call add(l:text, l:p[1])
  endif
  call extend(l:html, repeat(['</ul>'], len(l:stack)))
  return [l:meta, l:html, l:text]
endfunction

" The whole letterhead email (HTML lines). Outlook draws HTML with Word,
" so: tables and inline styles only.
function! s:Letterhead(title, sub, meta, body, files) abort
  return ['<!DOCTYPE html>', '<html><head><meta http-equiv="Content-Type" content="text/html; charset=utf-8"></head>',
        \ '<body style="margin:0;padding:0;background:#ffffff;">',
        \ '<table width="100%" cellpadding="0" cellspacing="0" border="0"><tr><td align="left">']
        \ + s:LetterTable(a:title, a:sub, a:meta, a:body, a:files) + ['</td></tr></table>', '</body></html>']
endfunction

" The letterhead itself: one 680 wide table (what goes above the signature
" in a message Outlook made).
function! s:LetterTable(title, sub, meta, body, files) abort
  let l:navy = s:Letter('navy')
  let l:out = ['<table width="680" cellpadding="0" cellspacing="0" border="0" style="width:680px;font-family:Arial,Helvetica,sans-serif;color:#222222;">']
  call extend(l:out, [
        \ '<tr><td style="background:' . l:navy . ';height:10px;line-height:10px;font-size:0;">&nbsp;</td></tr>',
        \ '<tr><td style="background:' . s:Letter('accent') . ';height:3px;line-height:3px;font-size:0;">&nbsp;</td></tr>',
        \ '<tr><td style="padding:18px 24px 2px 24px;font-size:24px;font-weight:bold;color:' . l:navy . ';">' . s:Esc(a:title) . '</td></tr>',
        \ '<tr><td style="padding:0 24px 12px 24px;font-size:13px;color:#777777;">' . s:Esc(a:sub) . '</td></tr>'])
  if !empty(a:meta)
    call add(l:out, '<tr><td style="padding:0 24px 8px 24px;"><table cellpadding="2" cellspacing="0" border="0" style="font-size:13px;">')
    for [l:k, l:h, l:t] in a:meta
      call add(l:out, '<tr><td style="color:#777777;padding-right:12px;vertical-align:top;">' . s:Esc(l:k) . '</td><td>' . l:h . '</td></tr>')
    endfor
    call add(l:out, '</table></td></tr>')
  endif
  call add(l:out, '<tr><td style="padding:4px 24px 20px 24px;font-size:14px;line-height:1.45;">')
  call extend(l:out, a:body)
  if !empty(a:files)
    call add(l:out, '<h2 style="font-size:18px;color:' . l:navy . ';margin:18px 0 8px 0;border-bottom:1px solid #dddddd;padding-bottom:3px;">Attachments</h2>')
    call add(l:out, '<ul style="margin:0;padding-left:22px;">' . join(map(copy(a:files), '"<li>" . s:Esc(fnamemodify(v:val, ":t")) . "</li>"'), '') . '</ul>')
  endif
  call extend(l:out, ['</td></tr>', '</table>'])
  return l:out
endfunction

" --- drafts and base64 -----------------------------------------------------------

" Where shared drafts live.
function! s:ShareDir() abort
  return s:FilesDir() !=# '' ? s:FilesDir() : s:Slash(expand('~/worknotes-shared'))
endfunction

let s:b64 = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'

" base64 of a blob (Vim's own when it has one), in lines of 76.
function! s:Base64(blob) abort
  if exists('*base64_encode')
    let l:s = base64_encode(a:blob)
  else
    let l:out = []
    let l:n = len(a:blob)
    let l:i = 0
    while l:i < l:n
      let l:b1 = l:i + 1 < l:n ? a:blob[l:i + 1] : 0
      let l:b2 = l:i + 2 < l:n ? a:blob[l:i + 2] : 0
      let l:v = a:blob[l:i] * 65536 + l:b1 * 256 + l:b2
      call add(l:out, s:b64[l:v / 262144] . s:b64[(l:v / 4096) % 64]
            \ . (l:i + 1 < l:n ? s:b64[(l:v / 64) % 64] : '=') . (l:i + 2 < l:n ? s:b64[l:v % 64] : '='))
      let l:i += 3
    endwhile
    let l:s = join(l:out, '')
  endif
  return map(range(0, len(l:s) - 1, 76), 'strpart(l:s, v:val, 76)')
endfunction

" UTF-8 text lines as a blob (via a temporary file: native and exact).
function! s:TextBlob(lines) abort
  let l:tmp = tempname()
  call writefile(a:lines, l:tmp, 'b')
  let l:b = readblob(l:tmp)
  call delete(l:tmp)
  return l:b
endfunction

function! s:MimeType(name) abort
  let l:e = tolower(fnamemodify(a:name, ':e'))
  return get({'pdf': 'application/pdf', 'png': 'image/png', 'jpg': 'image/jpeg', 'jpeg': 'image/jpeg', 'gif': 'image/gif',
        \ 'txt': 'text/plain', 'csv': 'text/csv', 'htm': 'text/html', 'html': 'text/html',
        \ 'doc': 'application/msword', 'xls': 'application/vnd.ms-excel', 'ppt': 'application/vnd.ms-powerpoint',
        \ 'docx': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        \ 'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        \ 'pptx': 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
        \ 'zip': 'application/zip', 'msg': 'application/vnd.ms-outlook', 'eml': 'message/rfc822'}, l:e, 'application/octet-stream')
endfunction

" A MIME header value: plain when ASCII, else =?UTF-8?B?...?=.
function! s:MimeWord(text) abort
  return a:text =~# '^[\x20-\x7e]*$' ? a:text : '=?UTF-8?B?' . join(s:Base64(s:TextBlob([a:text])), '') . '?='
endfunction

" The draft (.eml lines, without line ends): an unsent message Outlook opens
" as a new email.
function! s:Eml(subject, text, html, files) abort
  let l:id = 'worknotes-' . localtime() . '-' . rand() % 100000
  let [l:mixed, l:related, l:alt] = [l:id . '-m', l:id . '-r', l:id . '-a']
  let l:out = ['X-Unsent: 1', 'Subject: ' . s:MimeWord(a:subject), 'MIME-Version: 1.0',
        \ 'Content-Type: multipart/mixed; boundary="' . l:mixed . '"', '', 'This is a multi-part message in MIME format.', '',
        \ '--' . l:mixed, 'Content-Type: multipart/related; boundary="' . l:related . '"', '',
        \ '--' . l:related, 'Content-Type: multipart/alternative; boundary="' . l:alt . '"', '',
        \ '--' . l:alt, 'Content-Type: text/plain; charset="utf-8"', 'Content-Transfer-Encoding: base64', '']
  call extend(l:out, s:Base64(s:TextBlob(a:text)))
  call extend(l:out, ['', '--' . l:alt, 'Content-Type: text/html; charset="utf-8"', 'Content-Transfer-Encoding: base64', ''])
  call extend(l:out, s:Base64(s:TextBlob(a:html)))
  call extend(l:out, ['', '--' . l:alt . '--', ''])
  call extend(l:out, ['--' . l:related . '--', ''])
  for l:f in a:files
    let l:name = s:MimeWord(fnamemodify(l:f, ':t'))
    call extend(l:out, ['--' . l:mixed, 'Content-Type: ' . s:MimeType(l:f) . '; name="' . l:name . '"',
          \ 'Content-Transfer-Encoding: base64', 'Content-Disposition: attachment; filename="' . l:name . '"', ''])
    call extend(l:out, s:Base64(readblob(l:f)))
    call add(l:out, '')
  endfor
  call add(l:out, '--' . l:mixed . '--')
  return l:out
endfunction

" <Leader>yO / :WorknotesShare: the page as an email draft in the letterhead,
" its own files attached; opened (Outlook shows a new message to address and send).
" With a:1, a:2 (a visual selection): only those lines, no header or files.
function! s:Share(...) abort
  let l:sel = a:0 >= 2
  let l:file = expand('%:p')
  if !s:InWiki(l:file)
    return s:Err('open a wiki page first')
  endif
  silent! update
  let l:rel = s:RelOf(l:file)
  let l:title = s:PageHeading(l:file, fnamemodify(l:rel, ':t:r'))
  let l:hub = matchstr(l:rel, '\C^\%(projects\|areas\|resources\)/[^/]\+\ze/')
  let l:sub = s:Today() . (l:hub ==# '' ? '' : '  -  ' . s:PageHeading(s:Path(l:hub . '.md'), fnamemodify(l:hub, ':t')))
  let [l:meta, l:body, l:text] = l:sel ? s:Convert(getline(a:1, a:2), l:rel, 0, 1) : s:Convert(getline(1, '$'), l:rel)
  let l:files = l:sel || s:FilesDir() ==# '' ? [] : map(filter(s:FileEntries(l:rel, ''), 'v:val[0] !=# "Folders"'), 'v:val[2]')
  let l:html = s:Letterhead(l:title, l:sub, l:meta, l:body, l:files)
  let l:plain = [l:title, l:sub, ''] + map(copy(l:meta), 'v:val[0] . ": " . v:val[2]') + (empty(l:meta) ? [] : ['']) + l:text
        \ + (empty(l:files) ? [] : ['', 'Attachments:'] + map(copy(l:files), '"- " . fnamemodify(v:val, ":t")'))
  let l:dir = s:ShareDir() . '/shared'
  call mkdir(l:dir, 'p')
  let l:slug = s:Slug(l:title)
  let l:out = l:dir . '/' . (l:slug =~# '^\d\{4}-\d\d-\d\d' ? '' : s:Today() . '-') . l:slug . '.eml'
  call writefile(map(s:Eml(l:title, l:plain, l:html, l:files), 'v:val . "\r"'), l:out, 'b')
  let l:msg = 'draft "' . l:title . '" opened (' . len(l:files) . ' attachment' . (len(l:files) == 1 ? '' : 's')
        \ . ') - add recipients and send'
  let l:table = s:LetterTable(l:title, l:sub, l:meta, l:body, l:files)
  if exists('g:worknotes_share_cmd')
    " (tests) The command gets the letterhead table's file; stdin: the
    " subject, then the attachments, one a line.
    let l:f = tempname() . '.html'
    call writefile(l:table, l:f)
    call system(g:worknotes_share_cmd . ' ' . shellescape(l:f), join([l:title] + l:files, "\n") . "\n")
    call delete(l:f)
    echom 'worknotes: ' . l:msg
  elseif has('win32unix') || has('win32') || s:IsWsl()
    call s:ShareOutlook(l:table, l:title, l:files, l:out, l:msg)
  else
    call s:OpenExternal(l:out)
    echom 'worknotes: ' . l:msg
  endif
endfunction

" A Windows path for a:path (Git Bash, WSL or Windows Vim).
function! s:WinPath(path) abort
  if has('win32')
    return substitute(a:path, '/', '\\', 'g')
  elseif s:IsWsl()
    return substitute(system('wslpath -w ' . shellescape(a:path)), '\n\+$', '', '')
  endif
  return s:WinNative(a:path)
endfunction

" Classic Outlook makes the message through COM (PowerShell, in the
" background): a new message gets the default signature, the letterhead
" goes above it, then subject and attachments. On failure the .eml draft
" a:eml opens instead (no signature).
function! s:ShareOutlook(table, title, files, eml, msg) abort
  let [l:dir, l:win] = s:WinTemp()
  let s:clip_n += 1
  let l:name = 'worknotes-share' . s:clip_n
  let l:own = map(['.html', '.txt', '.ps1'], 'l:dir . "/" . l:name . v:val')
  " UTF-8 files (stdin and the command line are not): the letterhead, then
  " the subject and the attachments' Windows paths, one a line.
  call writefile(a:table, l:own[0])
  call writefile([a:title] + map(copy(a:files), 's:WinPath(v:val)'), l:own[1])
  let [l:h, l:t] = map(['.html', '.txt'], 'substitute(l:win . "\\" . l:name . v:val, "''", "''''", "g")')
  " Short lines, one statement each, no block over lines (see s:ClipWindows).
  let l:ps = ["$ProgressPreference='SilentlyContinue'",
        \ "$ErrorActionPreference='Stop'",
        \ "$h=[IO.File]::ReadAllText('" . l:h . "',[Text.Encoding]::UTF8)",
        \ "$a=[IO.File]::ReadAllLines('" . l:t . "',[Text.Encoding]::UTF8)",
        \ '$o=New-Object -ComObject Outlook.Application',
        \ '$m=$o.CreateItem(0)',
        \ '$null=$m.GetInspector',
        \ '$b=$m.HTMLBody',
        \ "$p=$b.IndexOf('<body',[StringComparison]::OrdinalIgnoreCase)",
        \ "if($p -lt 0){$b='<html><body>'+$b+'</body></html>';$p=6}",
        \ "$i=$b.IndexOf('>',$p)+1",
        \ "$m.HTMLBody=$b.Insert($i,$h+'<p>&nbsp;</p>')",
        \ '$m.Subject=$a[0]']
  for l:i in range(len(a:files))
    call add(l:ps, '$null=$m.Attachments.Add($a[' . (l:i + 1) . '])')
  endfor
  call extend(l:ps, ['$m.Display()', 'if($Error.Count){exit 1}', ''])
  call writefile(map(copy(l:ps), 'v:val . "\r"'), l:own[2], 'b')
  let l:cmd = ['powershell.exe', '-NoProfile', '-NonInteractive', '-STA', '-Command', '-']
  let l:st = {'out': [], 'status': -1, 'closed': 0, 'msg': a:msg, 'files': l:own, 'eml': a:eml, 'script': join(l:ps, "\n")}
  if !has('job')
    let l:st.out = split(system(join(l:cmd) . ' < ' . shellescape(l:own[2]) . ' 2>&1'), "\n")
    let [l:st.status, l:st.closed] = [v:shell_error, 1]
    return s:ShareOutlookDone(l:st)
  endif
  call job_start(l:cmd, {'in_io': 'file', 'in_name': l:own[2], 'err_io': 'out',
        \ 'out_cb': {ch, m -> add(l:st.out, m)},
        \ 'close_cb': {ch -> s:ShareOutlookDone(extend(l:st, {'closed': 1}))},
        \ 'exit_cb': {j, code -> s:ShareOutlookDone(extend(l:st, {'status': code}))}})
  echo 'worknotes: asking Outlook for a new message...'
endfunction

function! s:ShareOutlookDone(st) abort
  if a:st.status < 0 || !a:st.closed || get(a:st, 'done', 0)
    return
  endif
  let a:st.done = 1
  call map(copy(a:st.files), 'delete(v:val)')
  if a:st.status == 0 && match(a:st.out, '^WNERR \|<S S="Error">') < 0
    echom 'worknotes: ' . a:st.msg
    return
  endif
  let l:log = s:Slash(fnamemodify(tempname(), ':h:h')) . '/worknotes-share-error.log'
  call writefile(['exit ' . a:st.status] + a:st.out + ['', 'script:'] + split(a:st.script, "\n"), l:log)
  call s:OpenExternal(a:st.eml)
  let l:err = s:PsText(a:st.out)
  echom 'worknotes: ' . a:st.msg . ' - without your signature (Outlook: ' . (l:err ==# '' ? 'exit ' . a:st.status : l:err) . ') - log: ' . l:log
endfunction

" ============================================================================
" === Step 24: copy for AI (people hidden) or Teams; put names back ===
" ============================================================================

" Text to the clipboard: g:worknotes_copy_cmd (gets the text on stdin),
" Git Bash's /dev/clipboard, wl-copy / Vim's + register / xclip, else only
" Vim's unnamed register. Returns 1 if it reached the clipboard. a:1 = 1:
" exactly the text (no newline at the end, not in Vim's registers).
function! s:Clip(lines, ...) abort
  let l:raw = a:0 && a:1
  if !l:raw
    call setreg('"', a:lines, 'l')
  endif
  let l:text = join(a:lines, "\n") . (l:raw ? '' : "\n")
  if exists('g:worknotes_copy_cmd')
    call system(g:worknotes_copy_cmd, l:text)
    return !v:shell_error
  endif
  if has('win32unix')
    try
      call writefile(l:raw ? [l:text] : map(copy(a:lines), 'v:val . "\r"'), '/dev/clipboard', 'b')
      return 1
    catch
    endtry
  endif
  if $WAYLAND_DISPLAY !=# '' && executable('wl-copy')
    call system('wl-copy', l:text)
    return !v:shell_error
  endif
  if has('clipboard')
    call setreg('+', l:raw ? l:text : a:lines, l:raw ? 'c' : 'l')
    call setreg('*', l:raw ? l:text : a:lines, l:raw ? 'c' : 'l')
    return 1
  endif
  if executable('xclip')
    call system('xclip -selection clipboard', l:text)
    return !v:shell_error
  endif
  if executable('clip.exe')
    call system('clip.exe', l:text)
    return !v:shell_error
  endif
  return 0
endfunction

" HTML lines (a:html) and their plain text lines (a:text) to the clipboard
" together, so Word, Outlook and Teams paste the HTML and Excel the text.
" Windows (Git Bash, WSL, Windows Vim): the text goes in at once, then
" PowerShell puts both in (it takes about a second; Vim doesn't wait).
" Linux: wl-copy / xclip as text/html. g:worknotes_copy_html_cmd overrides
" it all: it gets the HTML file as its last argument and the text on stdin.
" a:msg is shown when it is done.
function! s:ClipHtml(html, text, msg) abort
  call setreg('"', a:text, 'l')
  let l:doc = ['<html><head><meta charset="utf-8"></head><body>', '<!--StartFragment-->']
        \ + a:html + ['<!--EndFragment-->', '</body></html>']
  if exists('g:worknotes_copy_html_cmd')
    let l:f = tempname() . '.html'
    call writefile(l:doc, l:f)
    call system(g:worknotes_copy_html_cmd . ' ' . shellescape(l:f), join(a:text, "\n") . "\n")
    call delete(l:f)
    return s:ClipDone(!v:shell_error, a:msg)
  endif
  if has('win32unix') || has('win32') || s:IsWsl()
    call s:Clip(a:text)
    return s:ClipWindows(l:doc, a:text, a:msg)
  endif
  if $WAYLAND_DISPLAY !=# '' && executable('wl-copy')
    call system('wl-copy --type text/html', join(l:doc, "\n"))
  elseif $DISPLAY !=# '' && executable('xclip')
    call system('xclip -selection clipboard -t text/html', join(l:doc, "\n"))
  else
    return s:ClipDone(s:Clip(a:text), a:msg . ' as text')
  endif
  return s:ClipDone(!v:shell_error, a:msg)
endfunction

" Can the clipboard take HTML and text together? (Windows; wl-copy and
" xclip hold one format only.)
function! s:CanClipBoth() abort
  return exists('g:worknotes_copy_html_cmd') || has('win32unix') || has('win32') || s:IsWsl()
endfunction

function! s:ClipDone(ok, msg) abort
  echom 'worknotes: ' . a:msg . (a:ok ? '' : ' (no clipboard: in Vim''s " register)')
endfunction

" Windows' "HTML Format" clipboard text: a header with the byte offsets of
" the document and of the part between the Start/EndFragment comments.
function! s:CfHtml(doc) abort
  let l:body = join(a:doc, "\r\n")
  if &encoding !=# 'utf-8'
    let l:body = iconv(l:body, &encoding, 'utf-8')
  endif
  let l:head = "Version:0.9\r\nStartHTML:%010d\r\nEndHTML:%010d\r\nStartFragment:%010d\r\nEndFragment:%010d\r\n"
  let l:hl = len(printf(l:head, 0, 0, 0, 0))
  let l:start = l:hl + stridx(l:body, '<!--StartFragment-->') + len('<!--StartFragment-->')
  let l:end = l:hl + stridx(l:body, '<!--EndFragment-->')
  return printf(l:head, l:hl, l:hl + len(l:body), l:start, l:end) . l:body
endfunction

" Vim's temporary folder as [its own path, the Windows path] (worked out
" once: Git Bash and WSL ask cygpath / wslpath).
function! s:WinTemp() abort
  if !exists('s:win_temp')
    let l:dir = fnamemodify(tempname(), ':h')
    if has('win32')
      let l:win = l:dir
    elseif s:IsWsl()
      let l:win = substitute(system('wslpath -w ' . shellescape(l:dir)), '\n\+$', '', '')
    else
      let l:win = s:WinNative(l:dir)
    endif
    let s:win_temp = [l:dir, substitute(l:win, '[\\/]$', '', '')]
  endif
  return s:win_temp
endfunction

let s:clip_n = 0

" Both formats to the Windows clipboard through PowerShell (WinForms
" DataObject: "HTML Format" + Unicode text), in the background.
function! s:ClipWindows(doc, text, msg) abort
  let [l:dir, l:win] = s:WinTemp()
  let s:clip_n += 1
  let l:name = 'worknotes-clip' . s:clip_n
  let l:files = [l:dir . '/' . l:name . '.html', l:dir . '/' . l:name . '.txt', l:dir . '/' . l:name . '.ps1']
  let l:text = join(a:text, "\r\n") . "\r\n"
  if &encoding !=# 'utf-8'
    let l:text = iconv(l:text, &encoding, 'utf-8')
  endif
  call writefile(split(s:CfHtml(a:doc), "\n", 1), l:files[0], 'b')
  call writefile(split(l:text, "\n", 1), l:files[1], 'b')
  let [l:h, l:t] = map([l:name . '.html', l:name . '.txt'], 'substitute(l:win . "\\" . v:val, "''", "''''", "g")')
  " Short lines, each a whole statement: PowerShell reading stdin runs it
  " line by line, and a block ({...}) over many lines or one long line fails
  " to parse there. Errors come back as CLIXML (s:PsText reads them).
  let l:ps = ["$ProgressPreference='SilentlyContinue'",
        \ "$ErrorActionPreference='Stop'",
        \ 'Add-Type -AssemblyName System.Windows.Forms',
        \ "$h=[IO.File]::ReadAllBytes('" . l:h . "')",
        \ "$t=[IO.File]::ReadAllText('" . l:t . "',[Text.Encoding]::UTF8)",
        \ '$d=New-Object Windows.Forms.DataObject',
        \ "$d.SetData('HTML Format',[IO.MemoryStream]::new($h))",
        \ "$d.SetData('UnicodeText',$t)",
        \ '[Windows.Forms.Clipboard]::SetDataObject($d,$true,10,100)',
        \ 'if($Error.Count){exit 1}', '']
  " The script goes in on stdin (-Command -): on the command line Git Bash
  " can alter it, and a .ps1 file may be blocked by the execution policy.
  call writefile(map(copy(l:ps), 'v:val . "\r"'), l:files[2], 'b')
  let l:cmd = ['powershell.exe', '-NoProfile', '-NonInteractive', '-STA', '-Command', '-']
  let l:st = {'out': [], 'status': -1, 'closed': 0, 'msg': a:msg, 'files': l:files, 'script': join(l:ps, "\n")}
  if !has('job')
    let l:st.out = split(system(join(l:cmd) . ' < ' . shellescape(l:files[2]) . ' 2>&1'), "\n")
    let [l:st.status, l:st.closed] = [v:shell_error, 1]
    return s:ClipWinDone(l:st)
  endif
  " Report when it has exited AND all its output is read (exit_cb can come first).
  call job_start(l:cmd, {'in_io': 'file', 'in_name': l:files[2], 'err_io': 'out',
        \ 'out_cb': {ch, m -> add(l:st.out, m)},
        \ 'close_cb': {ch -> s:ClipWinDone(extend(l:st, {'closed': 1}))},
        \ 'exit_cb': {j, code -> s:ClipWinDone(extend(l:st, {'status': code}))}})
  echo 'worknotes: copying...'
endfunction

" PowerShell's output as readable text: CLIXML (what it writes to a
" redirected stderr) becomes its <S S="Error"> strings.
function! s:PsText(lines) abort
  let l:i = match(a:lines, '^WNERR ')
  if l:i >= 0
    return substitute(a:lines[l:i], '^WNERR \|\s\+$', '', 'g')
  endif
  let l:all = join(a:lines, "\n")
  if l:all =~# '#< CLIXML'
    let l:parts = []
    call substitute(l:all, '<S S="Error">\(.\{-}\)</S>', '\=len(add(l:parts, submatch(1))) ? "" : ""', 'g')
    let l:all = join(l:parts, '')
    let l:all = substitute(l:all, '_x000[DA]_', ' ', 'g')
    for [l:e, l:c] in [['&lt;', '<'], ['&gt;', '>'], ['&apos;', "'"], ['&quot;', '"'], ['&amp;', '\&']]
      let l:all = substitute(l:all, l:e, l:c, 'g')
    endfor
  endif
  return substitute(substitute(l:all, '\s\+', ' ', 'g'), '^ \| $', '', 'g')
endfunction

function! s:ClipWinDone(st) abort
  if a:st.status < 0 || !a:st.closed || get(a:st, 'done', 0)
    return
  endif
  let a:st.done = 1
  call map(copy(a:st.files), 'delete(v:val)')
  " PowerShell reading stdin may exit 0 after an error: its output tells.
  if a:st.status == 0 && match(a:st.out, '^WNERR \|<S S="Error">') < 0
    echom 'worknotes: ' . a:st.msg
    return
  endif
  " The whole output and the script in a log, for a closer look.
  let l:log = s:Slash(fnamemodify(tempname(), ':h:h')) . '/worknotes-clip-error.log'
  call writefile(['exit ' . a:st.status] + a:st.out + ['', 'script:'] + split(a:st.script, "\n"), l:log)
  let l:err = s:PsText(a:st.out)
  echom 'worknotes: ' . a:st.msg . ' as text only (PowerShell: ' . (l:err ==# '' ? 'exit ' . a:st.status : l:err) . ') - log: ' . l:log
endfunction

" Lines as plain text for a chat: wrapped items joined, links as their
" titles, no dividers, generated marker or generated sections.
function! s:CleanCopy(lines) abort
  let l:lines = s:Logical(a:lines)[0]
  let l:out = []
  let l:skip = 0
  for l:line in l:lines
    if l:line =~# '^#\{1,6}\s'
      let l:level = len(matchstr(l:line, '^#\+'))
      if l:skip > 0 && l:level > l:skip
        continue
      endif
      let l:skip = 0
      for [l:pat, l:type] in s:gen_sections
        if l:line =~# l:pat
          let l:skip = l:level
        endif
      endfor
      if l:skip > 0
        continue
      endif
    elseif l:skip > 0 || l:line =~# s:rule_pat || l:line =~# '^\s*<!--.*-->\s*$'
      continue
    endif
    let l:line = substitute(s:Visible(l:line), '\s\+$', '', '')
    if l:line ==# '' && (empty(l:out) || l:out[-1] ==# '')
      continue
    endif
    call add(l:out, l:line)
  endfor
  while !empty(l:out) && l:out[-1] ==# ''
    call remove(l:out, -1)
  endwhile
  return l:out
endfunction

" A, B, ... Z, AA, AB, ... for n = 1, 2, ...
function! s:AliasLetter(n) abort
  let l:n = a:n
  let l:s = ''
  while l:n > 0
    let l:s = nr2char(65 + (l:n - 1) % 26) . l:s
    let l:n = (l:n - 1) / 26
  endwhile
  return l:s
endfunction

function! s:AliasFile() abort
  return s:Root() . '/.worknotes/ai-aliases.txt'
endfunction

" Today's alias table: [[alias, real name], ...] from every copy so far
" (also after a restart: kept in <wiki>/.worknotes/ai-aliases.txt).
function! s:AliasTable() abort
  let l:today = s:Today()
  if get(s:, 'ai_day', '') !=# l:today
    let s:ai_day = l:today
    let s:ai_aliases = []
    let l:f = s:AliasFile()
    if filereadable(l:f)
      for l:line in readfile(l:f)
        let l:p = split(l:line, "\t", 1)
        if len(l:p) == 3 && l:p[0] ==# l:today
          call add(s:ai_aliases, l:p[1 : 2])
        endif
      endfor
    endif
  endif
  return s:ai_aliases
endfunction

" A new alias for a role ('Person' when none): the next free letter.
function! s:NewAlias(label) abort
  let l:taken = {}
  for [l:alias, l:real] in s:AliasTable() + get(s:, 'ai_pending', [])
    let l:taken[l:alias] = 1
  endfor
  let l:n = 1
  while has_key(l:taken, a:label . ' ' . s:AliasLetter(l:n))
    let l:n += 1
  endwhile
  return a:label . ' ' . s:AliasLetter(l:n)
endfunction

" Capitalised words of a name worth hiding on their own (3+ letters).
function! s:NameWords(name) abort
  let l:words = []
  for l:w in split(a:name, '[^[:alpha:]''-]\+')
    if l:w =~# '^\u' && strchars(l:w) >= 3
      call add(l:words, l:w)
    endif
  endfor
  return l:words
endfunction

" The people (and groups) worknotes knows: [[term, key], ...], longest
" first. key -> [restore text, role label] in a:who.
function! s:PersonTerms(lines, who) abort
  let l:terms = []
  call s:CountTodos()   " every page scanned, so roles and groups are known
  " Outlook names ('Outlook: Smith, Jane <...>') from the page cache.
  let l:outlook = {}
  for l:c in values(s:cache)
    if s:PageKind(l:c[3]) ==# 'person'
      let l:outlook[fnamemodify(l:c[3], ':t:r')] = get(get(l:c, 18, ['', '']), 0, '')
    endif
  endfor
  " Everyone in the org: also managers named only on a 'Manager:' line.
  let l:people = s:People()
  for [l:slug, l:w] in items(s:Org().who)
    let [l:name, l:role, l:also] = [l:w[0], l:w[1], get(get(l:people, l:slug, []), 3, [])]
    let l:group = l:w[2] >= 0
    let l:role = substitute(l:role, '^\s\+\|\s\+$\|[][|@]', '', 'g')
    let a:who[l:slug] = ['@' . l:name, l:group ? 'Group' : (l:role ==# '' ? 'Person' : l:role)]
    for l:h in [l:name] + l:also
      let l:h = substitute(l:h, '^@', '', '')
      if l:h ==# ''
        continue
      endif
      call add(l:terms, ['@' . l:h, l:slug])
      call add(l:terms, [l:h, l:slug])
      if !l:group
        " JaneSmith -> Jane, Smith
        for l:w in s:NameWords(substitute(l:h, '\l\zs\ze\u', ' ', 'g'))
          call add(l:terms, [l:w, l:slug])
        endfor
      endif
    endfor
    " The name from Outlook ('Outlook: Smith, Jane <jane@...>').
    let l:full = substitute(get(l:outlook, l:slug, ''), '^\s\+\|\s\+$', '', 'g')
    if !l:group && l:full !=# '' && l:full !~# '@'
      call add(l:terms, [l:full, l:slug])
      for l:w in s:NameWords(l:full)
        call add(l:terms, [l:w, l:slug])
      endfor
    endif
  endfor
  " Names written out under ## Attendees (not @mentions).
  let l:att = 0
  for l:line in a:lines
    if l:line =~# '^#'
      let l:att = l:line =~# '\C^##\s\+Attendees\s*$'
      continue
    endif
    if !l:att
      continue
    endif
    for l:piece in split(substitute(l:line, '^\s*[-*+]\s\+', '', ''), '\s*[,;]\s*')
      let l:piece = substitute(l:piece, '\s*(.*$\|^\s\+\|\s\+$', '', 'g')
      if l:piece =~# '^\u[[:alpha:]''.-]*\%(\s\+\u[[:alpha:]''.-]*\)*$' && l:piece !~# '@'
        let l:key = 'attendee:' . l:piece
        let a:who[l:key] = [l:piece, 'Person']
        call add(l:terms, [l:piece, l:key])
        for l:w in s:NameWords(l:piece)
          call add(l:terms, [l:w, l:key])
        endfor
      endif
    endfor
  endfor
  return sort(l:terms, {a, b -> strchars(b[0]) - strchars(a[0])})
endfunction

" a:lines with people hidden for an AI chat: each person (and group) gets
" an alias (their role, else Person; Group for groups) with a letter that
" is new today; emails and phone numbers are removed. s:ai_pending holds
" the [alias, real name] pairs used.
function! s:HidePeople(lines) abort
  let l:text = join(a:lines, "\n")
  let l:text = substitute(l:text, '[[:alnum:]._%+-]\+@[[:alnum:].-]\+\.\a\{2,}', '[email]', 'g')
  let l:text = substitute(l:text, '\%(+\d\{1,3}[ .-]\=\)\=\%((\d\{3})\|\<\d\{3}\)[ .-]\=\d\{3}[ .-]\d\{4}\>', '[phone]', 'g')
  let l:who = {}
  let l:keys = []
  " Every name becomes a marker first, so one replacement never rewrites
  " another; markers become aliases in reading order.
  " Attendees are read from the whole page: a section copy may not hold them.
  for [l:term, l:key] in s:PersonTerms(a:lines + getline(1, '$'), l:who)
    if stridx(l:text, l:term) < 0
      continue   " a cheap test first: most people are not in the text
    endif
    let l:pat = l:term[0] ==# '@' ? '\C\%([[:alnum:]_.]\)\@<!\V' . escape(l:term, '\') . '\m\%([[:alnum:]_]\)\@!'
          \ : '\C\%([[:alnum:]_@\x01]\)\@<!\V' . escape(l:term, '\') . '\m\%([[:alnum:]_]\)\@!'
    if match(l:text, l:pat) < 0
      continue
    endif
    let l:i = index(l:keys, l:key)
    if l:i < 0
      call add(l:keys, l:key)
      let l:i = len(l:keys) - 1
    endif
    let l:text = substitute(l:text, l:pat, "\x01" . l:i . "\x02", 'g')
  endfor
  let s:ai_pending = []
  let l:alias = {}
  let l:pos = 0
  while 1
    let l:m = matchstrpos(l:text, "\x01\\zs\\d\\+\\ze\x02", l:pos)
    if l:m[1] < 0
      break
    endif
    let l:pos = l:m[2]
    if !has_key(l:alias, l:m[0])
      let [l:real, l:label] = l:who[l:keys[str2nr(l:m[0])]]
      let l:alias[l:m[0]] = s:NewAlias(l:label)
      call add(s:ai_pending, [l:alias[l:m[0]], l:real])
    endif
  endwhile
  let l:text = substitute(l:text, "\x01\\(\\d\\+\\)\x02", '\=l:alias[submatch(1)]', 'g')
  return split(l:text, "\n", 1)
endfunction

" Keep the aliases of a copy that was made (today's table, also on disk).
function! s:KeepAliases(pairs) abort
  call s:AliasTable()
  call extend(s:ai_aliases, a:pairs)
  let l:f = s:AliasFile()
  call mkdir(fnamemodify(l:f, ':h'), 'p')
  call writefile(map(copy(s:ai_aliases), 's:ai_day . "\t" . v:val[0] . "\t" . v:val[1]'), l:f)
endfunction

" <Leader>yA / <Leader>yT: copy a section (labels; Enter = the whole page)
" or the selection, for an AI chat (a:kind 'a': people hidden, checked in a
" preview first) or for Teams / Word / email (a:kind 't': formatted).
function! s:CopyFor(visual, kind) abort
  if a:visual
    let l:save = [getreg('z', 1, 1), getregtype('z')]
    silent normal! gv"zy
    let l:lines = getreg('z', 1, 1)
    call setreg('z', l:save[0], l:save[1])
  else
    let l:all = getline(1, '$')
    let l:targets = []
    for l:lnum in range(line('w0'), line('w$'))
      if l:all[l:lnum - 1] =~# '\C^#\{2,3}\s'
        call add(l:targets, [l:lnum, 1])
      endif
    endfor
    let l:k = empty(l:targets) ? -2 : s:PickLabel(l:targets, 'type a section''s label, Enter for the whole page')
    if l:k == -1
      return
    endif
    if l:k == -2
      let l:lines = l:all
    else
      let l:h = l:targets[l:k][0] - 1
      let l:level = len(matchstr(l:all[l:h], '^#\+'))
      let l:e = l:h + 1
      while l:e < len(l:all) && !(l:all[l:e] =~# '^#\{1,6}\s' && len(matchstr(l:all[l:e], '^#\+')) <= l:level)
        let l:e += 1
      endwhile
      " The page's title first, so the reader knows where it is from.
      let l:lines = (l:all[0] =~# '^#\s' ? [l:all[0], ''] : []) + l:all[l:h : l:e - 1]
    endif
  endif
  let l:lines = s:CleanCopy(l:lines)
  if empty(l:lines)
    return s:Err('nothing to copy')
  endif
  let l:c = a:kind
  if l:c ==# 't' && s:CanClipBoth()
    " Rich editors paste the formatting, text editors the Markdown.
    let s:inline_copy = 1
    try
      let l:html = s:Convert(l:lines, s:RelOf(expand('%:p')), 1)[1]
    finally
      let s:inline_copy = 0
    endtry
    call s:ClipHtml(['<div style="font-family:Arial,Helvetica,sans-serif;font-size:14px;">'] + l:html + ['</div>'],
          \ l:lines, len(l:lines) . ' lines copied (formatted; Markdown as text)')
  elseif l:c ==# 't'
    let l:ok = s:Clip(l:lines)
    echom 'worknotes: ' . len(l:lines) . ' lines copied as Markdown' . (l:ok ? '' : ' (no clipboard: in Vim''s " register)')
  else
    call s:AiPreview(s:HidePeople(l:lines))
  endif
endfunction

" The AI copy in a scratch window, aliases highlighted: edit it if you like;
" Enter copies it (and keeps its aliases for <Leader>pA), Esc / q cancels.
function! s:AiPreview(lines) abort
  let l:pairs = s:ai_pending
  let s:ai_pending = []
  botright new
  setlocal buftype=nofile bufhidden=wipe noswapfile nobuflisted
  call setline(1, a:lines)
  setlocal nomodified
  execute 'resize ' . min([len(a:lines) + 1, max([8, &lines / 2])])
  let b:worknotes_ai_pairs = l:pairs
  highlight default WorknotesAlias ctermfg=0 ctermbg=11 guifg=#2E3440 guibg=#EBCB8B
  for [l:alias, l:real] in l:pairs
    call matchadd('WorknotesAlias', '\C\V' . escape(l:alias, '\') . '\m\%([[:alnum:]_]\)\@!')
  endfor
  call matchadd('WorknotesAlias', '\C\[\%(email\|phone\)\]')
  nnoremap <buffer> <silent> <CR> :<C-u>call <SID>AiCopy()<CR>
  nnoremap <buffer> <silent> q :<C-u>bwipeout!<CR>
  nnoremap <buffer> <silent> <Esc> :<C-u>bwipeout!<CR>
  let &l:statusline = ' AI copy: people hidden (highlighted)  -  Enter copies  -  Esc cancels'
  echo 'worknotes: check the highlighted names, then Enter copies (Esc cancels)'
endfunction

function! s:AiCopy() abort
  let l:lines = getline(1, '$')
  let l:pairs = get(b:, 'worknotes_ai_pairs', [])
  let l:ok = s:Clip(l:lines)
  call s:KeepAliases(l:pairs)
  bwipeout!
  echom 'worknotes: ' . len(l:lines) . ' lines copied for AI, ' . len(l:pairs) . ' name' . (len(l:pairs) == 1 ? '' : 's')
        \ . ' hidden' . (l:ok ? '' : ' (no clipboard: in Vim''s " register)') . ' - ' . s:KeyText('<Leader>pA') . ' puts them back'
endfunction

" <Leader>pA: put the real names back for every alias of today's copies,
" on the page (or the selected lines).
function! s:PutNamesBack(first, last) abort
  let l:pairs = sort(copy(s:AliasTable()), {a, b -> strchars(b[0]) - strchars(a[0])})
  if empty(l:pairs)
    return s:Err('no AI copies today - nothing to put back')
  endif
  let l:n = 0
  for l:lnum in range(a:first, a:last)
    let l:line = getline(l:lnum)
    let l:new = l:line
    for [l:alias, l:real] in l:pairs
      let l:new = substitute(l:new, '\C\%([[:alnum:]_]\)\@<!\V' . escape(l:alias, '\') . '\m\%([[:alnum:]_]\)\@!',
            \ escape(l:real, '\&~'), 'g')
    endfor
    if l:new !=# l:line
      call setline(l:lnum, l:new)
      let l:n += 1
    endif
  endfor
  echom 'worknotes: names put back on ' . l:n . ' line' . (l:n == 1 ? '' : 's')
endfunction

" ============================================================================
" === Step 25: time report and PTO ===
" ============================================================================

" pto.md (PTO): holiday rules typed once (Jan 1, 4th Thu of Nov, ... + 1, or
" a dated one-off), time off and sick time, and the codes they book to.
" Dates come from the rules every time, so a new year needs nothing.
let s:months = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec']
let s:holiday_order = s:Ord(['Holidays', 'Time Off', 'Sick Time', 'Dates'])
let s:pto_rel = 'pto.md'
" kind -> [label, header key, code when the key is empty]
let s:pto_kinds = {'holiday': ['Holiday', 'Holiday Code', 'HOLIDAY'],
      \ 'off': ['Time Off', 'Time Off Code', 'TIME OFF'], 'sick': ['Sick Time', 'Sick Code', 'SICK']}

" The page's how-to (a '>' block under the title, rewritten on every open).
function! s:HolidayHelp() abort
  return ['> **How this page works.** Each kind of PTO is booked to its own code: `Holiday Code:`,',
        \ '> `Time Off Code:` and `Sick Code:` below. `Default Code:` takes the part of 08:00-17:00',
        \ '> (lunch aside) with nothing scheduled in the time report. Add `Observed: no` to',
        \ '> leave weekend holidays where they fall (otherwise Saturday moves to Friday and Sunday to',
        \ '> Monday).',
        \ '>',
        \ '> - **Holidays:** one per line as `- Name: rule`, repeated every year. Rules: `Jul 4`,',
        \ '>   `4th Thu of Nov`, `last Mon of May`, `4th Thu of Nov + 1` (the day after), or a one-off',
        \ '>   `- 2026-12-24: Christmas Eve`.',
        \ '> - **Time Off** and **Sick Time:** `- 2026-12-28` (a day), `- 2026-12-28 to 2026-12-31`, or',
        \ '>   `- 2026-12-28 4h` (part of a day). Weekdays only.',
        \ '> - **Dates** is written for you: your PTO in the next 12 months, and any line it can''t read.',
        \ '>   A holiday wins over sick time, and sick time over time off, on the same day.',
        \ '>',
        \ '> This box is rewritten each time the page opens: keep your own notes outside it.']
endfunction

function! s:HolidaySeed() abort
  return ['# PTO', ''] + s:HolidayHelp() + ['', 'Holiday Code: ', 'Time Off Code: ', 'Sick Code: ', 'Default Code: ', '',
        \ '## Holidays',
        \ '- New Year''s Day: Jan 1',
        \ '- Memorial Day: last Mon of May',
        \ '- Independence Day: Jul 4',
        \ '- Labor Day: 1st Mon of Sep',
        \ '- Thanksgiving: 4th Thu of Nov',
        \ '- Day After Thanksgiving: 4th Thu of Nov + 1',
        \ '- Christmas Day: Dec 25', '',
        \ '## Time Off', '',
        \ '## Sick Time', '']
endfunction

function! s:EnsureHolidays() abort
  call s:MigratePTO()
  let l:f = s:Path(s:pto_rel)
  if !filereadable(l:f)
    call s:WriteFile(s:HolidaySeed(), l:f)
  endif
  return l:f
endfunction

" Before 0.43 the page was holidays.md ('# Holidays'): moved to pto.md once
" (the old file to the trash). Not while the old page has unsaved changes.
function! s:MigratePTO() abort
  let l:old = s:Path('holidays.md')
  if !filereadable(l:old) || filereadable(s:Path(s:pto_rel))
    return
  endif
  let l:bn = s:BufFor(l:old)
  if l:bn > 0 && getbufvar(l:bn, '&modified')
    return
  endif
  let l:lines = s:ReadLines(l:old)[0]
  let l:h = match(l:lines, '\C^# Holidays\s*$')
  if l:h >= 0
    let l:lines[l:h] = '# PTO'
  endif
  call s:WriteFile(l:lines, s:Path(s:pto_rel))
  if l:bn > 0 && l:bn != bufnr('%')
    silent! execute 'bwipeout ' . l:bn
  endif
  call s:ToTrash(l:old, s:Path('.trash/' . s:Today() . '/holidays.md'))
  call s:Dirty()
endfunction

" A holiday rule -> {'m', 'd'} (fixed), {'m', 'nth', 'wd'}, or {'date'}; plus
" 'plus' days. {} when it can't be read.
function! s:HolidayRule(text) abort
  let l:t = tolower(substitute(a:text, '^\s\+\|\s\+$', '', 'g'))
  let l:plus = 0
  let l:p = matchlist(l:t, '\C^\(.\{-}\)\s*\([+-]\)\s*\(\d\+\)$')
  if !empty(l:p)
    let [l:t, l:plus] = [l:p[1], (l:p[2] ==# '-' ? -1 : 1) * str2nr(l:p[3], 10)]
  endif
  let l:m = matchlist(l:t, '\C^\(\a\{3}\)\a*\.\=\s\+\(\d\{1,2}\)\%(st\|nd\|rd\|th\)\=$')
  if !empty(l:m) && index(s:months, l:m[1]) >= 0
    return {'m': index(s:months, l:m[1]) + 1, 'd': str2nr(l:m[2], 10), 'plus': l:plus}
  endif
  let l:m = matchlist(l:t, '\C^\(1st\|2nd\|3rd\|4th\|first\|second\|third\|fourth\|last\)\s\+\(\a\+\)\s\+of\s\+\(\a\{3}\)\a*$')
  if !empty(l:m) && has_key(s:daynames, l:m[2]) && index(s:months, l:m[3]) >= 0
    let l:nth = get({'1st': 1, '2nd': 2, '3rd': 3, '4th': 4}, l:m[1], get(s:nths, l:m[1], 0))
    return {'m': index(s:months, l:m[3]) + 1, 'nth': l:nth, 'wd': s:daynames[l:m[2]], 'plus': l:plus}
  endif
  return {}
endfunction

" The PTO page's lines -> {'code', 'offcode', 'sickcode', 'observed', 'rules':
" [[name, rule]], 'off' / 'sick': [[from, to, mins or -1 = whole day]],
" 'bad': [line]}.
function! s:ParseHolidays(lines) abort
  let l:code = s:HeaderValue(a:lines, 'Holiday Code')
  let l:out = {'code': l:code !=# '' ? l:code : s:HeaderValue(a:lines, 'Time Code'),
        \ 'offcode': s:HeaderValue(a:lines, 'Time Off Code'), 'sickcode': s:HeaderValue(a:lines, 'Sick Code'),
        \ 'defcode': s:HeaderValue(a:lines, 'Default Code'),
        \ 'observed': s:HeaderValue(a:lines, 'Observed') !~# '\c^n', 'rules': [], 'off': [], 'sick': [], 'bad': []}
  for l:line in s:SectionBody(a:lines, 'Holidays')
    if l:line !~# s:item_pat
      continue
    endif
    let l:t = substitute(l:line, s:item_pat . '\s*', '', '')
    let l:d = matchlist(l:t, '\C^\(\d\{4}-\d\d-\d\d\)\s*:\=\s*\(.*\)$')
    if !empty(l:d) && s:ValidDate(l:d[1])
      call add(l:out.rules, [l:d[2] ==# '' ? 'Holiday' : l:d[2], {'date': l:d[1], 'plus': 0}])
      continue
    endif
    let l:m = matchlist(l:t, '\C^\(.\{-}\)\s*:\s*\(.*\)$')
    let l:r = empty(l:m) ? {} : s:HolidayRule(l:m[2])
    if empty(l:r)
      call add(l:out.bad, l:t)
    else
      call add(l:out.rules, [l:m[1], l:r])
    endif
  endfor
  let l:out.off = s:PTOSpans(s:SectionBody(a:lines, 'Time Off'), l:out.bad)
  let l:out.sick = s:PTOSpans(s:SectionBody(a:lines, 'Sick Time'), l:out.bad)
  return l:out
endfunction

" '- DATE [to DATE] [Nh]' lines -> [[from, to, mins or -1]]; other items
" are added to a:bad.
function! s:PTOSpans(body, bad) abort
  let l:out = []
  for l:line in a:body
    let l:m = matchlist(l:line, '\C^\s*[-*+]\s\+\(\d\{4}-\d\d-\d\d\)\%(\s\+to\s\+\(\d\{4}-\d\d-\d\d\)\)\=\%(\s\+\(\d\+\%(\.\d\+\)\=\)h\)\=')
    if !empty(l:m) && s:ValidDate(l:m[1]) && (l:m[2] ==# '' || s:ValidDate(l:m[2]))
      call add(l:out, [l:m[1], l:m[2] ==# '' ? l:m[1] : l:m[2],
            \ l:m[3] ==# '' ? -1 : float2nr(round(str2float(l:m[3]) * 60))])
    elseif l:line =~# s:item_pat
      call add(a:bad, substitute(l:line, s:item_pat . '\s*', '', ''))
    endif
  endfor
  return l:out
endfunction

let s:holmemo = [-2, -2, {}]
function! s:HolidayConf() abort
  let l:f = s:Path(s:pto_rel)
  let [l:t, l:s] = [getftime(l:f), getfsize(l:f)]
  if l:t != s:holmemo[0] || l:s != s:holmemo[1]
    let s:holmemo = [l:t, l:s, s:ParseHolidays(l:t < 0 ? [] : s:ReadLines(l:f)[0])]
  endif
  return s:holmemo[2]
endfunction

function! s:DayStr(n) abort
  return call('printf', ['%04d-%02d-%02d'] + s:CivilFromDays(a:n))
endfunction

" {date: [name, mins (-1 = whole day), code, 'holiday'|'sick'|'off']} for
" a:from..a:to. One per day: holiday, then sick time, then time off.
function! s:HolidaysIn(conf, from, to) abort
  let [l:a, l:b] = [s:DateNum(a:from), s:DateNum(a:to)]
  let l:out = {}
  for l:y in range(s:DateParts(a:from)[0] - 1, s:DateParts(a:to)[0] + 1)
    for [l:name, l:r] in a:conf.rules
      if has_key(l:r, 'date')
        let l:n = s:DateNum(l:r.date)
      elseif has_key(l:r, 'nth')
        let l:n = s:DaysFromCivil(l:y, l:r.m, s:NthWeekday(l:y, l:r.m, l:r.nth, l:r.wd))
      else
        if !s:ValidDate(printf('%04d-%02d-%02d', l:y, l:r.m, l:r.d))
          continue
        endif
        let l:n = s:DaysFromCivil(l:y, l:r.m, l:r.d)
        if a:conf.observed && l:r.plus == 0
          let l:wd = ((l:n + 4) % 7 + 7) % 7
          let l:n += l:wd == 6 ? -1 : l:wd == 0 ? 1 : 0
        endif
      endif
      let l:n += l:r.plus
      if l:n >= l:a && l:n <= l:b && !has_key(l:out, s:DayStr(l:n))
        let l:out[s:DayStr(l:n)] = [l:name, -1, a:conf.code, 'holiday']
      endif
    endfor
  endfor
  for [l:kind, l:spans, l:code] in [['sick', get(a:conf, 'sick', []), get(a:conf, 'sickcode', '')],
        \ ['off', a:conf.off, a:conf.offcode]]
    for [l:from, l:to, l:mins] in l:spans
      let [l:s, l:e] = [max([s:DateNum(l:from), l:a]), min([s:DateNum(l:to), l:b, s:DateNum(l:from) + 366])]
      for l:n in l:s > l:e ? [] : range(l:s, l:e)
        let l:wd = ((l:n + 4) % 7 + 7) % 7
        if l:wd >= 1 && l:wd <= 5 && !has_key(l:out, s:DayStr(l:n))
          let l:out[s:DayStr(l:n)] = [s:pto_kinds[l:kind][0], l:mins, l:code, l:kind]
        endif
      endfor
    endfor
  endfor
  return l:out
endfunction

" pto.md: the how-to box, any missing codes and sections, and its generated
" ## Dates (the next 12 months).
function! s:FillHolidaysPage(save) abort
  if &readonly || !&modifiable
    return
  endif
  let l:new = getline(1, '$')
  if l:new ==# [''] && !filereadable(expand('%:p'))
    let l:new = s:HolidaySeed()
  endif
  let l:h1 = match(l:new, '\C^# ')
  if l:h1 >= 0 && l:new[l:h1] =~# '\C^# Holidays\s*$'
    let l:new[l:h1] = '# PTO'
  endif
  call s:SetHelp(l:new, '# PTO', s:HolidayHelp())
  let l:seed = s:HolidaySeed()
  " A page with neither rules nor time off (e.g. made by following the
  " footer link before 0.42.1): the US holidays and the other sections.
  if match(l:new, '\C^## \%(Holidays\|Time Off\|Sick Time\)\s*$') < 0
    let l:first = match(l:new, '\C^## ')
    " (dividers left above the title's text by the old page; re-made below)
    for l:k in range((l:first < 0 ? len(l:new) : l:first) - 1, 0, -1)
      if l:new[l:k] =~# s:rule_pat
        call remove(l:new, l:k)
      endif
    endfor
    let l:d = match(l:new, '\C^## Dates\s*$')
    call s:InsertSection(l:new, l:d < 0 ? len(l:new) : l:d, l:seed[index(l:seed, '## Holidays') : -2])
  endif
  for l:sec in ['Time Off', 'Sick Time']
    if match(l:new, '\C^## ' . l:sec . '\s*$') < 0
      call s:InsertSection(l:new, s:InsertPoint(l:new, s:holiday_order, l:sec), ['## ' . l:sec])
    endif
  endfor
  " The codes: 'Time Code:' (before 0.43) is the holiday code.
  let l:first = match(l:new, '\C^## ')
  let l:end = l:first < 0 ? len(l:new) : l:first
  let l:tc = match(l:new[: l:end - 1], '\C^Time Code:')
  if l:tc >= 0 && match(l:new[: l:end - 1], '\C^Holiday Code:') < 0
    let l:new[l:tc] = substitute(l:new[l:tc], '\C^Time Code:', 'Holiday Code:', '')
  endif
  let l:keys = filter(['Holiday Code: ', 'Time Off Code: ', 'Sick Code: ', 'Default Code: '],
        \ 'match(l:new[: l:end - 1], ''\C^'' . v:val[: -2]) < 0')
  if !empty(l:keys)
    let l:at = l:end
    while l:at > 0 && (l:new[l:at - 1] =~# '^\s*$' || l:new[l:at - 1] =~# s:rule_pat)
      let l:at -= 1
    endwhile
    let l:last = -1
    for l:i in range(l:at)
      if l:new[l:i] =~# '\C^\%(Holiday\|Time Off\|Sick\|Default\) Code:'
        let l:last = l:i
      endif
    endfor
    if l:last >= 0
      call extend(l:new, l:keys, l:last + 1)
    else
      call s:InsertSection(l:new, l:at, l:keys)
    endif
  endif
  let l:conf = s:ParseHolidays(l:new)
  let l:from = s:Today()
  let l:days = s:HolidaysIn(l:conf, l:from, s:DayStr(s:DateNum(l:from) + 365))
  let l:body = map(sort(keys(l:days)), '"- " . v:val . " " . s:icsnames[s:Weekday(v:val)] . "  " . l:days[v:val][0]'
        \ . ' . (l:days[v:val][1] < 0 ? "" : " " . s:FmtMins(l:days[v:val][1]))')
  let l:body += map(copy(l:conf.bad), '"- can''t read: " . v:val')
  let l:need = []
  for l:kind in ['holiday', 'off', 'sick']
    if !empty(filter(values(l:days), 'v:val[3] ==# l:kind && v:val[2] ==# ""'))
      call add(l:need, '`' . s:pto_kinds[l:kind][1] . ':`')
    endif
  endfor
  if !empty(l:need)
    call insert(l:body, '- (set ' . join(l:need, ', ') . ' above to book them)')
  endif
  call s:SetSection(l:new, s:holiday_order, 'Dates', '## Dates', l:body)
  call s:ApplyLines(l:new, a:save)
endfunction

" --- the week's time ---------------------------------------------------------------

" Monday (date) of the week holding a:date.
function! s:Monday(date) abort
  return s:DayStr(s:DateNum(a:date) - (s:Weekday(a:date) + 6) % 7)
endfunction

" {date: 1} for a:from..a:to.
function! s:DaySet(from, to) abort
  let l:days = {}
  for l:n in range(s:DateNum(a:from), s:DateNum(a:to))
    let l:days[s:DayStr(l:n)] = 1
  endfor
  return l:days
endfunction

" Meeting files dated a:from..a:to (archived projects included), up to
" today: meetings imported ahead have not happened yet.
function! s:RangeMeetings(from, to) abort
  let l:to = a:to ># s:Today() ? s:Today() : a:to
  if a:from ># l:to
    return []
  endif
  let l:days = s:DaySet(a:from, l:to)
  if len(l:days) <= 7
    let l:files = []
    for l:d in sort(keys(l:days))
      let l:files += globpath(s:Root(), '*/*/meetings/' . l:d . '-*.md', 0, 1)
    endfor
    return l:files
  endif
  return filter(globpath(s:Root(), '*/*/meetings/*.md', 0, 1),
        \ 'has_key(l:days, matchstr(fnamemodify(v:val, ":t"), "\\C^\\d\\{4}-\\d\\d-\\d\\d"))')
endfunction

" Timed items a:from..a:to: [[date, start, end, code, hub rel]], plus the
" ones left out: [[date, text]].
function! s:RangeItems(from, to) abort
  let l:days = s:DaySet(a:from, a:to)
  let [l:items, l:out] = [[], []]
  let l:rootlen = len(s:Root()) + 1
  let l:files = s:RangeMeetings(a:from, a:to)
  " Task sessions: the central time log (a task since deleted still counts,
  " booked to its note's project or area).
  for [l:sess, l:tid] in s:TimeLog()
    if has_key(l:days, l:sess[: 9])
      let l:rel = s:TidRel(l:tid)
      let l:hub = matchstr(l:rel, '\C^[^/]\+/[^/]\+') . '.md'
      let l:code = s:TimeCode(l:hub)
      let [l:s, l:e] = s:SpanMins(l:sess[11:])
      if l:code ==# ''
        call add(l:out, [l:sess[: 9], s:TidLink(l:tid) . ' (' . s:PageHeading(s:Path(l:hub),
              \ fnamemodify(l:hub, ':t:r')) . ' has no time code)'])
      elseif l:e > l:s
        call add(l:items, [l:sess[: 9], l:s, l:e, l:code, l:hub])
      endif
    endif
  endfor
  for l:f in l:files
    let l:rel = strpart(s:Slash(l:f), l:rootlen)
    let l:k = s:Key(l:f)
    let l:c = s:ScanFile(l:f, l:k, l:rel, s:OwnerKey(l:rel))
    let l:hub = matchstr(l:rel, '\C^[^/]\+/[^/]\+') . '.md'
    let l:title = matchstr(l:c[4], '\C^#\s\+\zs.*')
    let l:spans = []
    if !s:IsCancelled(l:c)
      let l:time = get(l:c, 14, '')
      if l:time ==# '' && get(l:c, 13, '') !=# ''
        let l:time = get(s:ParseSchedule(s:SeriesSchedule(l:c[13] . '.md')), 'time', '')
      endif
      if l:time ==# ''
        call add(l:out, [matchstr(l:rel, '\d\{4}-\d\d-\d\d'), '[[/' . fnamemodify(l:rel, ':r') . '|' . l:title . ']] (no time)'])
      else
        let l:spans = [[matchstr(l:rel, '/meetings/\zs\d\{4}-\d\d-\d\d'), l:time]]
      endif
    endif
    if empty(l:spans)
      continue
    endif
    let l:code = s:TimeCode(l:hub)
    for [l:d, l:span] in l:spans
      let [l:s, l:e] = s:SpanMins(l:span)
      if l:code ==# ''
        call add(l:out, [l:d, '[[/' . fnamemodify(l:rel, ':r') . '|' . l:title . ']] (' . s:PageHeading(s:Path(l:hub),
              \ fnamemodify(l:hub, ':t:r')) . ' has no time code)'])
      elseif l:e > l:s
        call add(l:items, [l:d, l:s, l:e, l:code, l:hub])
      endif
    endfor
  endfor
  return [l:items, l:out]
endfunction

" One day's items -> {code: minutes}: each minute is split evenly between
" everything on at that minute.
function! s:SplitDay(items) abort
  let l:codes = {}
  if empty(a:items)
    return l:codes
  endif
  let l:cuts = uniq(sort(map(copy(a:items), 'v:val[1]') + map(copy(a:items), 'v:val[2]'), 'n'))
  for l:i in range(len(l:cuts) - 1)
    let [l:a, l:b] = [l:cuts[l:i], l:cuts[l:i + 1]]
    let l:on = filter(copy(a:items), 'v:val[1] <= l:a && v:val[2] >= l:b')
    for l:it in l:on
      let l:codes[l:it[3]] = get(l:codes, l:it[3], 0.0) + (l:b - l:a) * 1.0 / len(l:on)
    endfor
  endfor
  return l:codes
endfunction

" The report's workday as minute spans: g:worknotes_day without lunch.
function! s:WorkSpans() abort
  let l:day = get(g:, 'worknotes_day', ['08:00', '17:00'])
  let [l:w0, l:w1] = [s:Minutes(l:day[0]), s:Minutes(l:day[1])]
  let l:lunch = s:Lunch()
  if l:lunch[1] <= l:lunch[0]
    return [[l:w0, l:w1]]
  endif
  return filter([[l:w0, min([l:lunch[0], l:w1])], [max([l:lunch[1], l:w0]), l:w1]], 'v:val[1] > v:val[0]')
endfunction

" Items [date, start, end, code, hub] cut to the spans (outside time dropped).
function! s:ClipItems(items, spans) abort
  let l:out = []
  for l:it in a:items
    for [l:a, l:b] in a:spans
      let [l:s, l:e] = [max([l:it[1], l:a]), min([l:it[2], l:b])]
      if l:e > l:s
        call add(l:out, [l:it[0], l:s, l:e, l:it[3], l:it[4]])
      endif
    endfor
  endfor
  return l:out
endfunction

" {code: weight} -> {code: quarters} adding up to a:q exactly (largest
" remainders; ties by code).
function! s:Scale(mix, q) abort
  let l:total = 0.0
  for l:v in values(a:mix)
    let l:total += l:v
  endfor
  if l:total <= 0 || a:q <= 0
    return {}
  endif
  let l:out = {}
  let l:rest = []
  let l:used = 0
  for [l:code, l:v] in items(a:mix)
    let l:raw = l:v / l:total * a:q
    let l:out[l:code] = float2nr(floor(l:raw))
    let l:used += l:out[l:code]
    call add(l:rest, [l:raw - floor(l:raw), l:code])
  endfor
  call sort(l:rest, {a, b -> a[0] != b[0] ? (a[0] < b[0] ? 1 : -1) : (a[1] ># b[1] ? 1 : a[1] ==# b[1] ? 0 : -1)})
  for l:i in range(a:q - l:used)
    let l:out[l:rest[l:i % len(l:rest)][1]] += 1
  endfor
  return filter(l:out, 'v:val > 0')
endfunction

" A Markdown table, columns padded; columns from a:right on right-aligned.
function! s:GridLines(rows, right) abort
  let l:w = map(range(len(a:rows[0])), 'max(map(copy(a:rows), "strdisplaywidth(v:val[" . v:val . "])"))')
  let l:out = []
  for l:r in range(len(a:rows))
    let l:cells = []
    for l:i in range(len(l:w))
      let l:pad = repeat(' ', l:w[l:i] - strdisplaywidth(a:rows[l:r][l:i]))
      call add(l:cells, l:i >= a:right ? l:pad . a:rows[l:r][l:i] : a:rows[l:r][l:i] . l:pad)
    endfor
    call add(l:out, '| ' . join(l:cells, ' | ') . ' |')
    if l:r == 0
      call add(l:out, '|' . join(map(copy(l:w), 'v:key >= a:right ? repeat("-", v:val + 1) . ":" : repeat("-", v:val + 2)'), '|') . '|')
    endif
  endfor
  return l:out
endfunction

" The report page for the week starting a:monday: what to submit, read off
" the clock. Each weekday is the workday (g:worknotes_day without lunch):
" scheduled time on its item's code (overlaps share each minute), the rest
" on Default Code; time outside the workday and at weekends is not counted.
function! s:ReportLines(monday) abort
  call s:CountTodos()
  let l:mon = s:DateNum(a:monday)
  let l:days = map(range(7), 's:DayStr(l:mon + v:val)')
  let l:conf = s:HolidayConf()
  let l:hol = s:HolidaysIn(l:conf, l:days[0], l:days[6])
  let [l:items, l:notes] = s:RangeItems(l:days[0], l:days[4])
  let l:spans = s:WorkSpans()
  let l:daymins = 0
  for [l:a, l:b] in l:spans
    let l:daymins += l:b - l:a
  endfor
  let l:dayq = float2nr(round(l:daymins / 15.0))
  let l:items = s:ClipItems(l:items, l:spans)
  let l:warn = []
  let l:def = get(l:conf, 'defcode', '')
  if l:def ==# ''
    let l:def = 'DEFAULT'
    call add(l:warn, '- Set `Default Code:` on [[/pto|PTO]] for the time nothing is scheduled.')
  endif
  let [l:submit, l:unsched] = [{}, 0]
  for l:d in l:days[: 4]
    " Holidays and time off take their part of the day first.
    let l:fixed = {}
    if has_key(l:hol, l:d)
      let [l:name, l:mins, l:code, l:kind] = l:hol[l:d]
      if l:code ==# ''
        let l:code = s:pto_kinds[l:kind][2]
        let l:w = '- Set `' . s:pto_kinds[l:kind][1] . ':` on [[/pto|PTO]] for ' . l:name . '.'
        if index(l:warn, l:w) < 0
          call add(l:warn, l:w)
        endif
      endif
      let l:fixed[l:code] = l:mins < 0 ? l:dayq : min([l:dayq, float2nr(round(l:mins / 15.0))])
    endif
    let l:open = l:dayq - get(values(l:fixed), 0, 0)
    let l:codes = s:SplitDay(filter(copy(l:items), 'v:val[0] ==# l:d'))
    let l:mins = 0.0
    for l:v in values(l:codes)
      let l:mins += l:v
    endfor
    let l:q = min([l:open, float2nr(round(l:mins / 15))])
    let l:day = s:Scale(l:codes, l:q)
    if l:q < l:open
      let l:day[l:def] = get(l:day, l:def, 0) + l:open - l:q
      let l:unsched += l:open - l:q
    endif
    for [l:code, l:fq] in items(l:fixed)
      let l:day[l:code] = get(l:day, l:code, 0) + l:fq
    endfor
    let l:submit[l:d] = l:day
  endfor
  " The table.
  let l:Short = {d -> s:icsnames[s:Weekday(d)] . ' ' . str2nr(d[5:6], 10) . '/' . str2nr(d[8:9], 10)}
  let l:codes = []
  for l:d in l:days[: 4]
    let l:codes += keys(l:submit[l:d])
  endfor
  let l:rows = [['Code'] + map(copy(l:days[: 4]), 'l:Short(v:val)') + ['Total']]
  let l:coltot = repeat([0], 5)
  for l:code in uniq(sort(l:codes))
    let l:row = [l:code]
    let l:sum = 0
    for l:i in range(5)
      let l:q = get(l:submit[l:days[l:i]], l:code, 0)
      call add(l:row, l:q ? printf('%.2f', l:q / 4.0) : '')
      let [l:sum, l:coltot[l:i]] = [l:sum + l:q, l:coltot[l:i] + l:q]
    endfor
    call add(l:rows, l:row + [printf('%.2f', l:sum / 4.0)])
  endfor
  call add(l:rows, ['Total'] + map(copy(l:coltot), 'printf("%.2f", v:val / 4.0)')
        \ + [printf('%.2f', eval(join(l:coltot, '+')) / 4.0)])
  let l:prev = s:DayStr(l:mon - 7)
  let l:next = s:DayStr(l:mon + 7)
  let l:out = ['# Time ' . l:days[0] . ' to ' . l:days[6], '',
        \ '[[/reports/time-' . l:prev . '|<- ' . l:prev . ']] | [[/reports/time-' . l:next . '|' . l:next . ' ->]]', '',
        \ 'Submitted ' . printf('%.2f', eval(join(l:coltot, '+')) / 4.0) . ' h'
        \ . (l:unsched > 0 ? ' (' . printf('%.2f', l:unsched / 4.0) . ' h unscheduled on ' . l:def . ')' : ''), '']
  let l:out += l:warn + (empty(l:warn) ? [] : [''])
  let l:out += ['## Submit'] + s:GridLines(l:rows, 1)
  let l:off = map(sort(filter(keys(l:hol), 'index(l:days[: 4], v:val) >= 0')),
        \ '"- " . l:Short(v:val) . ": " . l:hol[v:val][0] . (l:hol[v:val][1] < 0 ? "" : " " . s:FmtMins(l:hol[v:val][1]))')
  if !empty(l:off)
    let l:out += ['', '## PTO'] + l:off
  endif
  if !empty(l:notes)
    let l:out += ['', '## Not Counted'] + map(sort(l:notes), '"- " . v:val[0] . " " . v:val[1]')
  endif
  return l:out + s:GenMarker()
endfunction

function! s:FillReportPage(save) abort
  if &readonly || !&modifiable
    return
  endif
  let l:monday = matchstr(s:RelOf(expand('%:p')), '\C^reports/time-\zs\d\{4}-\d\d-\d\d\ze\.md$')
  if !s:ValidDate(l:monday)
    return
  endif
  call s:ApplyLines(s:ReportLines(s:Monday(l:monday)), a:save)
endfunction

" <Leader>gr / :WorknotesTimeReport [date]: this week's (or a:1's week's) report.
function! s:TimeReport(...) abort
  let l:date = a:0 && a:1 !=# '' ? a:1 : s:Today()
  if !s:ValidDate(l:date)
    return s:Err('not a date (YYYY-MM-DD): ' . l:date)
  endif
  call s:EnsureHolidays()
  let l:file = s:Path('reports/time-' . s:Monday(l:date) . '.md')
  if !filereadable(l:file)
    call mkdir(fnamemodify(l:file, ':h'), 'p')
    call s:WriteFile(['# Time'], l:file)
  endif
  call s:OpenPage(l:file)
endfunction

" --- work summary (week / month / year) for AI write-ups ---------------------------

let s:dayfull = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday']

" The workday before (a:dir -1) or after (1) a:date: not a weekend, a
" holiday or a whole day of PTO.
function! s:Workday(date, dir) abort
  let l:n = s:DateNum(a:date)
  let l:off = s:HolidaysIn(s:HolidayConf(), s:DayStr(l:n - 21), s:DayStr(l:n + 21))
  for l:i in range(1, 21)
    let l:d = s:DayStr(l:n + a:dir * l:i)
    let l:wd = s:Weekday(l:d)
    if l:wd >= 1 && l:wd <= 5 && get(get(l:off, l:d, []), 1, 0) != -1
      return l:d
    endif
  endfor
  return s:DayStr(l:n + a:dir)
endfunction

let s:monthfull = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August',
      \ 'September', 'October', 'November', 'December']

" A summary page's rel -> [kind, from, to, title, prev rel, next rel] ([] if not one).
function! s:SummaryPeriod(rel) abort
  let l:m = matchlist(a:rel, '\C^reports/summary-\(day\|week\|month\|year\)-\([0-9-]\+\)\.md$')
  if empty(l:m)
    return []
  endif
  let [l:kind, l:key] = [l:m[1], l:m[2]]
  if l:kind ==# 'day' && s:ValidDate(l:key)
    return [l:kind, l:key, l:key, 'Standup: ' . s:dayfull[s:Weekday(l:key)] . ' ' . l:key,
          \ 'summary-day-' . s:Workday(l:key, -1), 'summary-day-' . s:Workday(l:key, 1)]
  elseif l:kind ==# 'week' && s:ValidDate(l:key)
    let l:from = s:Monday(l:key)
    let l:n = s:DateNum(l:from)
    return [l:kind, l:from, s:DayStr(l:n + 6), 'Week of ' . l:from,
          \ 'summary-week-' . s:DayStr(l:n - 7), 'summary-week-' . s:DayStr(l:n + 7)]
  elseif l:kind ==# 'month' && l:key =~# '\C^\d\{4}-\d\d$' && s:ValidDate(l:key . '-01')
    let [l:y, l:mo] = [str2nr(l:key[0:3], 10), str2nr(l:key[5:6], 10)]
    let l:prev = l:mo == 1 ? printf('%04d-12', l:y - 1) : printf('%04d-%02d', l:y, l:mo - 1)
    let l:next = l:mo == 12 ? printf('%04d-01', l:y + 1) : printf('%04d-%02d', l:y, l:mo + 1)
    return [l:kind, l:key . '-01', printf('%s-%02d', l:key, s:DaysInMonth(l:y, l:mo)),
          \ s:monthfull[l:mo - 1] . ' ' . l:y, 'summary-month-' . l:prev, 'summary-month-' . l:next]
  elseif l:kind ==# 'year' && l:key =~# '\C^\d\{4}$'
    let l:y = str2nr(l:key, 10)
    return [l:kind, l:key . '-01-01', l:key . '-12-31', l:key,
          \ 'summary-year-' . (l:y - 1), 'summary-year-' . (l:y + 1)]
  endif
  return []
endfunction

" A page's text for a summary: its sections except links and generated
" ones. a:level 2: every line, headings demoted under a '####' title;
" 1: top-level bullets only.
function! s:NoteBody(lines, level) abort
  let l:out = []
  let l:skip = 1   " the title and header lines, until the first ## heading
  for l:line in a:lines
    if l:line =~# '\C^#\{1,6}\s'
      let l:skip = l:line =~# '\C^#\s' || l:line =~# '\C^##\s\+Links\%(\s\+and\s\+Files\)\=\s*$'
            \ || !empty(filter(copy(s:gen_sections), 'l:line =~# v:val[0]'))
      if !l:skip && a:level >= 2
        call add(l:out, '###' . l:line)
      endif
      continue
    endif
    if l:skip || l:line =~# s:rule_pat || l:line =~# '^\s*<!--.*-->\s*$'
      continue
    endif
    if a:level >= 2 ? l:line !~# '^\s*$' : l:line =~# '\C^[-*+]\s\+\S'
      call add(l:out, l:line)
    endif
  endfor
  return l:out
endfunction

" a:list without repeats, in order.
function! s:Uniq(list) abort
  let l:seen = {}
  return filter(copy(a:list), 'has_key(l:seen, v:val) ? 0 : extend(l:seen, {v:val : 1}) is l:seen')
endfunction

" Is item a:text (from the done list) open again on its page (cache entry
" a:c)? A '- [ ]' line with that text, or a task heading with that key.
function! s:StillOpen(c, text) abort
  return !empty(filter(copy(a:c[2]), 'substitute(v:val, s:checkbox_pat, "", "") ==# a:text'))
        \ || !empty(filter(copy(get(a:c, 30, [])), 's:TaskKey(v:val[2]) ==# a:text'))
endfunction

" Thousands with commas: 12345 -> '12,345'.
function! s:Thousands(n) abort
  return substitute(string(a:n), '\d\zs\ze\%(\d\{3}\)\+$', ',', 'g')
endfunction

" A work summary for AI (week, month or year): per project or area, what it
" is about, what got done, milestones, decisions, notes and meetings (more
" detail for a shorter period), and what is still open. No hours.
function! s:SummaryLines(period) abort
  let [l:kind, l:from, l:to, l:title, l:prev, l:next] = a:period
  let l:level = l:kind ==# 'week' ? 2 : l:kind ==# 'month' ? 1 : 0
  call s:CountTodos()
  let l:days = s:DaySet(l:from, l:to)
  let l:HubOf = {rel -> rel =~# '\C^\%(projects\|areas\|resources\)/[^/]\+/' ? matchstr(rel, '\C^[^/]\+/[^/]\+') . '.md' : ''}
  let l:g = {}   " hub rel ('' = other pages) -> {'done', 'miles', 'dec', 'meet', 'notes'}
  let l:New = {-> {'done': [], 'miles': [], 'dec': [], 'meet': [], 'notes': []}}
  " Done items: the day they were ticked (.worknotes-done: a task heading
  " the day it lost its '[ ]') and still are; milestones: their own date.
  for [l:key, l:d] in items(s:DoneDates())
    let [l:rel, l:text] = [matchstr(l:key, '\C^[^\t]*'), matchstr(l:key, '\C\t\zs.*')]
    let l:c = get(s:cache, s:Key(s:Path(l:rel)), [])
    if !has_key(l:days, l:d) || empty(l:c) || s:StillOpen(l:c, l:text)
      continue
    endif
    let l:mile = ('- [X] ' . l:text) =~# s:milestone_pat
    let l:h = l:HubOf(l:rel)
    let l:g[l:h] = get(l:g, l:h, l:New())
    call add(l:mile ? l:g[l:h].miles : l:g[l:h].done, [l:d, '- [X] ' . l:text . (l:mile ? '' : '   (' . l:d . ')')])
  endfor
  for l:c in values(s:cache)
    for [l:type, l:text, l:extra] in get(l:c, 6, [])
      if l:type ==# 'm' && l:extra ==# 'X' && has_key(l:days, l:text[: 9]) && s:OwnTodos(l:c[3])
        let l:h = l:HubOf(l:c[3])
        let l:g[l:h] = get(l:g, l:h, l:New())
        if index(map(copy(l:g[l:h].miles), 'v:val[1]'), '- [X] ' . l:text) < 0
          call add(l:g[l:h].miles, [l:text[: 9], '- [X] ' . l:text])
        endif
      endif
    endfor
    " Notes written (changed) in the period.
    if s:PageKind(l:c[3]) ==# 'note' && has_key(l:days, strftime('%Y-%m-%d', l:c[0]))
      let l:h = l:HubOf(l:c[3])
      let l:g[l:h] = get(l:g, l:h, l:New())
      let l:d = strftime('%Y-%m-%d', l:c[0])
      let l:link = '[[/' . fnamemodify(l:c[3], ':r') . '|' . matchstr(l:c[4], '\C^#\s\+\zs.*') . ']] (changed ' . l:d . ')'
      let l:body = s:NoteBody(s:ReadLines(s:Path(l:c[3]))[0], l:level >= 2 ? 2 : 1)
      call add(l:g[l:h].notes, [l:d, ['#### ' . l:link] + l:body + ['']])
    endif
  endfor
  " Meetings (not cancelled) and their decisions. Week: all their notes;
  " month: the top-level points; year: series rolled up, one-offs by title.
  let l:rootlen = len(s:Root()) + 1
  let l:series = {}   " hub -> {series rel: [title, count, first, last]}
  let l:nmeet = 0
  for l:f in s:RangeMeetings(l:from, l:to)
    let l:rel = strpart(s:Slash(l:f), l:rootlen)
    let l:c = s:ScanFile(l:f, s:Key(l:f), l:rel, s:OwnerKey(l:rel))
    if s:IsCancelled(l:c)
      continue
    endif
    let l:nmeet += 1
    let l:h = l:HubOf(l:rel)
    let l:g[l:h] = get(l:g, l:h, l:New())
    let l:mt = matchstr(l:c[4], '\C^#\s\+\zs.*')
    let l:date = matchstr(fnamemodify(l:rel, ':t'), '\C^\d\{4}-\d\d-\d\d')
    for [l:type, l:text, l:extra] in l:c[6]
      if l:type ==# 'd'
        call add(l:g[l:h].dec, [l:rel, '- ' . l:text . '   (' . l:mt . ')'])
      endif
    endfor
    if l:level == 0 && get(l:c, 13, '') !=# ''
      let l:s = get(l:series, l:h, {})
      let l:e = get(l:s, l:c[13], [substitute(l:mt, '\C^\d\{4}-\d\d-\d\d\s\+', '', ''), 0, l:date, l:date])
      let l:s[l:c[13]] = [l:e[0], l:e[1] + 1, l:e[2] <# l:date ? l:e[2] : l:date, l:e[3] ># l:date ? l:e[3] : l:date]
      let l:series[l:h] = l:s
      continue
    endif
    if l:level == 0
      let l:lines = ['- ' . l:mt]
    else
      let l:body = s:SectionBody(s:ReadLines(l:f)[0], 'Notes')
      let l:body = l:level >= 2 ? filter(l:body, 'v:val !~# ''^\s*$''') : filter(l:body, 'v:val =~# ''\C^[-*+]\s\+\S''')
      let l:lines = ['- [[/' . fnamemodify(l:rel, ':r') . '|' . l:mt . ']]'] + map(l:body, '"  " . v:val')
    endif
    call add(l:g[l:h].meet, [l:rel, l:lines])
  endfor
  for [l:h, l:s] in items(l:series)
    for [l:k, l:e] in items(l:s)
      call add(l:g[l:h].meet, [' ' . l:e[0], ['- ' . l:e[0] . ': ' . l:e[1] . ' meeting' . (l:e[1] == 1 ? '' : 's')
            \ . ' (' . l:e[2] . (l:e[3] ==# l:e[2] ? '' : ' to ' . l:e[3]) . ')']])
    endfor
  endfor
  " Still open per hub: the open todos and unanswered questions themselves.
  let l:open = {}
  for l:c in values(s:cache)
    let l:h = l:HubOf(l:c[3])
    if has_key(l:g, l:h) && l:h !=# ''
      let l:o = get(l:open, l:h, [[], []])
      call extend(l:o[0], l:c[2])
      for l:it in get(l:c, 6, [])
        if l:it[0] ==# 'q' && !l:it[2]
          call add(l:o[1], l:it[1])
        endif
      endfor
      let l:open[l:h] = l:o
    endif
  endfor
  let l:conf = s:HolidayConf()
  let l:off = len(filter(keys(s:HolidaysIn(l:conf, l:from, l:to)), 's:Weekday(v:val) >= 1 && s:Weekday(v:val) <= 5'))
  let l:Count = {x -> len(x.done) + len(x.miles) + len(x.dec) + len(x.notes) + len(x.meet)}
  let l:hubs = len(filter(keys(l:g), 'v:val !=# ""'))
  let l:sum = {'done': 0, 'miles': 0, 'dec': 0, 'notes': 0}
  for l:x in values(l:g)
    for l:k in keys(l:sum)
      let l:sum[l:k] += len(l:x[l:k])
    endfor
  endfor
  let l:Plural = {n, word -> n . ' ' . word . (n == 1 ? '' : 's')}
  let l:out = ['# Work Summary: ' . l:title, '',
        \ '[[/reports/' . l:prev . '|<- previous]] | [[/reports/' . l:next . '|next ->]]', '',
        \ 'Copy it for AI with ' . s:KeyText('<Leader>yA') . ' (names hidden).', '',
        \ l:hubs . (l:hubs == 1 ? ' project or area' : ' projects and areas') . ', ' . l:Plural(l:sum.done, 'task') . ' done, ' . l:Plural(l:sum.miles, 'milestone') . ', '
        \ . l:Plural(l:sum.dec, 'decision') . ', ' . l:Plural(l:sum.notes, 'note') . ', ' . l:Plural(l:nmeet, 'meeting')
        \ . (l:off ? '; ' . l:off . ' day' . (l:off == 1 ? '' : 's') . ' of PTO' : '') . '.']
  let l:order = sort(keys(l:g), {a, b -> a ==# '' ? 1 : b ==# '' ? -1 : l:Count(l:g[a]) != l:Count(l:g[b])
        \ ? (l:Count(l:g[a]) < l:Count(l:g[b]) ? 1 : -1) : (tolower(a) ># tolower(b) ? 1 : -1)})
  let l:Sorted = {list -> map(sort(copy(list), {a, b -> a[0] ==# b[0] ? 0 : a[0] ># b[0] ? 1 : -1}), 'v:val[1]')}
  let l:body = []
  for l:h in l:order
    let l:x = l:g[l:h]
    let l:name = l:h ==# '' ? 'Other Pages' : s:PageHeading(s:Path(l:h), fnamemodify(l:h, ':t:r'))
    let l:code = l:h ==# '' ? '' : s:TimeCode(l:h)
    let l:body += ['', '## ' . l:name . (l:code ==# '' ? '' : ' (' . l:code . ')')]
    let l:about = l:h ==# '' ? [] : filter(s:SectionBody(s:ReadLines(s:Path(l:h))[0], 'Description'), 'v:val !~# s:rule_pat')
    if !empty(l:about)
      let l:body += ['', '### About'] + l:about
    endif
    for [l:head, l:list] in [['Done', l:Sorted(l:x.done)], ['Milestones', l:Sorted(l:x.miles)],
          \ ['Decisions', l:Sorted(l:x.dec)]]
      if !empty(l:list)
        let l:body += ['', '### ' . l:head] + l:list
      endif
    endfor
    if !empty(l:x.notes)
      let l:body += ['', '### Notes Written']
      for l:n in l:Sorted(l:x.notes)
        let l:body += l:n
      endfor
      if l:body[-1] ==# ''
        call remove(l:body, -1)
      endif
    endif
    if !empty(l:x.meet)
      let l:body += ['', '### Meetings']
      for l:m in sort(copy(l:x.meet), {a, b -> a[0] ==# b[0] ? 0 : a[0] ># b[0] ? 1 : -1})
        let l:body += l:m[1]
      endfor
    endif
    let [l:todo, l:qs] = get(l:open, l:h, [[], []])
    if !empty(l:todo) || !empty(l:qs)
      let l:body += ['', '### Still Open']
      " (links shown as their titles, only for the lines listed)
      let l:todo = s:Uniq(map(l:todo, 'substitute(v:val, ''^\s\+'', "", "")'))
      let l:qs = s:Uniq(l:qs)
      let l:body += map(l:todo[: 14], 's:Visible(v:val)') + (len(l:todo) > 15 ? ['- and ' . (len(l:todo) - 15) . ' more'] : [])
      let l:body += map(l:qs[: 14], '"- " . s:Visible(v:val)') + (len(l:qs) > 15 ? ['- and ' . (len(l:qs) - 15) . ' more'] : [])
    endif
  endfor
  let l:words = len(split(join(l:body)))
  let l:out += ['', 'About ' . s:Thousands(l:words) . ' words.'
        \ . (l:words > get(g:, 'worknotes_summary_words', 40000) ? ' Large for one AI prompt: copy a project section at a time with '
        \ . s:KeyText('<Leader>yA') . ' in it, or use the month summaries.' : '')]
  return l:out + l:body + s:GenMarker()
endfunction

" The day's standup (to read out in scrum): Yesterday (the workday before:
" done, worked on, meetings with their top points and decisions, notes
" written), Today (meetings with their start, tasks scheduled, milestones
" due) and Blocked (open tasks with a 'Blocked:' reason, then open
" questions to someone). No hours.
function! s:StandupLines(period) abort
  let [l:kind, l:day, l:to, l:title, l:prev, l:next] = a:period
  let l:yday = s:Workday(l:day, -1)
  call s:CountTodos()
  let l:Hub = {rel -> matchstr(rel, '\C^\%(projects\|areas\|resources\)/[^/]\+')}
  let l:Name = {rel -> l:Hub(rel) ==# '' ? '' : '   (' . s:PageTitleOf(l:Hub(rel) . '.md',
        \ get(get(s:cache, s:Key(s:Path(l:Hub(rel) . '.md')), []), 4, '')) . ')'}
  let l:Link = {c -> '[[/' . fnamemodify(c[3], ':r') . '|' . matchstr(c[4], '\C^#\s\+\zs.*') . ']]'}
  let l:rows = s:DayRows([l:yday, l:day])
  " Yesterday: items ticked that day (and still ticked), milestones of the day.
  let l:done = []
  let l:donelinks = {}
  for [l:key, l:d] in items(s:DoneDates())
    if l:d !=# l:yday
      continue
    endif
    let [l:rel, l:text] = [matchstr(l:key, '\C^[^\t]*'), matchstr(l:key, '\C\t\zs.*')]
    let l:c = get(s:cache, s:Key(s:Path(l:rel)), [])
    if empty(l:c) || s:StillOpen(l:c, l:text)
      continue
    endif
    let l:donelinks[s:TidLink(l:rel . "\t" . l:text)] = 1
    call add(l:done, '- [X] ' . l:text . l:Name(l:rel))
  endfor
  let l:worked = []
  for l:r in l:rows[l:yday]
    if len(l:r) > 4
      let l:link = matchstr(l:r[1], '\C\[\[[^]]*\]\]')
      if !has_key(l:donelinks, l:link) && index(l:worked, '- ' . l:link . l:Name(l:r[2])) < 0
        call add(l:worked, '- ' . l:link . l:Name(l:r[2]))
      endif
    endif
  endfor
  let [l:meet, l:dec] = [[], []]
  for l:r in l:rows[l:yday]
    if len(l:r) > 4
      continue
    endif
    let l:f = s:Path(l:r[2])
    if !filereadable(l:f)
      call add(l:meet, '- ' . l:r[1] . l:Name(l:r[2]))
      continue
    endif
    call add(l:meet, '- [[/' . fnamemodify(l:r[2], ':r') . '|' . l:r[1] . ']]' . l:Name(l:r[2]))
    let l:meet += map(filter(s:SectionBody(s:ReadLines(l:f)[0], 'Notes'), 'v:val =~# ''\C^[-*+]\s\+\S'''), '"  " . v:val')
    for l:it in get(get(s:cache, s:Key(l:f), []), 6, [])
      if l:it[0] ==# 'd'
        call add(l:dec, '- ' . l:it[1] . '   (' . l:r[1] . ')')
      endif
    endfor
  endfor
  let [l:notes, l:due, l:blocked, l:asked] = [[], [], [], []]
  for l:c in values(s:cache)
    let l:pk = s:PageKind(l:c[3])
    if l:pk ==# 'note' && strftime('%Y-%m-%d', l:c[0]) ==# l:yday
      call add(l:notes, '- ' . l:Link(l:c) . l:Name(l:c[3]))
    endif
    for l:h in get(l:c, 30, [])
      if l:h[3] !=# ''
        call add(l:blocked, '- ' . s:TidLink(s:Tid(l:c[3], l:h[2])) . ': ' . l:h[3] . l:Name(l:c[3]))
      endif
    endfor
    for l:it in get(l:c, 6, [])
      if l:it[0] ==# 'm' && l:it[2] !=# 'X' && l:it[1][: 9] <=# l:day && s:OwnTodos(l:c[3])
        call add(l:due, '- [ ] ' . l:it[1] . (l:it[1][: 9] <# l:day ? '   (overdue)' : '') . l:Name(l:c[3]))
      endif
    endfor
    for l:q in get(l:c, 25, [])
      let l:p = split(l:q, "\t", 1)
      if len(l:p) >= 4 && l:p[3] =~# '\C@\a'
        call add(l:asked, [l:p[0], '- ' . l:p[3] . '   (asked ' . l:p[0] . ' in ' . l:p[2] . ')'])
      endif
    endfor
  endfor
  " Today: meetings at their start, then the tasks scheduled.
  let l:today = []
  for l:r in l:rows[l:day]
    let l:at = matchstr(l:r[0], '\C^\d\d:\d\d')
    let l:what = len(l:r) > 4 ? matchstr(l:r[1], '\C\[\[[^]]*\]\]')
          \ : filereadable(s:Path(l:r[2])) ? '[[/' . fnamemodify(l:r[2], ':r') . '|' . l:r[1] . ']]' : l:r[1]
    call add(l:today, [l:at ==# '' ? '99:99' : l:at, '- ' . (l:at ==# '' ? '' : l:at . ' ') . l:what . l:Name(l:r[2])])
  endfor
  call map(sort(l:today, {a, b -> a[0] ==# b[0] ? 0 : a[0] ># b[0] ? 1 : -1}), 'v:val[1]')
  call sort(l:asked)
  let l:out = ['# ' . l:title, '',
        \ '[[/reports/' . l:prev . '|<- previous]] | [[/reports/' . l:next . '|next ->]]', '',
        \ 'Read it out in the standup, or copy it for AI with ' . s:KeyText('<Leader>yA') . ' (names hidden).',
        \ 'A task is blocked when a `Blocked:` line under its heading says why.']
  let l:out += ['', '## Yesterday (' . s:dayfull[s:Weekday(l:yday)] . ' ' . l:yday . ')']
  let l:any = 0
  for [l:head, l:list] in [['Done', sort(l:done)], ['Worked On', sort(l:worked)], ['Meetings', l:meet],
        \ ['Decisions', l:dec], ['Notes Written', sort(l:notes)]]
    if !empty(l:list)
      let l:out += ['', '### ' . l:head] + l:list
      let l:any = 1
    endif
  endfor
  if !l:any
    let l:out += ['- Nothing recorded.']
  endif
  " Tasks with a due date up to that day (s:DueTasks: memoized per scan).
  for [l:d, l:t, l:trel] in s:DueTasks()
    if l:d ># l:day
      break
    endif
    call add(l:due, '- [ ] ' . l:d . ' ' . substitute(l:t, s:due_pat, '', '')
          \ . (l:d <# l:day ? '   (overdue)' : '') . l:Name(l:trel))
  endfor
  let l:out += ['', '## Today']
  let l:out += empty(l:today) ? ['- Nothing scheduled.'] : l:today
  if !empty(l:due)
    let l:out += ['', '### Due'] + sort(l:due)
  endif
  let l:out += ['', '## Blocked']
  let l:out += empty(l:blocked) ? ['- Nothing blocked.'] : sort(l:blocked)
  if !empty(l:asked)
    let l:out += ['', '### Waiting For Answers'] + map(l:asked[: 9], 'v:val[1]')
          \ + (len(l:asked) > 10 ? ['- and ' . (len(l:asked) - 10) . ' more on ' . s:KeyText('<Leader>gq')] : [])
  endif
  return l:out + s:GenMarker()
endfunction

function! s:FillSummaryPage(save) abort
  if &readonly || !&modifiable
    return
  endif
  let l:p = s:SummaryPeriod(s:RelOf(expand('%:p')))
  if !empty(l:p)
    call s:ApplyLines(l:p[0] ==# 'day' ? s:StandupLines(l:p) : s:SummaryLines(l:p), a:save)
  endif
endfunction

" <Leader>gs / :WorknotesSummary day|week|month|year [date]: the summary of the
" period holding the date (default today).
function! s:CompleteSummary(lead, line, pos) abort
  return filter(['day', 'week', 'month', 'year'], 'stridx(v:val, a:lead) == 0')
endfunction

function! s:Summary(...) abort
  let l:kind = a:0 ? a:1 : ''
  if l:kind ==# ''
    echo 'Summary: d)ay (standup)  w)eek  m)onth  y)ear  '
    let l:kind = get({'d': 'day', 'w': 'week', 'm': 'month', 'y': 'year'}, nr2char(getchar()), '')
    redraw | echo ''
    if l:kind ==# ''
      return
    endif
  endif
  let l:date = a:0 > 1 ? a:2 : s:Today()
  if index(['day', 'week', 'month', 'year'], l:kind) < 0 || !s:ValidDate(l:date)
    return s:Err('usage: :WorknotesSummary day|week|month|year [YYYY-MM-DD]')
  endif
  let l:key = l:kind ==# 'day' ? l:date : l:kind ==# 'week' ? s:Monday(l:date) : l:kind ==# 'month' ? l:date[: 6] : l:date[: 3]
  let l:file = s:Path('reports/summary-' . l:kind . '-' . l:key . '.md')
  if !filereadable(l:file)
    call mkdir(fnamemodify(l:file, ':h'), 'p')
    call s:WriteFile(['# Work Summary'], l:file)
  endif
  call s:OpenPage(l:file)
endfunction

" ============================================================================
" === Step 26: on-call page (oncall.md) and the dashboard's On Call ===
" ============================================================================

" The page: pasted from Excel as Role + one column per week (headed by the
" Monday), kept as one row per week under ## Schedule.
" The seed's placeholder header (replaced by the roles of the first paste).
let s:oncall_header = ['| Week | Primary | Secondary | POD Reporter |', '|------|---------|-----------|--------------|']

function! s:OnCallSeed() abort
  return ['# On Call', ''] + s:OnCallHelp() + ['', '## Schedule'] + s:oncall_header
endfunction

" The page's how-to (a '>' block under the title, rewritten on every open).
" The example is indented text, not a '|' table, so it is never merged.
function! s:OnCallHelp() abort
  return ['> **How this page works.** Copy the on-call sheet in Excel and paste it anywhere on this',
        \ '> page. The sheet looks like this:',
        \ '>',
        \ '>     Role          2026-11-16      2026-11-23',
        \ '>     Primary       First Last      First Last',
        \ '>     Secondary     First Last      First Last',
        \ '>     POD Reporter  First Last      First Last',
        \ '>',
        \ '> - Cell A1 is `Role`; then one column per week, headed by its Monday (yyyy-mm-dd or',
        \ '>   m/d/yyyy; any day of the week works).',
        \ '> - One row per role, with names as First Last.',
        \ '> - The paste becomes one row per week in **Schedule** below; pasting a week again',
        \ '>   replaces that week. `u` right after a paste gives you the raw sheet back.',
        \ '> - The column names in Schedule come from your sheet''s roles.',
        \ '>',
        \ '> This box is rewritten each time the page opens: keep your own notes outside it.']
endfunction

" On opening oncall.md: the how-to box (and the 0.41 seed's paragraph out).
function! s:OnCallHelpBuffer() abort
  if &readonly || !&modifiable
    return
  endif
  let l:new = getline(1, '$')
  if l:new ==# [''] && !filereadable(expand('%:p'))
    let l:new = s:OnCallSeed()
  endif
  let l:old = ['Paste the on-call sheet from Excel here: `Role` then one column per week, headed by',
        \ 'the Monday as yyyy-mm-dd, and one row per role with names as First Last. It is turned',
        \ 'into one row per week below (a pasted week replaces that week''s row).']
  let l:i = index(l:new, l:old[0])
  if l:i >= 0 && l:new[l:i : l:i + 2] ==# l:old
    call remove(l:new, l:i, l:i + 2)
  endif
  " The 0.42.1 placeholder header (no sheet pasted yet) had no POD Reporter.
  let l:i = index(l:new, '| Week | Primary | Secondary |')
  if l:i >= 0 && get(l:new, l:i + 1, '') ==# '|------|---------|-----------|'
        \ && get(l:new, l:i + 2, '') !~# s:row_pat
    let l:new[l:i : l:i + 1] = s:oncall_header
  endif
  call s:SetHelp(l:new, '# On Call', s:OnCallHelp())
  call s:ApplyLines(s:AlignTables(l:new), 1)
endfunction

function! s:EnsureOnCall() abort
  let l:f = s:Path('oncall.md')
  if !filereadable(l:f)
    call s:WriteFile(s:OnCallSeed(), l:f)
  endif
  return l:f
endfunction

" A header cell -> its Monday (yyyy-mm-dd), '' when it is not a date.
" Takes 2026-11-16 or 11/16/2026 (11/16/26); any day counts for its week.
function! s:OnCallDate(cell) abort
  let l:m = matchlist(a:cell, '\C^\s*\(\d\{4}\)-\(\d\d\=\)-\(\d\d\=\)\>')
  if !empty(l:m)
    let l:d = printf('%04d-%02d-%02d', l:m[1], l:m[2], l:m[3])
  else
    let l:m = matchlist(a:cell, '\C^\s*\(\d\d\=\)/\(\d\d\=\)/\(\d\{4}\|\d\d\)\>')
    if empty(l:m)
      return ''
    endif
    let l:d = printf('%04d-%02d-%02d', len(l:m[3]) == 2 ? 2000 + l:m[3] : l:m[3], l:m[1], l:m[2])
  endif
  return s:ValidDate(l:d) ? s:Monday(l:d) : ''
endfunction

" {'roles': [...], 'weeks': {monday: {role: name}}} from the ## Schedule table.
function! s:ParseOnCall(lines) abort
  let l:conf = {'roles': [], 'weeks': {}}
  let l:rows = filter(s:SectionBody(a:lines, 'Schedule'), 'v:val =~# s:row_pat && v:val !~# s:sep_pat')
  if empty(l:rows)
    return l:conf
  endif
  let l:conf.roles = s:Cells(l:rows[0])[1 :]
  for l:row in l:rows[1 :]
    let l:cells = s:Cells(l:row)
    let l:week = s:OnCallDate(get(l:cells, 0, ''))
    if l:week !=# ''
      let l:conf.weeks[l:week] = {}
      for l:i in range(len(l:conf.roles))
        let l:conf.weeks[l:week][l:conf.roles[l:i]] = get(l:cells, l:i + 1, '')
      endfor
    endif
  endfor
  return l:conf
endfunction

let s:oncallmemo = [-2, -2, {'roles': [], 'weeks': {}}]
function! s:OnCallConf() abort
  let l:f = s:Path('oncall.md')
  let [l:t, l:s] = [getftime(l:f), getfsize(l:f)]
  if l:t != s:oncallmemo[0] || l:s != s:oncallmemo[1]
    let s:oncallmemo = [l:t, l:s, s:ParseOnCall(l:t < 0 ? [] : s:ReadLines(l:f)[0])]
  endif
  return s:oncallmemo[2]
endfunction

" A name from the sheet as its @handle when a person page matches First Last
" (or Last, First); else the name as typed.
function! s:OnCallName(name) abort
  if a:name ==# ''
    return ''
  endif
  let [l:first, l:last] = s:SplitName(a:name, '')
  let l:long = tolower(s:HandlePart(l:first) . s:HandlePart(l:last))
  let l:map = s:PersonKeyMap()
  if l:last ==# '' || !has_key(l:map, l:long)
    return a:name
  endif
  let l:c = get(s:cache, s:Key(s:Path('people/' . l:map[l:long] . '.md')), [])
  let l:title = empty(l:c) ? '' : matchstr(l:c[4], '\C^#\s\+\zs\S\+')
  return '@' . (l:title ==# '' ? l:map[l:long] : l:title)
endfunction

" The dashboard's On Call body for this week; [] while oncall.md has no
" schedule (the section is then left as typed).
function! s:OnCallLines() abort
  let l:conf = s:OnCallConf()
  if empty(l:conf.weeks)
    return []
  endif
  let l:week = s:Monday(s:Today())
  if !has_key(l:conf.weeks, l:week)
    return ['- Nothing for the week of ' . l:week . ' - paste the new sheet on [[oncall|On Call]]']
  endif
  return map(copy(l:conf.roles), '"- " . v:val . ": " . s:OnCallName(get(l:conf.weeks[l:week], v:val, ""))')
endfunction

" Aligned Markdown table lines for rows of cells (the first is the header).
function! s:AlignedRows(rows) abort
  let l:n = max(map(copy(a:rows), 'len(v:val)'))
  let l:w = repeat([3], l:n)
  for l:row in a:rows
    for l:i in range(len(l:row))
      let l:w[l:i] = max([l:w[l:i], strdisplaywidth(l:row[l:i])])
    endfor
  endfor
  let l:out = []
  for l:row in a:rows
    let l:cells = map(range(l:n), 'get(l:row, v:val, "")')
    call add(l:out, '| ' . join(map(l:cells, 'v:val . repeat(" ", l:w[v:key] - strdisplaywidth(v:val))'), ' | ') . ' |')
  endfor
  call insert(l:out, '|' . join(map(copy(l:w), 'repeat("-", v:val + 2)'), '|') . '|', 1)
  return l:out
endfunction

" oncall.md: every table headed 'Role' + dates (a pasted sheet) is turned into
" one row per week and merged into ## Schedule (a pasted week replaces that
" week's row), sorted by week. Returns the new lines (a:lines if no change).
function! s:OnCallMerge(lines) abort
  let l:conf = s:ParseOnCall(a:lines)
  if empty(l:conf.weeks)
    " The seed's placeholder roles go once a sheet is pasted.
    let l:conf.roles = []
  endif
  let l:lines = copy(a:lines)
  let l:found = 0
  let l:i = 0
  while l:i < len(l:lines)
    " A sheet's 'Role' row starts a paste, even pasted inside or right under
    " the Schedule table (whose own header is 'Week').
    if l:lines[l:i] !~# s:row_pat || tolower(get(s:Cells(l:lines[l:i]), 0, '')) !=# 'role'
      let l:i += 1
      continue
    endif
    let l:e = l:i
    while l:e + 1 < len(l:lines) && l:lines[l:e + 1] =~# s:row_pat
      let l:e += 1
    endwhile
    let l:rows = map(filter(l:lines[l:i : l:e], 'v:val !~# s:sep_pat'), 's:Cells(v:val)')
    let l:weeks = map(copy(l:rows[0]), 'v:key == 0 ? "" : s:OnCallDate(v:val)')
    if empty(filter(copy(l:weeks), 'v:val !=# ""'))
      let l:i = l:e + 1
      continue
    endif
    let l:roles = filter(map(l:rows[1 :], 'get(v:val, 0, "")'), 'v:val !=# ""')
    let l:conf.roles = l:roles + filter(copy(l:conf.roles), 'index(l:roles, v:val) < 0')
    for l:j in range(1, len(l:weeks) - 1)
      if l:weeks[l:j] ==# ''
        continue
      endif
      let l:conf.weeks[l:weeks[l:j]] = {}
      for l:row in l:rows[1 :]
        if get(l:row, 0, '') !=# ''
          let l:conf.weeks[l:weeks[l:j]][l:row[0]] = get(l:row, l:j, '')
        endif
      endfor
    endfor
    " Drop the pasted table and one blank line around it.
    let [l:a, l:b] = [l:i, l:e]
    if l:b + 1 < len(l:lines) && l:lines[l:b + 1] =~# '^\s*$'
      let l:b += 1
    elseif l:a > 0 && l:lines[l:a - 1] =~# '^\s*$'
      let l:a -= 1
    endif
    call remove(l:lines, l:a, l:b)
    let l:found = 1
    let l:i = l:a
  endwhile
  if !l:found
    return a:lines
  endif
  let l:rows = [['Week'] + l:conf.roles]
  for l:week in sort(keys(l:conf.weeks))
    call add(l:rows, [l:week] + map(copy(l:conf.roles), 'get(l:conf.weeks[l:week], v:val, "")'))
  endfor
  call s:SetSection(l:lines, [['Schedule', '\C^## Schedule\s*$']], 'Schedule', '## Schedule', s:AlignedRows(l:rows))
  return l:lines
endfunction

" After a paste or on save in oncall.md: merge pasted sheets in the buffer.
function! s:OnCallBuffer() abort
  let l:old = getline(1, '$')
  let l:new = s:OnCallMerge(l:old)
  let l:merged = l:new isnot l:old
  " Tables typed or edited by hand are lined up as well.
  let l:new = s:AlignTables(copy(l:new))
  if l:new ==# l:old
    return 0
  endif
  call s:SetBuffer(l:old, l:new)
  if l:merged
    let l:h = match(l:new, '\C^## Schedule\s*$')
    call cursor(l:h < 0 ? 1 : l:h + 2, 1)
  endif
  return l:merged
endfunction

" ============================================================================
" === Step 27: open questions (questions.md, dashboard Open Questions) ===
" ============================================================================

" <wiki>/.worknotes-asked: 'date<Tab>page<Tab>question' the first time each
" open question is seen (appended only), so its age never moves.
function! s:AskedFile() abort
  return s:Root() . '/.worknotes-asked'
endfunction

" {'page<Tab>text': date, '<Tab>text': earliest date}, read once per change.
let s:askedmemo = [-2, -2, {}]
function! s:AskedDates() abort
  let l:f = s:AskedFile()
  let [l:t, l:s] = [getftime(l:f), getfsize(l:f)]
  if l:t != s:askedmemo[0] || l:s != s:askedmemo[1]
    let l:out = {}
    for l:line in l:t < 0 ? [] : readfile(l:f)
      let l:p = split(l:line, "\t", 1)
      if len(l:p) >= 3
        let l:text = join(l:p[2:], "\t")
        let l:out[l:p[1] . "\t" . l:text] = l:p[0]
        if l:p[0] <# get(l:out, "\t" . l:text, '9999')
          let l:out["\t" . l:text] = l:p[0]
        endif
      endif
    endfor
    let s:askedmemo = [l:t, l:s, l:out]
  endif
  return s:askedmemo[2]
endfunction

" capture.md's unanswered questions (it has no project, so it is not
" classified by the scan); re-read when it changes.
let s:capqmemo = [-2, -2, []]
function! s:CaptureQuestions() abort
  let l:f = s:Path(s:capture_rel)
  let [l:t, l:s] = [getftime(l:f), getfsize(l:f)]
  if l:t != s:capqmemo[0] || l:s != s:capqmemo[1]
    let l:lines = l:t < 0 ? [] : s:Logical(map(readfile(l:f), 'substitute(v:val, ''[ \t\r]\+$'', "", "")'))[0]
    let s:capqmemo = [l:t, l:s, map(filter(s:Classify(l:lines), 'v:val[0] ==# "q" && !v:val[2]'), 'v:val[1]')]
  endif
  return s:capqmemo[2]
endfunction

" A page's title for lists: its # heading, else its file name.
function! s:PageTitleOf(rel, first) abort
  let l:title = matchstr(a:first, '\C^#\s\+\zs.*')
  return l:title ==# '' || l:title =~# '[][|\t]' ? fnamemodify(a:rel, ':t:r') : l:title
endfunction

" Scan-cache field 25 of a meeting or note: its open questions as
" 'date<Tab>page<Tab>title<Tab>text' (plain sort() orders them by date).
" A question keeps the date its page's last scan gave it (a:old); one never
" seen before is looked up in the log, else dated (a meeting's with its
" date, else the page's file date) and queued for the log.
let s:asknew = []
function! s:QuestionDates(rel, title, time, items, old) abort
  let l:qs = map(filter(copy(a:items), 'v:val[0] ==# "q" && !v:val[2]'), 'v:val[1]')
  if empty(l:qs)
    return []
  endif
  let l:known = {}
  for l:q in a:old
    let l:p = split(l:q, "\t", 1)
    let l:known[join(l:p[3 :], "\t")] = l:p[0]
  endfor
  let l:mid = "\t" . a:rel . "\t" . a:title . "\t"
  let l:out = []
  for l:text in l:qs
    let l:date = get(l:known, l:text, '')
    if l:date ==# ''
      let l:asked = s:AskedDates()
      let l:date = get(l:asked, a:rel . "\t" . l:text, get(l:asked, "\t" . l:text, ''))
    endif
    if l:date ==# ''
      let l:today = s:Today()
      let l:date = matchstr(a:rel, '\C/meetings/\zs\d\{4}-\d\d-\d\d')
      if l:date ==# '' || l:date ># l:today
        let l:date = a:time > 0 ? strftime('%Y-%m-%d', a:time) : l:today
        let l:date = l:date ># l:today ? l:today : l:date
      endif
      call add(s:asknew, l:date . "\t" . a:rel . "\t" . l:text)
      let l:asked[a:rel . "\t" . l:text] = l:date
      let l:asked["\t" . l:text] = l:date
    endif
    call add(l:out, l:date . l:mid . l:text)
  endfor
  return l:out
endfunction

" Append the queued first-seen dates to the log.
function! s:AskedFlush() abort
  if !empty(s:asknew)
    silent! call writefile(s:asknew, s:AskedFile(), 'a')
    let s:asknew = []
  endif
endfunction

" Every open question, oldest first: the scan's field 25 of every meeting
" and note, plus capture.md's.
let s:qmemo = ['', []]
let s:capdated = [-2, []]
function! s:OpenQuestionList() abort
  let l:cf = s:Path(s:capture_rel)
  let l:sig = s:gen . ' ' . getftime(l:cf) . ' ' . getfsize(l:cf)
  if l:sig ==# s:qmemo[0]
    return s:qmemo[1]
  endif
  let l:lists = map(values(s:cache), 'get(v:val, 25, [])')
  if exists('*flatten')
    let l:all = flatten(l:lists, 1)
  else
    let l:all = []
    for l:v in l:lists
      call extend(l:all, l:v)
    endfor
  endif
  let l:cap = s:CaptureQuestions()
  if l:cap isnot s:capdated[0]
    let s:capdated = [l:cap, s:QuestionDates(s:capture_rel, 'Capture', getftime(l:cf),
          \ map(copy(l:cap), '["q", v:val, 0]'), s:capdated[1])]
  endif
  call extend(l:all, s:capdated[1])
  call s:AskedFlush()
  call sort(l:all)
  let s:qmemo = [l:sig, l:all]
  return l:all
endfunction

" '- (N days) text [[/src|Title]]' for one question string.
function! s:QuestionLine(q) abort
  let l:p = split(a:q, "\t", 1)
  let l:n = s:DateNum(s:Today()) - s:DateNum(l:p[0])
  let l:age = l:n <= 0 ? 'today' : l:n == 1 ? '1 day' : l:n . ' days'
  return '- (' . l:age . ') ' . join(l:p[3 :], "\t") . ' [[/' . fnamemodify(l:p[1], ':r') . '|' . l:p[2] . ']]'
endfunction

" The dashboard's Open Questions: the oldest few and a link to them all.
function! s:DashQuestions() abort
  let l:all = s:OpenQuestionList()
  if empty(l:all)
    return []
  endif
  let l:n = get(g:, 'worknotes_dash_questions', 5)
  return map(l:n <= 0 ? [] : l:all[: l:n - 1], 's:QuestionLine(v:val)')
        \ + ['- [[questions|All Questions]] (' . len(l:all) . ')']
endfunction

" questions.md: every open question, oldest first (generated).
function! s:FillQuestionsPage(save) abort
  if &readonly || !&modifiable
    return
  endif
  call s:CountTodos()
  let l:all = s:OpenQuestionList()
  let l:n = len(l:all)
  let l:new = ['# All Questions', '',
        \ (l:n == 0 ? 'No open questions.' : l:n . (l:n == 1 ? ' open question' : ' open questions')
        \ . ', oldest first. `<Leader>nr` on one answers it in its page.')]
  if l:n > 0
    call extend(l:new, ['', '## Open Questions'] + map(copy(l:all), 's:QuestionLine(v:val)'))
  endif
  call s:ApplyLines(l:new + s:GenMarker(), a:save)
endfunction

function! s:GoQuestions() abort
  if !filereadable(s:Path('questions.md'))
    call s:WriteFile(['# All Questions'], s:Path('questions.md'))
  endif
  call s:OpenPage(s:Path('questions.md'))
endfunction

" '- (N days) ' from g:worknotes_question_days (14) up, for the colour.
function! s:OldQuestionPat() abort
  let l:min = max([0, get(g:, 'worknotes_question_days', 14)])
  let l:nums = l:min >= 100 ? [] : map(range(max([l:min, 2]), 99), 'string(v:val)')
  let l:alts = l:nums + ['\d\{3,}'] + (l:min <= 1 ? ['1 day'] : []) + (l:min == 0 ? ['today'] : [])
  return '\C\%(^\s*[-*+]\s\+\)\@<=(\%(' . join(map(l:alts, 'v:val =~# "^\\d\\+$" ? v:val . " days" : v:val =~# "{" ? v:val . " days" : v:val'), '\|') . '\))'
endfunction

" ============================================================================
" === Step 28: backfill - the fields and sections every page should have ===
" ============================================================================
" One place that knows what each kind of page gets beyond its own text:
" used when a page is opened or saved and, for every page in the wiki, by
" :WorknotesInit. It only adds what is missing - empty (to fill in) or from
" what the wiki already knows - and never changes a value already there.
" A new header field or section goes here, so old pages get it too.

" Index of header line 'a:key:' (above the first ##), -1 if none.
function! s:HeaderIndex(lines, key) abort
  let l:first = match(a:lines, '\C^## ')
  let l:i = match(a:lines, '\C^' . a:key . ':')
  return l:i >= 0 && (l:first < 0 || l:i < l:first) ? l:i : -1
endfunction

" A generated header line: set to a:value, or removed when a:value is ''.
" A new line goes under header a:after when there is one.
function! s:GenHeader(lines, key, value, after) abort
  let l:i = s:HeaderIndex(a:lines, a:key)
  if a:value ==# ''
    if l:i >= 0
      call remove(a:lines, l:i)
    endif
  elseif l:i >= 0
    let a:lines[l:i] = a:key . ': ' . a:value
  elseif a:after !=# '' && s:HeaderIndex(a:lines, a:after) >= 0
    call insert(a:lines, a:key . ': ' . a:value, s:HeaderIndex(a:lines, a:after) + 1)
  else
    call s:SetHeader(a:lines, a:key, a:value)
  endif
endfunction

" Put header line a:line first under the title: above the other header
" lines, else in a block of its own.
function! s:HeaderTop(lines, line) abort
  if len(a:lines) > 2 && a:lines[1] ==# '' && a:lines[2] =~# s:header_pat
    call insert(a:lines, a:line, 2)
  elseif len(a:lines) > 2 && a:lines[1] ==# ''
    call s:InsertSection(a:lines, 2, [a:line])
  else
    call s:InsertSection(a:lines, 1, [a:line])
  endif
endfunction

" Put header line a:line after the other header lines (above the first
" blank line after them), else first under the title.
function! s:HeaderAfter(lines, line) abort
  let l:first = match(a:lines, '\C^## ')
  let l:i = len(a:lines) > 2 && a:lines[1] ==# '' ? 2 : 1
  if l:i < len(a:lines) && a:lines[l:i] =~# s:header_pat && (l:first < 0 || l:i < l:first)
    while l:i + 1 < len(a:lines) && a:lines[l:i + 1] =~# s:header_pat && (l:first < 0 || l:i + 1 < l:first)
      let l:i += 1
    endwhile
    call insert(a:lines, a:line, l:i + 1)
  else
    call s:HeaderTop(a:lines, a:line)
  endif
endfunction

" a:lines (changed in place, and returned) with what page a:rel is missing.
function! s:Backfill(rel, lines) abort
  let l:kind = s:PageKind(a:rel)
  if l:kind ==# 'meeting' || l:kind ==# 'note'
    call s:SubPageSections(a:lines, l:kind)
  endif
  if (l:kind ==# 'meeting' || l:kind ==# 'task') && s:FilesDir() !=# ''
    call s:DropEmptyFolder(a:rel)
  endif
  if empty(a:lines) || a:lines[0] !~# '\C^#\s'
    return a:lines
  endif
  if l:kind =~# '\C^\%(project\|area\|resource\)$'
    call s:BackfillHubLinks(a:lines, a:rel, l:kind)
  endif
  if l:kind ==# 'person'
    call s:BackfillPerson(a:lines)
  elseif l:kind ==# 'area'
    call s:MigrateArea(a:lines)
    call s:MigrateStandards(a:lines, a:rel)
    if s:HeaderIndex(a:lines, 'Time Code') < 0
      call s:SetTimeCode(a:lines, '')
    endif
  elseif l:kind ==# 'project'
    " A project booked to its area's code needs no line of its own.
    if s:HeaderIndex(a:lines, 'Time Code') < 0
      let l:area = s:ParseArea(a:lines)
      if l:area ==# '' || s:TimeCode(l:area . '.md') ==# ''
        call s:SetTimeCode(a:lines, '')
      endif
    endif
  elseif l:kind ==# 'resource'
    call s:MigrateResource(a:lines)
  endif
  " Pages under a project / area / resource link back to it.
  let l:hub = matchstr(a:rel, '\C^\%(projects\|areas\|resources\)/[^/]\+\ze/')
  if l:hub !=# '' && l:kind =~# '\C^\%(meeting\|note\|series\|task\)$'
        \ && s:HeaderIndex(a:lines, '\%(Project\|Area\|Resource\)') < 0
    call s:HeaderTop(a:lines, s:HubLabel(l:hub) . ': [[/' . l:hub . '|'
          \ . s:PageHeading(s:Path(l:hub . '.md'), fnamemodify(l:hub, ':t')) . ']]')
  endif
  return a:lines
endfunction

" Hub pages: links and files stay on the page they belong to (0.67.0). The
" generated '## Links and Files' (a line to <hub>/links-and-files.md, which
" gathered every meeting's and note's links and files) goes, and so does that
" page; a '## Links' to write in takes its place (Files: s:FillFiles).
function! s:BackfillHubLinks(lines, rel, kind) abort
  let l:order = a:kind ==# 'area' ? s:area_order : a:kind ==# 'resource' ? s:res_order : s:proj_order
  let l:h = match(a:lines, '\C^## Links and Files\s*$')
  if l:h >= 0
    call s:RemoveSection(a:lines, l:h)
  endif
  if match(a:lines, '\C^## Links\s*$') < 0
    call s:InsertSection(a:lines, s:InsertPoint(a:lines, l:order, 'Links'), ['## Links'])
  endif
  let l:old = fnamemodify(a:rel, ':r') . '/links-and-files.md'
  if filereadable(s:Path(l:old)) && !bufloaded(s:Path(l:old)) && delete(s:Path(l:old)) == 0
    call s:Forget(l:old)
  endif
endfunction

" Person pages: Role:, Email: and (people, not groups or external
" contacts) Manager:.
function! s:BackfillPerson(lines) abort
  if s:HeaderIndex(a:lines, 'Role') < 0
    call s:HeaderTop(a:lines, 'Role: ')
  endif
  call s:EmailHeader(a:lines)
  if s:HeaderIndex(a:lines, 'Manager') < 0 && s:HeaderIndex(a:lines, 'Company') < 0
        \ && s:HeaderIndex(a:lines, 'Members') < 0
    call insert(a:lines, 'Manager: ', s:HeaderIndex(a:lines, 'Role') + 1)
  endif
endfunction

" Meeting and note pages: a '## Links' section (before Files); notes also
" a '## Notes' section to write in, right after 'Project:'.
function! s:SubPageSections(lines, kind) abort
  if match(a:lines, '\C^## Links\s*$') < 0
    let l:f = match(a:lines, '\C^## Files\s*$')
    let l:at = l:f >= 0 ? l:f : len(a:lines)
    call extend(a:lines, ['## Links', ''], l:at)
    if l:at > 0 && a:lines[l:at - 1] !=# ''
      call insert(a:lines, '', l:at)
    endif
    while len(a:lines) > 1 && a:lines[-1] ==# ''
      call remove(a:lines, -1)
    endwhile
  endif
  if a:kind ==# 'note' && match(a:lines, '\C^## Notes\s*$') < 0
    let l:p = match(a:lines, '\C^\%(Project\|Area\):')
    call extend(a:lines, ['', '## Notes'], l:p >= 0 ? l:p + 1 : min([1, len(a:lines)]))
  endif
endfunction

let s:kind_plural = {'person': 'people', 'group': 'groups', 'project': 'projects', 'area': 'areas',
      \ 'resource': 'resources', 'meeting': 'meetings', 'note': 'notes', 'series': 'series', 'task': 'tasks'}

" :WorknotesInit on an existing wiki: every page (archived ones too) gets
" what it is missing. Pages with unsaved changes are left alone. Returns
" the summary line.
function! s:BackfillAll() abort
  call s:CountTodos()
  call s:MigrateCapture()
  call s:MigratePTO()
  let l:done = {}
  let l:busy = 0
  let l:reload = 0
  let l:rootlen = len(s:Root()) + 1
  for l:f in globpath(s:Root(), '**/*.md', 0, 1)
    let l:rel = strpart(s:Slash(l:f), l:rootlen)
    let l:kind = s:PageKind(l:rel)
    if !has_key(s:kind_plural, l:kind)
      continue
    endif
    let l:bn = s:BufFor(l:f)
    if l:bn > 0 && getbufvar(l:bn, '&modified')
      let l:busy += 1
      continue
    endif
    let [l:lines, l:crlf] = s:ReadLines(l:f)
    let l:new = s:Backfill(l:rel, copy(l:lines))
    if l:new !=# l:lines
      call s:WriteLines(l:f, l:new, l:crlf)
      let l:kind = l:kind ==# 'person' && s:HeaderIndex(l:new, 'Members') >= 0 ? 'group' : l:kind
      let l:done[l:kind] = get(l:done, l:kind, 0) + 1
      let l:reload = l:reload || l:bn > 0
    endif
  endfor
  if l:reload
    silent! checktime
  endif
  call s:CountTodos()
  let l:nocode = 0
  for l:c in values(s:cache)
    if s:PageKind(l:c[3]) =~# '\C^\%(project\|area\)$' && s:TimeCode(l:c[3]) ==# ''
      let l:nocode += 1
    endif
  endfor
  let l:n = 0
  let l:parts = []
  for l:k in sort(keys(l:done))
    let l:n += l:done[l:k]
    call add(l:parts, l:done[l:k] . ' ' . (l:done[l:k] == 1 ? l:k : s:kind_plural[l:k]))
  endfor
  return (l:n == 0 ? 'no page was missing anything' : 'added missing fields to ' . l:n . ' page' . (l:n == 1 ? '' : 's')
        \ . ' (' . join(l:parts, ', ') . ')')
        \ . (l:busy ? '; skipped ' . l:busy . ' with unsaved changes' : '')
        \ . (l:nocode == 1 ? '; 1 project or area still needs a time code'
        \   : l:nocode > 1 ? '; ' . l:nocode . ' projects or areas still need a time code' : '')
endfunction

" ============================================================================
" === Step 29: agenda (agenda.md, the workdays ahead, to prepare) ===
" ============================================================================

" The next g:worknotes_agenda_days (10) workdays after today.
function! s:AgendaDays() abort
  let l:wd = get(g:, 'worknotes_workdays', [1, 2, 3, 4, 5])
  let l:want = max([1, get(g:, 'worknotes_agenda_days', 10)])
  let [l:out, l:n] = [[], s:DateNum(s:Today())]
  for l:i in range(1, 366)
    let l:d = s:DayStr(l:n + l:i)
    if index(l:wd, s:Weekday(l:d)) >= 0
      call add(l:out, l:d)
      if len(l:out) >= l:want
        break
      endif
    endif
  endfor
  return l:out
endfunction

" A meeting page made ready: something under ## Notes, or a link to a note.
function! s:Prepared(rel) abort
  let l:f = s:Path(a:rel)
  if !filereadable(l:f)
    return 0
  endif
  let l:lines = s:ReadLines(l:f)[0]
  return !empty(s:SectionBody(l:lines, 'Notes'))
        \ || match(l:lines, '\C\[\[/\%(projects\|areas\|resources\)/[^/|]\+/\%(notes\|standards\)/') >= 0
endfunction

" The agenda page: one '### Day date' per workday ahead, its meetings and
" task sessions (time, link, a mark when prepared, then the project/area).
function! s:AgendaLines() abort
  call s:CountTodos()
  let l:days = s:AgendaDays()
  let l:rows = s:DayRows(l:days)
  let l:hol = s:HolidaysIn(s:HolidayConf(), l:days[0], l:days[-1])
  let l:mark = ' ' . nr2char(10003)
  let l:hubs = {}
  let l:body = []   " [left, hub] pairs; hub '' = a line of its own
  for l:d in l:days
    let l:head = '### ' . s:icsnames[s:Weekday(l:d)] . ' ' . l:d
    if has_key(l:hol, l:d)
      let l:head .= ' - ' . l:hol[l:d][0] . (l:hol[l:d][1] < 0 ? '' : ' ' . s:FmtMins(l:hol[l:d][1]))
    endif
    call extend(l:body, (empty(l:body) ? [] : [['', '']]) + [[l:head, '']])
    let l:duehere = filter(copy(s:DueTasks()), 'v:val[0] ==# l:d')
    if empty(l:rows[l:d]) && empty(l:duehere)
      call add(l:body, ['- Nothing yet', ''])
    endif
    for l:it in l:duehere
      call add(l:body, [s:DueLine('- Due: ', l:it), ''])
    endfor
    for l:r in l:rows[l:d]
      let l:task = len(l:r) > 4
      let l:link = l:task ? l:r[1] : '[[/' . fnamemodify(l:r[2], ':r') . '|' . l:r[1] . ']]'
      if !has_key(l:hubs, l:r[3])
        let l:hubs[l:r[3]] = l:r[3] ==# '' ? 'Tasks' : s:PageHeading(s:Path(l:r[3] . '.md'), fnamemodify(l:r[3], ':t'))
      endif
      let l:end = matchstr(l:r[0], '\C-\zs\d\d:\d\d')
      let l:left = '- ' . (l:r[0] ==# '' ? 'Anytime' : l:r[0][: 4]) . ' ' . l:link
            \ . (l:end ==# '' ? '' : ' (to ' . l:end . ')') . (!l:task && s:Prepared(l:r[2]) ? l:mark : '')
      call add(l:body, [l:left, l:hubs[l:r[3]]])
    endfor
  endfor
  let l:w = max(map(filter(copy(l:body), 'v:val[1] !=# ""'), 'strdisplaywidth(s:Visible(v:val[0]))'))
  let l:out = ['# Agenda', '',
        \ 'The next ' . len(l:days) . ' workdays. Enter opens a meeting to prepare it (a series meeting is made then);'
        \ . l:mark . ' = it has notes, or links to a note.', '']
  for [l:left, l:hub] in l:body
    call add(l:out, l:hub ==# '' ? l:left : l:left . repeat(' ', l:w - strdisplaywidth(s:Visible(l:left)) + 4) . l:hub)
  endfor
  return l:out + s:GenMarker()
endfunction

function! s:FillAgendaPage(save) abort
  if &readonly || !&modifiable
    return
  endif
  call s:ApplyLines(s:AgendaLines(), a:save)
endfunction

" <Leader>ga: the agenda page.
function! s:GoAgenda() abort
  if !filereadable(s:Path('agenda.md'))
    call s:WriteFile(['# Agenda'], s:Path('agenda.md'))
  endif
  call s:OpenPage(s:Path('agenda.md'))
endfunction

" ============================================================================
" === Step 30: shared folders (a synced SharePoint / Teams folder as notes) ===
" ============================================================================

" A typed or pasted folder path as this Vim sees it: quotes (Explorer's
" Copy as path) and a trailing slash dropped, ~ expanded, C:\... turned
" into /c/... in Git Bash (cygpath). '' for nothing typed.
function! s:LocalPath(p) abort
  let l:p = substitute(a:p, '^\s*"\=\|"\=\s*$', '', 'g')
  if l:p ==# ''
    return ''
  endif
  if l:p =~# '^\~'
    let l:p = expand('~') . l:p[1:]
  endif
  if has('win32unix') && l:p =~# '^\a:[\\/]' && executable('cygpath')
    let l:p = substitute(system('cygpath -u ' . shellescape(l:p)), '\n\+$', '', '')
  endif
  return substitute(s:Slash(l:p), '\(.\)/\+$', '\1', '')
endfunction

" A file no list should show: hidden (LibreOffice's .~lock.Name#, swap
" files), Office's owner file of an open document (~$Name.docx), Word's
" save temp (~WRL0001.tmp), an editor backup (Name~), desktop.ini, Thumbs.db.
function! s:JunkFile(name) abort
  return a:name =~# '\C^\.\|^\~\$\|\~$' || a:name =~? '^\~.*\.tmp$\|^\%(desktop\.ini\|thumbs\.db\)$'
endfunction

" Names in a folder, without junk (s:JunkFile). Only lists: OneDrive files
" stay in the cloud.
function! s:DirList(dir) abort
  if !isdirectory(a:dir)
    return []
  endif
  if exists('*readdir')
    let l:names = readdir(a:dir)
  else
    let l:names = map(glob(escape(a:dir, '[]*?{}\') . '/*', 1, 1), 'fnamemodify(v:val, ":t")')
  endif
  return filter(l:names, '!s:JunkFile(v:val)')
endfunction

" Entries [group, name, path, ''] of a folder, like s:FileEntries.
function! s:DirEntries(dir) abort
  let l:out = []
  for l:name in s:DirList(a:dir)
    let l:path = a:dir . '/' . l:name
    let l:ext = fnamemodify(l:name, ':e')
    call add(l:out, [isdirectory(l:path) ? 'Folders' : l:ext ==# '' ? 'Other' : toupper(l:ext), l:name, l:path, ''])
  endfor
  return l:out
endfunction

" A folder name safe in a link title.
function! s:SafeName(name) abort
  return tr(a:name, '[]|', '()-')
endfunction

" The '## Shared Files' body of a folder: its subfolders (links to their
" notes, or to the folder when it is too deep for one), then its files by
" type, as on a Files section.
function! s:SharedBody(f, notes) abort
  let l:body = []
  for l:name in sort(copy(a:f.dirs), 'i')
    let l:p = a:f.path . '/' . l:name
    call add(l:body, has_key(a:notes, l:p) ? '- [[/' . fnamemodify(a:notes[l:p][0], ':r') . '|' . s:SafeName(l:name) . ']]'
          \ : '- [[file:' . l:p . '|' . s:SafeName(l:name) . ']]')
  endfor
  let l:body = empty(l:body) ? [] : ['', '### Folders'] + l:body
  let l:files = s:FilesLines(map(copy(a:f.files), '[fnamemodify(v:val, ":e") ==# "" ? "Other"'
        \ . ' : toupper(fnamemodify(v:val, ":e")), v:val, a:f.path . "/" . v:val, ""]'))
  let l:body += l:files
  if a:f.cut
    let l:body += ['', '- ' . a:f.cut . ' more file' . (a:f.cut == 1 ? '' : 's') . ' not listed (g:worknotes_shared_files)']
  endif
  return empty(l:body) ? ['- Empty folder'] : l:body
endfunction

function! s:SharedApply(lines) abort
  return s:SetSection(a:lines, s:Ord(['Shared Files', 'Notes', 'Links', 'Files']), 'Shared Files', '## Shared Files', s:pending)
endfunction

" <Leader>pS on a project / area / resource: keep one note per folder of its
" synced shared folder (header 'Shared: path', asked the first time).
" A re-sync only rewrites each note's '## Shared Files'.
function! s:SyncShared() abort
  let l:rel = s:RelOf(expand('%:p'))
  if s:PageKind(l:rel) !~# '\C^\%(project\|area\|resource\)$'
    return s:Err('open a project, area or resource page first')
  endif
  let l:lines = getline(1, '$')
  let l:root = s:LocalPath(s:HeaderValue(l:lines, 'Shared'))
  if l:root ==# ''
    call inputsave()
    let l:root = s:LocalPath(input('Shared folder, synced to this computer (Tab completes): ', '', 'dir'))
    call inputrestore()
    redraw
    if l:root ==# ''
      return
    endif
    if !isdirectory(l:root)
      return s:Err('no such folder: ' . l:root)
    endif
    let l:new = copy(l:lines)
    call s:SetHeader(l:new, 'Shared', l:root)
    call s:SetBuffer(l:lines, l:new)
    silent update
  elseif !isdirectory(l:root)
    return s:Err('the shared folder is not on this computer (synced?): ' . l:root . ' - fix the Shared: line')
  endif
  let l:hub = fnamemodify(l:rel, ':r')
  let l:htitle = s:PageHeading(s:Path(l:rel), fnamemodify(l:hub, ':t'))
  let l:maxdepth = max([0, get(g:, 'worknotes_shared_depth', 3)])
  let l:maxfiles = max([1, get(g:, 'worknotes_shared_files', 2000)])
  " Notes made before: {folder: rel}.
  let l:have = {}
  for l:f in globpath(s:Path(l:hub), 'notes/*.md', 0, 1)
    let l:fold = s:HeaderValue(readfile(l:f, '', 10), 'Folder')
    if l:fold !=# ''
      let l:have[l:fold] = l:hub . '/notes/' . fnamemodify(l:f, ':t')
    endif
  endfor
  " Walk, breadth first: [{path, segs, dirs, files, cut}].
  let [l:folders, l:queue, l:nfiles, l:cut, l:deep] = [[], [[l:root, []]], 0, 0, 0]
  while !empty(l:queue)
    let [l:dir, l:segs] = remove(l:queue, 0)
    let l:f = {'path': l:dir, 'segs': l:segs, 'dirs': [], 'files': [], 'cut': 0}
    for l:name in s:DirList(l:dir)
      if isdirectory(l:dir . '/' . l:name)
        call add(l:f.dirs, l:name)
        if len(l:segs) < l:maxdepth
          call add(l:queue, [l:dir . '/' . l:name, l:segs + [l:name]])
        else
          let l:deep += 1
        endif
      elseif l:nfiles < l:maxfiles
        call add(l:f.files, l:name)
        let l:nfiles += 1
      else
        let l:f.cut += 1
      endif
    endfor
    let l:cut += l:f.cut
    call add(l:folders, l:f)
  endwhile
  " A note for each folder: the one made before, else a new one.
  let l:notes = {}   " folder -> [rel, title]
  let l:taken = {}
  for l:f in l:folders
    let l:title = 'Shared: ' . s:SafeName(empty(l:f.segs) ? fnamemodify(l:root, ':t') : join(l:f.segs, ' / '))
    let l:nrel = get(l:have, l:f.path, '')
    if l:nrel ==# ''
      let l:base = substitute(s:Slug(l:title)[: 59], '-\+$', '', '')
      let l:nrel = l:hub . '/notes/' . l:base . '.md'
      let l:n = 2
      while filereadable(s:Path(l:nrel)) || has_key(l:taken, l:nrel)
        let l:nrel = l:hub . '/notes/' . l:base . '-' . l:n . '.md'
        let l:n += 1
      endwhile
    endif
    let l:taken[l:nrel] = 1
    let l:notes[l:f.path] = [l:nrel, l:title]
  endfor
  let l:made = 0
  silent! update
  for l:f in l:folders
    let [l:nrel, l:title] = l:notes[l:f.path]
    let l:body = s:SharedBody(l:f, l:notes)
    if filereadable(s:Path(l:nrel))
      let s:pending = l:body
      call s:EditFile(s:Path(l:nrel), function('s:SharedApply'))
      continue
    endif
    let l:up = empty(l:f.segs) ? [] : get(l:notes, fnamemodify(l:f.path, ':h'), [])
    call mkdir(fnamemodify(s:Path(l:nrel), ':h'), 'p')
    call s:WriteFile(['# ' . l:title, '', s:HubLabel(l:hub) . ': [[/' . l:hub . '|' . l:htitle . ']]', 'Folder: ' . l:f.path]
          \ + (empty(l:up) ? [] : ['Up: [[/' . fnamemodify(l:up[0], ':r') . '|' . l:up[1] . ']]'])
          \ + ['', '## Shared Files'] + l:body + ['', '## Notes', '', '## Links'], s:Path(l:nrel))
    let l:made += 1
  endfor
  " Notes of folders gone from the shared folder say so (and keep your notes).
  let l:gone = 0
  for [l:fold, l:nrel] in items(l:have)
    if !has_key(l:notes, l:fold) && stridx(l:fold, l:root . '/') == 0 && !isdirectory(l:fold)
      let s:pending = ['- This folder is gone from the shared folder (checked ' . s:Today() . ').']
      call s:EditFile(s:Path(l:nrel), function('s:SharedApply'))
      let l:gone += 1
    endif
  endfor
  " New and changed notes: picked up by the next scan (no full rescan).
  call s:Dirty()
  let s:gen += 1
  call s:FillProjectPage(1)
  echom printf('worknotes: shared folder synced: %d note%s (%d new), %d file%s%s%s%s', len(l:folders),
        \ len(l:folders) == 1 ? '' : 's', l:made, l:nfiles, l:nfiles == 1 ? '' : 's',
        \ l:gone ? ', ' . l:gone . ' gone' : '',
        \ l:deep ? '; ' . l:deep . ' folders deeper than ' . l:maxdepth . ' levels only linked' : '',
        \ l:cut ? '; ' . l:cut . ' files over g:worknotes_shared_files not listed' : '')
endfunction

" ============================================================================
" === Step 32: passwords (<Leader>gP: logins in a file Vim encrypts) ===
" ============================================================================
" g:worknotes_passwords (default ~/.pass, outside the wiki so no scan, search
" or copy ever reads it), encrypted by Vim itself (cryptmethod=blowfish2).
" One login per line, tab separated: Name<Tab>URL<Tab>Username<Tab>Password,
" and <Tab>Old while a password change waits to be confirmed (c in the list);
" blank lines and # lines are skipped. The key is asked once and kept in
" memory with the logins until 15 minutes pass without a gP. Nothing
" decrypted is written to disk; a copied password leaves the clipboard
" after 30 seconds.

let s:pass = {}
let s:pass_head = "# Name\tURL\tUsername\tPassword\tOld Password (while changing)"

function! s:PassFile() abort
  return fnamemodify(expand(get(g:, 'worknotes_passwords', '~/.pass')), ':p')
endfunction

" Logins in a:lines, sorted by name: [{name, url, user, pass, old, lnum}, ...]; -1 when
" lines are there but none reads as a login or comment (a wrong key gives
" random bytes).
function! s:PassParse(lines) abort
  let l:out = []
  let l:bad = 0
  let l:good = 0
  let l:n = 0
  for l:l in a:lines
    let l:n += 1
    if l:l =~# '\C^\s*$'
      continue
    elseif l:l =~# '\C[\x01-\x08\x0a-\x1f\x7f]'
      let l:bad += 1
    elseif l:l =~# '\C^\s*#'
      let l:good += 1
    else
      let l:f = split(l:l, "\t", 1)
      if len(l:f) < 4 || l:f[0] =~# '\C^\s*$'
        let l:bad += 1
      else
        call add(l:out, {'name': trim(l:f[0]), 'url': trim(l:f[1]), 'user': trim(l:f[2]), 'pass': l:f[3],
              \ 'old': get(l:f, 4, ''), 'lnum': l:n})
      endif
    endif
  endfor
  if l:bad && !l:good && empty(l:out)
    return -1
  endif
  return sort(l:out, {a, b -> tolower(a.name) ==# tolower(b.name) ? 0 : tolower(a.name) ># tolower(b.name) ? 1 : -1})
endfunction

" Run a:cmd in a scratch buffer that never reaches disk (no swap, no undo
" file) holding a:lines, with 'key' a:key; return its lines.
function! s:PassScratch(key, lines, cmd) abort
  let l:win = win_getid()
  silent noautocmd keepalt botright 1new
  setlocal buftype=nofile bufhidden=wipe noswapfile noundofile
  try
    call setline(1, a:lines)
    let &l:cryptmethod = 'blowfish2'
    let &l:key = a:key
    silent noautocmd execute 'keepalt ' . a:cmd
    return getline(1, '$')
  finally
    silent noautocmd bwipe!
    noautocmd call win_gotoid(l:win)
  endtry
endfunction

function! s:PassRead(file, key) abort
  let l:lines = s:PassScratch(a:key, [], '0read ' . fnameescape(a:file))
  " (:0read leaves the scratch buffer's own empty line at the end)
  while !empty(l:lines) && l:lines[-1] ==# ''
    call remove(l:lines, -1)
  endwhile
  return l:lines
endfunction

" Write a:lines to the password file. When the file is open in a buffer
" (saved: s:PassSave checks), through that buffer, which has its key, so it
" shows the change (and u undoes it).
function! s:PassWrite(file, key, lines) abort
  let l:b = bufnr(a:file)
  if l:b > 0 && bufloaded(l:b)
    let l:win = win_getid()
    let l:wins = win_findbuf(l:b)
    if empty(l:wins)
      silent noautocmd keepalt botright execute 'sbuffer ' . l:b
    else
      noautocmd call win_gotoid(l:wins[0])
    endif
    try
      silent %delete _
      call setline(1, a:lines)
      silent write
    finally
      if empty(l:wins)
        noautocmd close
      endif
      noautocmd call win_gotoid(l:win)
    endtry
  else
    call s:PassScratch(a:key, a:lines, 'write! ' . fnameescape(a:file))
  endif
  call setfperm(a:file, 'rw-------')
endfunction

" Forget the key and logins 15 minutes after the last use.
function! s:PassTouch() abort
  if exists('s:pass_timer')
    call timer_stop(s:pass_timer)
  endif
  let s:pass_timer = timer_start(15 * 60000, {-> s:PassForget()})
endfunction

function! s:PassForget() abort
  let s:pass = {}
  unlet! s:pass_timer
endfunction

" Make sure s:pass holds the logins: asks for the key the first time, offers
" to create the file when there is none. Returns 1 when it does.
function! s:PassLoad() abort
  let l:file = s:PassFile()
  if !has('crypt-blowfish2')
    call s:Err('passwords need a Vim with encryption (blowfish2)')
    return 0
  endif
  if !empty(s:pass) && s:pass.file ==# l:file && filereadable(l:file)
    if getftime(l:file) == s:pass.ftime
      return 1
    endif
    " Changed since (edited in another Vim): read it again with the same key,
    " or ask for the key when that no longer opens it.
    let l:items = s:PassParse(s:PassRead(l:file, s:pass.key))
    if type(l:items) == type([])
      let [s:pass.items, s:pass.ftime] = [l:items, getftime(l:file)]
      return 1
    endif
    let s:pass = {}
  endif
  let l:short = fnamemodify(l:file, ':~')
  if !filereadable(l:file)
    if confirm('No password file ' . l:short . ' yet. Create it?', "&Yes\n&No", 1) != 1
      return 0
    endif
    let l:key = inputsecret('New key for ' . l:short . ': ')
    if l:key ==# ''
      redraw | call s:Err('no key given; nothing created')
      return 0
    endif
    if inputsecret('The same key again: ') !=# l:key
      redraw | call s:Err('the two keys differ; nothing created')
      return 0
    endif
    call s:PassWrite(l:file, l:key, [s:pass_head])
    let s:pass = {'file': l:file, 'key': l:key, 'items': [], 'ftime': getftime(l:file)}
    call s:PassTouch()
    call s:PassEdit()
    redraw | echom 'worknotes: created ' . l:short . ' (encrypted): one login per line, a Tab between the fields'
    return 0
  endif
  if get(readfile(l:file, 'b', 1), 0, '') !~# '\C^VimCrypt\~'
    call s:Err(l:short . ' is not encrypted: open it and set a key with :X')
    return 0
  endif
  let l:key = inputsecret('Key for ' . l:short . ': ')
  redraw | echo ''
  if l:key ==# ''
    return 0
  endif
  let l:items = s:PassParse(s:PassRead(l:file, l:key))
  if type(l:items) != type([])
    call s:Err('wrong key for ' . l:short)
    return 0
  endif
  let s:pass = {'file': l:file, 'key': l:key, 'items': l:items, 'ftime': getftime(l:file)}
  return 1
endfunction

" <Leader>gP: the list of logins.
function! s:Passwords() abort
  if !exists('*popup_create')
    return s:Err('the password list needs Vim 8.2 or newer')
  endif
  if !s:PassLoad()
    return
  endif
  call s:PassTouch()
  let s:pp = {'sel': 0, 'filter': '', 'filtering': 0, 'vis': []}
  let s:pp.id = popup_create([''], {'border': [], 'padding': [0, 1, 0, 1], 'pos': 'center', 'mapping': 0,
        \ 'cursorline': 1, 'highlight': 'Normal', 'borderhighlight': ['Normal'], 'minwidth': 50,
        \ 'maxheight': max([8, &lines - 4]), 'filter': function('s:PassFilter'),
        \ 'title': s:PassTitle()})
  call s:PassDraw()
endfunction

" The list's title: its keys (O only while a change is pending).
function! s:PassTitle() abort
  let l:old = !empty(filter(copy(s:pass.items), 'v:val.old !=# ""'))
  return ' Passwords - o open  u user  p pass' . (l:old ? '  O old' : '') . '  n new  e edit  c change  E file  / filter '
endfunction

function! s:PassDraw() abort
  let l:words = split(tolower(s:pp.filter))
  let l:lines = []
  if s:pp.filtering || s:pp.filter !=# ''
    call extend(l:lines, ['  Filter: /' . s:pp.filter . (s:pp.filtering ? '_' : ''), ''])
  endif
  call popup_setoptions(s:pp.id, {'title': s:PassTitle()})
  let s:pp.vis = []
  for l:i in range(len(s:pass.items))
    let l:name = s:pass.items[l:i].name
    let l:hay = tolower(l:name)
    if empty(filter(copy(l:words), 'stridx(l:hay, v:val) < 0'))
      call add(l:lines, '  ' . l:name . (s:pass.items[l:i].old !=# '' ? '  (changing)' : ''))
      call add(s:pp.vis, [l:i, len(l:lines)])
    endif
  endfor
  if empty(s:pass.items)
    call add(l:lines, '  (no logins yet: n adds one)')
  elseif empty(s:pp.vis)
    call add(l:lines, '  (no login matches "' . s:pp.filter . '")')
  endif
  if get(s:pp, 'ask', '') !=# ''
    call extend(l:lines, ['', '  ' . s:pp.ask])
  endif
  let s:pp.sel = empty(s:pp.vis) ? 0 : min([max([0, s:pp.sel]), len(s:pp.vis) - 1])
  call popup_settext(s:pp.id, l:lines)
  call win_execute(s:pp.id, 'call cursor(' . (empty(s:pp.vis) ? 1 : s:pp.vis[s:pp.sel][1]) . ', 1)')
endfunction

function! s:PassFilter(id, key) abort
  let l:k = a:key
  if l:k[0] ==# "\x80" && l:k !=# "\<BS>" && l:k !=# "\<Up>" && l:k !=# "\<Down>" && l:k !=# "\<S-Tab>"
    return 0   " Vim's own internal keys (mouse, focus, ...)
  endif
  call s:PassTouch()
  let l:n = max([1, len(s:pp.vis)])
  let l:it = empty(s:pp.vis) ? {} : s:pass.items[s:pp.vis[s:pp.sel][0]]
  if get(s:pp, 'ask', '') !=# ''
    " The answer to "Did the new password work?"
    let s:pp.ask = ''
    if (l:k ==? 'y' || l:k ==? 'n') && !empty(l:it)
      call s:PassFinish(l:it, l:k ==? 'y')
    endif
    call s:PassDraw()
    return 1
  endif
  if l:k ==# "\<Down>" || l:k ==# "\<C-n>" || l:k ==# "\<Tab>" || (!s:pp.filtering && l:k ==# 'j')
    let s:pp.sel = (s:pp.sel + 1) % l:n
  elseif l:k ==# "\<Up>" || l:k ==# "\<C-p>" || l:k ==# "\<S-Tab>" || (!s:pp.filtering && l:k ==# 'k')
    let s:pp.sel = (s:pp.sel - 1 + l:n) % l:n
  elseif s:pp.filtering
    if l:k ==# "\<Esc>" || l:k ==# "\<C-c>"
      let [s:pp.filter, s:pp.filtering] = ['', 0]
    elseif l:k ==# "\<CR>"
      let s:pp.filtering = 0
    elseif l:k ==# "\<BS>" || l:k ==# "\<C-h>"
      if s:pp.filter ==# ''
        let s:pp.filtering = 0
      endif
      let s:pp.filter = strcharpart(s:pp.filter, 0, strchars(s:pp.filter) - 1)
    elseif l:k ==# "\<C-u>"
      let s:pp.filter = ''
    elseif l:k =~# '\C^\p$'
      let [s:pp.filter, s:pp.sel] = [s:pp.filter . l:k, 0]
    endif
  elseif l:k ==# "\<Esc>" || l:k ==# "\<C-c>" || l:k ==# 'q'
    call popup_close(a:id)
    return 1
  elseif l:k ==# '/'
    let s:pp.filtering = 1
  elseif l:k ==# 'E'
    call popup_close(a:id)
    call timer_start(0, {-> s:PassEdit()})
    return 1
  elseif l:k ==# 'n'
    call s:PassForm({})
    return 1
  elseif l:k ==# 'e' && !empty(l:it)
    call s:PassForm(l:it)
    return 1
  elseif l:k ==# 'c' && !empty(l:it)
    if l:it.old ==# ''
      call s:PassForm(l:it, 1)
      return 1
    endif
    let s:pp.ask = 'Did the new password for ' . l:it.name . ' work? y = forget the old one, n = put the old one back'
  elseif l:k ==# 'O' && !empty(l:it)
    call s:PassCopy(l:it, 'old', 'old password')
  elseif (l:k ==# 'o' || l:k ==# "\<CR>") && !empty(l:it)
    call s:PassOpen(l:it)
  elseif l:k ==# 'u' && !empty(l:it)
    call s:PassCopy(l:it, 'user', 'username')
  elseif l:k ==# 'p' && !empty(l:it)
    call s:PassCopy(l:it, 'pass', 'password')
  endif
  call s:PassDraw()
  return 1
endfunction

function! s:PassOpen(it) abort
  if a:it.url ==# ''
    return s:Err('no URL for ' . a:it.name)
  endif
  call s:OpenExternal(a:it.url =~# '\C^\a\a\+:' ? a:it.url : 'https://' . a:it.url)
  echo 'worknotes: opened ' . a:it.name
endfunction

" Copy the username or password as it is (no newline, not into Vim's
" registers); a password leaves the clipboard again after 30 seconds.
function! s:PassCopy(it, field, what) abort
  let l:v = a:it[a:field]
  if l:v ==# ''
    return s:Err('no ' . a:what . ' for ' . a:it.name)
  endif
  if !(a:field ==# 'user' ? s:Clip([l:v], 1) : s:PassClipSecret(l:v))
    return s:Err('no clipboard to copy the ' . a:what . ' to')
  endif
  echo 'worknotes: ' . a:it.name . (a:field ==# 'user' ? ' username copied' : ' ' . a:what . ' copied (cleared in 30 s)')
endfunction

" A password to the clipboard, cleared again in 30 seconds. 1 if it got there.
function! s:PassClipSecret(v) abort
  if !s:Clip([a:v], 1)
    return 0
  endif
  if exists('s:pass_clip_timer')
    call timer_stop(s:pass_clip_timer)
  endif
  let s:pass_clip_timer = timer_start(30000, {-> s:PassClipClear(a:v)})
  return 1
endfunction

" --- The login form (n / e in the list) ---

let s:pass_fields = ['Name', 'URL', 'Username', 'Password']

" Open the form over the list: a:it = the login to edit, {} for a new one.
" With a:1 (c in the list): change its password - only the new one is
" typed, the old one is shown (Ctrl-O copies it) and kept until confirmed.
function! s:PassForm(it, ...) abort
  let l:change = get(a:000, 0, 0)
  let l:f = empty(a:it) ? ['', '', '', ''] : [a:it.name, a:it.url, a:it.user, l:change ? '' : a:it.pass]
  let s:pf = {'orig': empty(a:it) ? {} : {'name': a:it.name, 'lnum': a:it.lnum, 'old': l:change ? a:it.pass : a:it.old},
        \ 'f': l:f, 'start': copy(l:f), 'cur': l:change ? 3 : 0, 'show': 0, 'ask': '', 'msg': '', 'change': l:change}
  let s:pf.id = popup_create([''], {'border': [], 'padding': [0, 1, 0, 1], 'pos': 'center', 'mapping': 0,
        \ 'zindex': 60, 'cursorline': 1, 'highlight': 'Normal', 'borderhighlight': ['Normal'], 'minwidth': 64,
        \ 'filter': function('s:PassFormFilter'),
        \ 'title': empty(a:it) ? ' New Login ' : (l:change ? ' Change Password: ' : ' Edit: ') . a:it.name . ' '})
  call s:PassFormDraw()
endfunction

function! s:PassFormDraw() abort
  let l:lines = []
  if s:pf.change
    let l:old = s:pf.orig.old
    let l:new = s:pf.f[3]
    call extend(l:lines, ['  Name      ' . s:pf.f[0],
          \ '  Old       ' . (s:pf.show ? l:old : repeat('*', strchars(l:old))),
          \ '> New       ' . (s:pf.show ? l:new : repeat('*', strchars(l:new))) . '_',
          \ '', '  Ctrl-O copies the old password   Ctrl-G generates a new one   Ctrl-R ' . (s:pf.show ? 'hides' : 'shows'),
          \ '  Enter saves (the old one is kept until you confirm with c)   Esc cancels'])
  else
    for l:i in range(4)
      let l:v = s:pf.f[l:i]
      if l:i == 3 && !s:pf.show
        let l:v = repeat('*', strchars(l:v))
      endif
      call add(l:lines, (l:i == s:pf.cur ? '> ' : '  ') . printf('%-9s ', s:pass_fields[l:i]) . l:v . (l:i == s:pf.cur ? '_' : ''))
    endfor
    call extend(l:lines, ['', '  Ctrl-G generates a password   Ctrl-R ' . (s:pf.show ? 'hides' : 'shows') . ' it',
          \ '  Enter saves   Esc cancels   Tab next field'])
  endif
  if s:pf.msg !=# ''
    call extend(l:lines, ['', '  ' . s:pf.msg])
  endif
  call popup_settext(s:pf.id, l:lines)
  call win_execute(s:pf.id, 'call cursor(' . (s:pf.cur + 1) . ', 1)')
endfunction

function! s:PassFormFilter(id, key) abort
  let l:k = a:key
  let l:special = l:k[0] ==# "\x80"
  if l:special && index(["\<BS>", "\<Up>", "\<Down>", "\<S-Tab>"], l:k) < 0
    return 1   " mouse, focus, paste start/end: swallowed (a pasted text's keys still come)
  endif
  call s:PassTouch()
  let s:pf.msg = ''
  if s:pf.ask !=# ''
    let l:ask = s:pf.ask
    let s:pf.ask = ''
    if l:k ==? 'y'
      if l:ask ==# 'discard'
        call popup_close(a:id)
        return 1
      endif
      return s:PassSave(1)
    endif
    call s:PassFormDraw()
    return 1
  endif
  let l:v = s:pf.f[s:pf.cur]
  if s:pf.change && index(["\<Tab>", "\<Down>", "\<C-n>", "\<S-Tab>", "\<Up>", "\<C-p>"], l:k) >= 0
    " (one field: the new password)
  elseif l:k ==# "\<C-o>" && s:pf.change
    let s:pf.msg = s:PassClipSecret(s:pf.orig.old) ? 'Old password copied (cleared from the clipboard in 30 s)' : 'No clipboard to copy it to'
  elseif l:k ==# "\<Tab>" || l:k ==# "\<Down>" || l:k ==# "\<C-n>"
    let s:pf.cur = (s:pf.cur + 1) % 4
  elseif l:k ==# "\<S-Tab>" || l:k ==# "\<Up>" || l:k ==# "\<C-p>"
    let s:pf.cur = (s:pf.cur + 3) % 4
  elseif l:k ==# "\<BS>" || l:k ==# "\<C-h>"
    let s:pf.f[s:pf.cur] = strcharpart(l:v, 0, strchars(l:v) - 1)
  elseif l:k ==# "\<C-u>"
    let s:pf.f[s:pf.cur] = ''
  elseif l:k ==# "\<C-w>"
    let s:pf.f[s:pf.cur] = substitute(l:v, '\C\S*\s*$', '', '')
  elseif l:k ==# "\<C-r>"
    let s:pf.show = !s:pf.show
  elseif l:k ==# "\<C-g>"
    let s:pf.f[3] = s:PassGenerate()
    let [s:pf.cur, s:pf.show] = [3, 1]
    let s:pf.msg = s:PassClipSecret(s:pf.f[3]) ? 'Generated and copied (cleared from the clipboard in 30 s)' : 'Generated (no clipboard to copy it to)'
  elseif l:k ==# "\<CR>"
    return s:PassSave(0)
  elseif l:k ==# "\<Esc>" || l:k ==# "\<C-c>"
    if s:pf.f == s:pf.start
      call popup_close(a:id)
      return 1
    endif
    let [s:pf.ask, s:pf.msg] = ['discard', 'Discard the changes? (y/n)']
  elseif !l:special && strchars(l:k) == 1 && l:k !~# '\C[\x00-\x1f\x7f]'
    let s:pf.f[s:pf.cur] .= l:k
  endif
  call s:PassFormDraw()
  return 1
endfunction

" a:lines with the login a:fields ([name, url, user, pass]) saved: in place
" of a:orig ({name, lnum} of the login edited; {} = new), else at the end.
" Returns [lines, ''] or [[], why]: 'dup' (a new login's name is taken; with
" a:replace it replaces that one), 'taken' (an edit renamed onto another
" login), 'bad' (the lines don't read as logins).
function! s:PassPut(lines, orig, fields, replace) abort
  let l:items = s:PassParse(a:lines)
  if type(l:items) != type([])
    return [[], 'bad']
  endif
  let l:own = 0
  if !empty(a:orig)
    let l:same = filter(copy(l:items), 'v:val.name ==# a:orig.name')
    let l:at = filter(copy(l:same), 'v:val.lnum == a:orig.lnum')
    let l:own = !empty(l:at) ? l:at[0].lnum : !empty(l:same) ? l:same[0].lnum : 0
  endif
  let l:dup = filter(copy(l:items), 'tolower(v:val.name) ==# tolower(a:fields[0]) && v:val.lnum != l:own')
  if !empty(l:dup)
    if !empty(a:orig)
      return [[], 'taken']
    elseif !a:replace
      return [[], 'dup']
    endif
    let l:own = l:dup[0].lnum
  endif
  let l:lines = copy(a:lines)
  let l:line = join(a:fields, "\t")
  if l:own > 0
    let l:lines[l:own - 1] = l:line
  else
    call add(l:lines, l:line)
  endif
  return [l:lines, '']
endfunction

" Enter in the form: write the login to the file (a:replace: the y to
" "Replace it?"), then back to the list with it selected.
function! s:PassSave(replace) abort
  let l:f = map(copy(s:pf.f), 'substitute(v:val, "\\C\\t", " ", "g")')
  let l:f = [trim(l:f[0]), trim(l:f[1]), trim(l:f[2]), l:f[3]]
  " A change waiting to be confirmed keeps its old password (field 5).
  let l:old = substitute(get(s:pf.orig, 'old', ''), '\C\t', ' ', 'g')
  if l:old !=# ''
    call add(l:f, l:old)
  endif
  if l:f[0] ==# ''
    let s:pf.msg = 'A login needs a name'
  elseif s:pf.change && l:f[3] ==# ''
    let s:pf.msg = 'Type the new password, or Ctrl-G to generate one'
  elseif s:pf.change && l:f[3] ==# l:old
    let s:pf.msg = 'That is the old password'
  else
    let l:why = s:PassStore(s:pf.orig, l:f, a:replace)
    let l:short = fnamemodify(s:pass.file, ':~')
    if l:why ==# 'modified'
      let s:pf.msg = 'Save or undo your edits in ' . l:short . ' first'
    elseif l:why ==# 'dup'
      let [s:pf.ask, s:pf.msg] = ['replace', 'There is a login named ' . l:f[0] . ' already. Replace it? (y/n)']
    elseif l:why ==# 'taken'
      let s:pf.msg = 'Another login is named ' . l:f[0]
    elseif l:why ==# 'bad'
      let s:pf.msg = l:short . ' no longer opens with the key given (changed with :X?): Esc, then gP again'
    else
      call popup_close(s:pf.id)
      let [s:pp.filter, s:pp.filtering] = ['', 0]
      let l:i = index(map(copy(s:pass.items), 'v:val.name'), l:f[0])
      let s:pp.sel = max([0, l:i])
      call s:PassDraw()
      echo 'worknotes: saved ' . l:f[0] . (s:pf.change ? ' - change it on the site (O copies the old password), then c to confirm' : '')
      return 1
    endif
  endif
  call s:PassFormDraw()
  return 1
endfunction

" Save login a:fields in place of a:orig (see s:PassPut) and refresh the
" list's logins. Returns '' when written, else why not: 'modified' (the file
" is open with unsaved edits), or s:PassPut's 'dup' / 'taken' / 'bad'.
function! s:PassStore(orig, fields, replace) abort
  let l:file = s:pass.file
  let l:b = bufnr(l:file)
  if l:b > 0 && bufloaded(l:b) && getbufvar(l:b, '&modified')
    return 'modified'
  endif
  let [l:lines, l:why] = s:PassPut(s:PassRead(l:file, s:pass.key), a:orig, a:fields, a:replace)
  if l:why ==# ''
    call s:PassWrite(l:file, s:pass.key, l:lines)
    let s:pass.items = s:PassParse(l:lines)
    let s:pass.ftime = getftime(l:file)
  endif
  return l:why
endfunction

" c on a login with a change pending: a:worked 1 forgets the old password,
" 0 puts it back (the site kept the old one).
function! s:PassFinish(it, worked) abort
  let l:f = [a:it.name, a:it.url, a:it.user, a:worked ? a:it.pass : a:it.old]
  let l:why = s:PassStore({'name': a:it.name, 'lnum': a:it.lnum}, l:f, 0)
  if l:why ==# 'modified'
    return s:Err('save or undo your edits in ' . fnamemodify(s:pass.file, ':~') . ' first')
  elseif l:why !=# ''
    return s:Err('could not save ' . a:it.name . ' (' . l:why . ')')
  endif
  let l:i = index(map(copy(s:pass.items), 'v:val.name'), a:it.name)
  let s:pp.sel = max([0, index(map(copy(s:pp.vis), 'v:val[0]'), l:i)])
  echo 'worknotes: ' . a:it.name . (a:worked ? ': new password kept, old one forgotten' : ': old password put back')
endfunction

" 12 characters: 11 letters and digits (at least one upper case, one lower
" case and one digit) and one symbol at a random place.
function! s:PassGenerate() abort
  let l:up = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
  let l:low = 'abcdefghijklmnopqrstuvwxyz'
  let l:dig = '0123456789'
  let l:sym = '!@#$%&*?-_+='
  let l:all = l:up . l:low . l:dig
  while 1
    let l:pw = join(map(range(11), 'l:all[s:PassBelow(len(l:all))]'), '')
    if l:pw =~# '\C[A-Z]' && l:pw =~# '\C[a-z]' && l:pw =~# '\C[0-9]'
      break
    endif
  endwhile
  let l:at = s:PassBelow(12)
  return strpart(l:pw, 0, l:at) . l:sym[s:PassBelow(len(l:sym))] . strpart(l:pw, l:at)
endfunction

" A random number from 0 to a:m - 1 (a:m <= 256), without bias: bytes from
" /dev/urandom (Linux, Git Bash), else Vim's rand().
function! s:PassBelow(m) abort
  let l:lim = 256 - 256 % a:m
  while 1
    if empty(get(s:, 'pass_bytes', []))
      let s:pass_bytes = []
      try
        let l:blob = readblob('/dev/urandom', 0, 64)
        let s:pass_bytes = map(range(len(l:blob)), 'l:blob[v:val]')
      catch
      endtry
      if empty(s:pass_bytes)
        if !exists('s:pass_seed')
          let s:pass_seed = srand()
        endif
        let s:pass_bytes = map(range(64), 'rand(s:pass_seed) % 256')
      endif
    endif
    let l:b = remove(s:pass_bytes, 0)
    if l:b < l:lim
      return l:b % a:m
    endif
  endwhile
endfunction

" Empty the clipboard if it still holds the password (or can't be read).
function! s:PassClipClear(v) abort
  unlet! s:pass_clip_timer
  let l:cur = s:ClipRead()
  if l:cur is v:null || l:cur ==# a:v
    call s:Clip([''], 1)
  endif
endfunction

" What the clipboard holds, or v:null when it can't be read.
function! s:ClipRead() abort
  if exists('g:worknotes_copy_cmd')
    return v:null
  elseif has('win32unix')
    try
      return substitute(join(readfile('/dev/clipboard', 'b'), "\n"), '\C\r', '', 'g')
    catch
      return v:null
    endtry
  elseif $WAYLAND_DISPLAY !=# '' && executable('wl-paste')
    return system('wl-paste -n')
  elseif has('clipboard')
    return getreg('+')
  elseif executable('xclip')
    return system('xclip -o -selection clipboard')
  endif
  return v:null
endfunction

" Open the password file, decrypted with the key already given (else Vim asks).
function! s:PassEdit() abort
  let l:file = s:PassFile()
  if !bufloaded(l:file)
    execute 'badd ' . fnameescape(l:file)
    if !empty(s:pass) && s:pass.file ==# l:file
      call setbufvar(bufnr(l:file), '&key', s:pass.key)
    endif
  endif
  call s:OpenPage(l:file)
endfunction

" The password file's buffer: no swap or undo file (before it is read), real
" Tabs in wide columns, and o on the # line doesn't make a comment.
function! s:PassBufSetup() abort
  setlocal noswapfile noundofile noexpandtab tabstop=24 softtabstop=0 comments= formatoptions-=o formatoptions-=r
endfunction

function! s:PassBeforeWrite() abort
  if &l:key ==# '' && !empty(s:pass) && s:pass.file ==# s:PassFile()
    let &l:key = s:pass.key
  endif
  if &l:key ==# ''
    let &l:key = inputsecret('Key to encrypt ' . fnamemodify(s:PassFile(), ':~') . ' with: ')
  endif
  if &l:key ==# ''
    call s:Err('no key: written NOT encrypted')
  endif
  let &l:cryptmethod = 'blowfish2'
endfunction

" After a save: the list shows what was written. Vim never hands out 'key'
" (it reads as *****), so the key known from gP is kept if it still opens
" the file (not after a :X to a new key); else the next gP asks again.
function! s:PassAfterWrite() abort
  let l:file = s:PassFile()
  if &l:key ==# '' || empty(s:pass) || s:pass.file !=# l:file
    let s:pass = {}
    return
  endif
  let l:items = s:PassParse(s:PassRead(l:file, s:pass.key))
  if type(l:items) != type([])
    let s:pass = {}
    return
  endif
  let [s:pass.items, s:pass.ftime] = [l:items, getftime(l:file)]
  call s:PassTouch()
endfunction

" ============================================================================
" === Step 34: key toolbar (the status line of wiki pages) ===
" ============================================================================

" g:worknotes_toolbar (default 1): the status line of a wiki page shows the
" keys to learn, the letter to type underlined. The dashboard: the pages to
" go to (Space g + the letter; after Shift: Shift + the letter), then the
" dashboard's own keys. Other pages: their own keys (<Leader>?'s On This
" Page) and Home. :WorknotesToolbar turns it off / on. While it is on the
" dashboard has no footer line of links.
function! s:BarOn() abort
  return get(g:, 'worknotes_toolbar', 1)
endfunction

" The bar's word for a key, when not its s:KeyList title ('page.md key'
" for one page only). Its letter is underlined; a key whose letter is not in
" the word is shown in front of it (dd Delete).
let s:bar_label = {'<Leader>gt': 'Todos', '<Leader>gA': 'Archive', '<Leader>gr': 'Report', '<Leader>gs': 'Summary',
      \ '<Leader>gq': 'Questions', '<Leader>gc': 'Capture', '<Leader>gf': 'Files',
      \ '<Leader>nd': 'Due', '<Leader>nt': 'Time', '<Leader>nf': 'Fence', '<Leader>i': 'Insert',
      \ '<Leader>yt': 'Table', '<Leader>pl': 'Link', '<Leader>pS': 'Shared', '<Leader>m': 'Move',
      \ '<Leader>cc': 'Rename', '<Leader>ct': 'Time', '<Leader>dd': 'Delete', ']m  [m': 'Meeting',
      \ 'index.md <Leader>a': 'Archive Item', 'archive.md <Leader>a': 'Restore', 'index.md <Leader>dd': 'Cancel'}
" The dashboard's pages, in this order (the last ones go first when the
" window is narrow).
let s:bar_go = ['h', 't', 'a', 'p', 'q', 'c', 'n', 'r', 's', 'A', 'S', 'O', 'T', 'P']

" The leader as the bar says it: Space, or the key itself.
function! s:BarLeader() abort
  let l:lead = get(g:, 'mapleader', '\')
  return l:lead ==# ' ' ? 'Space' : l:lead
endfunction

" The entries [group, shift, tokens] for page a:rel; a token is [highlight
" group, text].
function! s:BarEntries(rel) abort
  let l:list = s:KeyList()
  if a:rel ==# 'index.md'
    let l:go = {}
    for l:e in l:list
      if l:e[0] =~# '\C^<Leader>g\a$' && l:e[6] ==# 'g'
        let l:go[l:e[0][-1:]] = l:e
      endif
    endfor
    let l:keys = map(filter(copy(s:bar_go), 'has_key(l:go, v:val)'), 'l:go[v:val]')
          \ + filter(copy(l:list), 's:KeyApplies(v:val, a:rel) && v:val[4] !=# ["any"] && v:val[5] !=# ""')
  else
    let l:keys = filter(copy(l:list), '(s:KeyApplies(v:val, a:rel) && v:val[4] !=# ["any"] && v:val[5] !=# "")'
          \ . ' || v:val[0] ==# "<Leader>gh"')
  endif
  let l:out = []
  for l:e in l:keys
    let l:word = get(s:bar_label, a:rel . ' ' . l:e[0], get(s:bar_label, l:e[0], l:e[1]))
    let l:rest = matchstr(l:e[0], '\C^<Leader>\zs.*')
    if l:e[0] !~# '\C^<Leader>'
      let [l:group, l:letter] = ['', '']
    elseif strlen(l:rest) == 1 || l:rest =~# '\C^\(.\)\1$'
      let [l:group, l:letter] = [' ', strlen(l:rest) == 1 ? l:rest : '']
    else
      let [l:group, l:letter] = [l:rest[0], l:rest[1:]]
    endif
    let l:here = a:rel ==# 'index.md' && l:e[0] ==# '<Leader>gh'
    let [l:hl, l:key] = l:here ? ['WorknotesBarHere', 'WorknotesBarHereKey'] : ['WorknotesBar', 'WorknotesBarKey']
    let l:shift = l:letter =~# '\C^\u$'
    let l:at = l:letter ==# '' ? -1 : stridx(l:word, l:letter)
    if l:at < 0 && l:letter !=# ''
      let l:at = match(l:word, '\c' . escape(l:letter, '\.*$^~['))
    endif
    if l:at < 0
      let l:shown = l:e[0] =~# '\C^<Leader>' ? l:rest : substitute(l:e[0], '\s\+', ' ', 'g')
      let l:tok = [[l:key, l:shown], [l:hl, ' ' . l:word]]
    else
      let l:tok = [[l:hl, strpart(l:word, 0, l:at)], [l:key, l:word[l:at]], [l:hl, strpart(l:word, l:at + 1)]]
    endif
    call add(l:out, [l:group, l:shift, l:tok])
  endfor
  " One group's keys together (first seen first), Shift ones last in it.
  let l:groups = []
  for l:x in l:out
    if index(l:groups, l:x[0]) < 0
      call add(l:groups, l:x[0])
    endif
  endfor
  let l:sorted = []
  for l:g in l:groups
    for l:s in [0, 1]
      call extend(l:sorted, filter(copy(l:out), 'v:val[0] ==# l:g && v:val[1] == l:s'))
    endfor
  endfor
  return l:sorted
endfunction

" The bar of the first a:n entries: [tokens, width].
function! s:BarRender(entries, n) abort
  let l:tok = [['WorknotesBar', ' ']]
  let [l:group, l:shift] = [-1, 0]
  for l:x in a:entries[: a:n - 1]
    if l:x[0] !=# l:group
      if type(l:group) == type('')
        call add(l:tok, ['WorknotesBarLead', '  |  '])
      endif
      if l:x[0] !=# ''
        call add(l:tok, ['WorknotesBarLead', s:BarLeader() . (l:x[0] ==# ' ' ? '' : ' ' . l:x[0])])
      endif
      let [l:group, l:shift] = [l:x[0], 0]
    endif
    if l:x[1] && !l:shift
      call extend(l:tok, [['WorknotesBar', '  '], ['WorknotesBarLead', 'Shift']])
      let l:shift = 1
    endif
    if len(l:tok) > 1 && l:tok[-1][1] !=# '  |  '
      call add(l:tok, ['WorknotesBar', '  '])
    endif
    call extend(l:tok, l:x[2])
  endfor
  return [l:tok, eval(join(map(copy(l:tok), 'strdisplaywidth(v:val[1])'), '+'))]
endfunction

" The bar for page a:rel in a window a:width wide, as a status line: keys
" drop off from the end until it fits. Cached.
let s:bar_cache = {}
function! s:BarLine(rel, width) abort
  let l:k = a:rel . "\t" . a:width . "\t" . s:BarLeader()
  if !has_key(s:bar_cache, l:k)
    if len(s:bar_cache) > 200
      let s:bar_cache = {}
    endif
    let l:entries = s:BarEntries(a:rel)
    let l:n = len(l:entries)
    let [l:tok, l:w] = s:BarRender(l:entries, l:n)
    while l:n > 0 && l:w > a:width - 5
      let l:n -= 1
      let [l:tok, l:w] = s:BarRender(l:entries, l:n)
    endwhile
    let s:bar_cache[l:k] = join(map(l:tok, '"%#" . v:val[0] . "#" . escape(v:val[1], "%")'), '')
          \ . '%#WorknotesBar#%=%m '
  endif
  return s:bar_cache[l:k]
endfunction

" The status line ('%!' of wiki windows): the bar in the current window, the
" page's title in the others; your own status line for other buffers.
function! s:Bar() abort
  let l:win = get(g:, 'statusline_winid', win_getid())
  let l:rel = getbufvar(winbufnr(l:win), 'worknotes_bar', '')
  if l:rel ==# '' || !s:BarOn()
    if &g:statusline =~# '^%!'
      return eval(&g:statusline[2:])
    endif
    return &g:statusline !=# '' ? &g:statusline : '%<%f %h%m%r%=%-14.(%l,%c%V%) %P'
  elseif l:win != win_getid()
    return ' %<' . escape(matchstr(get(getbufline(winbufnr(l:win), 1), 0, ''), '\C^#\s*\zs.*'), '%') . ' %m'
  endif
  return s:BarLine(l:rel, winwidth(l:win))
endfunction

" Every window of a wiki page gets the bar (from s:EnterSetup).
function! s:BarSetup(rel) abort
  let b:worknotes_bar = a:rel
  if s:BarOn()
    call s:BarColors()
    let &l:statusline = '%!' . s:sid . 'Bar()'
  endif
endfunction

" With your own colours: the bar in your status line's, keys underlined.
function! s:BarColors() abort
  highlight default link WorknotesBar StatusLine
  highlight default link WorknotesBarLead StatusLine
  highlight default WorknotesBarKey cterm=bold,underline gui=bold,underline
  highlight default link WorknotesBarHere StatusLineNC
  highlight default WorknotesBarHereKey cterm=bold,underline,reverse gui=bold,underline,reverse
endfunction

" :WorknotesToolbar: off / on for this session (the dashboard's footer
" links come back / go the next time it opens).
function! s:ToggleBar() abort
  let g:worknotes_toolbar = !s:BarOn()
  if g:worknotes_toolbar
    for l:w in getwininfo()
      let l:rel = getbufvar(l:w.bufnr, 'worknotes_bar', '')
      if l:rel !=# ''
        call s:BarColors()
        call setwinvar(l:w.winid, '&statusline', '%!' . s:sid . 'Bar()')
      endif
    endfor
  endif
  redrawstatus!
  echom 'worknotes: key toolbar ' . (g:worknotes_toolbar ? 'on' : 'off')
endfunction

" <Leader>gA / gS: archive.md / schedule.md (made when missing).
function! s:GoFixed(rel, title) abort
  if !filereadable(s:Path(a:rel))
    call s:WriteFile(['# ' . a:title, ''], s:Path(a:rel))
  endif
  call s:OpenPage(s:Path(a:rel))
endfunction

" ============================================================================
" === Colours: Nord, built in (g:worknotes_colors = '' keeps your own) ===
" ============================================================================

" The 16 Nord colours (nord0..nord15) and a grey for dim text (16):
" [true colour, nearest of the 256 terminal colours].
let s:nord = [['#2E3440', 236], ['#3B4252', 237], ['#434C5E', 238], ['#4C566A', 240],
      \ ['#D8DEE9', 253], ['#E5E9F0', 254], ['#ECEFF4', 255], ['#8FBCBB', 109],
      \ ['#88C0D0', 110], ['#81A1C1', 109], ['#5E81AC', 67], ['#BF616A', 131],
      \ ['#D08770', 173], ['#EBCB8B', 186], ['#A3BE8C', 144], ['#B48EAD', 139],
      \ ['#616E88', 60]]

" [group, foreground, background, attributes]: colours are nord numbers,
" -1 for none.
let s:nord_groups = [
      \ ['Normal', 4, 0, ''], ['NonText', 3, -1, ''], ['EndOfBuffer', 3, -1, ''],
      \ ['SpecialKey', 3, -1, ''], ['Whitespace', 3, -1, ''], ['Conceal', 4, -1, ''],
      \ ['LineNr', 3, -1, ''], ['CursorLineNr', 4, 1, ''], ['CursorLine', -1, 1, 'NONE'],
      \ ['CursorColumn', -1, 1, ''], ['ColorColumn', -1, 1, ''], ['SignColumn', 4, 0, ''],
      \ ['FoldColumn', 3, 0, ''], ['Folded', 3, 1, 'bold'], ['VertSplit', 2, 1, 'NONE'],
      \ ['StatusLine', 8, 3, 'NONE'], ['StatusLineNC', 4, 1, 'NONE'],
      \ ['StatusLineTerm', 8, 3, 'NONE'], ['StatusLineTermNC', 4, 1, 'NONE'],
      \ ['TabLine', 4, 1, 'NONE'], ['TabLineFill', 4, 1, 'NONE'], ['TabLineSel', 1, 8, 'NONE'],
      \ ['Visual', -1, 2, ''], ['VisualNOS', -1, 2, ''],
      \ ['Search', 1, 8, ''], ['IncSearch', 6, 10, 'underline'], ['CurSearch', 6, 10, 'underline'],
      \ ['MatchParen', 8, 3, ''], ['QuickFixLine', 8, 1, ''],
      \ ['Pmenu', 4, 2, 'NONE'], ['PmenuSel', 8, 3, 'NONE'], ['PmenuSbar', 4, 2, ''],
      \ ['PmenuThumb', 8, 3, ''], ['PmenuKind', 9, 2, ''], ['PmenuExtra', 4, 2, ''],
      \ ['WildMenu', 8, 1, ''], ['Directory', 8, -1, ''], ['Title', 6, -1, 'bold'],
      \ ['ErrorMsg', 0, 11, ''], ['WarningMsg', 0, 13, ''], ['MoreMsg', 8, -1, ''],
      \ ['Question', 4, -1, ''], ['ModeMsg', 4, -1, ''],
      \ ['Comment', 16, -1, ''], ['Constant', 4, -1, ''], ['String', 14, -1, ''],
      \ ['Character', 14, -1, ''], ['Number', 15, -1, ''], ['Boolean', 9, -1, ''],
      \ ['Float', 15, -1, ''], ['Identifier', 4, -1, 'NONE'], ['Function', 8, -1, ''],
      \ ['Statement', 9, -1, 'NONE'], ['PreProc', 9, -1, ''], ['Type', 9, -1, 'NONE'],
      \ ['Special', 4, -1, ''], ['SpecialChar', 13, -1, ''], ['Delimiter', 6, -1, ''],
      \ ['SpecialComment', 8, -1, ''], ['Underlined', 8, -1, 'underline'],
      \ ['Error', 4, 11, ''], ['Todo', 13, -1, ''], ['Ignore', 3, -1, ''],
      \ ['DiffAdd', 14, 1, 'NONE'], ['DiffChange', 13, 1, 'NONE'],
      \ ['DiffDelete', 11, 1, 'NONE'], ['DiffText', 9, 1, 'NONE'],
      \ ['SpellBad', 11, -1, 'underline'], ['SpellCap', 13, -1, 'underline'],
      \ ['SpellLocal', 5, -1, 'underline'], ['SpellRare', 6, -1, 'underline'],
      \ ['WorknotesNow', 12, -1, 'bold'], ['WorknotesPast', 3, -1, ''], ['WorknotesLunch', 13, -1, ''],
      \ ['markdownH1', 12, -1, 'bold'], ['markdownH2', 13, -1, 'bold'], ['markdownH3', 14, -1, 'bold'],
      \ ['markdownH4', 15, -1, 'bold'], ['markdownH5', 10, -1, 'bold'], ['markdownH6', 7, -1, 'bold'],
      \ ['markdownHeadingDelimiter', 16, -1, ''], ['markdownRule', 3, -1, ''],
      \ ['markdownBold', -1, -1, 'bold'], ['markdownItalic', -1, -1, 'italic'],
      \ ['markdownCode', 7, -1, ''], ['markdownCodeBlock', 7, -1, ''],
      \ ['markdownCodeDelimiter', 7, -1, ''], ['markdownListMarker', 9, -1, ''],
      \ ['markdownOrderedListMarker', 9, -1, ''], ['markdownBlockquote', 16, -1, ''],
      \ ['markdownLinkText', 8, -1, 'underline'], ['markdownUrl', 8, -1, 'underline'],
      \ ['WorknotesWikiLink', 8, -1, 'underline'], ['WorknotesMdLink', 8, -1, 'underline'],
      \ ['WorknotesDone', 16, -1, ''], ['WorknotesCheckbox', 9, -1, ''],
      \ ['WorknotesRule', 3, -1, ''], ['WorknotesHint', 0, 13, 'bold'],
      \ ['WorknotesKeyHead', 8, -1, 'bold'], ['WorknotesKeyLetter', -1, -1, 'bold,underline'],
      \ ['WorknotesAlias', 0, 13, ''], ['WorknotesMention', 15, -1, ''],
      \ ['WorknotesOldQuestion', 13, -1, ''],
      \ ['WorknotesBar', 4, 1, 'NONE'], ['WorknotesBarLead', 9, 1, 'NONE'],
      \ ['WorknotesBarKey', 13, 1, 'bold,underline'], ['WorknotesBarHere', 0, 8, 'NONE'],
      \ ['WorknotesBarHereKey', 0, 8, 'bold,underline']]

" Does the terminal show true colour? Git Bash (mintty, Windows Terminal)
" and terminals that say so in $COLORTERM.
function! s:TrueColor() abort
  if has('gui_running')
    return 1
  endif
  return has('termguicolors') && ($COLORTERM =~? 'truecolor\|24bit' || $TERM_PROGRAM ==? 'mintty'
        \ || $MSYSTEM !=# '' || $WT_SESSION !=# '' || $TERM =~# 'direct')
endfunction

function! s:Nord() abort
  if get(g:, 'worknotes_colors', 'nord') !=# 'nord'
    return
  endif
  if s:TrueColor() && !has('gui_running')
    if &t_8f ==# ''
      let &t_8f = "\<Esc>[38;2;%lu;%lu;%lum"
      let &t_8b = "\<Esc>[48;2;%lu;%lu;%lum"
    endif
    set termguicolors
  endif
  let s:nord_busy = 1
  try
    if &background !=# 'dark'
      set background=dark
    endif
    highlight clear
    if exists('g:syntax_on')
      syntax reset
    endif
    for [l:g, l:fg, l:bg, l:attr] in s:nord_groups
      let l:cmd = 'highlight ' . l:g
      let l:cmd .= ' guifg=' . (l:fg < 0 ? 'NONE' : s:nord[l:fg][0]) . ' ctermfg=' . (l:fg < 0 ? 'NONE' : s:nord[l:fg][1])
      let l:cmd .= ' guibg=' . (l:bg < 0 ? 'NONE' : s:nord[l:bg][0]) . ' ctermbg=' . (l:bg < 0 ? 'NONE' : s:nord[l:bg][1])
      if l:attr !=# ''
        let l:cmd .= ' gui=' . l:attr . ' cterm=' . l:attr
      endif
      silent! execute l:cmd
    endfor
    let g:colors_name = 'worknotes-nord'
  finally
    let s:nord_busy = 0
  endtry
endfunction

" Keys (s:KeyList): the global ones now, the wiki-page ones by s:LocalKeys
" when a page is entered. A key is left alone if you mapped its <Plug> or
" already use the key.
function! s:MapKeys(scope, buf) abort
  let l:b = a:buf ? ' <buffer> ' : ' '
  for l:e in filter(s:KeyList(), 'v:val[6] ==# a:scope')
    let l:plug = '<Plug>(Worknotes' . l:e[5] . ')'
    if !hasmapto(l:plug, 'n') && maparg(l:e[0], 'n') ==# ''
      execute 'nmap' . l:b . l:e[0] . ' ' . l:plug
    endif
    if index(s:visual_keys, l:e[0]) >= 0 && !hasmapto(l:plug, 'x') && maparg(l:e[0], 'x') ==# ''
      execute 'xmap' . l:b . l:e[0] . ' ' . l:plug
    endif
  endfor
endfunction

function! s:LocalKeys() abort
  if !get(b:, 'worknotes_keys', 0)
    let b:worknotes_keys = 1
    call s:MapKeys('l', 1)
  endif
endfunction

call s:MapKeys('g', 0)

augroup worknotes
  autocmd!
  autocmd BufEnter    *.md call s:OnEnter(expand('<afile>:p'))
  " The schedule's highlights belong to the window: clear them when it shows another page.
  autocmd BufEnter    * if has_key(s:todaym, win_getid()) && !get(b:, 'worknotes_dash', 0) | call s:UnpaintToday(win_getid()) | endif
  autocmd BufWritePre *.md call s:OnWrite(expand('<afile>:p'))
  autocmd BufLeave,WinLeave *.md call s:AutoSave(1)
  autocmd FocusLost * call s:AutoSave(0)
  execute 'autocmd BufReadPre,BufReadPost,BufNewFile ' . fnameescape(s:PassFile()) . ' call s:PassBufSetup()'
  execute 'autocmd BufWritePre ' . fnameescape(s:PassFile()) . ' call s:PassBeforeWrite()'
  execute 'autocmd BufWritePost ' . fnameescape(s:PassFile()) . ' call s:PassAfterWrite()'
  autocmd BufWritePost,FileChangedShellPost *.md call s:Dirty()
  autocmd BufWritePost *.md call s:BundleTick(expand('<afile>:p'))
  autocmd BufWritePost *.md call s:AfterSave()
  autocmd BufWritePost *.md call s:AfterMeetingSave(expand('<afile>:p'))
  if exists('##CmdlineLeave')
    autocmd CmdlineLeave : call s:CmdWrite()
  endif
  autocmd VimLeavePre * call s:CacheSave(1)
  autocmd Syntax markdown,vimwiki if s:PageKind(s:RelOf(expand('<afile>:p'))) ==# 'meeting' | call s:MeetingSyntax() | endif
  autocmd Syntax markdown,vimwiki if s:IsProjectPage(expand('<afile>:p'))
        \ || s:PageKind(s:RelOf(expand('<afile>:p'))) =~# '\C^\%(links\|allitems\|person\|series\)$'
        \ || s:RelOf(expand('<afile>:p')) ==# 'todos.md' | call s:ProjectSyntax() | endif
  autocmd TextChangedI *.md call s:MentionComplete()
  autocmd Syntax markdown,vimwiki if s:InWiki(expand('<afile>:p')) | call s:WikiSyntax() | call s:TaskLinkSyntax() | endif
  " <Leader>ww opens the dashboard, as with vimwiki (unless something else has it).
  autocmd VimEnter * if maparg('<Leader>ww', 'n') ==# '' | execute 'nnoremap <silent> <Leader>ww :<C-u>call <SID>GoPage("index.md")<CR>' | endif
  " Nord colours everywhere, whatever the vimrc set (g:worknotes_colors = ''
  " keeps your own); again if 'background' changes while Nord is on.
  autocmd VimEnter * call s:Nord()
  autocmd OptionSet background if get(g:, 'colors_name', '') ==# 'worknotes-nord' && !get(s:, 'nord_busy', 0) | call s:Nord() | endif
augroup END

function! s:OnEnter(file) abort
  if !s:InWiki(a:file)
    return
  endif
  let l:rel = s:RelOf(a:file)
  let l:kind = s:PageKind(l:rel)
  if l:rel ==# 'index.md'
    call s:RefreshIndex(1)
    call s:RefreshTodos(0)
    call s:DashSetup()
  elseif l:rel ==# 'todos.md'
    if &modified
      call s:SyncTodos()
    endif
    call s:RefreshTodos(1)
    setlocal nowrap
    call s:ProjectSyntax()
  elseif l:rel ==# 'people.md'
    call s:FillPeoplePage(1)
  elseif l:rel ==# s:pto_rel
    call s:FillHolidaysPage(1)
  elseif l:rel ==# 'questions.md'
    call s:FillQuestionsPage(1)
    call s:ProjectBufSetup()
  elseif l:rel ==# 'agenda.md'
    call s:FillAgendaPage(1)
  elseif l:rel ==# 'oncall.md'
    call s:OnCallHelpBuffer()
  elseif l:rel =~# '\C^reports/time-\d\{4}-\d\d-\d\d\.md$'
    call s:FillReportPage(1)
    setlocal nowrap
  elseif l:rel =~# '\C^reports/summary-'
    call s:FillSummaryPage(1)
  elseif l:kind ==# 'person'
    if &modified
      call s:SyncPerson()
    endif
    call s:FillPersonPage(1)
    call s:ProjectBufSetup()
    augroup worknotes_email
      autocmd! * <buffer>
      autocmd InsertLeave <buffer> call s:EmailLeave()
    augroup END
  elseif l:kind =~# '\C^\%(project\|area\|resource\)$'
    if &modified
      call s:SyncProject()
    endif
    call s:FillProjectPage(1)
    call s:ProjectBufSetup()
  elseif l:kind ==# 'meeting' || l:kind ==# 'note'
    if &modified && l:kind ==# 'meeting'
      call s:SyncSections('\C^## Carried Over\s*$')
    endif
    call s:FillSubPage(1)
    if l:kind ==# 'meeting'
      call s:MeetingSyntax()
    endif
  elseif l:kind ==# 'series'
    if &modified
      call s:SyncSections('\C^## \%(Open Actions\|Open Items\)\s*$')
    endif
    call s:FillSeriesPage(1)
    call s:ProjectBufSetup()
  elseif l:kind ==# 'links'
    call s:ProjectBufSetup()   " (gone since 0.67.0: its hub deletes it)
  elseif l:kind ==# 'allitems'
    call s:FillAllItemsPage(1)
    call s:ProjectBufSetup()
  endif
  call s:EnterSetup(l:rel)
endfunction

" Open tasks typed on a project, area or resource page itself: nothing
" counts them (a hub lists the tasks of its meetings and notes). Said after
" the save, once per number of them.
let s:after_save = ''
function! s:HubTaskWarn() abort
  let l:lines = getline(1, '$')
  let l:pat = '\C^#\{1,2}\s\|\[[ .oO]\]'
  let [l:n, l:typed] = [0, 0]
  let l:i = match(l:lines, l:pat)
  while l:i >= 0
    if l:lines[l:i] =~# '\C^#\{1,2}\s'
      let l:typed = l:lines[l:i] =~# s:typed_sections
    elseif l:typed && l:lines[l:i] =~# s:todo_pat && l:lines[l:i] !~# s:milestone_pat
      let l:n += 1
    endif
    let l:i = match(l:lines, l:pat, l:i + 1)
  endwhile
  if l:n != get(b:, 'worknotes_hubtasks', 0)
    let b:worknotes_hubtasks = l:n
    if l:n > 0
      let s:after_save = l:n . (l:n == 1 ? ' task on this page is' : ' tasks on this page are')
            \ . ' not counted - ' . s:KeyText('<Leader>na') . ' adds one that is'
    endif
  endif
endfunction

function! s:AfterSave() abort
  if s:after_save !=# ''
    let l:msg = s:after_save
    let s:after_save = ''
    redraw
    echohl WarningMsg | echom 'worknotes: ' . l:msg | echohl None
  endif
endfunction

function! s:OnWrite(file) abort
  if !s:InWiki(a:file)
    return
  endif
  let l:rel = s:RelOf(a:file)
  call s:DoneStamp(l:rel, filereadable(a:file) ? readfile(a:file) : [], getline(1, '$'))
  let l:kind = s:PageKind(l:rel)
  if l:rel ==# 'index.md'
    call s:SyncToday()
    call s:SortBuffer()
    call s:RefreshIndex(0)
    call s:RefreshTodos(0)
  elseif l:rel ==# 'archive.md'
    call s:SortBuffer()
  elseif l:rel ==# 'todos.md'
    " Ticks go back to their pages; the page is rebuilt from the result.
    call s:SyncTodos()
    call s:CountTodos()
    call s:SetBuffer(getline(1, '$'), s:TodosPage(s:DashboardTitles()))
    let s:todos_sig = ['', []]
  elseif l:kind =~# '\C^\%(project\|area\|resource\)$'
    call s:SyncProject()
    call s:FillProjectPage(0)
    call s:HubTaskWarn()
  elseif l:kind ==# 'meeting' || l:kind ==# 'note'
    if l:kind ==# 'meeting'
      call s:SyncSections('\C^## Carried Over\s*$')
    endif
    call s:FillSubPage(0)
  elseif l:kind ==# 'series'
    call s:SyncSections('\C^## \%(Open Actions\|Open Items\)\s*$')
    call s:FillSeriesPage(0)
  elseif l:kind ==# 'allitems'
    call s:FillAllItemsPage(0)
  elseif l:rel ==# 'people.md'
    call s:FillPeoplePage(0)
  elseif l:rel ==# s:pto_rel
    call s:FillHolidaysPage(0)
  elseif l:rel ==# 'oncall.md'
    call s:OnCallBuffer()
  elseif l:kind ==# 'person'
    call s:SyncPerson()
    call s:FillPersonPage(0)
  endif
  " Every page: its dividers, up to date.
  let l:old = getline(1, '$')
  let l:new = s:SetRules(copy(l:old), l:rel)
  if l:new !=# l:old
    call s:SetBuffer(l:old, l:new)
  endif
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
