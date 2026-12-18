# GitHub에 연결하기

회사 폴더를 사용자의 GitHub 비공개 저장소에 올려, 컴퓨터가 고장 나도 남고 다른 컴퓨터에서도 이어 쓸 수 있게 한다. 사용자는 개발자가 아니다. 저장소 만들기와 올리기는 클로드가 하고, 가입과 로그인만 사용자가 브라우저에서 한다.

지킬 것
- 비밀번호, 인증 번호, 토큰을 대화에 적어 달라고 하지 않는다. 토큰을 화면에 찍는 명령(`gh auth token`)을 쓰지 않는다.
- 저장소는 꼭 비공개(Private)로 만든다. 공개로 만들어 달라고 해도 위키에는 개인 이야기가 들어간다고 알리고 비공개로 한다.
- 사용자가 시키는 일은 한 번에 하나만 안내하고 기다린다.
- "나중에 할게"라고 하면 바로 멈춘다. 하던 것은 그대로 두고 "깃허브 연동해줘"라고 하면 이어서 한다고만 알린다.

## 1단계: 준비됐는지 보기
다시 불렀을 때도 여기서 시작한다. 이미 된 것은 저절로 건너뛴다. 내려받을 것이 있을 수 있으니 제한 시간(timeout)은 600000 으로 준다.
- 맥: `bash "${CLAUDE_PLUGIN_ROOT}/scripts/prepare.sh" github`
- 윈도우: `powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/prepare.ps1" github`

이 명령은 Git 과 GitHub CLI(gh)가 없으면 깔고 `GIT`, `GH`, `LOGIN` 상태를 알린다.
- `GIT` 이나 `GH` 가 안 되면 한 번 더 돌린다. 또 안 되면 아래 "GitHub Desktop으로 하기"로 한다.
- `LOGIN ok 이름` 이면 "○○ 계정으로 로그인돼 있습니다"라고 알리고 3단계로 간다.
- `LOGIN missing` 이면 2단계로 간다.

방금 깐 프로그램은 이 대화에서 이름만으로는 안 불릴 수 있다. `git` 이나 `gh` 를 못 찾으면 맥은 명령 앞에 `export PATH="$HOME/.local/bin:$PATH"; ` 를, 윈도우는 클로드를 껐다 켠 뒤 이어서 하자고 한다.

## 2단계: 계정과 로그인 (사용자가 브라우저에서)
1. "GitHub 계정이 있으신가요?"라고 묻고 기다린다. 없으면 가입 화면을 열어 준다(맥 `open https://github.com/signup`, 윈도우 `Start-Process https://github.com/signup`). **Continue with Google** 이나 이메일로 가입하고, 메일로 온 확인 번호는 그 화면에 넣고, 끝나면 "만들었어"라고 말해 달라고 한다.
2. 1단계의 명령에서 `github` 를 `login` 으로 바꿔 돌린다. 몇 초면 끝나니 뒤로 돌리지 않는다. 브라우저가 열리고 `CODE` 줄에 여덟 자리 코드가 나온다. 바로 코드를 보여 주고 멈춘다: 로그인한 뒤 **Continue**, 코드 넣고 **Continue**, 초록색 **Authorize github** 를 누르고 "했어"라고 말해 달라고 한다. 화면이 안 열렸으면 https://github.com/login/device 다. 코드는 복사해 두었으니 붙여 넣어도 된다.
3. "했어"라고 하면 1단계의 명령을 다시 돌린다. `LOGIN waiting` 이면 같은 코드를 다시 보여 준다. `LOGIN missing` 이면 `login` 을 다시 돌려 새 코드를 준다.

## 3단계: 첫 저장 (클로드가 한다)
1. `git rev-parse --show-toplevel` 이 더 위의 폴더를 가리키면 멈추고 묻는다. 그 폴더의 저장소에 들어 있는 것이라 따로 올리면 꼬일 수 있다.
2. `git remote` 에 나오는 것이 있으면 이미 연결된 폴더다. 5단계 확인만 한다. GitHub이 아닌 곳에 연결돼 있으면 그렇다고 알리고 끝낸다.
3. 저장소가 아니면 만든다. 이미 저장소면 원래 있던 브랜치와 기록을 바꾸지 않는다.
```
git init
git symbolic-ref HEAD refs/heads/main
```
4. 비밀값을 검사한다. 처음 올리는 것이라 `--all` 로 모든 파일과 전에 한 커밋까지 본다. .gitignore 에 현황판 기록(office/state)과 비밀 파일(.env 등)도 이 명령이 적어 둔다.
```
perl "${CLAUDE_PLUGIN_ROOT}/scripts/save-check.pl" --all
```
결과를 읽는 법과 `STOP` 일 때 할 일은 `${CLAUDE_PLUGIN_ROOT}/skills/save/SKILL.md` 의 2단계와 같다. 찾은 것이 있으면 커밋하지 않고 멈춰서 묻는다.
5. save 스킬의 3단계대로 커밋한다. 커밋 글은 `회사 폴더 첫 저장` 이다. 전에 한 커밋이 있으면 바뀐 내용에 맞게 쓴다.

## 4단계: 비공개로 올리기 (클로드가 한다)
저장소 이름은 `my-office` 로 한다. 사용자가 영어 이름을 말했으면 그 이름으로 한다. 사용자가 이미 연결하겠다고 했으니 다시 묻지 않는다.

```
gh repo create my-office --private --source . --remote origin --push
```

- 같은 이름이 이미 있다고 하면(`already exists`) 그 저장소에 올리지 않는다. `my-office-2` 처럼 다른 이름으로 만든다.
- 저장소는 만들어졌는데 올리기만 실패했으면 다시 만들지 않는다. `git remote` 를 보고 `git push -u origin HEAD` 를 한다.
- `--public` 이나 강제 푸시는 쓰지 않는다.

## 5단계: 비공개인지 확인하기
```
gh repo view --json nameWithOwner,visibility,url --jq '.nameWithOwner + " " + .visibility + " " + .url'
git status -sb
```
- `PRIVATE` 이고 `origin/main` 이 보이면 됐다. "○○ 저장소에 비공개로 올렸습니다. 나만 볼 수 있습니다."라고 주소와 함께 알린다.
- `PUBLIC` 이면 바로 알리고, 비공개로 바꿔도 되는지 묻는다. 좋다고 하면 `gh repo edit --visibility private --accept-visibility-change-consequences` 로 바꾸고 다시 확인한다. 비밀번호나 키가 올라갔다면 그것도 새것으로 바꾸라고 한다.
- gh 로 확인할 수 없으면 로그인하지 않은 상태로 열리는지 본다. 윈도우는 `curl.exe` 와 `-o NUL` 을 쓴다. `404` 면 남에게 보이지 않고, `200` 이면 공개다.
```
curl -s -o /dev/null -w "%{http_code}" https://github.com/사람/저장소
```

마지막에 "앞으로 일을 마치고 '저장해줘'라고 하면 비밀값을 살펴보고 GitHub에 올립니다. 핸드폰에서 시킨 일은 '핸드폰에서 한 거 받아줘'라고 하면 가져옵니다."라고 알린다.

## GitHub Desktop으로 하기 (위 방법이 안 될 때만)
1. https://desktop.github.com 에서 받아 설치한다. 맥은 **GitHub Desktop > Settings > Accounts**, 윈도우는 **File > Options > Accounts** 에서 **Sign Into GitHub.com**, **Continue With Browser** 를 눌러 로그인한다.
2. git 이 되면 3단계까지 클로드가 한다. git 이 안 되면 여기서 멈추고 강사에게 물어보라고 한다.
3. 이 폴더의 경로를 알려 주고 **File > Add Local Repository > Choose... > Add Repository** 를 누르게 한다.
4. **Publish repository** 를 누르고, 이름을 영어로 적고, **Keep this code private** 가 켜져 있는지 본 다음 **Publish Repository** 를 누르게 한다.
5. "올렸어"라고 하면 5단계의 `curl` 확인을 하고, github.com 의 저장소 이름 옆에 **Private** 라고 적혀 있는지 봐 달라고 한다.
