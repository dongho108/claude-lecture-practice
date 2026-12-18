---
name: finance-sample
description: 샘플 부서인 재테크부(직원 13명)를 오피스에 들인다. "재테크부 샘플 넣어줘", "샘플 부서 보여줘"처럼 사용자가 샘플을 원할 때만 쓴다.
---

# 재테크부 샘플 들이기

매일 아침 재테크 브리핑을 만드는 직원 13명짜리 부서다. 현황판이 북적이는 모습을 보여 주는 시연용이다.

> Codex에서 쓸 때: 아래 명령의 플러그인 폴더 경로가 `${CLAUDE_PLUGIN_ROOT}` 글자 그대로 보이면, 이 SKILL.md 가 있는 폴더의 두 단계 위 폴더(플러그인 폴더)로 바꿔 쓴다.

## 순서
1. office/회사규칙.md 가 없으면 먼저 /my-ai-office:setup-company 를 하라고 안내하고 멈춘다.
2. projects/재테크부/ 가 이미 있으면 덮어쓰지 말고 알려 주고 멈춘다.
3. .claude/agents/ 에 news, kospi, usstock, rates, fx, realestate, commodity, crypto, analyst, checker, writer, designer, secretary 중 같은 이름의 파일이 이미 있는지 본다. 있으면 덮어쓰지 말고 어떤 파일이 겹치는지 알려 주고 멈춘다.
4. 아래처럼 한 번에 복사한다.

```
mkdir -p .claude/agents projects/재테크부/outputs && cp "${CLAUDE_PLUGIN_ROOT}"/templates/재테크부/agents/*.md .claude/agents/ && cp "${CLAUDE_PLUGIN_ROOT}/templates/재테크부/agents.md" projects/재테크부/agents.md && touch projects/재테크부/outputs/.gitkeep
```

   - (Codex) 복사한 다음 `sh "${CLAUDE_PLUGIN_ROOT}/scripts/codex-agents.sh"` 를 돌려 Codex용 직원 설정을 만든다. 이 명령은 샌드박스 밖에서 돌리도록 승인을 요청한다. Codex 샌드박스가 .codex/ 쓰기를 막기 때문이다.
5. office/회사규칙.md 의 부서 목록 표에 한 줄을 더한다: | 재테크부 | projects/재테크부/ | 매일 아침 재테크 브리핑과 재테크 정보 정리 | 13명 |
6. index.md 프로젝트 목록에 `- [[projects/재테크부/agents]] 매일 아침 재테크 브리핑 (샘플 부서, 직원 13명)` 을 더하고, log.md 맨 아래에 `## [YYYY-MM-DD HH:MM] department | 재테크부 신설 (샘플)` 을 덧붙인다. 원래 있던 위키라서 규칙이 따로 있으면 그 규칙을 따른다.
7. 사용자에게 알려준다: 재테크부 13명이 들어왔고, "아침 브리핑 해줘" 라고 하면 13명이 차례로 일한다. 현황판에 새 방이 생긴다. (Codex) 새 직원은 Codex를 다시 켜야(`codex resume --last`) 불린다고 알려 준다.
