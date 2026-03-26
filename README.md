# harvest-kit

Claude Code용 교훈 수확 킷. 작업 중 발생한 수정/보완 이력을 채굴해서 다음에 처음부터 반영되는 프로세스(Skill, Hook, CLAUDE.md, memory)로 적재한다.

## 포함 내용

### Skills (2개)
| 스킬 | 설명 |
|------|------|
| `/harvest` | 티키타카 이력 → 프로세스 적재. before(작업 전)/after(작업 후) 모드 |
| `/harvest-list` | 현재 자동화 현황 대시보드 (skills/hooks/rules/memory) |

## 설치

```bash
chmod +x install.sh
./install.sh
```

설치 스크립트가 하는 일:
1. `~/.claude/skills/` 디렉토리 생성 (없으면)
2. 파일별 충돌 감지 (같은 이름 → 교체/유지 선택)
3. Skills 2개 설치

## 사용법

### /harvest before (작업 전)
```
/harvest before
→ "캡처 모드 ON. 작업하면서 수정/보완한 것들을 기억하겠습니다."
→ 평소대로 작업
→ /harvest after
```

### /harvest after (작업 후)
```
/harvest after
→ Phase 1: Mine (채굴) — 수정/보완 이력 추출
→ Phase 2: Classify (분류) — 어디에 적재할지 결정
→ Phase 3: Design (설계) — 적재 내용 구체화
→ Phase 4: Apply (적재) — 파일 수정/생성
→ Phase 5: Verify (검증) — 적재한 것 동작 확인
→ Phase 6: Confirm (확인) — 요약 보고
```

> before 없이 after만 단독 사용 가능.

### /harvest-list
```
/harvest-list          # 전체 대시보드
/harvest-list skills   # 스킬만
/harvest-list hooks    # 훅만
/harvest-list rules    # CLAUDE.md 규칙만
/harvest-list memory   # memory know-how만
/harvest-list log      # 최근 변경 로그
```

## 요구사항

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) CLI
- bash 4.0+
- 추가 의존성 없음 (standalone)

## 제거

```bash
rm -rf ~/.claude/skills/{harvest,harvest-list}
```
