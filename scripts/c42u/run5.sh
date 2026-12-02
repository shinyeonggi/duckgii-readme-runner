#!/usr/bin/env bash
# c42 5차(Ubuntu판): Ubuntu에서 philosophers를 가상 터미널(script)로 실행해 캡처한다.
# 파일로 리다이렉트하면 printf 버퍼가 비워지기 전에 프로세스가 끝나 출력이 사라지므로, 터미널에서 직접 실행한 것과 같은 화면을 얻으려고 pty를 쓴다.
set -u
W="$GITHUB_WORKSPACE"
T="$W/scripts/c42/txt/philosophers"
P=$'\033[1;32m$\033[0m'
mkdir -p "$T"
# capt <파일> <제목> <최대 줄> <디렉토리> <초> <화면에 보일 명령> : 명령을 pty 안에서 실행하고 <초> 뒤 끊는다
capt() {
  local name="$1" title="$2" max="$3" dir="$4" sec="$5"; shift 5
  local cmd="$*"
  {
    echo "#title: $title"
    echo "#max: $max"
    printf '%s %s\n' "$P" "$cmd"
    ( cd "$dir" && perl -e 'alarm shift; exec @ARGV' "$sec" script -qefc "$cmd" /dev/null < /dev/null 2>&1 | tr -d '\r' | grep -v '^\^D' )
    pkill -f philo_bonus 2>/dev/null; pkill -x philo 2>/dev/null; sleep 1
  } | sed -e "s#$HOME#~#g" > "$T/$name.txt"
}
mkdir -p ~/demo && cd ~/demo
git clone -q https://github.com/duckgii/philosophers.git
M=~/demo/philosophers/mk3/mandatory
B=~/demo/philosophers/mk3/bonus
make -C $M CFLAGS='-Wall -Wextra' > /dev/null 2>&1
make -C $B CFLAGS='-Wall -Wextra -pthread -include fcntl.h' > /dev/null 2>&1
capt u05-no-death "Terminal: ./philo 5 800 200 200 (Ctrl+C 전까지 계속)" 30 $M 3 "./philo 5 800 200 200"
capt u05b-no-death-count "Terminal: 5명 20번씩 먹고 종료" 20 $M 30 "./philo 5 800 200 200 20 > log.txt; echo \"출력 \$(wc -l < log.txt | tr -d ' ')줄, 마지막 시각 \$(tail -n 1 log.txt | cut -d' ' -f1)ms, died: \$(grep -c died log.txt)\""
capt u06-410 "Terminal: 4명, 410 200 200 (세 번 실행)" 20 $M 30 "for i in 1 2 3; do ./philo 4 410 200 200 10 > log.txt; echo \"#\$i 출력 \$(wc -l < log.txt | tr -d ' ')줄, died: \$(grep -c died log.txt) \$(grep died log.txt)\"; done"
capt u13-bonus-run "Terminal: ./philo_bonus 5 800 200 200 (Ctrl+C 전까지 계속)" 30 $B 3 "./philo_bonus 5 800 200 200"
capt u14-bonus-must-eat "Terminal: ./philo_bonus 5 800 200 200 3" 40 $B 20 "./philo_bonus 5 800 200 200 3"
capt u14b-bonus-must-eat-count "Terminal: 보너스 7번씩 먹고 종료 (집계)" 20 $B 30 "script -qefc './philo_bonus 5 800 200 200 7' eat.txt > /dev/null; tr -d '\\r' < eat.txt > eat2.txt; grep 'is eating' eat2.txt | awk '{print \"철학자 \" \$2}' | sort | uniq -c; echo \"died: \$(grep -c died eat2.txt)\""
capt u15-bonus-death-4 "Terminal: 보너스 4명, 310 200 100 (사망)" 40 $B 10 "./philo_bonus 4 310 200 100"
capt u16-bonus-death-1 "Terminal: 보너스 1명 (사망)" 20 $B 10 "./philo_bonus 1 800 200 200"
capt u05c-mandatory-must-eat "Terminal: ./philo 5 800 200 200 3" 45 $M 20 "./philo 5 800 200 200 3"
ls "$T"; head -n 5 "$T"/t*.txt
