---
name: synapse-map
description: 회사 폴더의 노트가 서로 어떻게 이어져 있는지 우주 속 뇌 시냅스처럼 보여 주는 3D 지도(office/map/시냅스지도.html)를 만든다. "시냅스 지도 보여줘", "내 노트 지도 만들어줘", "노트가 어떻게 연결돼 있는지 보고 싶어", "지도 새로 그려줘"처럼 노트 전체를 그림으로 보고 싶을 때 쓴다. 직원이 일하는 모습을 보는 현황판(오피스.html)과는 다르다.
---

# 시냅스 지도 만들기

회사 폴더의 노트(.md)를 점으로, [[링크]]를 선으로 그린 지도를 만들어 브라우저로 연다. 노트는 읽기만 한다. 사용자에게는 짧게 말한다.

> Codex에서 쓸 때: 아래 명령의 플러그인 폴더 경로가 `${CLAUDE_PLUGIN_ROOT}` 글자 그대로 보이면, 이 SKILL.md 가 있는 폴더의 두 단계 위 폴더(플러그인 폴더)로 바꿔 쓴다. 지도를 여는 `open` 은 Codex 샌드박스에서 막히므로 승인을 요청해서 돌린다.

## 1단계: 만들기
office/회사규칙.md 가 없으면 /my-ai-office:setup-company 부터 하라고 안내하고 멈춘다. 있으면 회사 폴더 맨 위에서 돌린다.

```
perl "${CLAUDE_PLUGIN_ROOT}/scripts/synapse-map.pl"
```

- 사용자가 빼 달라는 폴더가 있으면 `--skip 폴더이름` 을 붙인다. 여러 개면 여러 번 붙인다.
- perl 은 맥에 들어 있고, 윈도우에는 Git for Windows 에 같이 들어 있다. python 이나 다른 프로그램을 새로 깔지 않는다.
- 윈도우 PowerShell 이라 perl 을 못 찾으면 Git 에 든 것을 바로 부른다. Git 이 다른 곳에 깔려 있으면 그 폴더의 usr\bin\perl.exe 를 쓴다.

```
& "$env:ProgramFiles\Git\usr\bin\perl.exe" "${CLAUDE_PLUGIN_ROOT}/scripts/synapse-map.pl"
& "$env:LOCALAPPDATA\Programs\Git\usr\bin\perl.exe" "${CLAUDE_PLUGIN_ROOT}/scripts/synapse-map.pl"
```

- 윈도우에 Git for Windows 가 없으면 https://git-scm.com 에서 깔아 달라고 안내하고 멈춘다.

끝나면 `ok notes=노트수 links=연결수 unlinked=연결없는노트수 tags=태그수 skipped=건너뛴파일수` 가 나온다. `error:` 로 시작하면 그 까닭을 쉬운 말로 알려 준다.

## 2단계: 열기
사용자가 보여 달라고 했으면 바로 연다. 열리지 않으면 office/map 폴더의 시냅스지도.html 을 더블클릭하라고 알려 준다.
- 맥: `open "office/map/시냅스지도.html"`
- 윈도우 Git Bash: `start "" "office/map/시냅스지도.html"`
- 윈도우 PowerShell: `Invoke-Item "office/map/시냅스지도.html"`

## 3단계: 안내
아래에서 필요한 것만 짧게 말한다.
- 노트 수와 연결 수.
- 노트를 누르면 이웃 노트로 신호가 퍼지고 내용 앞부분이 나온다. 바탕을 끌면 돌아가고 휠로 확대한다.
- 노트가 열 개도 안 되면 지도가 작은 것이 정상이다. 노트를 더 쓰고 [[링크]]로 이으면 지도도 커진다고 알려 준다. 아직 링크가 거의 없으면 폴더를 네모 점으로 그려 같은 폴더의 노트를 묶어 보여 준다.
- 지도는 만든 때의 모습이다. 노트가 바뀐 뒤에는 "지도 새로 그려줘" 라고 하면 된다.
- skipped 가 0 이 아니면, 이름에 password, secret, token 같은 말이 든 파일이나 폴더는 지도에서 뺐다고 알려 준다.
- 지도를 남에게 보내거나 인터넷에 올리겠다고 할 때만: 노트 제목과 앞부분이 들어 있는 파일이라고 먼저 알려 준다.

office/map/.gitignore 는 지도가 git 에 올라가지 않게 막는 파일이니 지우지 않는다. 지도는 노트가 아니니 목차나 변경 기록에 적지 않는다.
