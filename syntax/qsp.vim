if exists('b:current_syntax')
  finish
endif

syntax case ignore

syntax match qspLocation /^#\s*.*$/
syntax match qspLocationEnd /^---.*$/
syntax match qspLabel /^\s*:\h\w*/
syntax match qspNumber /\<\d\+\>/
syntax match qspVariable /[$%]\h[[:alnum:]_.]*/

syntax keyword qspControl if elseif else end act exit jump goto gt xgt gosub gs dynamic dyneval let set local
syntax keyword qspCommand addobj delobj killobj modobj addqst openqst opengame savegame killqst msg menu input wait play close view showacts showobjs showstat showinput settimer refint killvar killall copyarr pl p nl clear clr cla cls cmdclear cmdclr
syntax keyword qspFunction func iif arrsize arrpos countobj getobj obj no len mid instr replace trim lcase ucase str val isnum isplay min max rand rgb curloc selobj selact maintxt stattxt qspver
syntax match qspCommand /\*\%(p\|pl\|nl\|clear\|clr\)\>/

syntax region qspSingleString start=+'+ skip=+''+ end=+'+ contains=qspInterpolation keepend
syntax region qspDoubleString start=+"+ skip=+""+ end=+"+ contains=qspInterpolation keepend
syntax region qspBraceString start=+{+ end=+}+ contains=qspInterpolation,qspBraceString keepend
syntax region qspInterpolation start=+<<+ end=+>>+ contained contains=qspVariable,qspNumber,qspFunction,qspCommand

" ! is an operator elsewhere, so only a line start or an ampersand starts a comment.
syntax match qspComment /^\s*!!\?.*$/
syntax match qspComment /&\s*\zs!!\?.*$/

highlight default link qspLocation Function
highlight default link qspLocationEnd Function
highlight default link qspLabel Label
highlight default link qspNumber Number
highlight default link qspVariable Identifier
highlight default link qspControl Conditional
highlight default link qspCommand Statement
highlight default link qspFunction Function
highlight default link qspSingleString String
highlight default link qspDoubleString String
highlight default link qspBraceString String
highlight default link qspInterpolation Special
highlight default link qspComment Comment

let b:current_syntax = 'qsp'
