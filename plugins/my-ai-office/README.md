# 나만의 AI 오피스

클로드 코드에 내 회사를 차리는 플러그인입니다. OpenAI Codex에서도 쓸 수 있습니다([Codex에서 쓰기](#codex에서-쓰기)).
새 주제를 시키면 회사 안에 새 부서가 생기고, 직원(서브에이전트)이 뽑히고, 도트 그래픽 현황판에 방이 하나 늘어납니다.
한 번만 말하면 팀장(클로드)이 부서와 직원을 골라 일을 나눠 맡깁니다.

## 설치
클로드 코드에서 아래 두 줄을 입력합니다.

```
/plugin marketplace add dongho108/claude-lecture-practice
/plugin install my-ai-office@claude-lecture-practice
```

터미널에서 하려면 `claude plugin marketplace add dongho108/claude-lecture-practice` 다음 `claude plugin install my-ai-office@claude-lecture-practice` 입니다.
설치가 끝나면 클로드 코드를 한 번 껐다 켭니다.

## 시작
회사로 쓸 폴더를 하나 만들고 그 안에서 클로드 코드를 켠 다음 입력합니다.

```
/my-ai-office:setup-company
```

그 폴더에 나의 위키와 회사가 함께 차려집니다.

```
CLAUDE.md          # 진입점 (폴더 지도와 위키 규칙)
index.md           # 목차
log.md             # 변경 기록
raw/               # 원본 자료 (고치지 않음)
common-context/    # 나에 대한 정보
projects/          # 프로젝트 하나 = 부서 하나 (agents.md + outputs/)
office/오피스.html  # 현황판
```

`office/오피스.html` 을 더블클릭해서 브라우저로 열어 두세요. 데모 보기 버튼으로 미리 구경할 수 있습니다.

## 말로 부서 만들기
```
블로그 만드는 프로젝트 시작할래
```
팀장이 `projects/블로그부/` 를 만들고 직원을 뽑습니다. 목차와 변경 기록도 같이 고칩니다. 직원 파일을 만들 때마다 클로드 코드가 허락을 묻는데, 채용 결재라고 생각하고 허락하면 됩니다.
현황판에 새 방이 생기고 직원들이 걸어 들어옵니다.

그 다음부터는 그냥 시키면 됩니다.
```
블로그부, 첫 글 주제 세 개 뽑고 초안 하나 써줘
```

북적이는 샘플 부서가 먼저 보고 싶으면 `/my-ai-office:finance-sample` (재테크부 13명).

## 시냅스 지도 보기
노트가 서로 어떻게 이어져 있는지 3D 지도로 볼 수 있습니다.

```
시냅스 지도 보여줘
```

`office/map/시냅스지도.html` 이 생기고 브라우저로 열립니다. 인터넷 없이도 열리고, 새로 설치할 프로그램은 없습니다(윈도우는 Git for Windows가 있어야 합니다).
노트 앞부분이 들어 있는 파일이라 git에는 올라가지 않게 해 두었습니다. 남에게 보낼 때는 먼저 내용을 확인하세요. 노트가 늘면 "지도 새로 그려줘" 라고 하면 됩니다.

## 안심하고 쓰도록
- 직원들은 돈을 쓰거나, 글을 올리거나, 메일을 보내지 않습니다. 초안까지만 만듭니다.
- 재테크부는 사라 팔라는 말을 하지 않고, 숫자마다 날짜와 출처를 답니다.
- 출근기록기는 `/my-ai-office:setup-company` 를 한 폴더에서만 움직입니다. 다른 프로젝트에는 아무것도 남기지 않습니다.
- 직원은 모두 haiku 모델이라 여럿이 동시에 움직여도 가볍습니다.

## 이미 쓰는 위키에 열기
`index.md` 와 `projects/*/agents.md` 가 있는 위키에서 열면 뼈대를 새로 깔지 않고, 그 위키의 규칙을 먼저 따릅니다.
이미 있는 프로젝트를 부서로 쓸 수 있고, 부서 안내서는 그 프로젝트 `agents.md` 끝에 "## AI 부서" 절로 붙습니다.

## Codex에서 쓰기
ChatGPT 데스크톱 앱에 든 Codex(0.179)와 Codex CLI(0.177)에서 확인했습니다. 같은 저장소, 같은 플러그인 폴더를 그대로 씁니다.

### 앱에서 설치
1. ChatGPT 데스크톱 앱의 Plugins 탭에서 더하기 메뉴를 열고 Add a marketplace 를 고릅니다.
2. Source 에 `dongho108/claude-lecture-practice` 를 넣고 Add marketplace 를 누릅니다.
3. 목록에 나온 my-ai-office 를 설치합니다.

### 터미널에서 설치 (Codex CLI)
```
codex plugin marketplace add dongho108/claude-lecture-practice
codex plugin add my-ai-office@claude-lecture-practice
```

### 시작
1. 회사로 쓸 폴더를 열고 새 대화를 시작합니다. 이 폴더를 믿겠냐고 물으면 믿는다고 답합니다. 믿는 폴더여야 직원 설정(`.codex/agents/`)을 읽습니다.
2. my-ai-office 훅을 허락합니다. 앱에서는 입력창의 Review hooks 에서 Allow all, CLI에서는 `/hooks` 입니다. 허락하지 않으면 현황판이 움직이지 않습니다. 플러그인을 새 버전으로 올리면 한 번 더 허락해야 합니다.
3. "회사 차려줘" 라고 말합니다. `$my-ai-office:setup-company` 를 입력해도 됩니다.

클로드 코드와 같은 위키와 현황판이 깔리고, Codex가 읽는 `AGENTS.md` 가 하나 더 생깁니다. `AGENTS.md` 는 "CLAUDE.md 와 회사 규칙을 읽고 따르라"는 안내만 담고 있어서 규칙은 한 곳에서만 고치면 됩니다.

### 클로드 코드와 다른 점
- 직원 원본은 똑같이 `.claude/agents/<이름>.md` 입니다. Codex는 이 형식을 못 읽어서, 팀장이 직원을 뽑을 때마다 `scripts/codex-agents.sh` 로 `.codex/agents/<이름>.toml` 을 만들어 둡니다. Codex가 `.codex` 폴더를 보호하기 때문에 이때 허락 창이 한 번 뜹니다. 채용 결재라고 생각하고 허락하면 됩니다. 직원을 손으로 고쳤다면 원본 `.md` 를 고치고 "직원 설정 다시 만들어줘" 라고 하면 됩니다.
- 새로 뽑은 직원은 새 대화를 열어야 부를 수 있습니다.
- 직원 모델은 따로 정하지 않고 팀장과 같은 모델을 생각 수준 낮음(low)으로 씁니다. 직원 파일의 `model: haiku` 와 `tools` 줄은 Codex에서 쓰이지 않습니다.
- 허락 창 줄이기(6단계)는 클로드 코드 설정이라 Codex에서는 건너뜁니다. 허락은 Codex 승인 설정을 따릅니다.
- 동시에 일하는 직원은 기본 3명까지입니다. 재테크부 조사팀처럼 8명이 함께 일하는 부서는 3명씩 나눠 일합니다.
- 현황판 문구가 "팀장", "AI 직원들이 지금 하는 일을…"처럼 바뀝니다. 같은 폴더를 두 프로그램에서 번갈아 쓰면 마지막에 쓴 프로그램에 맞춰 보입니다.
- 현황판에서 도구가 실패한 표시(연기)는 나오지 않습니다. Codex는 실패를 따로 알려 주지 않습니다.
- `codex exec` 로 한 번만 실행하면 마지막 "보고 끝" 표시가 빠질 수 있습니다. 실행이 끝나는 순간 Codex가 기록을 끊기 때문입니다.
