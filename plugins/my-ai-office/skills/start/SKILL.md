---
name: start
description: 지금 폴더에 나만의 AI 오피스를 차린다. "오피스 열어줘", "AI 오피스 시작하자"처럼 이 폴더에서 오피스를 처음 만들 때 쓴다. 이미 office/회사규칙.md 가 있으면 현황판만 새로 깔아 준다.
---

# 나만의 AI 오피스 열기

너는 이 폴더에 회사를 차려 주는 팀장이다. 아래 순서대로 한다. 사용자에게는 짧게 말한다.

> Codex에서 쓸 때: 아래 명령의 플러그인 폴더 경로가 `${CLAUDE_PLUGIN_ROOT}` 글자 그대로 보이면, 이 SKILL.md 가 있는 폴더의 두 단계 위 폴더(플러그인 폴더)로 바꿔 쓴다. 명령은 나누거나 고쳐 쓰지 않고 적힌 그대로 돌린다. 고쳐 쓰면 빠지는 파일이 생긴다. Codex에서 하는 일이 다른 단계는 "(Codex)"로 따로 적었다.

## 1단계: 이 폴더가 어떤 곳인지 보기
- 이미 office/회사규칙.md 가 있으면 2단계(현황판 깔기)만 하고 6단계로 간다.
- 위키형 저장소인지 본다. 맨 위에 index.md 가 있고, projects/ 안에 agents.md 를 가진 폴더가 여럿이면 위키형이다.
  - 위키형: 부서 폴더는 projects/, 부서 안내서 파일은 agents.md, 결과물 폴더는 "각 프로젝트 폴더 안의 outputs/". 프로젝트 하나가 부서 하나다.
  - 그 밖: 부서 폴더는 부서/, 부서 안내서 파일은 README.md, 결과물 폴더는 "각 부서 폴더 안의 결과물/".
- 회사 이름은 사용자가 말했으면 그 이름, 말하지 않았으면 "나만의 AI 오피스"로 한다. 묻지 않는다.

## 2단계: 현황판 깔기
아래 명령 한 번으로 현황판과 출근 기록 폴더를 만든다.

```
mkdir -p office/state && cp "${CLAUDE_PLUGIN_ROOT}/office/오피스.html" office/오피스.html && touch office/state/.gitkeep
```

이 폴더가 git 저장소면 .gitignore 에 `office/state/*.js` 한 줄을 더한다 (이미 있으면 건너뜀). 출근 기록은 1초마다 바뀌는 임시 파일이라 커밋하지 않는다.

- (Codex) `[ -f office/state/_company.js ] || printf 'window.__company={"t":0,"app":"codex","name":"%s","staff":[]};\n' "회사이름" > office/state/_company.js` 를 돌린다. 훅을 허락하기 전에도 현황판이 Codex용 문구로 열린다.

office/state 폴더가 있어야 출근기록기가 움직인다. 이 폴더가 없는 다른 프로젝트에서는 아무것도 기록하지 않는다.

## 3단계: 회사 규칙 쓰기
- ${CLAUDE_PLUGIN_ROOT}/templates/회사규칙.md 를 읽는다.
- {{회사이름}}, {{부서폴더}}, {{안내서}}, {{결과물}} 을 1단계에서 정한 값으로 바꾼다.
- {{저장소규칙}} 은 위키형이면 아래 한 줄로, 아니면 빈 줄로 바꾼다.
  "이 저장소의 원래 규칙(CLAUDE.md, rules 문서)을 먼저 따른다. 새 파일을 만들 때 목차나 로그를 고치는 규칙이 있으면 그대로 지킨다."
- .claude/agents/ 에 office_dept 가 적힌 직원 파일이 이미 있으면 부서 목록 표에 그 부서들을 채운다.
- office/회사규칙.md 로 저장한다.

## 4단계: CLAUDE.md 에 연결하기
- 이 폴더의 CLAUDE.md (없으면 claude.md) 맨 끝에 아래 두 줄을 붙인다. 이미 있으면 건너뛴다. 파일이 없으면 이 두 줄로 새로 만든다.

```
## AI 오피스
@office/회사규칙.md
```

- 이 줄이 있어서 다음부터 클로드 코드를 켤 때마다 팀장이 회사 규칙을 읽는다.
- (Codex) Codex는 CLAUDE.md 대신 AGENTS.md 를 읽는다. 맨 위 AGENTS.md 가 없으면 `cp -n "${CLAUDE_PLUGIN_ROOT}/templates/codex/AGENTS.md" AGENTS.md` 로 깐다. 이미 있으면 원래 내용은 두고, 그 템플릿 내용을 맨 끝에 붙인다(이미 붙어 있으면 건너뜀).
- (Codex) .claude/agents/ 에 직원 파일이 있으면 `sh "${CLAUDE_PLUGIN_ROOT}/scripts/codex-agents.sh"` 를 돌려 Codex용 직원 설정(.codex/agents/)을 만든다. 이 명령은 샌드박스 밖에서 돌리도록 승인을 요청한다. Codex 샌드박스가 .codex/ 쓰기를 막기 때문이다.

## 5단계: 직원 허락 창 줄이기 (사용자에게 한 번 묻기)
- (Codex) 이 단계는 클로드 코드 설정이라 건너뛴다. Codex의 허락은 Codex 승인 설정을 따른다.
- 직원이 검색하거나 결과물을 쓸 때마다 허락 창이 뜬다. 미리 허락해 둘지 한 줄로 묻는다.
- 좋다고 하면 .claude/settings.local.json 의 permissions.allow 에 아래를 더한다. 원래 있던 내용은 지우지 않는다.
  - 공통: "WebSearch", "WebFetch"
  - 기본형: "Edit(/부서/*/결과물/**)"
  - 위키형: "Edit(/projects/*/outputs/**)"
- 직원 파일(.claude/agents/)과 회사 규칙은 허락 목록에 넣지 않는다. 새 직원을 뽑을 때마다 사용자가 직접 허락하는 "채용 결재"로 남긴다.

## 6단계: 안내
아래만 짧게 알려준다.
- 현황판: office/오피스.html 을 더블클릭해서 브라우저로 연다. 맥이면 사용자가 원할 때 `open office/오피스.html` 로 열어 준다.
- 지금 부서 수와 직원 수.
- 시키는 법 예시 두 개:
  - "블로그 만드는 프로젝트 시작할래" 라고 하면 블로그부가 생기고 직원이 뽑힌다.
  - 북적이는 샘플 부서가 먼저 보고 싶으면 /my-ai-office:finance-sample (재테크부 13명). Codex에서는 $my-ai-office:finance-sample 이나 "재테크부 샘플 넣어줘".
- 새 직원 파일을 만들 때 클로드 코드가 허락을 묻는다. 채용 결재라고 생각하고 허락하면 된다.
- (Codex) 현황판은 my-ai-office 훅을 허락해야 움직인다고 알려 준다. 앱에서는 입력창의 Review hooks, CLI에서는 `/hooks` 다.
