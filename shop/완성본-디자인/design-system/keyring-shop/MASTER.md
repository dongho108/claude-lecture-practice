# 작은 키링 가게 디자인

## 출처

기본 디자인: Your Next Store 스타일 (https://demo.yournextstore.com, MIT).
모양(배치·Tailwind 클래스)만 따라가고 데이터·문구는 우리 것으로 바꾼다.

## 느낌

흰 바탕에 검정 글씨, 색은 거의 없다. 키링 사진이 주인공이고 여백이 넓다.
버튼은 알약 모양(`rounded-full`), 사진 칸은 크게 둥근 사각형(`rounded-2xl`).
제목은 굵지 않게(`font-medium`) 자간을 살짝 좁힌다(`tracking-tight`).

## 색 (shadcn new-york / neutral)

| 이름 | 라이트 | 다크 | 용도 |
|---|---|---|---|
| background | `oklch(1 0 0)` | `oklch(0.145 0 0)` | 바탕 |
| foreground | `oklch(0.145 0 0)` | `oklch(0.985 0 0)` | 글자 |
| primary | `oklch(0.205 0 0)` | `oklch(0.922 0 0)` | 버튼·링크 |
| primary-foreground | `oklch(0.985 0 0)` | `oklch(0.205 0 0)` | 버튼 글자 |
| secondary / muted | `oklch(0.97 0 0)` | `oklch(0.269 0 0)` | 사진 칸·옅은 바탕 |
| muted-foreground | `oklch(0.52 0 0)` | `oklch(0.708 0 0)` | 보조 글자 |
| border | `oklch(0.922 0 0)` | `oklch(1 0 0 / 10%)` | 테두리 |
| destructive | `oklch(0.577 0.245 27.325)` | `oklch(0.704 0.191 22.216)` | 오류·품절 경고 |

주 색상은 하나(검정에 가까운 회색)뿐이다. 색을 더하고 싶으면 `--primary` 와 `--ring` 만 바꾼다.

## 글꼴

Pretendard 하나로 제목·본문 통일 (한글 지원).
`https://cdn.jsdelivr.net/gh/orioncactus/pretendard/dist/web/static/pretendard.css`

## 모서리

`--radius: 0.625rem`. 버튼 `rounded-full`, 사진 `rounded-2xl`.

## 공통 배치

- 폭: `max-w-7xl mx-auto px-4 sm:px-6 lg:px-8`
- 섹션 위아래 여백: `py-16 sm:py-24`
- 머리글: 위에 붙는 반투명 흰 막대(`sticky backdrop-blur-md`), 왼쪽 가게 이름, 오른쪽 "내 주문"

## 화면별 구성

1. 랜딩: 히어로(큰 제목 + 설명 + 알약 버튼 2개) → 상품 카드 그리드(1·2·3열, `gap-8`, 마우스 올리면 두 번째 사진) → 가게 소개 한 덩어리 → 바닥글
2. 상품 상세: 데스크톱 2열(왼쪽 사진 따라옴, 오른쪽 이름·가격·설명·"바로 구매"), 모바일 위아래. 품절이면 버튼 비활성
3. 결제: 주문 상품 요약 + 받는 사람·연락처·주소 입력 + 결제 버튼
4. 결제 완료 / 내 주문: 완료 안내 + 주문 목록(사진·이름·가격·배송상태)

## 하지 말 것

- 장바구니, 수량 선택, 뉴스레터, 리뷰, 채팅 위젯, 쿠키 동의
- 주 색상 외의 새 색 만들기
- 영문 전용 글꼴
- 직접 CSS 작성 (Tailwind 클래스와 shadcn 컴포넌트만)
