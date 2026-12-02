#!/usr/bin/env bash
set -u
mkdir -p out/cpp/_inv
for r in CPP Design-Pattern Word_test advent-of-code-2024 -; do
  git clone -q --depth 1 "https://github.com/duckgii/$r" "work/$r"
  ( cd "work/$r" && find . -type f -not -path './.git/*' | sort ) > "out/cpp/_inv/tree_${r}.txt"
  ( cd "work/$r" && for f in $(find . -name Makefile -not -path './.git/*' | sort); do echo "===== $f"; cat "$f"; done ) > "out/cpp/_inv/make_${r}.txt" 2>&1
done
