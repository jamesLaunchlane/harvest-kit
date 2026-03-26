---
name: harvest-list
description: /harvest로 적재된 모든 Skill, Hook, CLAUDE.md 규칙, memory know-how를 한눈에 보여준다
disable-model-invocation: true
user-invocable: true
allowed-tools: Read, Glob, Grep, Bash
argument-hint: [skills|hooks|rules|memory|all]
---

# Harvest List: 현재 자동화 현황 대시보드

`/harvest`로 적재된 것들 + 전체 자동화 현황을 정리해서 보여준다.

## 인자별 동작

| 입력 | 보여주는 것 |
|---|---|
| `skills` 또는 `s` | 스킬 목록만 |
| `hooks` 또는 `h` | 훅 목록만 |
| `rules` 또는 `r` | CLAUDE.md 규칙만 |
| `memory` 또는 `m` | memory know-how만 |
| `log` 또는 `l` | 최근 /harvest 변경 로그 |
| 인자 없음 또는 `all` | 전체 대시보드 |

## 실행 흐름

### 1. 스킬 스캔

아래 경로에서 모든 SKILL.md를 찾아 frontmatter의 `name`, `description`, `disable-model-invocation`을 읽는다:

```
~/.claude/skills/*/SKILL.md          # 개인 스킬
.claude/skills/*/SKILL.md            # 프로젝트 스킬
~/.claude/plugins/marketplaces/*/plugins/*/skills/*/SKILL.md  # 플러그인 스킬
```

**출력 형식:**

```
=== Skills (N개) ===

개인 (글로벌):
  /harvest        — 티키타카 이력을 프로세스로 적재 [수동]
  /harvest-list   — 자동화 현황 대시보드 [수동]

프로젝트:
  (없음)
```

트리거 표시: `[수동]` = disable-model-invocation: true, `[자동]` = false

---

### 2. 훅 스캔

아래 파일에서 hooks 설정을 읽는다:

```
~/.claude/settings.json
~/.claude/settings.local.json
.claude/settings.json
.claude/settings.local.json
```

**출력 형식:**

```
=== Hooks (N개) ===

SessionStart:
  - session-start.sh

UserPromptSubmit:
  - prompt-context.sh

PreToolUse [Edit|Write|MultiEdit]:
  - pre-edit-guard.sh — 플랜 없이 코드 수정 차단
  - pre-edit-security.sh — 보안 취약점 스캔

Stop:
  - stop-guard.sh — 테스트/리뷰 없이 종료 차단

SessionEnd:
  - session-end.sh
```

---

### 3. CLAUDE.md 규칙 스캔

아래 파일을 읽어 섹션 헤더(## )와 주요 규칙(- )을 추출한다:

```
~/.claude/CLAUDE.md                  # 글로벌
.claude/CLAUDE.md                    # 프로젝트
CLAUDE.md                            # 프로젝트 루트
```

**출력 형식:**

```
=== CLAUDE.md 규칙 ===

글로벌 (~/.claude/CLAUDE.md):
  ## Core Work Principle — 추측 금지, 리서치 기반
  ## Mistake Protocol — 3단계 실수 처리
  ## GitHub 계정 확인 — push 전 활성 계정 확인
  ## Domain Know-How — 영역별 memory 관리

프로젝트:
  (없음)
```

각 섹션의 핵심 한 줄만 보여준다 (전문 X).

---

### 4. Memory 스캔

아래 경로에서 memory 파일을 찾아 비어있지 않은 항목 수를 센다:

```
~/.claude/memory/*.md                # 글로벌
~/.claude/projects/*/memory/*.md     # 프로젝트별
```

**출력 형식:**

```
=== Memory Know-How ===

글로벌:
  dev.md          — 항목 2개 (Wizard Contribute 워크플로우, ...)
  design.md       — 항목 0개
  marketing.md    — 항목 0개
  business.md     — 항목 0개
  conversation.md — 항목 0개
  harvest-log.md  — 변경 기록 3건

프로젝트별:
  (없음)
```

항목 수는 ### 또는 **굵은제목** 패턴으로 카운트한다.

---

### 5. 최근 변경 로그

`~/.claude/memory/harvest-log.md`가 있으면 최근 3건만 보여준다:

```
=== 최근 /harvest 변경 (최근 3건) ===

2026-03-23:
  - [추가] ~/.claude/memory/dev.md — wizard contribute 워크플로우
  - [추가] CLAUDE.md — GitHub 계정 확인 규칙
```

로그 파일이 없으면 `/harvest를 아직 사용하지 않았습니다.` 표시.

---

## 출력 원칙

- **요약 우선** — 파일 전문을 보여주지 않는다. 이름 + 한줄 설명만.
- **없으면 "(없음)"** — 빈 섹션도 표시해서 뭐가 없는지 알 수 있게.
- **글로벌/프로젝트 구분** — 항상 스코프를 명시.
- **카운트 표시** — 각 카테고리별 총 개수 표시.
