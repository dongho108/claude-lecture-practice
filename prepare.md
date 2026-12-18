# 내 컴퓨터 준비하기

클로드가 읽고 따라 하는 순서다. 사용자는 개발자가 아니고, 이 문서를 준비해 달라고 직접 부탁했다.
끝나면 이 컴퓨터에 Git, GitHub 로그인, my-ai-office 플러그인이 준비된다. 여러 번 해도 안전하고, 이미 된 것은 저절로 건너뛴다.

## 지킬 것
- 아래 스크립트가 할 일을 다른 방법으로 하지 않는다. 맥에서 `git` 이나 `python3` 을 그냥 부르면 설치 창이 뜨니 직접 부르지 않는다. brew, winget, `xcode-select --install` 도 쓰지 않는다.
- 비밀번호, 메일로 온 인증 번호, 토큰을 대화에 적어 달라고 하지 않는다. 사용자가 적어 주어도 쓰지 않는다. 토큰을 화면에 찍는 명령(`gh auth token`, `gh auth status --show-token`)을 쓰지 않는다.
- GitHub 계정은 사용자가 직접 만든다. 대신 만들지 않는다.
- 사용자에게는 한 번에 한 가지만, 짧고 쉬운 말로 시킨다. 영어 로그나 명령어를 그대로 보여 주지 않는다.

## 1단계: 설치 (클로드가 한다)
먼저 이렇게 말한다: "필요한 프로그램을 확인하고 없는 것만 설치하겠습니다. 1분에서 5분쯤 걸립니다. 허락 창이 뜨면 허락해 주세요."

그다음 컴퓨터에 맞는 명령을 그대로 돌린다. 내려받는 데 시간이 걸리니 제한 시간(timeout)은 600000 으로 준다.

맥:
```
mkdir -p ~/.cache/my-ai-office && curl -fsSL -o ~/.cache/my-ai-office/prepare.sh https://raw.githubusercontent.com/dongho108/claude-lecture-practice/main/plugins/my-ai-office/scripts/prepare.sh && bash ~/.cache/my-ai-office/prepare.sh
```

윈도우 (PowerShell 도구로 돌린다):
```
$d = "$env:LOCALAPPDATA\my-ai-office"; New-Item -ItemType Directory -Force $d | Out-Null; Invoke-WebRequest -UseBasicParsing https://raw.githubusercontent.com/dongho108/claude-lecture-practice/main/plugins/my-ai-office/scripts/prepare.ps1 -OutFile "$d\prepare.ps1"; powershell -NoProfile -ExecutionPolicy Bypass -File "$d\prepare.ps1"
```

스크립트는 `GIT`, `GH`, `LOGIN`, `PLUGIN` 줄로 상태를 알리고 마지막 `NEXT` 줄로 다음 할 일을 알린다.
- `ok` 는 됐다는 뜻이다. `missing` 이나 `fail` 이 있으면 같은 명령을 한 번만 더 돌린다. 또 안 되면 무엇이 안 됐는지 쉬운 말로 알리고 강사를 불러 달라고 한다. 다른 설치 방법을 지어내지 않는다.
- `LOGIN ok` 면 4단계로 간다. `LOGIN waiting` 이면 3단계처럼 코드를 보여 준다. `LOGIN missing` 이면 2단계로 간다.

## 2단계: GitHub 계정 (사용자가 한다)
"GitHub 계정이 있으신가요?"라고만 묻고 답을 기다린다.

- 있다고 하면 3단계로 간다.
- 없다고 하면 가입 화면을 열어 준다. 맥은 `open https://github.com/signup`, 윈도우는 `Start-Process https://github.com/signup` 이다. 그리고 이렇게 안내하고 기다린다.
  1. **Continue with Google** 을 누르거나 이메일, 비밀번호, 사용자 이름(영어)을 채운다.
  2. 메일로 온 확인 번호를 그 화면에 넣는다. 대화에는 적지 않는다.
  3. 다 되면 "만들었어"라고 말한다.

## 3단계: GitHub 로그인 (사용자가 브라우저에서 한다)
1단계에서 받은 스크립트를 `login` 을 붙여 돌린다. 몇 초면 끝나니 뒤로(백그라운드) 돌리지 않는다.
- 맥: `bash ~/.cache/my-ai-office/prepare.sh login`
- 윈도우: `powershell -NoProfile -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\my-ai-office\prepare.ps1" login`

브라우저가 저절로 열리고 `CODE` 줄에 여덟 자리 코드가 나온다. **다른 일을 하지 말고 바로** 이렇게 알리고 멈춘다.

> 브라우저에 GitHub 화면이 열렸습니다. 안 열렸으면 https://github.com/login/device 를 열어 주세요.
> 1. 로그인 화면이 나오면 로그인하고 **Continue** 를 누릅니다.
> 2. 확인 코드 **(CODE 줄의 코드)** 를 넣고 **Continue** 를 누릅니다. 코드는 복사해 두었으니 붙여 넣어도 됩니다.
> 3. 초록색 **Authorize github** 를 누릅니다. 비밀번호를 한 번 더 물으면 그 화면에 넣습니다.
> 4. "Congratulations" 화면이 나오면 여기로 돌아와 "했어"라고 말해 주세요.

이 코드는 비밀번호가 아니고 15분 동안 한 번만 쓰는 번호라 대화에 보여 줘도 된다.

"했어"라고 하면 1단계의 스크립트를 붙인 것 없이 다시 돌린다. 이미 받은 파일을 쓴다(맥 `bash ~/.cache/my-ai-office/prepare.sh`, 윈도우도 같은 방법).
- `LOGIN ok 이름` 이면 4단계로 간다.
- `LOGIN waiting` 이면 아직 승인 전이다. 같은 코드를 다시 보여 주고 어느 화면이 보이는지 묻는다.
- `LOGIN missing` 이면 코드가 끝난 것이다. `login` 을 다시 돌려 새 코드를 보여 준다.

## 4단계: 결과 보여 주기
스크립트를 마지막으로 돌린 결과를 보고 표로 보여 준다. 짐작으로 채우지 않는다.

| 준비할 것 | 상태 |
|---|---|
| Git | 됨 (버전) |
| GitHub 로그인 | 됨 (계정 이름) |
| my-ai-office 플러그인 | 됨 (버전) |

모두 됐으면 이렇게 끝낸다. 이 대화에서는 회사를 차리지 않는다. 방금 깐 것은 클로드를 다시 켜야 보인다.

> 준비가 끝났습니다. 클로드를 **완전히 껐다가**(맥은 Command+Q, 윈도우는 작업 표시줄 오른쪽 아래 아이콘에서 Quit) 다시 켜고, 회사로 쓸 폴더를 열어 새 대화에 이렇게 입력해 주세요.
>
> 회사 차려줘

안 된 것이 있으면 표에 "안 됨"이라고 적고, 같은 문장을 다시 붙여 넣으면 이어서 한다고 알린다.
