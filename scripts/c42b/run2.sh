#!/usr/bin/env bash
# c42 3차: Ubuntu x86_64(gcc)에서 ft_printf, push_swap, philosophers 실행 화면을 txt로 남긴다.
# 결과: scripts/c42/txt/<레포>/<번호>-<이름>.txt (첫 줄 #title, 둘째 줄 #max) -> render.js가 assets/<레포>/*.png 로 렌더링
set -u
W="$GITHUB_WORKSPACE"
T="$W/scripts/c42/txt"
S="$W/scripts/c42"
P=$'\033[1;32m$\033[0m'
# cap <레포> <파일이름> <창 제목> <최대 줄> <작업 디렉토리> <명령>
cap() {
  local repo="$1" name="$2" title="$3" max="$4" dir="$5"; shift 5
  local cmd="$*"
  mkdir -p "$T/$repo"
  {
    echo "#title: $title"
    echo "#max: $max"
    printf '%s %s\n' "$P" "$cmd"
    ( cd "$dir" && timeout -k 5 40 bash -c "$cmd" 2>&1 < /dev/null )
    [ $? -eq 124 ] && echo "[40초 안에 끝나지 않아 중단함]"
    pkill -f philo_bonus 2>/dev/null; pkill -x philo 2>/dev/null
  } | sed -e "s#$HOME#~#g" > "$T/$repo/$name.txt"
}
mkdir -p ~/demo && cd ~/demo

# ---------------- ft_printf ----------------
R=ft_printf
cap $R 00-env "Terminal: 도구 확인 (Ubuntu)" 20 ~/demo "uname -sm; cc --version | head -1; make --version | head -1"
cap $R 01-clone "Terminal: 코드 받기" 30 ~/demo "git clone https://github.com/duckgii/ft_printf.git && cd ft_printf && ls"
cap $R 02-make "Terminal: make" 30 ~/demo/ft_printf "make && ls -l printf.a"
cp $S/printf_main.c ~/demo/ft_printf/main.c
cap $R 03-main "Terminal: 테스트 코드" 60 ~/demo/ft_printf "cat main.c"
cap $R 04-test "Terminal: 테스트 실행" 40 ~/demo/ft_printf "cc -Wall -Wextra -Werror main.c printf.a -o printf_test && ./printf_test"
cap $R 05-fclean "Terminal: 정리" 20 ~/demo/ft_printf "make fclean; ls"
# macOS(Apple Silicon) 실제 결과(1차 실행, macos-latest)
{ echo "#title: Terminal: Apple Silicon macOS에서 실행"; echo "#max: 20"
  printf '%s %s\n' "$P" "cc -Wall -Wextra -Werror main.c printf.a -o printf_test && ./printf_test"
  echo "ft_printf | A bash: line 1:  2202 Segmentation fault: 11  ./printf_test"; } > "$T/$R/90-mac-segfault.txt"

# ---------------- push_swap ----------------
R=pushswap
OBJS="command.o push_swap.o push.o reverse.o rotate.o swap.o free.o indexing.o radix_sort.o small_case.o start_magic.o radix_utile.o"
BOBJS="checker.o command_bonus.o push_bonus.o reverse_bonus.o rotate_bonus.o swap_bonus.o execute_bonus.o check_sort_bonus.o free_bonus.o command_array_bonus.o get_next_line/get_next_line.o get_next_line/get_next_line_utils.o"
cap $R 00-env "Terminal: 도구 확인 (Ubuntu)" 20 ~/demo "uname -sm; cc --version | head -1; make --version | head -1; python3 --version"
cap $R 01-clone "Terminal: 코드 받기" 40 ~/demo "git clone https://github.com/duckgii/pushswap.git && cd pushswap && ls"
cap $R 02-make-default "Terminal: make (기본 플래그)" 20 ~/demo/pushswap "make 2>&1 | tail -n 6"
cap $R 03-make "Terminal: make (-Werror 빼고)" 20 ~/demo/pushswap "make CFLAGS='-Wall -Wextra' 2>&1 | tail -n 4"
cap $R 04-link "Terminal: push_swap 직접 링크" 20 ~/demo/pushswap "cc -o push_swap $OBJS printf/libftprintf.a libft/libft.a && ls -l push_swap"
cap $R 05-bonus "Terminal: checker 빌드" 20 ~/demo/pushswap "make bonus CFLAGS='-Wall -Wextra' > /dev/null 2>&1; cc -o checker $BOBJS printf/libftprintf.a libft/libft.a && ls -l checker"
cap $R 06-small "Terminal: 작은 입력" 40 ~/demo/pushswap "./push_swap 2 1 3; echo ---; ./push_swap 5 2 3 1 4"
cap $R 07-three-five "Terminal: 3개, 5개 입력" 40 ~/demo/pushswap 'for a in "1 3 2" "2 1 3" "2 3 1" "3 1 2" "3 2 1" "5 4 3 2 1" "2 5 1 4 3" "1 5 2 4 3" "4 1 5 3 2"; do echo "[$a] $(./push_swap $a | wc -l | tr -d " ")회, checker: $(./push_swap $a | ./checker $a)"; done'
cap $R 08-errors "Terminal: 잘못된 입력" 40 ~/demo/pushswap "for a in '1 2 2' '1 two 3' '2147483648' '-2147483649' '1 + 3' '9999999999'; do echo \"[\$a]\"; ./push_swap \$a; done"
cap $R 09-edge "Terminal: 경계 입력" 40 ~/demo/pushswap "./push_swap; echo \"인자 없음: 출력 없음, exit \$?\"; echo \"정렬된 입력 1 2 3 4 5: \$(./push_swap 1 2 3 4 5 | wc -l | tr -d ' ')회\"; echo \"하나 42: \$(./push_swap 42 | wc -l | tr -d ' ')회\"; ./push_swap \"3 2 1\" | tr '\n' ' '; echo '(따옴표로 묶은 입력)'"
cap $R 10-checker "Terminal: checker 사용법" 40 ~/demo/pushswap "ARG=\"4 67 3 87 23\"; ./push_swap \$ARG | ./checker \$ARG; printf 'sa\n' | ./checker 2 1 3; printf 'ra\n' | ./checker 2 1 3"
cap $R 11-checker-errors "Terminal: checker 예외" 40 ~/demo/pushswap "printf 'xx\n' | ./checker 2 1 3; ./checker 1 1 2 < /dev/null; ./checker 1 2 3 < /dev/null"
cap $R 12-random100 "Terminal: 무작위 100개 (기준 700회 미만)" 40 ~/demo/pushswap 'for i in 1 2 3 4 5; do ARG=$(python3 -c "import random; print(*random.sample(range(-5000, 5000), 100))"); echo "100개 #$i: $(./push_swap $ARG | wc -l | tr -d " ")회, checker: $(./push_swap $ARG | ./checker $ARG)"; done'
cap $R 13-random500 "Terminal: 무작위 500개 (기준 5,500회 이하)" 40 ~/demo/pushswap 'for i in 1 2 3 4 5; do ARG=$(python3 -c "import random; print(*random.sample(range(-5000, 5000), 500))"); echo "500개 #$i: $(./push_swap $ARG | wc -l | tr -d " ")회, checker: $(./push_swap $ARG | ./checker $ARG)"; done'
cap $R 14-fclean "Terminal: 정리" 20 ~/demo/pushswap "make fclean > /dev/null; ls push_swap checker 2>&1"
{ echo "#title: Terminal: Apple Silicon macOS에서 make"; echo "#max: 20"
  printf '%s %s\n' "$P" "make 2>&1 | tail -n 6"
  cat <<'X'
cc -Wall -Wextra -Werror  -c command.c -o command.o
cc -Wall -Wextra -Werror  -c push_swap.c -o push_swap.o
push_swap.c:89:20: error: cast to smaller integer type 'int' from 'void *' [-Werror,-Wvoid-pointer-to-int-cast]
   89 |                 num_arr[idx++] = (int)temp->content;
      |                                  ^~~~~~~~~~~~~~~~~~
1 error generated.
make: *** [push_swap.o] Error 1
X
} > "$T/$R/90-mac-build-error.txt"

# ---------------- philosophers (mk3) ----------------
R=philosophers
M=~/demo/philosophers/mk3/mandatory
B=~/demo/philosophers/mk3/bonus
cap $R 00-env "Terminal: 도구 확인 (Ubuntu)" 20 ~/demo "uname -sm; cc --version | head -1; make --version | head -1"
cap $R 01-clone "Terminal: 코드 받기" 40 ~/demo "git clone https://github.com/duckgii/philosophers.git && ls philosophers philosophers/mk3"
cap $R 02-make-default "Terminal: make (기본 플래그)" 20 $M "make 2>&1 | tail -n 4"
cap $R 03-make "Terminal: make (-Werror 빼고)" 20 $M "make CFLAGS='-Wall -Wextra' 2>&1 | tail -n 2; ls -l philo"
cap $R 04-args-error "Terminal: 잘못된 인자" 30 $M "./philo 5 800 200; echo \"exit \$?\"; ./philo 5 -800 200 200; echo \"exit \$?\"; ./philo 0 800 200 200; echo \"exit \$?\"; ./philo 5 800 abc 200; echo \"exit \$?\""
cap $R 05-no-death "Terminal: 아무도 죽지 않는 경우 (5초 뒤 중단)" 40 $M "timeout 5 ./philo 5 800 200 200 > log.txt; echo \"5초 동안 \$(wc -l < log.txt | tr -d ' ')줄 출력, died: \$(grep -c died log.txt)\"; head -n 12 log.txt; echo ...; tail -n 4 log.txt"
cap $R 06-no-death-4 "Terminal: 4명, 410 200 200 (5초 뒤 중단)" 30 $M "timeout 5 ./philo 4 410 200 200 > log.txt; echo \"5초 동안 \$(wc -l < log.txt | tr -d ' ')줄 출력, died: \$(grep -c died log.txt)\"; tail -n 4 log.txt"
cap $R 07-must-eat-head "Terminal: 식사 횟수 인자 (앞부분)" 30 $M "./philo 5 800 200 200 7 | head -n 15"
cap $R 08-must-eat-count "Terminal: 식사 횟수 인자 (집계)" 30 $M "./philo 5 800 200 200 7 > eat.txt; grep 'is eating' eat.txt | awk '{print \"철학자 \" \$2}' | sort | uniq -c; echo \"died: \$(grep -c died eat.txt), 마지막 줄:\"; tail -n 2 eat.txt"
cap $R 09-death-1 "Terminal: 철학자 1명 (사망)" 20 $M "./philo 1 800 200 200"
cap $R 10-death-4 "Terminal: 4명, 310 200 100 (사망)" 40 $M "./philo 4 310 200 100"
cap $R 11-bonus-default "Terminal: make (보너스, 기본 플래그)" 20 $B "make 2>&1 | tail -n 4"
cap $R 12-bonus-make "Terminal: make (보너스, Linux)" 20 $B "make CFLAGS='-Wall -Wextra -pthread -include fcntl.h' 2>&1 | tail -n 2; ls -l philo_bonus"
cap $R 13-bonus-no-death "Terminal: 보너스 5명 (5초 뒤 중단)" 30 $B "timeout 5 ./philo_bonus 5 800 200 200 > log.txt; echo \"5초 동안 \$(wc -l < log.txt | tr -d ' ')줄 출력, died: \$(grep -c died log.txt)\"; head -n 10 log.txt"
cap $R 14-bonus-must-eat "Terminal: 보너스 식사 횟수 인자" 30 $B "./philo_bonus 5 800 200 200 7 > eat.txt; grep 'is eating' eat.txt | awk '{print \"철학자 \" \$2}' | sort | uniq -c; echo \"died: \$(grep -c died eat.txt)\""
cap $R 15-bonus-death-4 "Terminal: 보너스 4명, 310 200 100 (사망)" 40 $B "./philo_bonus 4 310 200 100"
cap $R 16-bonus-death-1 "Terminal: 보너스 1명 (사망)" 20 $B "./philo_bonus 1 800 200 200"
cap $R 17-fclean "Terminal: 정리" 20 $M "make fclean > /dev/null; make -C ../bonus fclean > /dev/null; ls philo ../bonus/philo_bonus 2>&1"
{ echo "#title: Terminal: Apple Silicon macOS에서 make"; echo "#max: 20"
  printf '%s %s\n' "$P" "make"
  cat <<'X'
cc -Wall -Wextra -Werror  -c main.c -o main.o
cc -Wall -Wextra -Werror  -c free.c -o free.o
cc -Wall -Wextra -Werror  -c free2.c -o free2.o
free2.c:36:7: error: variable 'idx' set but not used [-Werror,-Wunused-but-set-variable]
   36 |         int             idx;
      |                         ^
1 error generated.
make: *** [free2.o] Error 1
X
} > "$T/$R/90-mac-build-error.txt"
ls -R "$T"
