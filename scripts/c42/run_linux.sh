#!/usr/bin/env bash
# c42 그룹: Ubuntu(gcc)에서 빌드가 되는지 확인 (자주 나는 문제 정리용)
source scripts/common.sh
O="$GITHUB_WORKSPACE/out"
mkdir -p ~/demo && cd ~/demo
for r in Libft ft_printf pushswap philosophers; do git clone -q https://github.com/duckgii/$r.git; done
shot $O/Libft/linux-01-make.txt ~/demo/Libft "gcc --version | head -1; make"
shot $O/Libft/linux-02-workaround.txt ~/demo/Libft "make CFLAGS='-Wall -Wextra' 2>&1 | tail -n 3; ls -l libft.a"
shot $O/ft_printf/linux-01-make.txt ~/demo/ft_printf "make"
shot $O/pushswap/linux-01-make.txt ~/demo/pushswap "make && make bonus"
shot $O/philosophers/linux-01-make.txt ~/demo/philosophers/mk3/mandatory "make && ./philo 4 310 200 100"
shot $O/philosophers/linux-02-bonus.txt ~/demo/philosophers/mk3/bonus "make && ./philo_bonus 4 310 200 100"
