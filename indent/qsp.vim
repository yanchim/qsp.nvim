if exists('b:did_indent')
  finish
endif
let b:did_indent = 1

setlocal indentexpr=GetQspIndent(v:lnum)
setlocal indentkeys=0=end,0=else,0=elseif,0=},0=:,o,O

function! GetQspIndent(lnum) abort
  if getline(a:lnum) =~# '^\s*\%(#\|---\)'
    return 0
  endif
  let l:previous = prevnonblank(a:lnum - 1)
  while l:previous > 0 && getline(l:previous) =~# '^\s*!'
    let l:previous = prevnonblank(l:previous - 1)
  endwhile
  if l:previous == 0
    return 0
  endif

  let l:indent = indent(l:previous)
  let l:before = getline(l:previous)
  let l:current = getline(a:lnum)
  if l:before =~? '^\s*\%(if\|elseif\|else\|act\)\>.*:\s*$' || l:before =~? '^\s*else\s*$'
    let l:indent += shiftwidth()
  endif
  if l:current =~? '^\s*\%(end\|else\|elseif\)\>' || l:current =~# '^\s*}'
    let l:indent -= shiftwidth()
  endif
  return max([0, l:indent])
endfunction

let b:undo_indent = 'setlocal indentexpr< indentkeys<'
