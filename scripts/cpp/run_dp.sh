#!/usr/bin/env bash
set -u
source "$(dirname "$0")/lib.sh"
R=Design-Pattern; B="$HOME/Design-Pattern"
rm -rf "$B"
multi $R/00-clone.txt "$HOME" "git clone https://github.com/duckgii/Design-Pattern.git" "cd Design-Pattern && ls"
multi $R/01-strategy.txt "$B/1. 전략 패턴" 'make' './a.out' 'make fclean'
multi $R/02-observer.txt "$B/2. 옵저버 패턴" 'c++ -Wall -Wextra -Werror *.cpp -o observer' './observer'
multi $R/03-decorator.txt "$B/3. 데코레이터 패턴" 'c++ -Wall -Wextra -Werror *.cpp -o decorator' './decorator'
