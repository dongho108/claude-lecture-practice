# 나만의 AI 오피스

클로드 코드에 내 회사를 차리는 플러그인입니다.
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

## 안심하고 쓰도록
- 직원들은 돈을 쓰거나, 글을 올리거나, 메일을 보내지 않습니다. 초안까지만 만듭니다.
- 재테크부는 사라 팔라는 말을 하지 않고, 숫자마다 날짜와 출처를 답니다.
- 출근기록기는 `/my-ai-office:setup-company` 를 한 폴더에서만 움직입니다. 다른 프로젝트에는 아무것도 남기지 않습니다.
- 직원은 모두 haiku 모델이라 여럿이 동시에 움직여도 가볍습니다.

## 이미 쓰는 위키에 열기
`index.md` 와 `projects/*/agents.md` 가 있는 위키에서 열면 뼈대를 새로 깔지 않고, 그 위키의 규칙을 먼저 따릅니다.
이미 있는 프로젝트를 부서로 쓸 수 있고, 부서 안내서는 그 프로젝트 `agents.md` 끝에 "## AI 부서" 절로 붙습니다.
