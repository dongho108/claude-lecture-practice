# GitHub에 연결하기

회사 폴더를 사용자의 GitHub 비공개 저장소에 올려, 컴퓨터가 고장 나도 남고 다른 컴퓨터에서도 이어 쓸 수 있게 한다. 사용자는 개발자가 아니다. **한 번에 한 단계만** 안내하고, 사용자가 했다고 하면 다음으로 간다.

지킬 것
- 계정 만들기와 로그인은 사용자가 브라우저에서 직접 한다. 비밀번호, 인증 번호, 토큰을 대화에 적어 달라고 하지 않는다.
- 저장소를 GitHub에 만들고 올리는 것도 사용자가 GitHub Desktop 버튼으로 한다. 대신 올리거나 컴퓨터의 로그인 설정을 바꾸지 않는다.
- 저장소는 꼭 비공개(Private)로 한다.
- "나중에 할게"라고 하면 바로 멈춘다. 하던 것은 그대로 두고 "깃허브 연동해줘"라고 하면 이어서 한다고만 알린다.

## 어디까지 했는지 보기
다시 불렀을 때도 여기서 시작한다. 이미 된 단계는 건너뛴다.

- 맥에서는 `xcode-select -p` 가 실패하면 git 이 없는 것이다. 이때 git 명령을 돌리면 설치 창이 뜨니 먼저 알려 준다. git 이 없으면 맥은 터미널에서 `xcode-select --install`, 윈도우는 https://git-scm.com 에서 깔고 클로드를 껐다 켜 달라고 한다.
- `git rev-parse --show-toplevel` 이 더 위의 폴더를 가리키면 멈추고 묻는다. 그 폴더의 저장소에 들어 있는 것이라 따로 올리면 꼬일 수 있다.
- `git remote` 에 나오는 것이 있으면 이미 연결된 폴더다. 1단계부터 3단계까지 건너뛰고 4단계 확인만 한다. GitHub이 아닌 곳에 연결돼 있으면 그렇다고 알리고 끝낸다.
- 커밋이 있고 원격이 없으면 1단계를 했는지만 묻고 2단계의 검사를 다시 한 뒤 3단계로 간다.
- 아무것도 없으면 "GitHub 계정이 있나요? 이 컴퓨터에 GitHub Desktop을 깔고 로그인해 두셨나요?"를 한 번에 묻고 답을 기다린다. 계정과 로그인이 끝났다고 할 때까지 2단계(저장소 만들기, 검사, 커밋)를 먼저 하지 않는다.

## 1단계: 계정과 GitHub Desktop (사용자가 직접)
계정이 없으면
1. https://github.com/signup 을 연다. 이메일로 가입하거나 **Continue with Google** 을 누른다.
2. 메일로 온 확인 번호를 그 화면에 넣는다.

GitHub Desktop이 없으면
1. https://desktop.github.com 에서 받아 설치한다. 명령어 없이 올리고 받는 무료 프로그램이다.
2. 맥은 **GitHub Desktop > Settings > Accounts**, 윈도우는 **File > Options > Accounts** 에서 **Sign Into GitHub.com** 을 누른다.
3. **Continue With Browser** 를 누르면 브라우저가 열린다. 거기서 로그인하고 GitHub Desktop으로 돌아온다.

계정과 Desktop은 따로따로 안내한다. 끝나면 "했어"라고 말해 달라고 한다.

## 2단계: 올릴 준비 (클로드가 한다)
1. 저장소가 아니면 만든다.
```
git init
git symbolic-ref HEAD refs/heads/main
```
이미 저장소면 이 명령은 건너뛴다. 원래 있던 브랜치와 기록을 바꾸지 않는다.

2. 비밀값을 검사한다. 처음 올리는 것이라 `--all` 로 모든 파일과 전에 한 커밋까지 본다.
```
perl "${CLAUDE_PLUGIN_ROOT}/scripts/save-check.pl" --all
```
.gitignore 에 현황판 기록(office/state)과 비밀 파일(.env 등)도 이 명령이 적어 둔다. 결과를 읽는 법과 `STOP` 일 때 할 일은 `${CLAUDE_PLUGIN_ROOT}/skills/save/SKILL.md` 의 2단계와 같다. 찾은 것이 있으면 커밋하지 않고 멈춰서 묻는다.

3. save 스킬의 3단계대로 커밋한다. 이름과 이메일은 검사에서 `need-name` 이 나왔을 때만 묻는다. GitHub Desktop에 로그인하면 보통 정해진다. 커밋 글은 `회사 폴더 첫 저장` 이다. 전에 한 커밋이 있으면 바뀐 내용에 맞게 쓴다.

4. 몇 개의 파일을 저장했고 어떤 파일을 뺐는지 한두 줄로 알린다. "커밋은 지금 상태를 기록으로 저장한 것이고, 아직 내 컴퓨터에만 있습니다"라고 덧붙이고 3단계로 간다.

## 3단계: 비공개로 올리기 (사용자가 직접)
이 폴더의 전체 경로를 알려 주고 아래를 안내한다.
1. GitHub Desktop에서 **File > Add Local Repository** 를 누르고, **Choose...** 로 이 폴더를 고른 뒤 **Add Repository** 를 누른다.
2. 위쪽의 **Publish repository** 를 누른다.
3. 이름(Name)은 `my-office` 처럼 영어로 적는다.
4. **Keep this code private** 가 켜져 있는지 본다. 꺼져 있으면 켠다. 이것이 가장 중요하다.
5. **Publish Repository** 를 누르고, 끝나면 "올렸어"라고 말해 달라고 한다.

## 4단계: 비공개인지 확인하기
1. `git remote` 로 연결됐는지 본다. 비어 있거나 `git status -sb` 에 `origin/main` 같은 원격 이름이 안 보이면 아직 안 올라간 것이니 3단계를 다시 본다.
2. `git remote get-url origin` 의 주소에서 사람과 저장소 이름을 얻어, 로그인하지 않은 상태로 열리는지 본다. 윈도우는 `curl.exe` 와 `-o NUL` 을 쓴다.
```
curl -s -o /dev/null -w "%{http_code}" https://github.com/사람/저장소
```
- 올라간 것이 보이고 `404` 면 남에게는 보이지 않는다. 사용자에게도 github.com 의 저장소 이름 옆에 **Private** 라고 적혀 있는지 봐 달라고 한다.
- `200` 이면 **공개로 올라간 것이다.** 바로 알리고, 저장소의 **Settings** 맨 아래 **Danger Zone** 의 **Change visibility** 에서 Private 로 바꾸게 한다. 바꾼 뒤 다시 확인한다. 비밀번호나 키가 올라갔다면 그 비밀번호와 키도 새것으로 바꾸라고 한다.
- 다른 숫자가 나오면 확인 못 한 것이다. 사용자가 **Private** 표시를 직접 보게 한다.

3. 확인이 끝나면 이렇게 알린다: "연결됐습니다. 앞으로 일을 마치고 '저장해줘'라고 하면 비밀값을 살펴보고 저장합니다. 올리기가 안 되면 GitHub Desktop의 Push origin 을 누르면 됩니다."
