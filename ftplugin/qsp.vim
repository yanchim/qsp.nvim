if exists('b:did_ftplugin')
  finish
endif
let b:did_ftplugin = 1

setlocal comments=:!!,:!
setlocal commentstring=!!\ %s
setlocal suffixesadd+=.qsrc,.qsps
setlocal tagfunc=v:lua.require'qsp.definition'.tags

command! -buffer QspCopyCall lua require('qsp.navigation').copy_call()

let b:undo_ftplugin = 'setlocal comments< commentstring< suffixesadd< tagfunc< | delcommand -buffer QspCopyCall'
if empty(maparg('<LocalLeader>y', 'n'))
  nnoremap <buffer> <LocalLeader>y <Cmd>QspCopyCall<CR>
  let b:undo_ftplugin .= ' | silent! nunmap <buffer> <LocalLeader>y'
endif
