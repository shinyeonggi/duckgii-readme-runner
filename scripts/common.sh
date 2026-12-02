#!/usr/bin/env bash
# 공용 도구: freeze 설치, 터미널 캡처, 결과 커밋
set -u
OUT_ROOT="${GITHUB_WORKSPACE:-$PWD}/out"

install_freeze() {
  if command -v freeze >/dev/null 2>&1; then return; fi
  local v=0.2.2
  local arch=x86_64
  [ "$(uname -s)" = Darwin ] && os=Darwin || os=Linux
  [ "$(uname -m)" = arm64 ] && arch=arm64
  curl -fsSL "https://github.com/charmbracelet/freeze/releases/download/v${v}/freeze_${v}_${os}_${arch}.tar.gz" -o /tmp/freeze.tgz
  mkdir -p /tmp/freeze && tar -xzf /tmp/freeze.tgz -C /tmp/freeze
  sudo install "$(find /tmp/freeze -type f -name freeze | head -1)" /usr/local/bin/freeze
}

# shot <출력파일.png> <작업디렉토리> <명령...>
# 프롬프트와 명령, 출력이 함께 보이는 터미널 이미지를 만든다
shot() {
  local out="$1"; shift
  local dir="$1"; shift
  local cmd="$*"
  mkdir -p "$(dirname "$out")"
  local log=/tmp/shot_$$.txt
  ( cd "$dir" && printf '\033[1;32m$\033[0m %s\n' "$cmd" && bash -c "$cmd" 2>&1 ) > "$log" || true
  cp "$log" "${out%.png}.txt"
  freeze "$log" --language ansi --window --theme dracula --font.size 14 --padding 20 --margin 0 --border.radius 8 --output "$out" >/dev/null 2>&1 || echo "freeze failed for $out"
}

commit_out() {
  cd "${GITHUB_WORKSPACE:-$PWD}"
  git config user.name "duckgii-bot"
  git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
  git add out
  git commit -m "결과 갱신: ${GITHUB_WORKFLOW:-local}" || return 0
  for i in 1 2 3 4 5; do
    git pull --rebase -X theirs origin main && git push origin HEAD:main && return 0
    sleep $((RANDOM % 10 + 3))
  done
}
