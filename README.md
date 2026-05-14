# 러버덕 (RubberDuck)

> 메뉴바에 사는, 말 없이 들어주는 3D 디오라마 친구

러버덕 디버깅 기법(혼잣말하며 스스로 답을 찾는 방법)을 디지털화한 macOS 메뉴바 앱.
입력도 응답도 사운드도 없다 — 그저 캐릭터가 거기 있다.

## 캐릭터
- 🦆 **말랑덕** — 광택 노란 오리
- 🐱 **포포** — 크림+화이트 고양이
- 🐶 **몽구** — 시바견 강아지

## 요구사항
- macOS 14 (Sonoma) 이상
- Xcode 16+ (빌드 시)

## 빌드 / 실행
```bash
open RubberDuck/RubberDuck.xcodeproj
```
Xcode에서 ⌘R.

빌드 후 메뉴바에 캐릭터 실루엣이 등장. 클릭하면 풀바디 컬러 캐릭터가 idle 모션을 보여준다.

## 테스트
```bash
xcodebuild test -project RubberDuck/RubberDuck.xcodeproj -scheme RubberDuck -destination 'platform=macOS'
```

## 디자인 스펙 / 구현 계획
- 디자인: [`docs/superpowers/specs/2026-05-14-rubberduck-design.md`](docs/superpowers/specs/2026-05-14-rubberduck-design.md)
- 구현: [`docs/superpowers/plans/2026-05-14-rubberduck-implementation.md`](docs/superpowers/plans/2026-05-14-rubberduck-implementation.md)

## 라이선스
TBD
