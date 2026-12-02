#!/usr/bin/env bash
set -u
source "$(dirname "$0")/lib.sh"
R=boj; B="$HOME/boj"
rm -rf "$B"
multi $R/00-clone.txt "$HOME" "git clone https://github.com/duckgii/-.git boj" "cd boj && ls"
mkdir -p "$B/examples"
python3 - "$HERE/boj/samples.json" "$B/examples" <<'PY'
import json, sys
d = json.load(open(sys.argv[1], encoding='utf-8'))
for n, ins in d.items():
    for k, s in enumerate(ins, 1):
        open(f"{sys.argv[2]}/{n}-{k}.txt", 'w').write(s)
PY
for n in 2042 10999 9426 13460 20055 10993 16719 4779 3967 15654 15663 22251 9465; do
  cmds=("c++ -std=c++17 -O2 -o $n $n.cpp")
  for f in $(ls "$B/examples" | grep "^$n-" | sort -t- -k2 -n); do
    cmds+=("./$n < examples/$f")
  done
  multi $R/$n.txt "$B" "${cmds[@]}"
done
multi $R/_sam.txt "$B/sam" 'ls' 'head -c 600 1.cpp' 'head -c 600 main1.cpp' 'head -c 300 sample_input.txt'
