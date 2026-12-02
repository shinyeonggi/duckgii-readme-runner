#!/usr/bin/env bash
# cpp 그룹 전용 도구
OUT="${GITHUB_WORKSPACE:-$PWD}/out/cpp"
HERE="${GITHUB_WORKSPACE:-$PWD}/scripts/cpp"
export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

_prompt() { local d="${1/#$HOME/~}"; printf '\033[1;34m%s\033[0m \033[1;32m$\033[0m %s\n' "$d" "$2"; }

# multi <out상대경로> <dir> <cmd1> [cmd2 ...]  명령마다 프롬프트를 찍고 결과를 이어 붙인다
multi() {
  local out="$OUT/$1" dir="$2"; shift 2
  mkdir -p "$(dirname "$out")"; : > "$out"
  for c in "$@"; do
    _prompt "$dir" "$c" >> "$out"
    ( cd "$dir" && perl -e 'alarm 60; exec @ARGV' bash -c "$c" ) >> "$out" 2>&1
  done
}

# ptyshot <out상대경로> <dir> <cmd> <입력파일>  대화형 실행. 입력한 글자도 터미널처럼 보인다
ptyshot() {
  local out="$OUT/$1"; mkdir -p "$(dirname "$out")"; : > "$out"
  python3 "$HERE/ptyrun.py" "$out" "$2" "$3" "$4"
}
