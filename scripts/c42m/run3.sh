#!/usr/bin/env bash
# c42 4차: macOS(Apple Silicon)에서 philosophers mk3 필수, 보너스 실행 화면을 txt로 남긴다 (Linux에서는 보너스가 출력 없이 끝났음)
set -u
W="$GITHUB_WORKSPACE"
T="$W/mac-txt/philosophers"
P=$'\033[1;32m$\033[0m'
mkdir -p "$T"
# 명령을 N초 뒤 끊는다 (macOS에는 timeout이 없어 perl alarm 사용)
mkdir -p "$HOME/bin"
printf '#!/bin/sh\ns=$1; shift; exec perl -e %s "$s" "$@"\n' "'alarm shift; exec @ARGV'" > "$HOME/bin/stopafter"
chmod +x "$HOME/bin/stopafter"
export PATH="$HOME/bin:$PATH"
cap() {
  local name="$1" title="$2" max="$3" dir="$4"; shift 4
  local cmd="$*"
  {
    echo "#title: $title"
    echo "#max: $max"
    printf '%s %s\n' "$P" "$cmd"
    ( cd "$dir" && perl -e 'alarm shift; exec @ARGV' 40 bash -c "$cmd" 2>&1 < /dev/null )
    [ $? -eq 142 ] && echo "[40초 안에 끝나지 않아 중단함]"
    pkill -f philo_bonus 2>/dev/null; pkill -x philo 2>/dev/null
  } | sed -e "s#$HOME#~#g" > "$T/$name.txt"
}
mkdir -p ~/demo && cd ~/demo
git clone -q https://github.com/duckgii/philosophers.git
M=~/demo/philosophers/mk3/mandatory
B=~/demo/philosophers/mk3/bonus
cap m00-env "Terminal: 도구 확인 (macOS)" 20 ~/demo "uname -sm; sysctl -n hw.ncpu; cc --version | head -1; make --version | head -1"
cap m03-make "Terminal: make (-Werror 빼고)" 20 $M "make CFLAGS='-Wall -Wextra' 2>&1 | tail -n 2; ls -l philo"
cap m05-no-death "Terminal: 아무도 죽지 않는 경우 (5초 뒤 중단)" 40 $M "stopafter 5 ./philo 5 800 200 200 > log.txt; echo \"5초 동안 \$(wc -l < log.txt | tr -d ' ')줄 출력, died: \$(grep -c died log.txt)\"; head -n 12 log.txt; echo ...; tail -n 3 log.txt"
cap m06-no-death-4 "Terminal: 4명, 410 200 200 (5초 뒤 중단)" 30 $M "stopafter 5 ./philo 4 410 200 200 > log.txt; echo \"5초 동안 \$(wc -l < log.txt | tr -d ' ')줄 출력, died: \$(grep -c died log.txt)\"; tail -n 3 log.txt"
cap m08-must-eat-count "Terminal: 식사 횟수 인자 (집계)" 30 $M "for i in 1 2 3; do ./philo 5 800 200 200 7 > eat.txt; echo \"#\$i 식사 횟수: \$(grep 'is eating' eat.txt | awk '{print \$2}' | sort | uniq -c | awk '{printf \"%s번 \", \$1}')/ died: \$(grep -c died eat.txt)\"; done"
cap m09-death-1 "Terminal: 철학자 1명 (사망)" 20 $M "./philo 1 800 200 200"
cap m10-death-4 "Terminal: 4명, 310 200 100 (사망)" 40 $M "./philo 4 310 200 100"
cap m11-bonus-default "Terminal: make (보너스, 기본 플래그)" 20 $B "make 2>&1 | tail -n 6"
cap m12-bonus-make "Terminal: make (보너스, -Werror 빼고)" 20 $B "make CFLAGS='-Wall -Wextra' 2>&1 | tail -n 2; ls -l philo_bonus"
cap m13-bonus-no-death "Terminal: 보너스 5명 (5초 뒤 중단)" 30 $B "stopafter 5 ./philo_bonus 5 800 200 200 > log.txt; echo \"5초 동안 \$(wc -l < log.txt | tr -d ' ')줄 출력, died: \$(grep -c died log.txt)\"; head -n 10 log.txt"
cap m14-bonus-must-eat "Terminal: 보너스 식사 횟수 인자" 30 $B "./philo_bonus 5 800 200 200 7 > eat.txt; echo \"종료 코드: \$?\"; grep 'is eating' eat.txt | awk '{print \"철학자 \" \$2}' | sort | uniq -c; echo \"died: \$(grep -c died eat.txt)\""
cap m15-bonus-death-4 "Terminal: 보너스 4명, 310 200 100 (사망)" 40 $B "./philo_bonus 4 310 200 100"
cap m16-bonus-death-1 "Terminal: 보너스 1명 (사망)" 20 $B "./philo_bonus 1 800 200 200"
ls "$T"
