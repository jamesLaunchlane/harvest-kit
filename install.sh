#!/bin/bash
set -euo pipefail

# harvest-kit installer
# 스마트 충돌 감지

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"

# 색상
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 카운터
INSTALLED=0
SKIPPED=0
REPLACED=0

# 로그 배열
INSTALL_LOG=()

log_action() {
  INSTALL_LOG+=("$1")
}

# ──────────────────────────────────────────────
# 스마트 파일 설치 함수
# ──────────────────────────────────────────────
install_file() {
  local src="$1"
  local dest="$2"
  local label="$3"
  local dest_dir
  dest_dir="$(dirname "$dest")"

  mkdir -p "$dest_dir"

  if [ -f "$dest" ]; then
    # 파일 존재 — diff 비교
    if diff -q "$src" "$dest" > /dev/null 2>&1; then
      echo -e "  ${BLUE}[동일]${NC} $label — 이미 같은 내용. 스킵."
      log_action "[스킵] $label (동일)"
      SKIPPED=$((SKIPPED + 1))
      return
    fi

    # 내용이 다름
    echo ""
    echo -e "  ${YELLOW}[충돌]${NC} $label — 이미 존재하고 내용이 다릅니다."
    echo "    대상: $dest"
    echo ""
    echo "    [r] 패키지 것으로 교체 (기존은 *.bak으로 백업)"
    echo "    [k] 기존 것 유지 (스킵)"
    echo ""
    while true; do
      read -rp "    선택 [r/k]: " choice
      case "$choice" in
        r|R)
          cp "$dest" "${dest}.bak"
          cp "$src" "$dest"
          echo -e "  ${GREEN}[교체]${NC} $label (기존 → ${dest}.bak)"
          log_action "[교체] $label"
          REPLACED=$((REPLACED + 1))
          return
          ;;
        k|K)
          echo -e "  ${BLUE}[유지]${NC} $label — 기존 파일 유지."
          log_action "[스킵] $label (유지)"
          SKIPPED=$((SKIPPED + 1))
          return
          ;;
        *)
          echo "    r 또는 k를 입력해주세요."
          ;;
      esac
    done
  fi

  # 존재하지 않음 → 바로 설치
  cp "$src" "$dest"
  echo -e "  ${GREEN}[설치]${NC} $label"
  log_action "[설치] $label"
  INSTALLED=$((INSTALLED + 1))
}

# ──────────────────────────────────────────────
# 스킬 디렉토리 설치 함수
# ──────────────────────────────────────────────
install_skill() {
  local src_dir="$1"
  local dest_dir="$2"
  local label="$3"

  mkdir -p "$dest_dir"

  # SKILL.md 기준으로 충돌 감지
  install_file "$src_dir/SKILL.md" "$dest_dir/SKILL.md" "$label"

  # 디렉토리 내 다른 파일도 설치 (SKILL.md 제외)
  for f in "$src_dir"/*; do
    [ "$(basename "$f")" = "SKILL.md" ] && continue
    [ -f "$f" ] && install_file "$f" "$dest_dir/$(basename "$f")" "$label ($(basename "$f"))"
  done
}

# ──────────────────────────────────────────────
# 메인 설치
# ──────────────────────────────────────────────
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo " harvest-kit 설치"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# 1. 디렉토리 확인/생성
if [ ! -d "$CLAUDE_DIR/skills" ]; then
  mkdir -p "$CLAUDE_DIR/skills"
  echo -e "${GREEN}[생성]${NC} $CLAUDE_DIR/skills"
fi

# 2. Skills (2개)
echo "── Skills ──"
install_skill "$SCRIPT_DIR/skills/harvest" "$CLAUDE_DIR/skills/harvest" "skills/harvest/SKILL.md"
install_skill "$SCRIPT_DIR/skills/harvest-list" "$CLAUDE_DIR/skills/harvest-list" "skills/harvest-list/SKILL.md"

# ──────────────────────────────────────────────
# 설치 완료 요약
# ──────────────────────────────────────────────
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo " 설치 완료"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo -e " ${GREEN}설치${NC}: $INSTALLED개  ${YELLOW}교체${NC}: $REPLACED개  ${BLUE}스킵${NC}: $SKIPPED개"
echo ""

if [ ${#INSTALL_LOG[@]} -gt 0 ]; then
  echo " 상세:"
  for entry in "${INSTALL_LOG[@]}"; do
    echo "   $entry"
  done
  echo ""
fi

echo " 사용법:"
echo "   /harvest before      — 작업 전 캡처 모드 시작"
echo "   /harvest after       — 작업 후 프로세스 적재"
echo "   /harvest-list        — 자동화 현황 대시보드"
echo ""
