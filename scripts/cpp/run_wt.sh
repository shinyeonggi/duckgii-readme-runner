#!/usr/bin/env bash
set -u
source "$(dirname "$0")/lib.sh"
R=Word_test; B="$HOME/Word_test"
rm -rf "$B"
multi $R/00-clone.txt "$HOME" "git clone https://github.com/duckgii/Word_test.git" "cd Word_test && ls"
multi $R/01-make.txt "$B" 'make' 'head -5 words.txt'
# 메뉴 시연: 잘못된 날짜, 잘못된 메뉴, 2, 3, 4
printf '%s\n' 0 1 5 2 3 4 > /tmp/wt_menu.txt
ptyshot $R/02-menu.txt "$B" ./Tester /tmp/wt_menu.txt
# 1번 시험: 1일차 단어를 대부분 맞히고 3개는 틀리게 답한 뒤 틀린 것만 다시 시험
W="$B/words.txt"
{
  echo 1; echo 1
  awk -F: '$1==1 {n++; if (n==3||n==6||n==9) print "모름"; else print $3}' "$W" | tr -d '\r'
  echo 1
  awk -F: '$1==1 {n++; if (n==3) print $3; else if (n==6) print $3; else if (n==9) print "다시 모름"}' "$W" | tr -d '\r'
  echo 4
} > /tmp/wt_test.txt
wc -l /tmp/wt_test.txt
ptyshot $R/03-test.txt "$B" ./Tester /tmp/wt_test.txt
multi $R/04-clean.txt "$B" 'make fclean'
