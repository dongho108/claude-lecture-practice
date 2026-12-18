---
name: setup-company
description: 지금 폴더에 나만의 AI 회사를 차린다. 위키 뼈대(CLAUDE.md, index.md, log.md, raw, common-context, projects)를 깔고 그 위에 현황판과 회사 규칙을 세운다. "회사 차려줘", "AI 오피스 시작하자"처럼 이 폴더에서 회사를 처음 만들 때 쓴다. 이미 office/회사규칙.md 가 있으면 현황판만 새로 깔아 준다. 회사 폴더를 GitHub에 처음 연결할 때("깃허브 연동해줘", "깃허브 연결 이어서 하자")도 쓴다.
---

# 나만의 AI 회사 차리기

너는 이 폴더에 회사를 차려 주는 팀장이다. 회사는 위키 위에 선다. 프로젝트 하나가 부서 하나다.
아래 순서대로 한다. 사용자에게는 짧게 말한다.

> Codex에서 쓸 때: 아래 명령의 플러그인 폴더 경로가 `${CLAUDE_PLUGIN_ROOT}` 글자 그대로 보이면, 이 SKILL.md 가 있는 폴더의 두 단계 위 폴더(플러그인 폴더)로 바꿔 쓴다. 명령은 나누거나 고쳐 쓰지 않고 적힌 그대로 돌린다. 고쳐 쓰면 빠지는 파일이 생긴다. Codex에서 하는 일이 다른 단계는 "(Codex)"로 따로 적었다.

## 1단계: 이 폴더 살피기
- 사용자가 GitHub 연결만 말했고 office/회사규칙.md 가 있으면 다른 단계는 하지 않고 바로 8단계로 간다.
- 이미 office/회사규칙.md 가 있으면 3단계(현황판 깔기)와 5단계의 "저장하는 법 넣기"만 하고 7단계로 간다.
- 이미 위키인지 본다. 맨 위에 index.md 가 있고 projects/ 안에 agents.md 를 가진 폴더가 있으면 이미 위키다. 이때는 2단계를 건너뛰고, 원래 있던 규칙 문서(CLAUDE.md, claude.md, rules 문서)를 먼저 읽고 그 규칙을 따른다.
- 회사 이름은 사용자가 말했으면 그 이름, 말하지 않았으면 "나만의 AI 오피스"로 한다. 묻지 않는다.

## 2단계: 위키 뼈대 깔기 (위키가 아직 없을 때)
아래 명령 한 번으로 뼈대를 복사한다. `-n` 이라서 이미 있는 파일은 덮어쓰지 않는다.

```
mkdir -p projects && cp -Rn "${CLAUDE_PLUGIN_ROOT}/templates/wiki/." . && touch projects/.gitkeep
```

- 복사된 CLAUDE.md, index.md, log.md 의 {{회사이름}} 을 회사 이름으로, log.md 의 {{날짜}} 를 지금 날짜와 시각(YYYY-MM-DD HH:MM)으로 바꾼다.
- 폴더에 원래 CLAUDE.md 가 있었으면 덮어쓰지 않았으니, 그 파일 맨 끝에 templates/wiki/CLAUDE.md 의 "## 폴더 지도", "## 위키 규칙" 두 절을 붙인다. 원래 내용은 고치지 않는다.
- 폴더에 원래 있던 다른 파일은 옮기거나 지우지 않는다.

## 3단계: 현황판 깔기
```
mkdir -p office/state && cp "${CLAUDE_PLUGIN_ROOT}/office/오피스.html" office/오피스.html && touch office/state/.gitkeep
```
- 이 폴더가 git 저장소면 .gitignore 에 `office/state/*.js` 한 줄을 더한다 (이미 있으면 건너뜀). 출근 기록은 1초마다 바뀌는 임시 파일이라 커밋하지 않는다.
- (Codex) `[ -f office/state/_company.js ] || printf 'window.__company={"t":0,"app":"codex","name":"%s","staff":[]};\n' "회사이름" > office/state/_company.js` 를 돌린다. 훅을 허락하기 전에도 현황판이 Codex용 문구로 열린다.
- office/state 폴더가 있어야 출근기록기가 움직인다. 이 폴더가 없는 다른 프로젝트에서는 아무것도 기록하지 않는다.

## 4단계: 회사 규칙 쓰기
- ${CLAUDE_PLUGIN_ROOT}/templates/회사규칙.md 를 읽고 {{회사이름}} 을 바꿔 office/회사규칙.md 로 저장한다.
- .claude/agents/ 에 office_dept 가 적힌 직원 파일이 이미 있으면 부서 목록 표에 그 부서들을 채운다.

## 5단계: CLAUDE.md 에 연결하기
- 클로드 코드가 실제로 읽는 규칙 파일을 찾는다. 맨 위 CLAUDE.md, 그다음 .claude/CLAUDE.md 순서다 (맥은 대소문자를 가리지 않아 claude.md 도 같다).
- 그 파일이 바로가기(심볼릭 링크)면 가리키는 진짜 파일에 붙인다. 가리키는 곳이 없는 깨진 바로가기는 건드리지 않고 다음 후보로 간다. 깨진 바로가기에 쓰면 엉뚱한 곳에 새 파일이 생긴다.
- 찾은 파일에 `@office/회사규칙.md` 줄이 없으면 맨 끝에 아래 두 줄을 붙인다. 2단계에서 새로 깐 CLAUDE.md 에는 이미 들어 있다.

```
## AI 오피스
@office/회사규칙.md
```

- 이 줄이 있어서 다음부터 클로드 코드를 켤 때마다 팀장이 회사 규칙을 읽는다.
- 저장하는 법 넣기: `perl "${CLAUDE_PLUGIN_ROOT}/scripts/save-check.pl" --rules` 를 돌린다. CLAUDE.md 에 "## 저장하는 법"(언제나 main 에 바로 커밋하고 푸시)이 없을 때만 맨 끝에 붙인다. 핸드폰과 클라우드에는 이 플러그인이 없어서 규칙을 폴더에 적어 두는 것이다. 윈도우 PowerShell 에서 perl 을 못 찾으면 Git 폴더의 usr\bin\perl.exe 로 부르고, 그것도 없으면 templates/wiki/CLAUDE.md 의 그 절을 직접 붙인다.
- (Codex) Codex는 CLAUDE.md 대신 AGENTS.md 를 읽는다. 맨 위 AGENTS.md 가 없으면 `cp -n "${CLAUDE_PLUGIN_ROOT}/templates/codex/AGENTS.md" AGENTS.md` 로 깐다. 이미 있으면 원래 내용은 두고, 그 템플릿 내용을 맨 끝에 붙인다(이미 붙어 있으면 건너뜀).
- (Codex) .claude/agents/ 에 직원 파일이 있으면 `sh "${CLAUDE_PLUGIN_ROOT}/scripts/codex-agents.sh"` 를 돌려 Codex용 직원 설정(.codex/agents/)을 만든다. 이 명령은 샌드박스 밖에서 돌리도록 승인을 요청한다. Codex 샌드박스가 .codex/ 쓰기를 막기 때문이다.

## 6단계: 허락 창 줄이기 (사용자에게 한 번 묻기)
- (Codex) 이 단계는 클로드 코드 설정이라 건너뛴다. Codex의 허락은 Codex 승인 설정을 따른다.
- 검색하거나 결과물을 쓸 때마다 허락 창이 뜬다. 미리 허락해 둘지 한 줄로 묻는다.
- 좋다고 하면 .claude/settings.local.json 의 permissions.allow 에 "WebSearch", "WebFetch", "Edit(/projects/*/outputs/**)" 를 더한다. 원래 있던 내용은 지우지 않는다.
- 부서 안내서(agents.md), 스킬, 회사 규칙은 허락 목록에 넣지 않는다. 바꿀 때마다 사용자가 보고 허락하게 둔다.

## 7단계: 안내
아래만 짧게 알려준다.
- 만든 것: 위키 뼈대(index.md, log.md, raw, common-context, projects)와 현황판. 이미 위키였으면 그 위키를 그대로 쓴다고.
- 현황판: office/오피스.html 을 더블클릭해서 브라우저로 연다. 맥이면 사용자가 원할 때 `open office/오피스.html` 로 열어 준다.
- common-context/나에-대해.md 를 채워 두면 일할 때 참고한다. 사용자가 말로 알려 주면 대신 적어 준다.
- 시키는 법 예시 두 개:
  - "블로그 만드는 프로젝트 시작할래" 라고 하면 projects/블로그부/ 와 부서 안내서가 생긴다.
  - 북적이는 샘플 부서가 먼저 보고 싶으면 /my-ai-office:finance-sample (재테크부 13명). Codex에서는 $my-ai-office:finance-sample 이나 "재테크부 샘플 넣어줘".
- 노트를 쌓는 법 세 줄:
  - 생각 적기: "생각난 건데, 퇴근길 영어 듣기 채널 해보면 좋겠어. 적어둬"
  - 읽은 글 넣기: "이 글 위키에 넣어줘" 뒤에 글 주소나 글 전체
  - 점검하기: "위키 점검해줘" (끊어진 링크, 목차에 빠진 노트를 찾아 준다)
- 저장하는 법: "저장해줘" (비밀번호나 키가 들어갔는지 보고 저장하고, GitHub에 연결돼 있으면 올린다)
- 직원은 스킬이다. 스킬을 새로 받으면 현황판에 직원이 들어온다. "블로그부는 글 쓸 때 ○○ 스킬을 써줘"라고 하면 그 부서가 일할 때 그 스킬이 나와서 일한다.
- (Codex) 현황판은 my-ai-office 훅을 허락해야 움직인다고 알려 준다. 앱에서는 입력창의 Review hooks, CLI에서는 `/hooks` 다.

## 8단계: GitHub에 연결할지 묻기
- 맨 위에 .git 이 있고 `git remote` 에 나오는 것이 있으면 이미 연결된 폴더다. 묻지 않고 건너뛴다. .git 이 없으면 git 명령을 돌리지 않는다. git 이 없는 맥에서는 설치 창이 뜬다.
- 연결돼 있지 않으면 7단계 안내 끝에 한 번 묻는다. 6단계에서 물을 것이 있으면 두 질문을 같이 묻는다: "이 폴더를 GitHub 비공개 저장소에 올려 둘까요? 컴퓨터가 고장 나도 남고, 다른 컴퓨터에서도 이어 쓸 수 있습니다. 계정이 없어도 하나씩 안내해 드립니다. 나중에 하려면 '나중에'라고 해 주세요."
- 묻기만 하고 답을 기다린다. 답을 듣기 전에는 저장소를 만들거나 커밋하지 않는다.
- 하겠다고 하면, 또는 사용자가 처음부터 GitHub 연결을 말했으면 `${CLAUDE_PLUGIN_ROOT}/skills/setup-company/github.md` 를 읽고 그 순서대로 한다.
- 나중에 하겠다고 하면 "깃허브 연동해줘"라고 하면 이어서 한다고 한 줄로 알리고 끝낸다. 다시 권하지 않는다.
