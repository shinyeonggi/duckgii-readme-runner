#!/usr/bin/env bash
# programming_ranguage: Lex/Yacc 분석기, Common Lisp, Prolog 실행 캡처
set -u
source "$GITHUB_WORKSPACE/scripts/common.sh"
O="$GITHUB_WORKSPACE/out/programming_ranguage"
mkdir -p "$O"
cd ~

shot "$O/00-tools.txt" ~ 'flex --version; bison --version | head -1; sbcl --version; swipl --version'
shot "$O/01-clone.txt" ~ git clone https://github.com/duckgii/programming_ranguage.git
shot "$O/02-ls.txt" ~/programming_ranguage 'ls sbj2 sbj3 hw6'

# sbj2: Lex/Yacc
shot "$O/03-make.txt" ~/programming_ranguage/sbj2 make
shot "$O/04-run-yacc.txt" ~/programming_ranguage/sbj2 './yacc < test.c'
shot "$O/05-testc-head.txt" ~/programming_ranguage/sbj2 'head -n 30 test.c'
shot "$O/06-fclean.txt" ~/programming_ranguage/sbj2 'make fclean'

# sbj3: Common Lisp
shot "$O/07-lisp-queen.txt" ~/programming_ranguage/sbj3 'sbcl --script hw4a.lisp'
shot "$O/08-lisp-sort.txt" ~/programming_ranguage/sbj3 'sbcl --script hw4b.lisp'

# hw6: Prolog (expect로 실제 대화형 입력)
cd ~/programming_ranguage/hw6
expect "$GITHUB_WORKSPACE/scripts/misc/sort.exp" > "$O/09-prolog-sort.txt" 2>&1 || true
expect "$GITHUB_WORKSPACE/scripts/misc/queen.exp" > "$O/10-prolog-queen.txt" 2>&1 || true
