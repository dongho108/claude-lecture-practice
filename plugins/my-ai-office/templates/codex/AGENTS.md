# AGENTS.md (Codex용 안내)

이 폴더의 규칙은 CLAUDE.md 와 office/회사규칙.md 에 있다. 클로드 코드와 Codex가 같은 규칙을 쓴다.
작업을 시작하기 전에 두 파일을 먼저 읽고 그대로 따른다. CLAUDE.md 안의 `@office/회사규칙.md` 줄은 "이 파일도 읽으라"는 뜻이다.

## Codex에서 직원 부르기
- 이 폴더는 AI 회사다. 회사 규칙에 따라 조사와 만들기는 직원(sub-agent)에게 나눠 맡긴다. 서로 기다릴 필요가 없는 직원은 동시에 부른다.
- 직원을 부를 때는 spawn_agent 의 agent_type 에 직원 name(예: news, blog-writer)을 넣는다. 작업 폴더와 할 일은 message 에 적는다.
- 동시에 일하는 직원은 기본 3명까지다. 안내서에 더 많은 직원을 동시에 부르라고 적혀 있으면 3명씩 나눠 부르고, 끝나는 대로 다음 직원을 부른다.
- 직원 원본은 .claude/agents/<name>.md 다. Codex용 설정 .codex/agents/<name>.toml 은 이 원본에서 만들어진다. 직원 파일을 새로 쓰거나 고친 다음에는 `sh <플러그인 폴더>/scripts/codex-agents.sh` 를 돌린다. Codex 샌드박스가 .codex/ 쓰기를 막으므로 승인을 요청해서 돌린다. 플러그인 폴더는 my-ai-office 스킬 목록에 나온 SKILL.md 의 두 단계 위 폴더다.
- 새로 뽑은 직원은 Codex를 다시 켜야(`codex resume --last`) agent_type 으로 부를 수 있다.
