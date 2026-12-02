#!/usr/bin/env bash
# 공용 도구. 각 워크플로에서 `source scripts/common.sh` 로 불러 쓴다.
# 터미널 이미지는 여기서 만들지 않는다. 명령과 출력을 .txt로 남기고, 이미지는 Aside 쪽에서 렌더링한다.
set -u

# shot <출력파일.txt> <작업디렉토리> <명령...>
# 프롬프트("$ 명령")와 출력(stdout+stderr)을 한 파일에 남긴다. 실패해도 멈추지 않는다.
shot() {
  local out="$1"; shift
  local dir="$1"; shift
  local cmd="$*"
  mkdir -p "$(dirname "$out")"
  {
    printf '\033[1;32m$\033[0m %s\n' "$cmd"
    ( cd "$dir" && bash -c "$cmd" 2>&1 )
    echo "[exit $?]" >&2
  } > "$out" 2>/dev/null || true
}

# shot_input <출력파일.txt> <작업디렉토리> <표시할 명령> <stdin 텍스트>
# 대화형 프로그램에 입력을 넣어 실행한다.
shot_input() {
  local out="$1" dir="$2" cmd="$3" input="$4"
  mkdir -p "$(dirname "$out")"
  {
    printf '\033[1;32m$\033[0m %s\n' "$cmd"
    ( cd "$dir" && printf '%s' "$input" | bash -c "$cmd" 2>&1 )
  } > "$out" 2>/dev/null || true
}

# commit_out: out/ 아래 결과를 main에 커밋한다. 동시에 도는 다른 워크플로와 충돌하면 재시도한다.
commit_out() {
  cd "${GITHUB_WORKSPACE:-$PWD}"
  git config user.name "github-actions[bot]"
  git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
  git add out
  git commit -q -m "결과 갱신: ${GITHUB_WORKFLOW:-local}" || return 0
  for i in 1 2 3 4 5 6; do
    git pull -q --rebase origin main && git push -q origin HEAD:main && return 0
    sleep $((RANDOM % 10 + 3))
  done
}
