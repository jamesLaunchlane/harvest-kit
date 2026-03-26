---
name: harvest
description: 작업 중 티키타카한 수정/보완 이력을 채굴해서 다음에는 처음부터 반영되는 프로세스로 적재. Skill, Hook, CLAUDE.md, memory의 최적 조합으로 만든다. 작업 후 "정리해", "이거 적재해", "다음에도 이렇게" 같은 요청 시 사용.
disable-model-invocation: true
user-invocable: true
allowed-tools: Read, Write, Edit, Glob, Grep, Bash, AskUserQuestion
argument-hint: [before|after 또는 작업 설명]
---

# Harvest: 티키타카 이력 → 프로세스 적재

작업하면서 생긴 수정/보완/깨달음을 채굴해서,
다음에 같은 작업을 하면 처음부터 보완된 상태로 돌아가게 만드는 스킬.

---

## 모드 판별

`$ARGUMENTS`를 보고 모드를 판별한다:

| 입력 | 모드 |
|---|---|
| `before`, `이거 나중에 또 할 거야` 등 | **Before** |
| `after`, `방금 한 거 정리해` 등 | **After** |
| 인자 없음 또는 모호 | AskUserQuestion으로 확인 |

---

## Mode A: Before (작업 전)

사용자가 지금부터 할 작업이 나중에 반복될 것으로 예상할 때.

**실행:**
1. 사용자에게 "어떤 작업을 시작하려는 건지" 간단히 확인
2. 안내 후 작업 시작:

```
캡처 모드 ON.
작업하면서 수정/보완한 것들을 기억하겠습니다.
끝나면 `/harvest after` 로 적재하세요.
```

3. 이후 평소처럼 작업 진행. 특별한 행동 변화 없음.

> 참고: before는 의도 선언용. 기술적 캡처 기능은 아님 (대화 기록은 자동 유지됨).
> before 없이 after만 단독 사용 가능.

---

## Mode B: After (작업 후)

작업이 끝난 후 (또는 before 없이 바로 사후 적재).
이 대화에서 있었던 모든 수정/보완 이력을 채굴한다.

아래 Phase 1~6를 순서대로 진행한다.
**각 Phase에서 사용자 컨펌 없이 다음으로 넘어가지 않는다.**

---

### Phase 1: Mine (채굴)

이 대화의 전체 맥락을 훑어서 아래 패턴을 찾는다.

**채굴 대상:**
- 사용자가 "아니 그게 아니라", "이렇게 해", "이것도 추가해" 등으로 수정한 것
- Claude가 처음에 틀렸다가 고친 것
- 중간에 방향이 바뀐 것
- 시행착오를 거쳐 최종적으로 정해진 패턴/규칙
- 사용자가 반복적으로 강조한 선호사항
- 처음부터 알았으면 삽질 안 했을 정보

**채굴 결과 형식:**

```
=== 채굴 결과 ===

1. [수정] OOO을 처음에 A로 했다가 B로 바꿈
   - 처음: A 방식
   - 최종: B 방식
   - 이유: ...

2. [추가] OOO가 빠져있어서 나중에 추가
   - 추가된 것: ...
   - 이유: ...

3. [선호] 사용자가 OOO 방식을 선호
   - 내용: ...

4. [삽질] OOO 때문에 시간 낭비
   - 원인 → 해결 → 다음엔 이렇게
```

→ "빠진 거 있나요? 추가할 거 있나요?" 확인.

---

### Phase 2: Classify (분류)

채굴한 각 항목을 **어디에 적재할지** + **기존에 관련된 것이 있는지** 분류한다.

**Step 2a: 기존 자동화 탐색**

먼저 관련 있을 수 있는 기존 자동화를 탐색한다:

```bash
# 기존 스킬 탐색
~/.claude/skills/*/SKILL.md
.claude/skills/*/SKILL.md

# 기존 훅 탐색
~/.claude/settings.json → hooks
~/.claude/settings.local.json → hooks
.claude/settings.json → hooks
.claude/settings.local.json → hooks

# 기존 규칙 탐색
~/.claude/CLAUDE.md
.claude/CLAUDE.md
CLAUDE.md

# 기존 memory 탐색
~/.claude/memory/*.md
~/.claude/projects/*/memory/*.md
```

**Step 2b: 분류 기준**

각 교훈에 대해:

```
Q1. 이 교훈이 다음에 적용되려면?
  A) Claude가 프로세스 중에 따라야 하는 단계/순서 → Skill
  B) 특정 이벤트마다 기계적으로 실행 → Hook
  C) Claude가 항상 알고 있으면 되는 규칙/선호 → CLAUDE.md 또는 memory

Q2. 기존에 관련된 것이 있나?
  A) 기존 Skill이 이 작업을 다룸 → 그 Skill 수정
  B) 관련된 게 없음 → 신규 생성
  C) 기존 것이 있지만 방향이 너무 다름 → 사용자에게 판단 요청

Q3. 범위?
  A) 이 프로젝트만 → .claude/
  B) 모든 프로젝트 → ~/.claude/
```

**분류 결과 테이블:**

```
┌────┬────────────────┬────────────┬──────────┬──────────────┐
│ #  │ 교훈            │ 적재 위치   │ 방식      │ 관련 기존 파일  │
├────┼────────────────┼────────────┼──────────┼──────────────┤
│ 1  │ B 방식으로 해야  │ Skill      │ 기존 수정 │ /deploy      │
│ 2  │ OOO 빠뜨리지 말기│ Skill      │ 기존 수정 │ /deploy      │
│ 3  │ 이 방식 선호     │ CLAUDE.md  │ 규칙 추가 │ (없음)       │
│ 4  │ OOO 자동 실행   │ Hook       │ 신규      │ (없음)       │
└────┴────────────────┴────────────┴──────────┴──────────────┘
```

→ 사용자에게 분류 결과 컨펌.

---

### Phase 3: Design (설계)

적재할 내용을 구체적으로 설계한다.

**3a: 기존 Skill에 적재하는 경우 — 업데이트 vs 재생성 판단**

기존 Skill을 수정해야 할 때, AskUserQuestion으로 물어본다:

```
기존 /deploy 스킬에 교훈을 적재합니다.

[기존 내용 요약]
- Phase 1: 테스트 실행
- Phase 2: 빌드
- Phase 3: 배포

[추가할 교훈]
- Phase 2에 "B 방식 먼저 시도" 추가
- Phase 3에 "OOO 체크" 추가
```

선택지:
- **기존 스킬 업데이트** — 위 내용을 기존 SKILL.md에 반영 (변경 부분만 수정)
- **기존 스킬 제거 후 새로 생성** — 구조가 많이 달라져서 처음부터 다시 쓰는 게 나을 때
- **별도 스킬로 분리** — 기존 것은 두고, 새 스킬을 추가로 만들 때

**3b: 신규 Skill 생성 시 — 이름 충돌 체크 + 트리거 방식 결정**

새 Skill 이름을 정할 때, 먼저 기존 스킬과 이름 충돌이 없는지 확인한다:

```bash
# 충돌 체크 대상 (모두 스캔)
~/.claude/skills/*/SKILL.md                              # 개인 스킬
.claude/skills/*/SKILL.md                                # 프로젝트 스킬
~/.claude/plugins/marketplaces/*/plugins/*/skills/*  # 플러그인 스킬 (존재하는 경로만)
```

스캔 후:
- **정확히 같은 name** → "이미 /OOO이 있습니다. 기존 것을 수정할까요, 다른 이름을 쓸까요?"
- **비슷한 name** (예: deploy vs deploy-prod) → "비슷한 /deploy가 있습니다. 관계를 정리할까요?"
- **충돌 없음** → 진행

새 Skill을 만들 때, AskUserQuestion으로 물어본다:

```
새 스킬 /OOO을 만듭니다. 어떻게 실행되면 좋겠나요?
```

선택지:
- **수동 전용** (`/OOO`으로 직접 호출) — `disable-model-invocation: true`
- **자동 감지** (Claude가 관련 작업 감지하면 자동 실행) — `disable-model-invocation: false`
- **둘 다** (자동 감지 + 수동 호출 가능) — `disable-model-invocation: false`

자동 감지를 선택한 경우, description을 Claude가 정확히 감지할 수 있도록 구체적으로 작성한다.
Claude는 스킬을 안 쓰는 쪽으로 편향되므로, description을 약간 적극적으로 써야 트리거가 잘 된다.
예: `description: "React 컴포넌트를 새로 만들 때 자동으로 실행. 컴포넌트 생성, UI 작업, 프론트엔드 구현 시에도 사용."` 처럼.
사용자에게 "이런 상황에서 자동 실행됩니다. 맞나요?" 확인.

**3c: 스킬 작성 원칙**

신규 스킬 또는 대규모 재작성 시:
- **이유를 설명**: ALWAYS/NEVER 대문자 강제보다 왜 그래야 하는지 설명. 모델은 이유를 이해하면 더 잘 따른다.
- **간결하게**: SKILL.md 본문은 500줄 이내. 넘으면 `references/` 디렉토리로 분리.
- **구체적 예시**: 추상적 지시보다 구체적 input/output 예시가 효과적.

**3d: Hook 전환 제안**

Skill로 분류했지만 아래 조건에 해당하면 Hook이 더 적합할 수 있다:
- 매번 예외 없이 실행돼야 함
- Claude의 판단이 필요 없는 기계적 동작
- 특정 도구 사용 전/후에 항상 발생

이 경우 "이건 Hook이 더 적합해 보이는데, Hook으로 바꿀까요?" 제안한다.

**설계 출력:**

```
=== 적재 설계 ===

1. [수정] ~/.claude/skills/deploy/SKILL.md
   - 변경: Phase 2에 "B 방식 먼저 시도" 추가
   - 변경: Phase 3에 "OOO 체크" 추가
   - 트리거: 기존 유지 (수동)

2. [신규] ~/.claude/skills/review/SKILL.md
   - 역할: 코드 리뷰 프로세스
   - 트리거: 자동 감지 (PR 관련 작업 시)

3. [추가] CLAUDE.md
   - 규칙: "OOO 작업 시 항상 B 방식 우선"

4. [신규] .claude/settings.json → Hook
   - PostToolUse + Edit → prettier 자동 실행
```

→ "이대로 적재할까요?" 컨펌.

---

### Phase 4: Apply (적재)

컨펌받은 설계대로 파일을 수정/생성한다.

**적재 규칙:**

| 대상 | 방법 |
|---|---|
| 기존 Skill 업데이트 | Read → Edit (해당 부분만 수정, 구조 유지) |
| 기존 Skill 재생성 | 기존 파일 Read → 참고하면서 Write로 새로 작성 |
| 신규 Skill | mkdir → Write (SKILL.md 생성) |
| CLAUDE.md 규칙 추가 | Read → Edit (적절한 섹션에 추가) |
| Hook 추가 | Read settings.json → Edit (hooks 배열에 병합) |
| Hook 스크립트 | Write → chmod +x |
| memory 파일 | Read → Edit (기존 내용 유지하며 추가) |

**변경 로그 기록:**

모든 생성/수정/삭제 작업을 `~/.claude/memory/harvest-log.md`에 기록한다.
파일이 없으면 새로 생성한다.

로그 형식:
```
## YYYY-MM-DD

### /harvest after
- [생성] ~/.claude/skills/review/SKILL.md — 코드 리뷰 프로세스
- [수정] ~/.claude/skills/deploy/SKILL.md — Phase 2, 3 보강
- [추가] CLAUDE.md — "OOO 시 B 방식 우선" 규칙
- [삭제] ~/.claude/hooks/old-hook.sh — 더 이상 사용 안 함
```

**절대 하지 않는 것:**
- 기존 파일을 Read 없이 Write로 덮어쓰기
- 기존 hooks 배열을 통째로 교체
- 사용자 컨펌 없이 파일 삭제

---

### Phase 5: Verify (검증)

적재한 것이 실제로 동작할지 빠르게 검증한다.

**신규 스킬 검증:**
- SKILL.md frontmatter 유효성: name, description 필수 필드 존재 확인
- 자동 감지 스킬이면: description이 의도한 상황에서 트리거될 만큼 구체적인지 확인
- 파일 경로/참조가 실제로 존재하는지 확인

**기존 스킬 수정 검증:**
- 수정 후 SKILL.md가 문법적으로 깨지지 않았는지 Read로 확인
- frontmatter YAML이 유효한지 확인

**Hook 검증:**
- 스크립트에 실행 권한이 있는지 확인
- settings.json에 등록되었는지 확인
- `bash -n` 문법 체크

**문제 발견 시:**
- 즉시 수정하고 사용자에게 "수정했습니다" 보고
- 수정 불가능한 문제면 사용자에게 알림

---

### Phase 6: Confirm (확인)

적재한 모든 것을 요약한다.

```
=== 적재 완료 ===

수정:
- /deploy → Phase 2, 3 보강

신규:
- /review → 자동 감지 (PR 작업 시 실행)

규칙:
- CLAUDE.md → "OOO 시 B 방식 우선"

검증:
- 모든 파일 정상 확인

다음에 이 작업을 하면:
- /deploy 실행 시 보강된 프로세스로 동작
- PR 관련 작업하면 /review가 자동 실행됨
- Claude가 B 방식을 기본으로 사용
```

---

## 주의사항

- Phase마다 사용자 컨펌 필수
- 기존 파일은 절대 덮어쓰지 않고 병합/보강
- 채굴 시 표면적 변경이 아니라 **왜 바꿨는지** 의도를 파악
- 이미 적재된 내용과 충돌하면 어느 쪽을 따를지 사용자에게 확인
- 적재 범위: 보편적이면 글로벌(~/.claude/), 프로젝트 특화면 프로젝트(.claude/)
- memory 적재 위치 결정:
  1. ~/.claude/CLAUDE.md에 memory 컨벤션이 정의되어 있으면 준수
  2. 없으면 사용자에게 확인. 기본 위치: ~/.claude/memory/lessons.md
  3. 디렉토리/파일이 없으면 자동 생성
- 스킬 작성 시: ALWAYS/NEVER 강제보다 이유 설명. description은 약간 적극적으로 (Claude는 안 쓰는 쪽으로 편향).
- SKILL.md 500줄 초과 시 references/ 디렉토리로 분리 권장
