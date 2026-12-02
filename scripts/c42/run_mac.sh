#!/usr/bin/env bash
# c42 그룹: macOS(clang)에서 Libft, ft_printf, get_next_line, push_swap, philosophers 실행 캡처
source scripts/common.sh
S="$GITHUB_WORKSPACE/scripts/c42"
O="$GITHUB_WORKSPACE/out"
mkdir -p ~/demo
cd ~/demo

# ---------- Libft ----------
shot $O/Libft/00-env.txt ~/demo "cc --version | head -1; make --version | head -1"
shot $O/Libft/01-clone.txt ~/demo "git clone https://github.com/duckgii/Libft.git && cd Libft && ls"
shot $O/Libft/02-make.txt ~/demo/Libft "make"
shot $O/Libft/03-make-bonus.txt ~/demo/Libft "make bonus"
shot $O/Libft/04-ls.txt ~/demo/Libft "ls -l libft.a"
cp $S/libft_main.c ~/demo/Libft/main.c
shot $O/Libft/05-test.txt ~/demo/Libft "cc -Wall -Wextra -Werror main.c -L. -lft -o libft_test && ./libft_test"
shot $O/Libft/06-fclean.txt ~/demo/Libft "make fclean && ls *.a *.o 2>/dev/null | wc -l"

# ---------- ft_printf ----------
shot $O/ft_printf/01-clone.txt ~/demo "git clone https://github.com/duckgii/ft_printf.git && cd ft_printf && ls"
shot $O/ft_printf/02-make.txt ~/demo/ft_printf "make && ls -l printf.a"
cp $S/printf_main.c ~/demo/ft_printf/main.c
shot $O/ft_printf/03-test.txt ~/demo/ft_printf "cc -Wall -Wextra -Werror main.c printf.a -o printf_test && ./printf_test"
shot $O/ft_printf/04-fclean.txt ~/demo/ft_printf "make fclean"

# ---------- push_swap ----------
shot $O/pushswap/01-clone.txt ~/demo "git clone https://github.com/duckgii/pushswap.git && cd pushswap && ls"
shot $O/pushswap/02-make.txt ~/demo/pushswap "make"
shot $O/pushswap/03-make-bonus.txt ~/demo/pushswap "make bonus"
shot $O/pushswap/04-small.txt ~/demo/pushswap "./push_swap 2 1 3; echo ---; ./push_swap 5 2 3 1 4"
shot $O/pushswap/05-errors.txt ~/demo/pushswap "./push_swap 1 2 2; ./push_swap 1 two 3; ./push_swap 2147483648; ./push_swap -2147483649"
shot $O/pushswap/05b-edge.txt ~/demo/pushswap "./push_swap; echo \"(인자 없음: 출력 없음, exit \$?)\"; ./push_swap 1 2 3 4 5 | wc -l; ./push_swap 42; ./push_swap \"3 2 1\""
shot $O/pushswap/05c-three-five.txt ~/demo/pushswap 'for a in "3 2 1" "1 3 2" "2 3 1" "5 4 3 2 1" "2 5 1 4 3" "1 5 2 4 3"; do echo "[$a] $(./push_swap $a | wc -l | tr -d " ")회, checker: $(./push_swap $a | ./checker $a)"; done'
shot $O/pushswap/06b-checker-errors.txt ~/demo/pushswap "printf 'xx\\n' | ./checker 2 1 3; ./checker 1 1 2 < /dev/null; ./checker 1 2 3 < /dev/null"
shot $O/pushswap/06-checker.txt ~/demo/pushswap "ARG=\"4 67 3 87 23\"; ./push_swap \$ARG | ./checker \$ARG; printf 'sa\n' | ./checker 2 1 3; printf 'ra\n' | ./checker 2 1 3"
shot $O/pushswap/07-random100.txt ~/demo/pushswap 'for i in 1 2 3 4 5; do ARG=$(python3 -c "import random; print(*random.sample(range(-5000, 5000), 100))"); echo "100개 #$i: $(./push_swap $ARG | wc -l | tr -d " ")회, checker: $(./push_swap $ARG | ./checker $ARG)"; done'
shot $O/pushswap/08-random500.txt ~/demo/pushswap 'for i in 1 2 3 4 5; do ARG=$(python3 -c "import random; print(*random.sample(range(-5000, 5000), 500))"); echo "500개 #$i: $(./push_swap $ARG | wc -l | tr -d " ")회, checker: $(./push_swap $ARG | ./checker $ARG)"; done'

# ---------- get_next_line (pushswap 저장소 안의 get_next_line 사용) ----------
mkdir -p ~/demo/gnl
cp ~/demo/pushswap/get_next_line/* ~/demo/gnl/
cp $S/gnl_main.c ~/demo/gnl/main.c
printf 'first line\nsecond line\n\nfourth line after empty line\nlast line without newline' > ~/demo/gnl/sample.txt
printf 'A-1\nA-2\nA-3\n' > ~/demo/gnl/a.txt
printf 'B-1\nB-2\n' > ~/demo/gnl/b.txt
shot $O/getNextLine/01-files.txt ~/demo "git clone https://github.com/duckgii/pushswap.git gnl-src && ls gnl-src/get_next_line"
shot $O/getNextLine/02-sample.txt ~/demo/gnl "cat -e sample.txt"
shot $O/getNextLine/03-bs1.txt ~/demo/gnl "cc -Wall -Wextra -Werror -D BUFFER_SIZE=1 main.c get_next_line.c get_next_line_utils.c -o gnl && ./gnl sample.txt"
shot $O/getNextLine/04-bs-various.txt ~/demo/gnl "for bs in 42 9999; do cc -Wall -Wextra -Werror -D BUFFER_SIZE=\$bs main.c get_next_line.c get_next_line_utils.c -o gnl && echo \"== BUFFER_SIZE=\$bs\" && ./gnl sample.txt; done"
shot $O/getNextLine/05-stdin.txt ~/demo/gnl "printf 'typed 1\ntyped 2\n' | ./gnl"
shot $O/getNextLine/06-multi-fd.txt ~/demo/gnl "./gnl a.txt b.txt"
shot $O/getNextLine/07-bad-fd.txt ~/demo/gnl "./gnl no_such_file.txt"

# ---------- philosophers (mk3) ----------
shot $O/philosophers/01-clone.txt ~/demo "git clone https://github.com/duckgii/philosophers.git && ls philosophers philosophers/mk3"
shot $O/philosophers/02-make.txt ~/demo/philosophers/mk3/mandatory "make"
shot $O/philosophers/03-args-error.txt ~/demo/philosophers/mk3/mandatory "./philo 5 800 200; echo \"exit code: \$?\"; ./philo 5 -800 200 200; echo \"exit code: \$?\""
shot $O/philosophers/04-must-eat-head.txt ~/demo/philosophers/mk3/mandatory "./philo 5 800 200 200 7 | head -n 15"
shot $O/philosophers/05-must-eat-count.txt ~/demo/philosophers/mk3/mandatory "./philo 5 800 200 200 7 | grep 'is eating' | awk '{print \"철학자 \" \$2}' | sort | uniq -c; ./philo 5 800 200 200 7 | grep -c died"
shot $O/philosophers/06-no-death.txt ~/demo/philosophers/mk3/mandatory "SECONDS=0; ./philo 5 800 200 200 | head -n 300 > log.txt; echo \"\$(wc -l < log.txt | tr -d ' ')줄 출력 (약 \${SECONDS}초), died: \$(grep -c died log.txt)\"; tail -n 5 log.txt"
shot $O/philosophers/07-death-1.txt ~/demo/philosophers/mk3/mandatory "./philo 1 800 200 200"
shot $O/philosophers/08-death-4.txt ~/demo/philosophers/mk3/mandatory "./philo 4 310 200 100"
shot $O/philosophers/09-bonus-make.txt ~/demo/philosophers/mk3/bonus "make"
shot $O/philosophers/10-bonus-must-eat.txt ~/demo/philosophers/mk3/bonus "./philo_bonus 5 800 200 200 7 | grep 'is eating' | awk '{print \"철학자 \" \$2}' | sort | uniq -c"
shot $O/philosophers/11-bonus-death.txt ~/demo/philosophers/mk3/bonus "./philo_bonus 4 310 200 100"
shot $O/philosophers/12-fclean.txt ~/demo/philosophers/mk3/mandatory "make fclean && make -C ../bonus fclean"
