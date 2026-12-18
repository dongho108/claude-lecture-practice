# claude-lecture-practice

클로드 활용 강의 실습 자료입니다.

| 폴더 | 내용 |
|---|---|
| `expense/` | 기본편 준비에서 받는 (주)온결리빙 재무 공유폴더 (2026년 1월부터 9월까지, 7개 팀 팀원별 경비 포함). 폴더 규칙 파일 `CLAUDE.md` 포함 |
| `10월-드라이브/` | 기본편 실습 5. 바탕화면에 받아 각자 구글 드라이브에 올리는 10월 자료 |
| `report-deck/` | 남이 만든 스킬 받아 쓰기 예시 |
| `skills/` | 나만의 AI 오피스로 만든 회사 폴더에 하나씩 더하는 스킬. `humanizer` (AI 티 나는 글 다듬기), `idea` (생각 적기), `learn` (읽은 글 정리해 넣기). `idea` 와 `learn` 은 `my-ai-office` 0.3.0부터 플러그인에 들어 있다 |
| `plugins/` | 클로드 코드와 Codex에서 쓰는 플러그인 모음. 지금은 `my-ai-office` (나만의 AI 오피스: 말로 부서를 만들고, 스킬이 직원이 되어 일하는 모습을 도트 현황판으로 보는 실습. 생각 적기, 읽은 글 넣기, 위키 점검, GitHub에 저장하기도 들어 있다) |
| `shop/` | 실전편(내 쇼핑몰 만들기). `기획서-예시.md` 는 기획이 막힐 때 받는 샘플 기획서, `완성본-디자인/` 은 디자인까지 끝난 예시 가게(작은 키링 가게)라 뒤처졌을 때 받아서 배포부터 이어간다 |

모든 회사, 사람, 숫자는 실습용으로 만든 가상 자료입니다. `shop/` 의 상품 사진은 Unsplash 무료 사진이고 출처는 `shop/완성본-디자인/data/image-sources.md` 에 있습니다.

## 받는 법

바탕화면에 빈 `expense` 폴더를 만들고, 클로드 Code 탭에서 그 폴더를 연 뒤 이렇게 입력합니다. 받기가 끝나면 새 대화를 엽니다.

```
github.com/dongho108/claude-lecture-practice 저장소의 expense 폴더 안 파일을 이 폴더에 받아줘
```

10월 자료는 실습 5에서 바탕화면에 받아 구글 드라이브에 올립니다.

```
github.com/dongho108/claude-lecture-practice 저장소의 10월-드라이브 폴더를 바탕화면에 받아줘
```

실전편에서 기획이 막히면 `myshop` 폴더에서 이렇게 입력합니다.

```
github.com/dongho108/claude-lecture-practice 저장소의 shop/기획서-예시.md 를 docs/기획서.md 로 받아줘
```

디자인 단계에서 뒤처졌으면 바탕화면에 빈 `myshop2` 폴더를 만들어 Code 탭에서 열고 이렇게 입력합니다. 받은 가게로 배포부터 이어갑니다.

```
github.com/dongho108/claude-lecture-practice 저장소의 shop/완성본-디자인 폴더 안 파일을 이 폴더에 받고, 필요한 것도 설치한 다음 이어서 해줘
```

## 스킬 받는 법

회사 폴더를 클로드 Code 탭에서 열고 이렇게 입력합니다. 받기가 끝나면 새 대화를 엽니다.

```
github.com/dongho108/claude-lecture-practice 저장소의 skills/humanizer 폴더를 이 폴더의 .claude/skills/humanizer 로 받아줘
```

`idea` 와 `learn` 은 `my-ai-office` 플러그인(0.3.0부터)에 들어 있어 따로 받지 않아도 됩니다. 플러그인 없이 쓰려면 `humanizer` 두 곳을 `idea` 나 `learn` 으로 바꿔 입력합니다. `humanizer` 는 [blader/humanizer](https://github.com/blader/humanizer)와 [claude-saturi](https://github.com/ahnbu/claude-saturi)를 바탕으로 고친 것이고, 둘 다 MIT 라이선스입니다(`skills/humanizer/LICENSE`).

## 플러그인 설치

클로드 데스크톱 앱만 깔린 컴퓨터라면 Code 탭에 이 문장을 붙여 넣습니다. Git, GitHub 로그인, 플러그인을 클로드가 하나씩 준비합니다(`prepare.md`).

```
내 컴퓨터를 준비해줘. https://raw.githubusercontent.com/dongho108/claude-lecture-practice/main/prepare.md 를 내려받아 읽고, 적힌 순서대로 해줘. 거기 나온 프로그램은 설치해도 돼.
```

직접 설치하려면 클로드 코드에서 이 두 줄을 입력합니다. 이 저장소가 플러그인 마켓플레이스 역할을 해서, 실습 플러그인이 늘어나도 같은 주소로 받습니다.

```
/plugin marketplace add dongho108/claude-lecture-practice
/plugin install my-ai-office@claude-lecture-practice
```

설치 뒤 클로드 코드를 껐다 켜고, 회사로 쓸 폴더에서 `/my-ai-office:setup-company` 를 입력합니다. 자세한 사용법은 `plugins/my-ai-office/README.md` 에 있습니다.

Codex CLI에서는 터미널에서 이렇게 설치합니다. ChatGPT 데스크톱 앱에서 설치하는 순서와 클로드 코드와 다른 점도 같은 README에 있습니다.

```
codex plugin marketplace add dongho108/claude-lecture-practice
codex plugin add my-ai-office@claude-lecture-practice
```

받기가 안 되면 이 페이지 위쪽 **Code** 버튼 → **Download ZIP**으로 통째로 받아 풀어도 됩니다.
