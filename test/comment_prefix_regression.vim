" Run with: vim -Nu NONE -n -es -S test/comment_prefix_regression.vim
set nocompatible
let s:root = fnamemodify(expand('<sfile>:p'), ':h:h')
execute 'set runtimepath^=' . fnameescape(s:root)
let s:generated = map(['rcsv_9_simple_23.vim', 'rcsv_2c_quoted_23.vim'],
            \ {_, name -> s:root . '/syntax/' . name})
let s:existing = filter(copy(s:generated), {_, path -> filereadable(path)})
let s:dir = tempname()
call mkdir(s:dir, 'p')
let g:rb_storage_dir = s:dir . '/storage'
let g:rainbow_table_index = s:dir . '/index'
let g:rainbow_comment_prefix = '#'
syntax on
filetype on
runtime plugin/rainbow_csv.vim
for [s:extension, s:delim, s:policy] in [['tsv', "\t", 'simple'], ['csv', ',', 'quoted']]
    let s:path = s:dir . '/test.' . s:extension
    call writefile(['# comment', 'a' . s:delim . 'b', 'x' . s:delim . 'y'], s:path)
    execute 'edit ' . fnameescape(s:path)
    call assert_equal([s:delim, s:policy, '#'], rainbow_csv#get_current_dialect())
    call assert_equal('Comment', synIDattr(synID(1, 1, 1), 'name'))
    NoRainbowComment
    call assert_equal([s:delim, s:policy, ''], rainbow_csv#get_current_dialect())
    bwipe!
    execute 'edit ' . fnameescape(s:path)
    call assert_equal([s:delim, s:policy, ''], rainbow_csv#get_current_dialect())
    bwipe!
endfor
" Disabling autodetection leaves unrecognized files alone. A recognized
" filetype can still use the configured prefix.
let g:disable_rainbow_csv_autodetect = 1
let s:path = s:dir . '/undetected.fixture'
call writefile(['a,b', 'x,y'], s:path)
execute 'edit ' . fnameescape(s:path)
call assert_equal('monocolumn', rainbow_csv#get_current_dialect()[1])
bwipe!
let s:path = s:dir . '/disabled.tsv'
call writefile(['# comment', "a\tb"], s:path)
execute 'edit ' . fnameescape(s:path)
call assert_equal(["\t", 'simple', '#'], rainbow_csv#get_current_dialect())
bwipe!
unlet g:disable_rainbow_csv_autodetect
" With no global prefix, use the built-in dialect.
unlet g:rainbow_comment_prefix
let s:path = s:dir . '/default.tsv'
call writefile(["a\tb"], s:path)
execute 'edit ' . fnameescape(s:path)
call assert_equal(["\t", 'simple', ''], rainbow_csv#get_current_dialect())
bwipe!
call delete(s:dir, 'rf')
for s:path in s:generated
    if index(s:existing, s:path) < 0 | call delete(s:path) | endif
endfor
if !empty(v:errors)
    call writefile(v:errors, s:root . '/test/comment-prefix-errors.log')
    cquit
endif
qa!
