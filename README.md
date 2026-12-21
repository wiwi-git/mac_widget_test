# PhotoFrameWidget

메인 앱에서 고른 이미지를 macOS 데스크탑 위젯에 꽉 차게 보여주는 앱.

- 앱: `PhotoFrameWidget` (dev.duse.PhotoFrameWidget)
- 위젯: `PhotoFrameWidgetExtension` (dev.duse.PhotoFrameWidget.Widget)
- 공유 코드: `Shared/` (App Group `group.dev.duse.PhotoFrameWidget`)

## 사용법

1. 앱에서 **사진 추가**로 보관함에 사진을 넣는다 (여러 장 가능, 우클릭으로 이름 변경·삭제).
2. 데스크탑에 Photo Frame 위젯을 추가한다.
3. 위젯 우클릭 → **위젯 편집** → **사진**에서 보여줄 사진을 고른다. 위젯마다 다른 사진을 지정할 수 있다.
   - 고르지 않으면 가장 최근에 추가한 사진을 보여준다.

## 개발 기록

이 프로젝트는 아래 블로그 글의 테스트 프로젝트(`DesktopWidgetTest`, `old.zip`에 보관)에서 시작했습니다.

- 맥os 위젯 만들기 테스트 : https://wiwi-pe.tistory.com/269
- 맥os 위젯 만들기 - 2 : https://wiwi-pe.tistory.com/272
