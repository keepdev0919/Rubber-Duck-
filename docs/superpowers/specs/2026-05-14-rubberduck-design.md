# 러버덕 (RubberDuck) — 디자인 스펙

**작성일:** 2026-05-14
**플랫폼:** macOS 14+ (Sonoma 이상)
**상태:** Design 확정, 구현 대기

---

## 1. 컨셉 한 줄

> **"메뉴바에 사는, 말 없이 들어주는 3D 디오라마 친구."**

러버덕 디버깅 기법(혼잣말로 설명하면서 스스로 해답을 찾는 방법)을 디지털화한 macOS 메뉴바 앱. **입력 없음, AI 응답 없음, 사운드 없음** — 그저 캐릭터가 존재하며 가끔 미세하게 움직일 뿐이다. 사용자는 마음속으로 혼잣말을 정리한다.

---

## 2. 핵심 사용 흐름

```
1. 앱 시작 (메뉴바에 단색 실루엣 아이콘 상주, Dock에는 안 보임)
2. 클릭 → 팝오버 등장 (300 × 360 pt)
3. 팝오버 안에 풀바디 컬러 캐릭터가 idle 모션 (느릿느릿)
4. 사용자는 마음속으로 혼잣말. 캐릭터는 가끔 깜빡이고 갸웃거림.
5. 팝오버 바깥 클릭 또는 ESC → 팝오버 닫힘
6. 메뉴바 아이콘은 항상 자리 지킴
```

---

## 3. 캐릭터 (MVP 3종 확정)

| ID | 이름 | 캐릭터 | 시그니처 색 (디오라마 베이스) |
|----|------|--------|--------------------------|
| `duck` | **말랑덕** | 광택 노란 오리 (Pop Mart 스타일 3D) | 민트 |
| `cat`  | **포포**   | 크림+화이트 털 고양이 | 핑크 |
| `dog`  | **몽구**   | 크림+탄 시바견 강아지 | 스카이 블루 |

- 비주얼 스타일: 3D 디오라마, 광택/털 차이로 개성 부여, Pop Mart designer-toy 결
- 베이스 원본: `assets/concepts/{duck,cat,dog}.png` (1024×1024)
- 누끼 처리본: `assets/cutouts/{duck,cat,dog}.png` (rembg 처리, 투명 배경 PNG)

---

## 4. 화면 구성

### 4-1. 메뉴바 아이콘

- **단색 템플릿 이미지** (macOS template image — 라이트/다크 모드 자동 대응)
- 선택된 캐릭터의 실루엣 (`duck-icon.pdf` 또는 SVG)
- 22pt 영역에 맞게 단순화된 형태 (디테일 X)
- 클릭 시 팝오버 토글

### 4-2. 팝오버

- 크기: **300 × 360 pt**
- 스타일: macOS 표준 `NSPopover` (transient behavior)
- 외부 클릭 / `Esc` 키 / 메뉴바 아이콘 재클릭 → 닫힘

```
┌─────────────────────────────────────┐
│                                      │   ← 상단 패딩 24pt
│            🦆                        │
│        (캐릭터 풀바디)                  │   ← idle 모션
│        ~ 220pt 정사각형                │
│                                      │
│  ┌─────────────────────────────┐    │
│  │  말랑덕   포포    몽구          │    │   ← 캐릭터 전환 (소형 썸네일)
│  └─────────────────────────────┘    │
│                              ⚙       │   ← 설정 (자동시작 토글, 종료)
└─────────────────────────────────────┘
```

### 4-3. 캐릭터 전환

- 하단 썸네일 (40×40pt) × 3개 — 풀바디 `base.png`의 축소 표시
- 선택된 캐릭터에 강조 외곽선 (해당 캐릭터 시그니처 색)
- 탭 시 메인 캐릭터 교체 (0.3s 크로스페이드)
- 메뉴바 아이콘도 동시에 해당 캐릭터 실루엣으로 즉시 교체 (페이드 없음)
- 선택은 `UserDefaults`에 영구 저장

### 4-4. 설정 메뉴

오른쪽 하단 ⚙ 버튼 → 작은 메뉴 표시:
- ☑ macOS 로그인 시 자동 시작
- ─────
- 러버덕 종료

---

## 5. 모션 시스템

### 5-1. 필요한 캐릭터 에셋 (캐릭터당 3장)

| 파일 | 용도 |
|------|------|
| `{character}-base.png` | 기본 idle 포즈 (✅ 이미 있음, 누끼 완료) |
| `{character}-eyes-closed.png` | 눈 깜빡임용 (200ms 표시 후 base로 복귀) |
| `{character}-mouth-open.png` | 하품용 (입 벌린 상태) |

→ 총 9장 필요 (현재 3장 보유, 6장 추가 생성 필요 — 구현 단계에서 처리)

### 5-2. Idle 모션 5종

SwiftUI 애니메이션으로 구현. 외부 라이브러리 없음.

| 모션 | 트리거 | 구현 방식 | 지속 시간 |
|------|--------|---------|---------|
| **숨쉬기** | 항상 (loop) | `scaleEffect(1.0 ↔ 1.02)` | 3.0s 주기, ease-in-out |
| **깜빡임** | 5~10초 무작위 | `base.png` ↔ `eyes-closed.png` 크로스페이드 | 200ms |
| **갸웃** | 10~15초 무작위 | `rotationEffect(±8°)` | 1.0s, spring |
| **끄덕임** | 20~40초 무작위 | `offset(y: 0 → -6 → 0)` 2회 반복 | 0.8s |
| **하품** | 50~90초 무작위 | `base.png` → `mouth-open.png` + `scaleEffect(1.05)` → base | 1.2s |

### 5-3. 모션 스케줄러

- `MotionScheduler` 클래스
- 각 모션마다 독립적인 `Timer` 또는 `Task.sleep` 기반
- **다른 종류는 동시 발화 가능** — SwiftUI transform이 자연스럽게 합성됨 (예: 숨쉬기의 scale + 갸웃의 rotation)
- **같은 종류는 순차 처리** — 갸웃 중에 또 갸웃이 들어와도 무시. 이전이 끝난 뒤 다음 스케줄로
- 포즈 교체(`base` ↔ `eyes-closed` ↔ `mouth-open`)는 단일 슬롯 — 깜빡임과 하품이 겹치면 늦게 시작된 쪽이 큐 대기

### 5-4. 철학

> **빈도는 차분하게. 5분 봐도 안 질리는 정도. 시선 안 뺏기.**

사용자가 혼잣말하는 동안 캐릭터가 너무 활발하면 오히려 방해. 미세함이 핵심.

---

## 6. 기술 스택

- **언어:** Swift 5.9+
- **UI:** SwiftUI (100%)
- **최소 OS:** macOS 14 (Sonoma)
  - 이유: `MenuBarExtra` SwiftUI 안정성, `@Observable` 매크로
- **외부 의존성:** **없음** (No Lottie, No SpriteKit, No SwiftPM 패키지)
- **저장:** `UserDefaults` via `@AppStorage`
- **앱 종류:**
  - `LSUIElement = YES` → Dock에 안 보이고 메뉴바에만
  - `MenuBarExtra` (macOS 14 native)
- **자동 시작:** `ServiceManagement.SMAppService` (macOS 13+ 표준 방식)

---

## 7. 프로젝트 구조

```
러버덕/
├── 러버덕.xcodeproj/
├── App/
│   ├── RubberDuckApp.swift         # @main, MenuBarExtra
│   └── AppState.swift              # @Observable, 선택 캐릭터 관리
├── Views/
│   ├── PopoverView.swift           # 팝오버 컨테이너
│   ├── CharacterView.swift         # 캐릭터 렌더링 + 모션
│   ├── CharacterPicker.swift       # 하단 캐릭터 전환 썸네일
│   └── SettingsMenu.swift          # ⚙ 메뉴
├── Models/
│   ├── Character.swift             # enum (말랑덕/포포/몽구)
│   └── MotionScheduler.swift       # 모션 타이머 관리
├── Services/
│   └── LaunchAtLoginService.swift  # SMAppService 래핑
├── Resources/
│   └── Assets.xcassets/
│       ├── AppIcon.appiconset/
│       ├── duck-base.imageset/
│       ├── duck-eyes-closed.imageset/
│       ├── duck-mouth-open.imageset/
│       ├── duck-menubar.imageset/     # template image
│       ├── cat-* (4 imageset)
│       └── dog-* (4 imageset)
├── Info.plist                       # LSUIElement=YES
└── assets/                          # 원본 보관 (Xcode에 직접 포함되지 않는 backup)
    ├── concepts/                    # AI 원본
    └── cutouts/                     # 누끼 처리본
```

---

## 8. 데이터 모델

```swift
enum Character: String, CaseIterable, Codable {
    case duck   // 말랑덕
    case cat    // 포포
    case dog    // 몽구

    var displayName: String { ... }
    var baseAsset: String { "\(rawValue)-base" }
    var eyesClosedAsset: String { "\(rawValue)-eyes-closed" }
    var mouthOpenAsset: String { "\(rawValue)-mouth-open" }
    var menubarAsset: String { "\(rawValue)-menubar" }
    var accentColor: Color { ... } // 시그니처 색
}

@Observable
final class AppState {
    var selectedCharacter: Character {
        didSet { UserDefaults.standard.set(selectedCharacter.rawValue, forKey: "character") }
    }
    init() { ... } // UserDefaults에서 복원
}
```

---

## 9. MVP 범위

### ✅ 포함

- [ ] 메뉴바 아이콘 (3 캐릭터 단색 실루엣)
- [ ] 팝오버 (300×360pt, 캐릭터 풀바디 표시)
- [ ] Idle 모션 5종 (숨쉬기/깜빡임/갸웃/끄덕임/하품)
- [ ] 캐릭터 3종 전환 (영구 저장)
- [ ] 자동 시작 토글
- [ ] 종료 메뉴

### ❌ 제외 (MVP 이후 검토)

- 사운드 효과
- 알림 / 푸시
- 음성 입력 / STT
- 텍스트 채팅 / 입력창
- AI 응답 (LLM 통합)
- 데스크탑 떠다니는 모드 (shimeji)
- 사용자 텍스트 노트 저장
- 캐릭터 추가 (4종 이상)
- 모션 빈도 사용자 조절 옵션
- 시스템 이벤트 반응 (예: 알림 받았을 때 캐릭터 반응)

---

## 10. 에셋 파이프라인

### 10-1. 캐릭터 풀바디 (현재)

1. AI 이미지 생성 (사용자가 도구 선택: NanoBanana / ChatGPT / Gemini / MJ)
2. 1024×1024 PNG, 회색 그라데이션 배경
3. `assets/concepts/{character}.png`에 저장
4. `rembg` (CPU 모드, U2Net) → 누끼
5. `assets/cutouts/{character}.png` 생성
6. Xcode `Assets.xcassets`에 `{character}-base` imageset으로 추가

### 10-2. 추가 포즈 (구현 단계에서 필요)

각 캐릭터마다:
- `eyes-closed.png` (눈 감은 동일 포즈)
- `mouth-open.png` (입 벌린 동일 포즈)

**일관성 유지:** 첫 base 이미지를 reference로 첨부하여 AI에게 "같은 캐릭터의 다른 포즈" 요청. 도구별 방법:
- ChatGPT/Gemini → 이미지 첨부 후 "이 캐릭터를 그대로, 눈만 감은 버전으로"
- Midjourney → `--cref [URL]` 옵션

### 10-3. 메뉴바 아이콘

- 단색 실루엣 PDF 또는 SVG
- 캐릭터당 1장 (라이트 모드에서 자동으로 다크 처리 / 다크 모드에서 라이트 처리됨 — macOS template image 기능)
- 생성 방법:
  - 옵션 A: Figma/Sketch에서 누끼 PNG 위에 직접 트레이스
  - 옵션 B: 누끼 PNG의 알파 채널 + 단색 fill (단순화 필요)

---

## 11. 보안 / 권한

- 입력 기능 없음 → 마이크/접근성 권한 **불필요**
- 네트워크 통신 없음 → 외부 통신 **불필요**
- 자동 시작에 한해 `SMAppService` 사용 (사용자 동의 후)
- 샌드박스 활성화 가능 (앱스토어 배포 대비)

---

## 12. 향후 확장 가능성 (참고용, 스코프 밖)

- **모드 토글:** 메뉴바 모드 ↔ 데스크탑 떠다님 모드
- **상호작용:** 캐릭터 클릭 시 특별 모션 (점프, 손 흔들기)
- **시스템 반응:** 작업 시간 길어지면 응원하는 듯한 모션
- **테마:** 캐릭터별 팝오버 배경 디오라마 (베이스 색에 맞춰)
- **새 캐릭터 DLC:** 4번째 캐릭터 추가 (Sticker pack 결제)
- **AI 모드 (별도 앱):** 진짜 응답하는 러버덕 — 단, 본 앱의 핵심 컨셉과 분리 유지

---

## 13. 성공 기준 (MVP)

- ✅ 앱을 켜두고 5분간 다른 작업해도 거슬리지 않는다
- ✅ 캐릭터가 정지된 사진처럼 보이지 않고 "거기 있다"는 인상을 준다
- ✅ 메뉴바 아이콘이 어떤 OS 테마에서도 자연스럽게 보인다
- ✅ 캐릭터 변경 시 메뉴바 아이콘도 즉시 바뀐다
- ✅ macOS 재시작 후에도 (자동 시작 켜뒀다면) 메뉴바에 다시 떠 있다
