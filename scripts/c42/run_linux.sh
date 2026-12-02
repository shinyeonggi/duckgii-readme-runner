#!/usr/bin/env bash
# c42 그룹 2차: Ubuntu(x86_64, gcc)에서 ft_printf, push_swap, philosophers 실행 캡처
# (Apple Silicon macOS에서는 ft_printf가 va_list 전달 방식 차이로 멈추고, 최신 clang 경고로 push_swap·philo 빌드가 실패했음)
source scripts/common.sh
# 명령마다 40초 제한. 끝나지 않으면 표시하고 넘어간다
shot() {
  local out="$1"; shift
  local dir="$1"; shift
  local cmd="$*"
  mkdir -p "$(dirname "$out")"
  {
    printf '\033[1;32m$\033[0m %s\n' "$cmd"
    ( cd "$dir" && timeout -k 5 40 bash -c "$cmd" 2>&1 < /dev/null )
    [ $? -eq 124 ] && echo "[40초 안에 끝나지 않아 중단함]"
    pkill -f philo_bonus 2>/dev/null; pkill -x philo 2>/dev/null
  } > "$out" 2>/dev/null || true
}
S="$GITHUB_WORKSPACE/scripts/c42"
O="$GITHUB_WORKSPACE/out"
mkdir -p ~/demo && cd ~/demo

shot $O/linux/00-env.txt ~/demo "uname -sm; gcc --version | head -1; make --version | head -1"
git clone -q https://github.com/duckgii/Libft.git
shot $O/Libft/linux-01-make.txt ~/demo/Libft "make"
shot $O/Libft/linux-02-workaround.txt ~/demo/Libft "make CFLAGS='-Wall -Wextra' 2>&1 | grep -c warning; ls -l libft.a"

# ---------- ft_printf ----------
shot $O/ft_printf/01-clone.txt ~/demo "git clone https://github.com/duckgii/ft_printf.git && cd ft_printf && ls"
shot $O/ft_printf/02-make.txt ~/demo/ft_printf "make && ls -l printf.a"
cp $S/printf_main.c ~/demo/ft_printf/main.c
shot $O/ft_printf/03-test.txt ~/demo/ft_printf "cc -Wall -Wextra -Werror main.c printf.a -o printf_test && ./printf_test"
shot $O/ft_printf/04-fclean.txt ~/demo/ft_printf "make fclean"

# ---------- push_swap ----------
shot $O/pushswap/01-clone.txt ~/demo "git clone https://github.com/duckgii/pushswap.git && cd pushswap && ls"
shot $O/pushswap/02a-make-default.txt ~/demo/pushswap "make 2>&1 | grep -E 'error|Error' | head -n 5"
shot $O/pushswap/02-make.txt ~/demo/pushswap "make CFLAGS='-Wall -Wextra' 2>&1 | tail -n 4; ls -l push_swap"
shot $O/pushswap/03-make-bonus.txt ~/demo/pushswap "make bonus CFLAGS='-Wall -Wextra' 2>&1 | tail -n 2; ls -l checker"
shot $O/pushswap/04-small.txt ~/demo/pushswap "./push_swap 2 1 3; echo ---; ./push_swap 5 2 3 1 4"
shot $O/pushswap/05-errors.txt ~/demo/pushswap "./push_swap 1 2 2; ./push_swap 1 two 3; ./push_swap 2147483648; ./push_swap -2147483649; ./push_swap 1 '' 3"
shot $O/pushswap/05b-edge.txt ~/demo/pushswap "./push_swap; echo \"(인자 없음, exit \$?)\"; ./push_swap 1 2 3 4 5 | wc -l; ./push_swap 42 | wc -l; ./push_swap \"3 2 1\" 4"
shot $O/pushswap/05c-three-five.txt ~/demo/pushswap 'for a in "3 2 1" "1 3 2" "2 3 1" "5 4 3 2 1" "2 5 1 4 3" "1 5 2 4 3"; do echo "[$a] $(./push_swap $a | wc -l | tr -d " ")회, checker: $(./push_swap $a | ./checker $a)"; done'
shot $O/pushswap/06-checker.txt ~/demo/pushswap "ARG=\"4 67 3 87 23\"; ./push_swap \$ARG | ./checker \$ARG; printf 'sa\n' | ./checker 2 1 3; printf 'ra\n' | ./checker 2 1 3"
shot $O/pushswap/06b-checker-errors.txt ~/demo/pushswap "printf 'xx\\n' | ./checker 2 1 3; ./checker 1 1 2 < /dev/null; ./checker 1 2 3 < /dev/null"
shot $O/pushswap/07-random100.txt ~/demo/pushswap 'for i in 1 2 3 4 5; do ARG=$(python3 -c "import random; print(*random.sample(range(-5000, 5000), 100))"); echo "100개 #$i: $(./push_swap $ARG | wc -l | tr -d " ")회, checker: $(./push_swap $ARG | ./checker $ARG)"; done'
shot $O/pushswap/08-random500.txt ~/demo/pushswap 'for i in 1 2 3 4 5; do ARG=$(python3 -c "import random; print(*random.sample(range(-5000, 5000), 500))"); echo "500개 #$i: $(./push_swap $ARG | wc -l | tr -d " ")회, checker: $(./push_swap $ARG | ./checker $ARG)"; done'
shot $O/pushswap/09-fclean.txt ~/demo/pushswap "make fclean > /dev/null && ls push_swap checker 2>&1"

# ---------- philosophers (mk3) ----------
shot $O/philosophers/01-clone.txt ~/demo "git clone https://github.com/duckgii/philosophers.git && ls philosophers philosophers/mk3"
shot $O/philosophers/02a-make-default.txt ~/demo/philosophers/mk3/mandatory "make 2>&1 | grep -E 'error|Error'"
shot $O/philosophers/02-make.txt ~/demo/philosophers/mk3/mandatory "make CFLAGS='-Wall -Wextra' 2>&1 | tail -n 2; ls -l philo"
shot $O/philosophers/03-args-error.txt ~/demo/philosophers/mk3/mandatory "./philo 5 800 200; echo \"exit code: \$?\"; ./philo 5 -800 200 200; echo \"exit code: \$?\"; ./philo 0 800 200 200; echo \"exit code: \$?\""
shot $O/philosophers/04-must-eat-head.txt ~/demo/philosophers/mk3/mandatory "./philo 5 800 200 200 7 | head -n 15"
shot $O/philosophers/05-must-eat-count.txt ~/demo/philosophers/mk3/mandatory "./philo 5 800 200 200 7 > eat.txt; grep 'is eating' eat.txt | awk '{print \"철학자 \" \$2}' | sort | uniq -c; echo \"died: \$(grep -c died eat.txt)\"; tail -n 3 eat.txt"
shot $O/philosophers/06-no-death.txt ~/demo/philosophers/mk3/mandatory "SECONDS=0; ./philo 5 800 200 200 | head -n 300 > log.txt; echo \"\$(wc -l < log.txt | tr -d ' ')줄 출력 (약 \${SECONDS}초), died: \$(grep -c died log.txt)\"; tail -n 5 log.txt"
shot $O/philosophers/07-death-1.txt ~/demo/philosophers/mk3/mandatory "./philo 1 800 200 200"
shot $O/philosophers/08-death-4.txt ~/demo/philosophers/mk3/mandatory "./philo 4 310 200 100"
shot $O/philosophers/09a-bonus-make-default.txt ~/demo/philosophers/mk3/bonus "make 2>&1 | grep -E 'error|Error'"
shot $O/philosophers/09-bonus-make.txt ~/demo/philosophers/mk3/bonus "make CFLAGS='-Wall -Wextra' 2>&1 | tail -n 2; ls -l philo_bonus"
shot $O/philosophers/10-bonus-must-eat.txt ~/demo/philosophers/mk3/bonus "./philo_bonus 5 800 200 200 7 > eat.txt; grep 'is eating' eat.txt | awk '{print \"철학자 \" \$2}' | sort | uniq -c; echo \"died: \$(grep -c died eat.txt)\""
shot $O/philosophers/10b-bonus-head.txt ~/demo/philosophers/mk3/bonus "./philo_bonus 5 800 200 200 3 | head -n 12"
shot $O/philosophers/11-bonus-death.txt ~/demo/philosophers/mk3/bonus "./philo_bonus 4 310 200 100"
shot $O/philosophers/11b-bonus-death-1.txt ~/demo/philosophers/mk3/bonus "./philo_bonus 1 800 200 200"
shot $O/philosophers/12-fclean.txt ~/demo/philosophers/mk3/mandatory "make fclean > /dev/null && make -C ../bonus fclean > /dev/null && ls ../mandatory/philo ../bonus/philo_bonus 2>&1"
