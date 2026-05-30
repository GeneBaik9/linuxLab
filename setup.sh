#!/usr/bin/env bash
#
# linuxLab — 안드로이드 Termux용 Claude Code 경량 설치 스크립트
#
# 사용법 (Termux 안에서):
#   curl -fsSL https://raw.githubusercontent.com/GeneBaik9/linuxLab/main/setup.sh | bash
# 또는:
#   bash setup.sh
#
# 이 스크립트는 비밀값/API 키를 저장하지 않습니다. Claude Code 인증은
# 설치 후 `claude` 를 처음 실행할 때 구독(Pro/Max) OAuth 로그인으로 진행됩니다.
#
# 여러 번 실행해도 안전합니다(이미 설치/설정된 항목은 건너뜀).

set -euo pipefail

# ----- 로그 helper ------------------------------------------------------------
if [ -t 1 ]; then
  C_BLUE='\033[1;34m'; C_GREEN='\033[1;32m'; C_YELLOW='\033[1;33m'
  C_RED='\033[1;31m'; C_RESET='\033[0m'
else
  C_BLUE=''; C_GREEN=''; C_YELLOW=''; C_RED=''; C_RESET=''
fi

info()  { printf "${C_BLUE}==>${C_RESET} %s\n" "$*"; }
ok()    { printf "${C_GREEN}  ✓${C_RESET} %s\n" "$*"; }
warn()  { printf "${C_YELLOW}  !${C_RESET} %s\n" "$*"; }
die()   { printf "${C_RED}✗ %s${C_RESET}\n" "$*" >&2; exit 1; }

# ----- 1. 환경 확인 -----------------------------------------------------------
info "환경 확인 중..."

if [ -z "${PREFIX:-}" ] || ! command -v pkg >/dev/null 2>&1; then
  die "Termux 환경이 아닙니다. 이 스크립트는 안드로이드 Termux 안에서 실행하세요.
   Termux는 F-Droid 또는 GitHub 버전을 설치하세요 (Play 스토어 버전은 오래됨)."
fi

ARCH="$(uname -m)"
ok "Termux 감지됨 (아키텍처: ${ARCH})"
case "$ARCH" in
  aarch64|arm64|armv7l|x86_64|i686) : ;;
  *) warn "검증되지 않은 아키텍처(${ARCH}). 계속 진행하지만 문제가 생길 수 있습니다." ;;
esac

# ----- 2. 패키지 갱신 ---------------------------------------------------------
info "패키지 목록 갱신 중... (pkg update && upgrade)"
yes | pkg update  >/dev/null 2>&1 || pkg update  -y || true
yes | pkg upgrade >/dev/null 2>&1 || pkg upgrade -y || true
ok "패키지 갱신 완료"

# ----- 3. Node.js + 도구 설치 -------------------------------------------------
info "Node.js / git / ripgrep 설치 중..."
pkg install -y nodejs-lts git ripgrep

command -v node >/dev/null 2>&1 || die "Node.js 설치에 실패했습니다."
ok "Node.js $(node --version) / npm $(npm --version)"
ok "ripgrep $(rg --version | head -n1)"

# ----- 4. Claude Code 설치 ----------------------------------------------------
if command -v claude >/dev/null 2>&1; then
  info "Claude Code가 이미 설치되어 있습니다. 최신 버전으로 갱신합니다..."
else
  info "Claude Code 설치 중... (npm install -g @anthropic-ai/claude-code)"
fi
npm install -g @anthropic-ai/claude-code
command -v claude >/dev/null 2>&1 || die "Claude Code 설치에 실패했습니다."
ok "Claude Code 설치/갱신 완료"

# ----- 5. 환경 설정 (멱등) ----------------------------------------------------
# 번들 ripgrep(glibc 바이너리)은 Termux에서 동작하지 않을 수 있으므로
# 시스템 ripgrep을 사용하도록 USE_BUILTIN_RIPGREP=0 을 설정한다.
BASHRC="${HOME}/.bashrc"
MARKER_START="# >>> linuxLab (claude-code) >>>"
MARKER_END="# <<< linuxLab (claude-code) <<<"

touch "$BASHRC"
if grep -qF "$MARKER_START" "$BASHRC"; then
  ok "환경 설정이 이미 ~/.bashrc 에 존재합니다 (건너뜀)"
else
  info "~/.bashrc 에 환경 설정 추가 중..."
  {
    printf '\n%s\n' "$MARKER_START"
    printf '# Termux에서 시스템 ripgrep을 쓰도록 설정 (번들 ripgrep glibc 비호환 회피)\n'
    printf 'export USE_BUILTIN_RIPGREP=0\n'
    printf '%s\n' "$MARKER_END"
  } >> "$BASHRC"
  ok "환경 설정 추가 완료"
fi
export USE_BUILTIN_RIPGREP=0

# ----- 6. 다음 단계 안내 ------------------------------------------------------
printf '\n'
ok "설치가 모두 끝났습니다!"
printf '\n'
printf "${C_BLUE}다음 단계:${C_RESET}\n"
printf "  1) 새 셸 설정을 적용:   ${C_GREEN}source ~/.bashrc${C_RESET}\n"
printf "  2) Claude Code 실행:    ${C_GREEN}claude${C_RESET}\n"
printf "  3) 처음 실행하면 OAuth 로그인 URL이 표시됩니다.\n"
printf "     브라우저로 열어 ${C_GREEN}Pro/Max 구독 계정${C_RESET}으로 로그인하세요.\n"
printf "     (URL이 자동으로 안 열리면: ${C_GREEN}termux-open-url <URL>${C_RESET} 또는 수동 복사)\n"
printf '\n'
printf "인증 토큰은 이 기기의 ~/.claude 에만 저장되며, 저장소에는 어떤 비밀값도 들어가지 않습니다.\n"
