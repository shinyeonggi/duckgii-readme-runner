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
# day1은 입력이 정확히 1000줄이라고 가정한다. 같은 형식의 1000줄 임의 입력을 만들어 돌리고 파이썬으로 같은 값을 계산해 대조한다
python3 -c "
import random
random.seed(2024)
print('\n'.join(f'{random.randint(10000,99999)}   {random.randint(10000,99999) if random.random()<0.5 else 0}' for _ in range(1000)))" > /tmp/day1_rand.txt
python3 - <<'PY'
import random
random.seed(7)
left=[random.randint(10000,99999) for _ in range(1000)]
right=[random.choice(left) if random.random()<0.3 else random.randint(10000,99999) for _ in range(1000)]
open('/tmp/day1_1000.txt','w').write('\n'.join(f'{a}   {b}' for a,b in zip(left,right))+'\n')
PY
cp /tmp/day1_1000.txt "$B/day1/input.txt"
cat > "$B/day1/check.py" <<'PY'
import sys
from collections import Counter
L, Rr = [], []
for line in open(sys.argv[1]):
    a, b = line.split()
    L.append(int(a)); Rr.append(int(b))
c = Counter(Rr)
print(sum(x * c[x] for x in L))
PY
multi $R/day1-1000.txt "$B/day1" "wc -l input.txt" "head -3 input.txt" "./day1 < input.txt" "python3 check.py input.txt"
