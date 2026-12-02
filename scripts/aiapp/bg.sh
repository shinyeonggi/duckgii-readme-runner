#!/usr/bin/env bash
# bg_shot <출력.txt> <표시할 명령> <로그파일>
# 백그라운드로 띄운 서버의 터미널 화면을 "$ 명령" + 로그 내용으로 남긴다.
bg_shot() {
  local out="$1" cmd="$2" log="$3"
  mkdir -p "$(dirname "$out")"
  { printf '\033[1;32m$\033[0m %s\n' "$cmd"; sed -e 's/\x1b\[[0-9;]*[A-HJKSTfhl]//g' "$log"; } > "$out"
}
