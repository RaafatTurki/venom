" helpers/better_qflist.lua formats lines as:
" lnum:col fname type text

" hence the need for this higlighter crutch

syntax clear
syntax match qfLineNum /^\s*\d\+:\d\+/
hi def link qfLineNum ErrorMsg
