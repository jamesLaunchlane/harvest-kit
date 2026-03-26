# /automate — 티키타카 이력을 프로세스로 적재하는 스킬

## 이게 뭔가?

Claude Code로 작업하다 보면 티키타카(수정, 보완, 방향 전환)가 발생한다.
`/automate`는 그 티키타카 이력을 채굴해서, 다음에 같은 작업을 하면 **처음부터 보완된 상태로 실행**되도록 Skill/Hook/CLAUDE.md/memory에 적재한다.

## 핵심 아이디어

```
1회차: 작업 → 수정 → 수정 → 수정 → 완료 (삽질 포함)
                    │
              /automate after
                    │
                    ▼
            교훈을 Skill/Hook/규칙에 적재
                    │
                    ▼
2회차: 작업 → 완료 (삽질 없음, 처음부터 보완된 프로세스)
```

## 두 가지 사용 시점

### Before — 작업 시작 전

```
/automate before
```

"이 작업은 나중에 또 할 거야. 지금부터 하는 거 기억해."
→ 캡처 모드 ON → 작업 진행 → 끝나면 `/automate after`

### After — 작업 끝난 후

```
/automate after
```

"방금 티키타카한 거 다 모아서 다음엔 한번에 되게 만들어."
→ 대화 이력 채굴 → 분류 → 설계 → 적재

`before` 없이 `after`만 써도 된다. 대화 이력이 있으면 채굴 가능.

## After 모드 실행 흐름 (5 Phase)

### Phase 1: Mine (채굴)

대화 이력에서 수정/보완/깨달음을 찾아낸다.

**채굴 대상:**
- 사용자가 "아니 그게 아니라"로 수정한 것
- Claude가 틀렸다가 고친 것
- 방향이 바뀐 것
- 시행착오 끝에 정해진 패턴
- 반복 강조된 선호사항
- 처음부터 알았으면 삽질 안 했을 정보

→ 리스트로 정리 → 사용자 컨펌

### Phase 2: Classify (분류)

각 교훈을 어디에 적재할지 + 기존에 관련된 것이 있는지 분류.

**적재 위치 판단:**
- 프로세스 단계/순서 → **Skill**
- 기계적 자동 실행 → **Hook**
- 배경 규칙/선호 → **CLAUDE.md** 또는 **memory**

**기존 파일 탐색:**
- 기존 Skill이 있으면 → 수정 (새로 안 만듦)
- 없으면 → 신규 생성

→ 분류 테이블 → 사용자 컨펌

### Phase 3: Design (설계)

세 가지 판단 포인트:

**3a. 기존 Skill 업데이트 vs 재생성**
기존 Skill을 수정해야 할 때:
- 업데이트 (변경 부분만 수정)
- 제거 후 재생성 (구조가 너무 달라졌을 때)
- 별도 스킬 분리 (기존 것은 두고 새로 추가)

**3b. 트리거 방식**
새 Skill을 만들 때:
- 수동 전용 (`/명령어`로 직접 호출)
- 자동 감지 (Claude가 관련 작업 감지 시 자동 실행)
- 둘 다

**3c. Hook 전환 제안**
"매번 예외 없이 + 판단 불필요 + 기계적"이면 Hook 제안

→ 설계안 → 사용자 컨펌

### Phase 4: Apply (적재)

컨펌받은 설계대로 파일 수정/생성.
기존 파일은 Read 후 Edit (덮어쓰기 안 함).

### Phase 5: Confirm (확인)

적재 결과 요약 + 다음에 이 작업하면 어떻게 달라지는지 안내.

## 적재 가능한 위치들

| 위치 | 용도 | 스코프 |
|---|---|---|
| `~/.claude/skills/이름/SKILL.md` | 커맨드형 프로세스 | 글로벌 |
| `.claude/skills/이름/SKILL.md` | 커맨드형 프로세스 | 프로젝트 |
| `~/.claude/CLAUDE.md` | 상시 규칙 | 글로벌 |
| `.claude/CLAUDE.md` 또는 `CLAUDE.md` | 상시 규칙 | 프로젝트 |
| `~/.claude/settings.json` → hooks | 자동 실행 | 글로벌 |
| `.claude/settings.json` → hooks | 자동 실행 | 프로젝트 |
| `~/.claude/memory/*.md` | 영역별 know-how | 글로벌 |

## 파일 구조

```
~/.claude/skills/automate/
├── SKILL.md          ← Claude에게 주는 지시서 (핵심)
├── README.md         ← 이 파일 (사람이 읽는 설명)
└── visualize.html    ← 시각화 (브라우저에서 열기)
```

## Wizard Contribute

로컬 테스트 후 wizard 플러그인에 기여할 때:
1. `wizard-{domain}/skills/automate/`로 이동
2. SKILL.md frontmatter에 `license` 필드 추가
3. 상위 `.claude-plugin/plugin.json` 매니페스트에 등록
