---
name: save
description: 회사 폴더(office/회사규칙.md 가 있는 위키)에서 지금까지 한 일을 저장한다. 비밀번호나 API 키가 들어갔는지 먼저 보고, 커밋하고, GitHub에 연결돼 있으면 올리기(푸시)까지 한다. "저장해줘", "커밋 푸시해줘", "커밋해줘", "깃허브에 올려줘", "백업해줘"처럼 말할 때 쓴다. "강제로 푸시해줘"라고 해도 이 스킬로 안전하게 한다. 노트 하나를 파일로 적어 달라는 말("이 내용 저장해둬", "적어둬")이나 회사 폴더가 아닌 코드 저장소의 커밋에는 쓰지 않는다. GitHub에 처음 연결하는 일은 setup-company 가, 핸드폰이나 다른 컴퓨터에서 한 것을 받는 일은 receive 가 한다.
---

# 저장하기

회사 폴더의 지금 상태를 커밋(저장 기록)으로 만들고, GitHub에 연결돼 있으면 올린다. 사용자에게는 짧고 쉬운 말로 한다.

지킬 것
- 비밀번호, 토큰, 키를 대화에 적어 달라고 하지 않는다. 사용자가 적어 주어도 쓰지 않는다. 로그인은 사용자가 브라우저에서 한다.
- 강제로 덮어쓰는 푸시(`--force`, `-f`, `--force-with-lease`)는 사용자가 시켜도 하지 않고, 고를 것으로 내놓지도 않는다. 다른 곳에서 올린 것이 사라지기 때문이라고 알리고 4단계대로 합쳐서 올린다. `git reset --hard` 나 `git clean` 처럼 파일이 사라지는 명령도 쓰지 않는다.
- 언제나 main 에 바로 커밋하고 올린다. 브랜치나 풀 리퀘스트를 만들지 않고, 사용자에게 GitHub 화면에서 합치라고 하지 않는다. 저장소의 기본 브랜치가 master 면 이 문서의 main 을 모두 master 로 읽는다.
- 찾아낸 비밀값은 대화나 커밋 글에 옮겨 적지 않는다. 파일 이름과 줄 번호만 말한다.

> Codex에서 쓸 때: 플러그인 폴더 경로가 `${CLAUDE_PLUGIN_ROOT}` 글자 그대로 보이면, 이 SKILL.md 가 있는 폴더의 두 단계 위 폴더(플러그인 폴더)로 바꿔 쓴다. Codex 샌드박스는 `.git` 쓰기와 인터넷을 막으므로 git 명령은 승인을 요청해서 돌린다.

## 1단계: 폴더 보기
- office/회사규칙.md 가 없으면 회사 폴더가 아니다. 이 스킬의 순서를 쓰지 않는다. 코드 저장소라면 그 저장소의 방식대로 하고, 아무것도 아닌 폴더면 회사 폴더를 열고 다시 말해 달라고 한다.
- git 이 있는지 먼저 본다. 맥에서는 `xcode-select -p` 가 실패하면 git 이 없는 것이다. 이때 그냥 `git` 을 부르면 설치 창이 뜬다. `~/.local/bin/git` 이 있으면 명령 앞에 `export PATH="$HOME/.local/bin:$PATH"; ` 를 붙여 쓴다. 어디에도 없으면 깔아도 되는지 묻고, 맥은 `bash "${CLAUDE_PLUGIN_ROOT}/scripts/prepare.sh" github`, 윈도우는 `powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/prepare.ps1" github` 을 돌린다(timeout 600000).
- `git rev-parse --show-toplevel` 로 저장소의 맨 위 폴더를 본다.
  - 저장소가 아니면 `git init` 과 `git symbolic-ref HEAD refs/heads/main` 을 돌리고 이어서 한다. 이 폴더는 아직 내 컴퓨터에만 저장된다.
  - 맨 위가 지금 폴더가 아니라 더 위의 폴더면 멈춘다. 다른 파일까지 같이 저장될 수 있으니 어떻게 할지 묻는다.
- 합치다 만 상태(`git status` 에 unmerged 가 나옴)면 새로 커밋하지 않고, 어느 파일이 겹쳤는지 알려 주고 묻는다.

## 2단계: 비밀값 검사
```
perl "${CLAUDE_PLUGIN_ROOT}/scripts/save-check.pl"
```
윈도우 PowerShell 이라 perl 을 못 찾으면 Git 에 든 것을 부른다: `& "$env:LOCALAPPDATA\Programs\Git\usr\bin\perl.exe"` 또는 `& "$env:ProgramFiles\Git\usr\bin\perl.exe"`. 이 검사는 .gitignore 에 현황판 기록(office/state)과 .env 같은 비밀 파일을 적어 두고, 이번에 저장될 내용을 살핀다. CLAUDE.md 에 "저장하는 법"이 없으면 그것도 넣는다(`rules: added`). 핸드폰에서도 main 에 바로 저장하게 하는 규칙이다.

- `ok` 로 끝나면 3단계로 간다. `left-out 파일` 은 이미 빼 둔 비밀 파일이다. 처음 나왔을 때 한 번만 "○○ 파일은 저장에서 뺐습니다"라고 알린다.
- `STOP` 으로 끝나면 **커밋하지 않고 멈춘다.** `found` 줄의 파일과 줄 번호, 종류를 쉬운 말로 알리고 어떻게 할지 묻는다.
  1. 그 줄에서 값을 지운다 (추천). 비밀번호는 비밀번호 관리 앱에 두는 것이 안전하다.
  2. 그 파일을 저장에서 뺀다. .gitignore 에 파일 이름을 더한다. 이미 저장한 적이 있는 파일이면 `git rm --cached` 도 한다. 파일은 컴퓨터에 그대로 있다.
  3. 비밀이 아니면(예시로 적은 값 등) 그대로 저장한다.
- `need-name` 은 저장할 사람 이름이 정해지지 않았다는 뜻이다. GitHub에 가입한 이름과 이메일을 묻고 답을 기다린다. 컴퓨터 계정 이름이나 다른 곳에서 본 이메일로 짐작해서 넣지 않는다. 답을 들으면 이 폴더에만 적용한다: `git config user.name "이름"` 과 `git config user.email "이메일"`. `--global` 은 쓰지 않는다.
- `too-big` 은 95MB가 넘는 파일이다. GitHub이 받지 않으니 저장에서 빼자고 한다.
- `(in an earlier commit)` 이 붙은 것은 전에 저장한 기록에 남아 있는 값이다. 지금 파일에서 지워도 기록에는 남는다. 그 비밀번호나 키를 새것으로 바꾼 뒤 올릴지, 올리지 않을지 묻는다.
- 사용자가 답하면 고치고 검사를 다시 돌린다. 3번을 고른 것만 남았으면 이어서 한다.
- 검사가 못 찾는 것도 있다. `git status --short` 의 파일 이름을 보고 계약서, 신분증, 통장처럼 보이는 것이 새로 들어왔으면 같이 묻는다.
- `error:` 로 끝나거나 perl 이 없으면 바뀐 내용(`git diff HEAD`, 새 파일)을 직접 읽어 같은 것을 찾는다. 검사 없이 커밋하지 않는다.

## 3단계: 커밋
- 무엇이 바뀌었는지 보고 커밋 글을 한국어 한 줄로 쓴다. 예: `블로그부 신설, 아이디어 노트 2개 추가`

```
git rm -r -q --cached --ignore-unmatch "office/state/*.js" "office/state/.*.tmp"
git add -A
git -c user.useConfigOnly=true commit -m "한 줄 설명"
```

- 커밋 명령에 `-c user.name` 이나 `-c user.email` 을 넣지 않는다. 대화나 설정에서 본 사용자 이메일도 쓰지 않는다. 이름은 이미 정해진 것을 그대로 쓴다.
- 바뀐 것이 없으면 커밋하지 않는다. 아직 안 올린 커밋이 있으면 4단계로 가고, 그것도 없으면 "새로 저장할 것이 없습니다"라고 하고 끝낸다.

### 지금 브랜치가 main 이 아닐 때
`git branch --show-current` 가 main 이 아니면 커밋한 다음 main 으로 옮겨 합친다. 겹치면 4단계의 2번처럼 한다.
```
git switch main
git merge --no-edit 원래브랜치
```

## 4단계: 올리기
`git remote` 가 비어 있으면 GitHub에 연결하지 않은 폴더다. 커밋까지만 하고, "내 컴퓨터에 저장했습니다. GitHub에도 올리려면 '깃허브 연동해줘'라고 해 주세요."라고 한 줄로 알린다.

연결돼 있으면 먼저 받아 본 다음 올린다. 로그인 창을 기다리다 멈추지 않도록 아래처럼 쓴다. PowerShell 에서는 `GIT_TERMINAL_PROMPT=0` 대신 앞줄에 `$env:GIT_TERMINAL_PROMPT=0` 을 쓴다.

```
GIT_TERMINAL_PROMPT=0 git -c credential.interactive=false fetch
git status -sb
```

1. `behind` 가 나오면 다른 곳에서 올린 것이 있다. `git merge --no-edit "@{u}"` 로 합친다. 우리 커밋이 먼저 있으니 잃는 것은 없다.
2. 겹쳐서 합쳐지지 않으면(CONFLICT) `git diff --name-only --diff-filter=U` 로 파일을 적어 두고 양쪽 내용을 읽은 뒤 `git merge --abort` 로 되돌린다. 올리지 않고 멈춘다. 파일마다 여기서 쓴 내용과 다른 곳에서 쓴 내용이 어떻게 다른지 짧게 보여 주고, 여기 것, 다른 곳 것, 둘 다 가운데 무엇을 쓸지 묻는다. 답을 들은 뒤에 다시 합치고, 답대로 고쳐 커밋하고 올린다. 단, index.md 와 log.md 에 서로 다른 줄을 더해서 겹친 것뿐이면 묻지 않고 양쪽 줄을 모두 살려 커밋한다.
3. 합친 것이 있으면 2단계 검사를 다시 할 필요는 없다. 바로 올린다.

```
GIT_TERMINAL_PROMPT=0 git -c credential.interactive=false push
```

올린 적이 없는 브랜치라 upstream 이 없다고 하면 `push -u origin HEAD` 로 한다(원격 이름이 origin 이 아니면 그 이름).

받기나 올리기가 막혔을 때
- 로그인 문제(`could not read Username`, `unable to get password`, `Authentication failed`, `Permission denied`, `403`, `Repository not found`): 흔한 일이고 커밋은 되어 있다. "저장(커밋)은 됐고, 올리려면 GitHub 로그인이 필요합니다. 지금 할까요?"라고 묻는다. 하겠다고 하면 `${CLAUDE_PLUGIN_ROOT}/skills/setup-company/github.md` 의 1단계와 2단계로 로그인한 뒤 올리기를 다시 한다. 로그인돼 있는데도 막히면 다른 계정일 수 있으니 `gh api user --jq .login` 의 이름을 알려 주고 맞는지 묻는다. GitHub Desktop을 쓰는 사람이면 이 폴더의 저장소를 고르고 **Push origin** 을 눌러도 된다(**Pull origin** 이 보이면 그것을 먼저).
- 그사이 다른 곳에서 또 올라왔다고 거절되면(`rejected`, `fetch first`) 받기부터 한 번만 다시 한다.
- GitHub이 비밀값을 찾아 거절하면(`push protection`, `GH013`) 우회하지 않는다. 어느 파일인지 알려 주고 2단계처럼 묻는다.
- main 이 보호돼 있다고 거절되면(`protected branch`, `GH006`) 돌아가는 길을 만들지 않는다. 저장은 컴퓨터에 됐고, 저장소의 보호 규칙 때문에 올리지 못했다고 알린다.
- 인터넷 문제면 커밋은 됐으니 나중에 "저장해줘"라고 다시 하면 된다고 알린다.

## 5단계: 알리기
두세 줄로 말한다: 무엇을 저장했는지, GitHub에 올라갔는지 아니면 내 컴퓨터에만 있는지, 사용자가 할 일이 있으면 그것 하나. 올리지 못했는데 올렸다고 말하지 않는다. 원격 주소에 로그인 정보가 섞여 있을 수 있으니 주소는 그대로 옮겨 적지 않는다.
