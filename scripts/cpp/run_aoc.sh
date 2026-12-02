#!/usr/bin/env bash
set -u
source "$(dirname "$0")/lib.sh"
R=advent-of-code-2024; B="$HOME/advent-of-code-2024"
rm -rf "$B"
multi $R/00-clone.txt "$HOME" "git clone https://github.com/duckgii/advent-of-code-2024.git" "cd advent-of-code-2024 && ls"
for d in 1 2 3 4 5 6 7 16; do
  dir="$B/day$d"
  f=$(grep -o 'filename = "[^"]*"' "$dir/day$d.cpp" | head -1 | cut -d'"' -f2)
  ex="$HERE/aoc/day$d.txt"
  if [ -z "$f" ]; then
    printf '%s' "$(cat "$ex")" > "$dir/input.txt"
    multi $R/day$d.txt "$dir" "c++ -o day$d day$d.cpp" "./day$d < input.txt"
  else
    printf '%s' "$(cat "$ex")" > "$dir/$f"
    multi $R/day$d.txt "$dir" "c++ -o day$d day$d.cpp" "./day$d"
  fi
  echo "day$d file=${f:-stdin}" >> "$OUT/$R/_files.txt"
done
