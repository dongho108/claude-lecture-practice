---
name: receive
description: 핸드폰이나 다른 컴퓨터에서 한 일을 GitHub에서 받아 회사 폴더의 main 에 넣는다. 브랜치로 올라온 것도 찾아 합치고, 다시 올리고, 정리까지 한다. "핸드폰에서 한 거 받아줘", "받아줘", "GitHub에서 받아줘", "다른 컴퓨터에서 한 거 가져와", "합쳐줘", "머지해줘", "PR 합쳐줘"처럼 말할 때 쓴다. 글이나 스킬을 새로 받아 달라는 말에는 쓰지 않는다.
---

# 핸드폰에서 한 것 받기

GitHub에 올라온 일을 받아 회사 폴더의 main 에 넣는다. 사용자는 GitHub 화면을 열지 않는다. 합치기, 올리기, 정리는 클로드가 한다. 풀 리퀘스트를 만들거나 사용자에게 Merge 를 누르라고 하지 않는다.

지킬 것은 save 스킬과 같다: 강제 푸시를 하지 않고, `git reset --hard` 나 `git clean` 처럼 파일이 사라지는 명령을 쓰지 않고, 비밀값을 대화에 옮겨 적지 않는다. office/회사규칙.md 가 없는 폴더면 회사 폴더를 열고 다시 말해 달라고 한다.

> Codex에서 쓸 때: 플러그인 폴더 경로가 `${CLAUDE_PLUGIN_ROOT}` 글자 그대로 보이면, 이 SKILL.md 가 있는 폴더의 두 단계 위 폴더(플러그인 폴더)로 바꿔 쓴다. git 명령은 승인을 요청해서 돌린다.

git 이나 perl 을 못 찾으면 `${CLAUDE_PLUGIN_ROOT}/skills/save/SKILL.md` 의 1단계와 2단계에 적힌 대로 찾는다.

## 1단계: 무엇이 올라왔는지 보기
```
perl "${CLAUDE_PLUGIN_ROOT}/scripts/incoming.pl"
```
- 첫 줄의 `new-on-github` 는 main 에 새로 올라온 커밋 수, `unsaved-files` 는 이 컴퓨터에서 아직 저장하지 않은 파일 수다.
- `branch 이름 OK` 는 핸드폰에서 시킨 일이 브랜치로 올라온 것이다. 합칠 것이다.
- `branch 이름 ASK(까닭)` 은 바로 합치지 않는다. `someone-else` 는 다른 사람이 한 커밋이 있다, `old` 는 일주일이 넘었다, `not-a-claude-branch` 는 클로드가 만든 브랜치가 아니라는 뜻이다. 무엇인지 한 줄로 보여 주고 합칠지 묻는다.
- `already-in-main 이름` 은 이미 main 에 들어간 브랜치다. 받을 것은 없고 4단계에서 정리만 한다.
- `NEXT nothing new` 면 "새로 받을 것이 없습니다."라고 한다. 정리할 것도 없으면 끝낸다.
- `error: no remote` 면 "깃허브 연동해줘"라고 하면 연결한다고 알리고 끝낸다. `error: fetch failed` 면 save 스킬의 "받기나 올리기가 막혔을 때"대로 한다.

합치기 전에 무엇을 합칠지 한 줄씩 보여 준다. 예: "받을 것: 동네 빵집 아이디어 추가 (12월 18일 21:10, 파일 3개)". `OK` 만 있으면 묻지 않고 이어서 한다.

## 2단계: 이 컴퓨터의 일 먼저 저장하기
`unsaved-files` 가 0 이 아니면 save 스킬의 2단계(비밀값 검사)와 3단계(커밋)를 먼저 한다. 올리지는 않는다. 비밀값이 나와 멈췄으면 받는 것도 멈추고 묻는다.

지금 브랜치가 main 이 아니면 `git switch main` 으로 옮긴다. 첫 줄의 `main=` 이 master 면 이 문서의 main 을 모두 master 로 읽는다.

## 3단계: 합치기
1. main 에 새로 올라온 것을 받는다: `git merge --no-edit origin/main`
2. 합칠 브랜치마다 비밀값을 먼저 본다.
```
perl "${CLAUDE_PLUGIN_ROOT}/scripts/save-check.pl" --range origin/main..origin/브랜치이름
```
`STOP` 이면 그 브랜치는 합치지 않고, 파일과 줄 번호를 알리고 묻는다. 이미 GitHub 비공개 저장소에는 올라간 값이니, 진짜 비밀번호나 키면 새것으로 바꾸라고 알려 준다. 사용자가 값을 지우고 합치라고 하면 합친 다음 그 값을 지워 커밋한다. 비밀이 아니라고 하면 그대로 합친다.
3. 하나씩 합친다. 먼저 올라온 것부터 한다.
```
git merge --no-ff -m "핸드폰에서 한 일 합치기: 한 줄 설명" origin/브랜치이름
```
4. 겹쳐서 합쳐지지 않으면(CONFLICT) 바로 멈춘다. `git diff --name-only --diff-filter=U` 로 파일을 적어 두고 양쪽 내용을 읽은 뒤 `git merge --abort` 로 되돌린다. 파일마다 여기서 쓴 내용과 핸드폰에서 쓴 내용을 짧게 보여 주고, 여기 것, 핸드폰 것, 둘 다 가운데 무엇을 쓸지 묻는다. 답을 들은 뒤 다시 합치고 답대로 고쳐 커밋한다.
   - index.md 와 log.md 에 서로 다른 줄을 더해서 겹친 것뿐이면 묻지 않는다. 양쪽 줄을 모두 살리고 log.md 는 시각 순서로 놓는다. 겹침 표시(`<<<<<<<`, `=======`, `>>>>>>>`)가 남지 않았는지 확인하고 커밋한다.

## 4단계: 올리고 정리하기
```
GIT_TERMINAL_PROMPT=0 git -c credential.interactive=false push origin main
```
- PowerShell 에서는 앞줄에 `$env:GIT_TERMINAL_PROMPT=0` 을 쓴다. 막히면 save 스킬의 "받기나 올리기가 막혔을 때"대로 한다.
- 올라간 것을 확인한 다음, main 에 다 들어간 브랜치만 지운다: 방금 합친 브랜치와 `already-in-main` 으로 나온 `claude/` 브랜치. 하나씩 `git merge-base --is-ancestor origin/브랜치이름 origin/main` 이 성공하는지 보고 `git push origin --delete 브랜치이름` 을 한다. 합치지 않은 브랜치는 지우지 않는다. 지우기가 막히면 그대로 둔다. 남아 있어도 문제없다.

## 5단계: 알리기
두세 줄로 말한다: 무엇을 받았는지, 어느 파일인지, main 에 들어가 GitHub에도 올라갔는지. 브랜치 이름이나 git 용어는 꼭 필요할 때만 쓴다. 합치지 않고 둔 것이 있으면 알려 준다.
