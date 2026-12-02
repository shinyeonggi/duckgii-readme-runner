#!/usr/bin/env bash
set -u
source "$(dirname "$0")/lib.sh"
R=CPP; B="$HOME/CPP"
rm -rf "$B"
multi $R/00-clone.txt "$HOME" "git clone https://github.com/duckgii/CPP.git" "cd CPP && ls"
multi $R/00-tools.txt "$HOME" "c++ --version" "make --version | head -1"

run() { local ex="$1"; shift; multi "$R/${ex//\//-}.txt" "$B/$ex" "make" "$@"; }

run cpp00/ex00 './megaphone "shhhhh... I think the students are asleep..."' './megaphone Damnit " ! " "Sorry students, I thought this thing was off."' './megaphone'
multi $R/cpp00-ex01.txt "$B/cpp00/ex01" make
printf '%s\n' SEARCH ADD Yeonggi Shin duckgii 010-1234-5678 01012345678 'I love diving' ADD Christopher Columbus explorer 01098765432 'lost at sea' SEARCH 2 HELLO EXIT > /tmp/pb.txt
ptyshot $R/cpp00-ex01-run.txt "$B/cpp00/ex01" ./phonebook /tmp/pb.txt
run cpp00/ex02 './account'
run cpp01/ex00 './zombie'
run cpp01/ex01 './zombie'
run cpp01/ex02 './zombie'
run cpp01/ex03 './weapon'
run cpp01/ex04 "printf 'Hello world\nHello 42 Seoul\n' > hello.txt" './sed hello.txt Hello Bonjour' 'cat hello.txt.replace' './sed hello.txt Hello'
run cpp01/ex05 './harl'
run cpp01/ex06 './harlFilter WARNING' './harlFilter DEBUG' './harlFilter "I am not sure how tired I am today..."'
for ex in cpp02/ex00 cpp02/ex01 cpp02/ex02 cpp02/ex03 cpp03/ex00 cpp03/ex03 cpp04/ex00 cpp04/ex01 cpp04/ex02 cpp04/ex03 cpp05/ex00 cpp05/ex01 cpp05/ex02 cpp05/ex03 cpp06/ex01 cpp06/ex02 cpp07/ex00 cpp07/ex01 cpp07/ex02 cpp08/ex00 cpp08/ex01 cpp08/ex02; do
  run $ex './a.out'
done
# ex01, ex02는 C++98에서 빌드가 멈춘다. 그 화면과, C++11로 직접 컴파일해 실행한 화면을 따로 남긴다
for ex in cpp03/ex01 cpp03/ex02; do
  multi "$R/${ex//\//-}.txt" "$B/$ex" "make"
  multi "$R/${ex//\//-}-cxx11.txt" "$B/$ex" "c++ -std=c++11 -Wall -Wextra -Werror *.cpp -o a.out" "./a.out"
done
run cpp06/ex00 './a.out 0' './a.out nan' './a.out 42.0f' './a.out a' './a.out -inff' './a.out hello'
run cpp09/ex00 'cat input.txt' './btc input.txt 2>/dev/null' './btc input.txt 2>&1 | grep -c "too large"' './btc input.txt 2>&1 | tail -3' './btc'
run cpp09/ex01 './RPN "8 9 * 9 - 9 - 9 - 4 - 1 +"' './RPN "7 7 * 7 -"' './RPN "1 2 * 2 / 2 * 2 4 - +"' './RPN "(1 + 1)"'
run cpp09/ex02 './PmergeMe 3 5 9 7 4' './PmergeMe 21 3 17 8 1 14 9 20 2 11 5 19 6 13 4 18 7 15 10 16 12' './PmergeMe 3 -1 5'
multi $R/99-clean.txt "$B/cpp09/ex02" 'make fclean' 'ls'
