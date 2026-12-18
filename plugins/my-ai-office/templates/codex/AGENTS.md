# AGENTS.md (Codex용 안내)

이 폴더의 규칙은 CLAUDE.md 와 office/회사규칙.md 에 있다. 클로드 코드와 Codex가 같은 규칙을 쓴다.
작업을 시작하기 전에 두 파일을 먼저 읽고 그대로 따른다. CLAUDE.md 안의 `@office/회사규칙.md` 줄은 "이 파일도 읽으라"는 뜻이다.

저장은 CLAUDE.md 의 "저장하는 법"대로 main 에 바로 커밋하고 푸시한다. 브랜치나 풀 리퀘스트를 만들지 않는다.

## Codex에서 스킬 쓰기
- 이 폴더는 AI 회사이고 직원은 스킬이다. 부서 안내서(agents.md)의 "쓰는 스킬"에 적힌 스킬은 그 단계에서 안내문(SKILL.md)을 읽고 그대로 따른다.
- 안내문은 스킬 목록에 나온 위치에 있다. 목록에 없으면 이 폴더의 .claude/skills/<이름>/SKILL.md 를 읽는다.

## 직원 명부가 있는 부서
- 안내서에 직원 명부가 있으면 spawn_agent 의 agent_type 에 직원 name(예: news)을 넣어 부른다. 작업 폴더와 할 일은 message 에 적는다. 동시에 3명까지 부르고, 끝나는 대로 다음 직원을 부른다.
- 직원 원본은 .claude/agents/<name>.md 다. 고친 다음에는 `sh <플러그인 폴더>/scripts/codex-agents.sh` 를 승인을 요청해서 돌린다(샌드박스가 .codex/ 쓰기를 막는다). 플러그인 폴더는 my-ai-office 스킬 목록에 나온 SKILL.md 의 두 단계 위 폴더다. 고친 직원은 새 대화부터 불린다.
