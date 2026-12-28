" Run from the repository root: vim -Nu NONE -i NONE -n -es -S test/top-level-string.vim
set runtimepath^=.
let g:vim_json_syntax_conceal = 0

function! s:check(lines, lnum, column, expected) abort
  enew!
  call setline(1, a:lines)
  syntax clear
  unlet! b:current_syntax
  source syntax/json.vim
  call assert_equal(a:expected, synIDattr(synID(a:lnum, a:column, 1), 'name'), string(a:lines))
endfunction

call s:check(['"hello"'], 1, 2, 'jsonString')
call s:check(['', '  "hello"  ', ''], 2, 4, 'jsonString')
call s:check(['""'], 1, 1, 'jsonQuote')
call s:check(['"say \"hello\""'], 1, 6, 'jsonEscape')
call s:check(['{"name": "hello"}'], 1, 11, 'jsonString')
call s:check(['"hello"'], 1, 1, 'jsonQuote')
let g:vim_json_syntax_conceal = 1
call s:check(['"hello"'], 1, 2, 'jsonString')
if has('conceal')
  setlocal conceallevel=2
  call assert_true(synconcealed(1, 1)[0])
endif
let g:vim_json_syntax_conceal = 0
call s:check(['hello'], 1, 1, 'jsonNoQuotesError')
call s:check(['"unterminated'], 1, 2, 'jsonNoQuotesError')

if !empty(v:errors)
  for error in v:errors
    echomsg error
  endfor
  cquit
endif
qa!
