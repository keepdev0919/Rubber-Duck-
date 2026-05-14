# 러버덕 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** macOS 메뉴바에 사는 무입력·무응답 러버덕 친구 앱을 만든다. 사용자가 클릭하면 팝오버 안에 3D 디오라마 캐릭터가 idle 모션을 보여준다.

**Architecture:** SwiftUI `MenuBarExtra`를 진입점으로 하는 LSUIElement 앱. 캐릭터 상태는 `@Observable` `AppState`에서 단일 소스로 관리하고 `UserDefaults`로 영속화한다. 모션은 `MotionScheduler`가 독립 `Task`로 스케줄링하며, SwiftUI 트랜스폼/포즈 교체로 표현한다.

**Tech Stack:** Swift 5.9+, SwiftUI, macOS 14+ (Sonoma), Xcode 16+ (Swift Testing 사용), `ServiceManagement.SMAppService`. 외부 패키지 의존성 없음.

**Spec:** `docs/superpowers/specs/2026-05-14-rubberduck-design.md`

---

## File Map (이 plan에서 생성/수정되는 파일)

```
RubberDuck.xcodeproj/                 # Task 1
RubberDuck/
├── App/
│   ├── RubberDuckApp.swift           # Task 5
│   └── AppState.swift                # Task 4
├── Views/
│   ├── PopoverView.swift             # Task 6
│   ├── CharacterView.swift           # Task 7
│   ├── CharacterPicker.swift         # Task 14
│   └── SettingsMenu.swift            # Task 16
├── Models/
│   ├── Character.swift               # Task 2
│   └── MotionScheduler.swift         # Task 9
├── Services/
│   └── LaunchAtLoginService.swift    # Task 17
├── Resources/
│   └── Assets.xcassets/              # Task 3, 15
└── Info.plist                        # Task 1
RubberDuckTests/
├── CharacterTests.swift              # Task 2
├── AppStateTests.swift               # Task 4
└── MotionSchedulerTests.swift        # Task 9
README.md                             # Task 18
```

---

## Conventions used in this plan

- 모든 Swift 파일은 Xcode가 자동 추가하는 `import Foundation` / `import SwiftUI` 헤더만 사용.
- 커밋 메시지는 `feat:`, `chore:`, `test:` prefix.
- 테스트는 Swift Testing (`import Testing`, `@Test`, `#expect`) 사용.
- 각 task 끝에 빌드/테스트가 통과해야 commit.

---

## Task 1: Xcode 프로젝트 부트스트랩

**Files:**
- Create: `RubberDuck.xcodeproj/` (Xcode가 생성)
- Create: `RubberDuck/Info.plist` (또는 project settings의 LSUIElement)
- Create: `RubberDuck/App/RubberDuckApp.swift` (임시 빈 구현)

- [ ] **Step 1: Xcode에서 새 프로젝트 생성**

Xcode 16+ 실행 → File → New → Project
- Template: **macOS → App**
- Product Name: `RubberDuck`
- Team: 본인 Apple ID
- Organization Identifier: `com.keepdev.rubberduck` (또는 원하는 도메인)
- Interface: **SwiftUI**
- Language: **Swift**
- Storage: **None**
- Include Tests: **체크**
- 저장 위치: `/Users/choikjun/Desktop/keepdev/러버덕/` 안에 `RubberDuck` 폴더로 생성

- [ ] **Step 2: 폴더 구조 정리**

Xcode 좌측 Project Navigator에서 `RubberDuck` 그룹 아래에 그룹 4개 추가:
- `App` — 생성된 `RubberDuckApp.swift`, `ContentView.swift` 이동
- `Views`
- `Models`
- `Services`

`ContentView.swift`는 일단 그대로 두되 다음 task에서 삭제 예정.

- [ ] **Step 3: macOS Deployment Target 설정**

Target → General → Deployment Info → macOS **14.0** 으로 설정.

- [ ] **Step 4: LSUIElement 설정 (메뉴바 전용, Dock에 안 보이게)**

Target → Info 탭 → Custom macOS Application Target Properties → `+` 클릭 → `Application is agent (UIElement)` 추가 → 값 `YES` (`Boolean`).

- [ ] **Step 5: App Sandbox 설정**

Target → Signing & Capabilities → `+ Capability` → **App Sandbox** 추가.
- Network: 모두 해제 (off)
- Hardware: 모두 해제
- App Data: 모두 해제

(샌드박스가 켜져 있으면 SMAppService도 Helper Plist 추가가 필요하지만 MVP에서는 일단 켜두고 자동시작 토큰만 ServiceManagement.SMAppService.mainApp 으로 처리)

- [ ] **Step 6: 빌드해서 메뉴바에 아무 아이콘도 안 뜨고 앱 실행되는지 확인**

⌘B 빌드 → Run. 현재는 `WindowGroup` 기본이라 빈 창이 뜸. 정상.

- [ ] **Step 7: Commit**

```bash
git add RubberDuck.xcodeproj RubberDuck RubberDuckTests
git commit -m "chore: Xcode 프로젝트 부트스트랩 (LSUIElement, macOS 14+)"
```

---

## Task 2: Character 모델

**Files:**
- Create: `RubberDuck/Models/Character.swift`
- Create: `RubberDuckTests/CharacterTests.swift`

- [ ] **Step 1: 실패하는 테스트 작성**

`RubberDuckTests/CharacterTests.swift`:
```swift
import Testing
import SwiftUI
@testable import RubberDuck

@Suite("Character")
struct CharacterTests {
    @Test func allCasesAreThreeAndOrdered() {
        #expect(Character.allCases == [.duck, .cat, .dog])
    }

    @Test func displayNamesAreKorean() {
        #expect(Character.duck.displayName == "말랑덕")
        #expect(Character.cat.displayName == "포포")
        #expect(Character.dog.displayName == "몽구")
    }

    @Test func assetNamesFollowConvention() {
        #expect(Character.duck.baseAsset == "duck-base")
        #expect(Character.duck.eyesClosedAsset == "duck-eyes-closed")
        #expect(Character.duck.mouthOpenAsset == "duck-mouth-open")
        #expect(Character.duck.menubarAsset == "duck-menubar")
    }

    @Test func rawValueIsLowercaseEnglish() {
        #expect(Character.duck.rawValue == "duck")
        #expect(Character.cat.rawValue == "cat")
        #expect(Character.dog.rawValue == "dog")
    }
}
```

- [ ] **Step 2: 테스트 실패 확인**

Xcode ⌘U 또는 터미널:
```bash
xcodebuild test -project RubberDuck.xcodeproj -scheme RubberDuck -destination 'platform=macOS' 2>&1 | tail -20
```
Expected: `Character` 타입 없음으로 컴파일 에러.

- [ ] **Step 3: 모델 구현**

`RubberDuck/Models/Character.swift`:
```swift
import SwiftUI

enum Character: String, CaseIterable, Codable, Identifiable {
    case duck
    case cat
    case dog

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .duck: return "말랑덕"
        case .cat:  return "포포"
        case .dog:  return "몽구"
        }
    }

    var baseAsset: String        { "\(rawValue)-base" }
    var eyesClosedAsset: String  { "\(rawValue)-eyes-closed" }
    var mouthOpenAsset: String   { "\(rawValue)-mouth-open" }
    var menubarAsset: String     { "\(rawValue)-menubar" }

    /// 시그니처 색 (디오라마 베이스 색에서 추출)
    var accentColor: Color {
        switch self {
        case .duck: return Color(red: 0.62, green: 0.92, blue: 0.85) // mint
        case .cat:  return Color(red: 1.00, green: 0.78, blue: 0.85) // pink
        case .dog:  return Color(red: 0.70, green: 0.87, blue: 0.96) // sky blue
        }
    }
}
```

- [ ] **Step 4: 테스트 통과 확인**

```bash
xcodebuild test -project RubberDuck.xcodeproj -scheme RubberDuck -destination 'platform=macOS' 2>&1 | tail -20
```
Expected: 4개 테스트 모두 PASS.

- [ ] **Step 5: Commit**

```bash
git add RubberDuck/Models/Character.swift RubberDuckTests/CharacterTests.swift
git commit -m "feat: Character 모델 (말랑덕/포포/몽구) + 테스트"
```

---

## Task 3: 캐릭터 에셋 임포트

**Files:**
- Modify: `RubberDuck/Resources/Assets.xcassets/` (Asset Catalog)

**참고:** 추가 포즈 (`eyes-closed`, `mouth-open`)는 아직 없음. **base PNG를 placeholder로 복사해서 동일 파일명**으로 추가하여, 모션 로직은 먼저 구현하고 나중에 실제 에셋만 교체. 메뉴바 단색 실루엣도 아직 없으므로 SF Symbol로 임시 처리.

- [ ] **Step 1: 누끼 PNG를 프로젝트 폴더로 옮기기 (placeholder 포함)**

터미널:
```bash
ASSETS=RubberDuck/Resources/Assets.xcassets
mkdir -p "$ASSETS"

# 각 캐릭터마다 base / eyes-closed / mouth-open imageset 만들기
# (eyes-closed와 mouth-open은 일단 base와 같은 파일로 placeholder)
for c in duck cat dog; do
  for variant in base eyes-closed mouth-open; do
    SET="$ASSETS/$c-$variant.imageset"
    mkdir -p "$SET"
    cp "assets/cutouts/$c.png" "$SET/$c-$variant.png"
    cat > "$SET/Contents.json" <<EOF
{
  "images" : [
    {
      "filename" : "$c-$variant.png",
      "idiom" : "universal",
      "scale" : "2x"
    }
  ],
  "info" : { "author" : "xcode", "version" : 1 }
}
EOF
  done
done
ls "$ASSETS"
```

Expected output:
```
cat-base.imageset       dog-base.imageset       duck-base.imageset
cat-eyes-closed.imageset dog-eyes-closed.imageset duck-eyes-closed.imageset
cat-mouth-open.imageset dog-mouth-open.imageset duck-mouth-open.imageset
```

- [ ] **Step 2: Xcode 프로젝트에 Asset Catalog 추가**

Xcode → File → Add Files to "RubberDuck"... → `RubberDuck/Resources/Assets.xcassets` 선택 → Add.

이미 프로젝트 생성 시 기본 Assets.xcassets이 다른 위치에 있을 수 있음. 그 경우 위 폴더의 imageset들을 기존 Assets.xcassets로 끌어 옮기고, 새로 만든 폴더는 삭제.

- [ ] **Step 3: 빌드 확인**

⌘B. 빌드 통과.

- [ ] **Step 4: Commit**

```bash
git add RubberDuck/Resources RubberDuck.xcodeproj
git commit -m "chore: 캐릭터 base 에셋 9개 imageset 추가 (eyes-closed/mouth-open은 placeholder)"
```

---

## Task 4: AppState (선택된 캐릭터 영속화)

**Files:**
- Create: `RubberDuck/App/AppState.swift`
- Create: `RubberDuckTests/AppStateTests.swift`

- [ ] **Step 1: 실패하는 테스트 작성**

`RubberDuckTests/AppStateTests.swift`:
```swift
import Testing
import Foundation
@testable import RubberDuck

@Suite("AppState")
struct AppStateTests {
    private func freshDefaults() -> UserDefaults {
        let name = "test-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        return d
    }

    @Test func defaultsToDuckWhenNothingSaved() {
        let state = AppState(defaults: freshDefaults())
        #expect(state.selectedCharacter == .duck)
    }

    @Test func persistsChangesToDefaults() {
        let defaults = freshDefaults()
        let state = AppState(defaults: defaults)
        state.selectedCharacter = .cat
        #expect(defaults.string(forKey: "selectedCharacter") == "cat")
    }

    @Test func restoresPersistedSelection() {
        let defaults = freshDefaults()
        defaults.set("dog", forKey: "selectedCharacter")
        let state = AppState(defaults: defaults)
        #expect(state.selectedCharacter == .dog)
    }

    @Test func ignoresInvalidPersistedValue() {
        let defaults = freshDefaults()
        defaults.set("dinosaur", forKey: "selectedCharacter")
        let state = AppState(defaults: defaults)
        #expect(state.selectedCharacter == .duck) // falls back to default
    }
}
```

- [ ] **Step 2: 테스트 실패 확인**

```bash
xcodebuild test -project RubberDuck.xcodeproj -scheme RubberDuck -destination 'platform=macOS' 2>&1 | tail -20
```
Expected: `AppState` 미정의 컴파일 에러.

- [ ] **Step 3: 구현**

`RubberDuck/App/AppState.swift`:
```swift
import Foundation
import Observation

@Observable
final class AppState {
    private let defaults: UserDefaults
    private let key = "selectedCharacter"

    var selectedCharacter: Character {
        didSet {
            defaults.set(selectedCharacter.rawValue, forKey: key)
        }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let raw = defaults.string(forKey: key),
           let restored = Character(rawValue: raw) {
            self.selectedCharacter = restored
        } else {
            self.selectedCharacter = .duck
        }
    }
}
```

- [ ] **Step 4: 테스트 통과 확인**

```bash
xcodebuild test -project RubberDuck.xcodeproj -scheme RubberDuck -destination 'platform=macOS' 2>&1 | tail -20
```
Expected: 4 + 이전 4 = 총 8 PASS.

- [ ] **Step 5: Commit**

```bash
git add RubberDuck/App/AppState.swift RubberDuckTests/AppStateTests.swift
git commit -m "feat: AppState - UserDefaults에 선택 캐릭터 영속화"
```

---

## Task 5: MenuBarExtra 진입점

**Files:**
- Modify: `RubberDuck/App/RubberDuckApp.swift`
- Delete: `RubberDuck/App/ContentView.swift` (있다면)

- [ ] **Step 1: 기존 ContentView.swift 삭제**

Xcode에서 ContentView.swift 우클릭 → Delete → Move to Trash.

- [ ] **Step 2: RubberDuckApp.swift 작성**

`RubberDuck/App/RubberDuckApp.swift`:
```swift
import SwiftUI

@main
struct RubberDuckApp: App {
    @State private var appState = AppState()

    var body: some Scene {
        MenuBarExtra {
            // PopoverView는 Task 6에서 작성
            Text("🦆")
                .padding()
                .environment(appState)
        } label: {
            // 임시: 캐릭터에 따라 SF Symbol 변경 (실루엣은 Task 15에서)
            Image(systemName: tempIconName)
        }
        .menuBarExtraStyle(.window)
    }

    private var tempIconName: String {
        switch appState.selectedCharacter {
        case .duck: return "bird.fill"
        case .cat:  return "cat.fill"
        case .dog:  return "dog.fill"
        }
    }
}
```

- [ ] **Step 3: 빌드 + 실행, 메뉴바 확인**

⌘R. 메뉴바에 새 모양 아이콘 등장 확인 (현재 캐릭터는 duck이므로 `bird.fill`). Dock에는 안 떠야 함.

클릭하면 작은 창에 🦆 텍스트가 보임.

- [ ] **Step 4: Commit**

```bash
git add RubberDuck/App/RubberDuckApp.swift RubberDuck.xcodeproj
git commit -m "feat: MenuBarExtra 진입점 + 임시 SF Symbol 아이콘"
```

---

## Task 6: PopoverView 골격

**Files:**
- Create: `RubberDuck/Views/PopoverView.swift`
- Modify: `RubberDuck/App/RubberDuckApp.swift`

- [ ] **Step 1: PopoverView 작성**

`RubberDuck/Views/PopoverView.swift`:
```swift
import SwiftUI

struct PopoverView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        VStack(spacing: 0) {
            // 캐릭터 영역 (Task 7에서 채움)
            ZStack {
                Color.clear
                Text(appState.selectedCharacter.displayName)
                    .font(.title2)
                    .foregroundStyle(.secondary)
            }
            .frame(width: 280, height: 240)

            Divider()

            // 캐릭터 피커 영역 (Task 14)
            HStack {
                Text("[picker placeholder]")
                    .foregroundStyle(.tertiary)
                Spacer()
                // 설정 메뉴 (Task 16)
                Text("⚙")
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 16)
            .frame(height: 60)
        }
        .frame(width: 300, height: 360)
    }
}

#Preview {
    PopoverView()
        .environment(AppState())
}
```

- [ ] **Step 2: RubberDuckApp.swift를 PopoverView 사용으로 변경**

`RubberDuck/App/RubberDuckApp.swift` body 부분 변경:
```swift
        MenuBarExtra {
            PopoverView()
                .environment(appState)
        } label: {
            Image(systemName: tempIconName)
        }
        .menuBarExtraStyle(.window)
```

- [ ] **Step 3: 빌드 + 실행 확인**

⌘R. 메뉴바 아이콘 클릭 → 300×360 팝오버가 뜨고 "말랑덕"이 표시되는지 확인.

- [ ] **Step 4: Commit**

```bash
git add RubberDuck/Views/PopoverView.swift RubberDuck/App/RubberDuckApp.swift RubberDuck.xcodeproj
git commit -m "feat: PopoverView 300x360 골격 (캐릭터/피커/설정 자리)"
```

---

## Task 7: CharacterView 정적 표시

**Files:**
- Create: `RubberDuck/Views/CharacterView.swift`
- Modify: `RubberDuck/Views/PopoverView.swift`

- [ ] **Step 1: CharacterView 작성**

`RubberDuck/Views/CharacterView.swift`:
```swift
import SwiftUI

struct CharacterView: View {
    let character: Character

    var body: some View {
        Image(character.baseAsset)
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: 220, height: 220)
    }
}

#Preview {
    CharacterView(character: .duck)
        .frame(width: 280, height: 240)
}
```

- [ ] **Step 2: PopoverView에서 사용**

`RubberDuck/Views/PopoverView.swift`의 캐릭터 영역(ZStack)을 교체:
```swift
            // 캐릭터 영역
            ZStack {
                Color.clear
                CharacterView(character: appState.selectedCharacter)
            }
            .frame(width: 280, height: 240)
```

- [ ] **Step 3: 빌드 + 실행 확인**

⌘R. 팝오버에 말랑덕 캐릭터가 220×220 크기로 표시되는지 확인.

- [ ] **Step 4: Commit**

```bash
git add RubberDuck/Views/CharacterView.swift RubberDuck/Views/PopoverView.swift
git commit -m "feat: CharacterView - 220x220 정적 캐릭터 표시"
```

---

## Task 8: 숨쉬기 모션 (지속 loop)

**Files:**
- Modify: `RubberDuck/Views/CharacterView.swift`

- [ ] **Step 1: scale loop 추가**

`RubberDuck/Views/CharacterView.swift` 전체 교체:
```swift
import SwiftUI

struct CharacterView: View {
    let character: Character

    @State private var breathing = false

    var body: some View {
        Image(character.baseAsset)
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: 220, height: 220)
            .scaleEffect(breathing ? 1.02 : 1.00)
            .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true),
                       value: breathing)
            .onAppear { breathing = true }
    }
}
```

- [ ] **Step 2: 실행 확인**

⌘R. 팝오버를 열어두고 캐릭터가 느릿느릿 호흡하듯 살짝 커졌다 작아졌다 하는지 시각적으로 확인 (3초 주기, 1.5초씩 in/out).

- [ ] **Step 3: Commit**

```bash
git add RubberDuck/Views/CharacterView.swift
git commit -m "feat: 캐릭터 숨쉬기 모션 (scaleEffect loop, 3s 주기)"
```

---

## Task 9: MotionScheduler

**Files:**
- Create: `RubberDuck/Models/MotionScheduler.swift`
- Create: `RubberDuckTests/MotionSchedulerTests.swift`

이 task는 모션 종류 enum + 다음 발화 시간 계산 로직만. 실제 UI 연동은 다음 task부터.

- [ ] **Step 1: 실패하는 테스트 작성**

`RubberDuckTests/MotionSchedulerTests.swift`:
```swift
import Testing
import Foundation
@testable import RubberDuck

@Suite("MotionScheduler")
struct MotionSchedulerTests {
    @Test func blinkIntervalIsWithinRange() {
        for _ in 0..<100 {
            let interval = Motion.blink.nextInterval()
            #expect(interval >= 5.0)
            #expect(interval <= 10.0)
        }
    }

    @Test func tiltIntervalIsWithinRange() {
        for _ in 0..<100 {
            let interval = Motion.tilt.nextInterval()
            #expect(interval >= 10.0)
            #expect(interval <= 15.0)
        }
    }

    @Test func nodIntervalIsWithinRange() {
        for _ in 0..<100 {
            let interval = Motion.nod.nextInterval()
            #expect(interval >= 20.0)
            #expect(interval <= 40.0)
        }
    }

    @Test func yawnIntervalIsWithinRange() {
        for _ in 0..<100 {
            let interval = Motion.yawn.nextInterval()
            #expect(interval >= 50.0)
            #expect(interval <= 90.0)
        }
    }

    @Test func allCasesAreFour() {
        // breathing은 별도 (loop), MotionScheduler 대상은 4개
        #expect(Motion.allCases.count == 4)
    }
}
```

- [ ] **Step 2: 테스트 실패 확인**

```bash
xcodebuild test -project RubberDuck.xcodeproj -scheme RubberDuck -destination 'platform=macOS' 2>&1 | tail -20
```
Expected: `Motion` 타입 미정의로 컴파일 실패.

- [ ] **Step 3: 구현**

`RubberDuck/Models/MotionScheduler.swift`:
```swift
import Foundation
import Observation

enum Motion: String, CaseIterable {
    case blink   // 깜빡임 (5~10s)
    case tilt    // 갸웃 (10~15s)
    case nod     // 끄덕임 (20~40s)
    case yawn    // 하품 (50~90s)

    /// 다음 발화까지 무작위 대기 시간 (초)
    func nextInterval() -> TimeInterval {
        switch self {
        case .blink: return TimeInterval.random(in: 5...10)
        case .tilt:  return TimeInterval.random(in: 10...15)
        case .nod:   return TimeInterval.random(in: 20...40)
        case .yawn:  return TimeInterval.random(in: 50...90)
        }
    }
}

/// 현재 실행 중인 모션 + 단일 포즈 슬롯을 관리.
/// CharacterView가 이 객체를 observe하여 트랜스폼/포즈를 결정한다.
@Observable
final class MotionScheduler {
    /// 활성 트랜스폼 모션 (동시 발화 가능 — 다른 종류는 합성됨)
    var activeTilt: Bool = false
    var activeNod: Bool = false

    /// 단일 포즈 슬롯 (blink/yawn은 이 슬롯을 두고 경합)
    enum Pose { case base, eyesClosed, mouthOpen }
    var pose: Pose = .base

    private var tasks: [Motion: Task<Void, Never>] = [:]

    func start() {
        for motion in Motion.allCases {
            schedule(motion)
        }
    }

    func stop() {
        tasks.values.forEach { $0.cancel() }
        tasks.removeAll()
    }

    private func schedule(_ motion: Motion) {
        tasks[motion]?.cancel()
        tasks[motion] = Task { @MainActor in
            while !Task.isCancelled {
                let wait = motion.nextInterval()
                try? await Task.sleep(for: .seconds(wait))
                if Task.isCancelled { break }
                await perform(motion)
            }
        }
    }

    @MainActor
    private func perform(_ motion: Motion) async {
        switch motion {
        case .blink:
            guard pose == .base else { return } // 다른 포즈 진행 중이면 skip
            pose = .eyesClosed
            try? await Task.sleep(for: .milliseconds(200))
            pose = .base

        case .yawn:
            guard pose == .base else { return }
            pose = .mouthOpen
            try? await Task.sleep(for: .milliseconds(1200))
            pose = .base

        case .tilt:
            guard !activeTilt else { return }
            activeTilt = true
            try? await Task.sleep(for: .seconds(1))
            activeTilt = false

        case .nod:
            guard !activeNod else { return }
            activeNod = true
            try? await Task.sleep(for: .milliseconds(800))
            activeNod = false
        }
    }
}
```

- [ ] **Step 4: 테스트 통과 확인**

```bash
xcodebuild test -project RubberDuck.xcodeproj -scheme RubberDuck -destination 'platform=macOS' 2>&1 | tail -20
```
Expected: 모든 테스트 PASS.

- [ ] **Step 5: Commit**

```bash
git add RubberDuck/Models/MotionScheduler.swift RubberDuckTests/MotionSchedulerTests.swift
git commit -m "feat: MotionScheduler - 4종 모션 무작위 스케줄링 + 포즈 슬롯 관리"
```

---

## Task 10: 갸웃 모션 (rotation)

**Files:**
- Modify: `RubberDuck/Views/CharacterView.swift`
- Modify: `RubberDuck/Views/PopoverView.swift`

- [ ] **Step 1: CharacterView가 MotionScheduler observe**

`RubberDuck/Views/CharacterView.swift` 전체 교체:
```swift
import SwiftUI

struct CharacterView: View {
    let character: Character
    let scheduler: MotionScheduler

    @State private var breathing = false

    var body: some View {
        Image(character.baseAsset)
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: 220, height: 220)
            .scaleEffect(breathing ? 1.02 : 1.00)
            .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true),
                       value: breathing)
            .rotationEffect(.degrees(scheduler.activeTilt ? 8 : 0))
            .animation(.spring(response: 0.5, dampingFraction: 0.5), value: scheduler.activeTilt)
            .onAppear { breathing = true }
    }
}
```

- [ ] **Step 2: PopoverView가 scheduler 소유 + 시작/중지**

`RubberDuck/Views/PopoverView.swift` 전체 교체:
```swift
import SwiftUI

struct PopoverView: View {
    @Environment(AppState.self) private var appState
    @State private var scheduler = MotionScheduler()

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Color.clear
                CharacterView(character: appState.selectedCharacter,
                              scheduler: scheduler)
            }
            .frame(width: 280, height: 240)

            Divider()

            HStack {
                Text("[picker placeholder]")
                    .foregroundStyle(.tertiary)
                Spacer()
                Text("⚙").foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 16)
            .frame(height: 60)
        }
        .frame(width: 300, height: 360)
        .onAppear { scheduler.start() }
        .onDisappear { scheduler.stop() }
    }
}
```

- [ ] **Step 3: 실행해서 갸웃 확인**

⌘R. 팝오버 열고 10~15초 기다리면 캐릭터가 살짝 갸웃거리는지 (시계방향으로 8도 회전 후 복귀) 확인. 여러 번 반복돼야 함.

- [ ] **Step 4: Commit**

```bash
git add RubberDuck/Views/CharacterView.swift RubberDuck/Views/PopoverView.swift
git commit -m "feat: 갸웃 모션 - rotationEffect spring 애니메이션"
```

---

## Task 11: 끄덕임 모션 (offset Y)

**Files:**
- Modify: `RubberDuck/Views/CharacterView.swift`

- [ ] **Step 1: nod offset 추가**

`RubberDuck/Views/CharacterView.swift`에서 body 부분에 `.offset` 추가:
```swift
    var body: some View {
        Image(character.baseAsset)
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: 220, height: 220)
            .scaleEffect(breathing ? 1.02 : 1.00)
            .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true),
                       value: breathing)
            .rotationEffect(.degrees(scheduler.activeTilt ? 8 : 0))
            .animation(.spring(response: 0.5, dampingFraction: 0.5), value: scheduler.activeTilt)
            .offset(y: scheduler.activeNod ? -6 : 0)
            .animation(.easeInOut(duration: 0.2).repeatCount(3, autoreverses: true),
                       value: scheduler.activeNod)
            .onAppear { breathing = true }
    }
```

- [ ] **Step 2: 실행 확인**

⌘R. 팝오버를 20~40초 기다리면 캐릭터가 위아래로 살짝 끄덕이는지 확인.

- [ ] **Step 3: Commit**

```bash
git add RubberDuck/Views/CharacterView.swift
git commit -m "feat: 끄덕임 모션 - offset Y 반복 애니메이션"
```

---

## Task 12: 깜빡임 모션 (포즈 swap)

**Files:**
- Modify: `RubberDuck/Views/CharacterView.swift`

- [ ] **Step 1: pose-driven asset 선택 로직 추가**

`RubberDuck/Views/CharacterView.swift` body 안 Image 부분 교체:
```swift
    var body: some View {
        Image(currentAsset)
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: 220, height: 220)
            .scaleEffect(breathing ? 1.02 : 1.00)
            .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true),
                       value: breathing)
            .rotationEffect(.degrees(scheduler.activeTilt ? 8 : 0))
            .animation(.spring(response: 0.5, dampingFraction: 0.5), value: scheduler.activeTilt)
            .offset(y: scheduler.activeNod ? -6 : 0)
            .animation(.easeInOut(duration: 0.2).repeatCount(3, autoreverses: true),
                       value: scheduler.activeNod)
            .onAppear { breathing = true }
    }

    private var currentAsset: String {
        switch scheduler.pose {
        case .base:       return character.baseAsset
        case .eyesClosed: return character.eyesClosedAsset
        case .mouthOpen:  return character.mouthOpenAsset
        }
    }
```

- [ ] **Step 2: 실행 확인 (placeholder라 시각적 차이는 없지만 깜빡임 로직 동작)**

⌘R. 팝오버를 5~10초 열고 있으면, 200ms 동안 `eyesClosedAsset`으로 swap된 후 복귀. 현재는 placeholder가 base와 같은 PNG라 시각적으로는 차이 없음. **(실제 에셋이 추가되면 자동 동작)**

확인 방법: Xcode Console에 다음 한 줄 디버그 print를 임시 추가해도 좋음 — 단, commit 전엔 제거.

- [ ] **Step 3: Commit**

```bash
git add RubberDuck/Views/CharacterView.swift
git commit -m "feat: 깜빡임 - 포즈 슬롯 기반 asset 교체"
```

---

## Task 13: 하품 모션 (포즈 + scale)

**Files:**
- Modify: `RubberDuck/Views/CharacterView.swift`

깜빡임과 동일한 포즈 슬롯을 사용하므로, scheduler.pose가 `.mouthOpen`인 동안 추가 scale 적용.

- [ ] **Step 1: pose === .mouthOpen일 때 추가 scale 적용**

`CharacterView.swift` body 부분에서 `scaleEffect`를 다음과 같이 합성:
```swift
            .scaleEffect((breathing ? 1.02 : 1.00) * (scheduler.pose == .mouthOpen ? 1.05 : 1.00))
            .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true),
                       value: breathing)
            .animation(.easeOut(duration: 0.4), value: scheduler.pose)
```

(SwiftUI는 같은 modifier에 여러 animation을 붙일 수 있으므로 위 두 줄 모두 유지)

- [ ] **Step 2: 실행 확인**

⌘R. 50~90초 기다리면 캐릭터가 약간 커지면서 입 벌리는(asset 교체) 모션 발생. placeholder라 입 벌리는 건 안 보이지만 scale은 보임.

- [ ] **Step 3: Commit**

```bash
git add RubberDuck/Views/CharacterView.swift
git commit -m "feat: 하품 - 포즈 mouthOpen + scale 1.05"
```

---

## Task 14: CharacterPicker (썸네일 3개)

**Files:**
- Create: `RubberDuck/Views/CharacterPicker.swift`
- Modify: `RubberDuck/Views/PopoverView.swift`

- [ ] **Step 1: CharacterPicker 작성**

`RubberDuck/Views/CharacterPicker.swift`:
```swift
import SwiftUI

struct CharacterPicker: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        HStack(spacing: 12) {
            ForEach(Character.allCases) { character in
                Button {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        appState.selectedCharacter = character
                    }
                } label: {
                    Image(character.baseAsset)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: 40, height: 40)
                        .padding(4)
                        .background(
                            Circle()
                                .stroke(character.accentColor,
                                        lineWidth: character == appState.selectedCharacter ? 2.5 : 0)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(character.displayName)
            }
        }
    }
}

#Preview {
    CharacterPicker().environment(AppState())
}
```

- [ ] **Step 2: PopoverView에서 picker 사용**

`RubberDuck/Views/PopoverView.swift`에서 picker placeholder 위치 교체:
```swift
            HStack {
                CharacterPicker()
                Spacer()
                Text("⚙").foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 16)
            .frame(height: 60)
```

- [ ] **Step 3: 실행 확인**

⌘R. 팝오버 하단에 캐릭터 썸네일 3개가 보이고, 선택된 캐릭터에 외곽선이 강조됨. 다른 썸네일 클릭 시 메인 캐릭터가 0.3s 페이드로 교체되는지 확인.

- [ ] **Step 4: Commit**

```bash
git add RubberDuck/Views/CharacterPicker.swift RubberDuck/Views/PopoverView.swift
git commit -m "feat: CharacterPicker - 썸네일 3개 + 시그니처 색 강조"
```

---

## Task 15: 메뉴바 아이콘 캐릭터별 동기화

**Files:**
- Modify: `RubberDuck/App/RubberDuckApp.swift`
- Modify: `RubberDuck/Resources/Assets.xcassets/` (아이콘 PDF/PNG 추가)

이 시점에 메뉴바 단색 실루엣 PDF가 아직 없을 가능성이 높음. 두 가지 대응 옵션 중 선택:
- **A (권장):** 누끼 PNG를 그대로 `[character]-menubar.imageset` 으로 추가하고 `.renderingMode(.template)` 사용 — macOS가 자동으로 단색 처리. 단, 디테일이 작은 사이즈에서 흐릿할 수 있음
- **B:** SF Symbol 그대로 유지하고 task만 placeholder로 닫기

여기서는 A로 진행.

- [ ] **Step 1: 메뉴바용 imageset 추가**

터미널:
```bash
ASSETS=RubberDuck/Resources/Assets.xcassets
for c in duck cat dog; do
  SET="$ASSETS/$c-menubar.imageset"
  mkdir -p "$SET"
  cp "assets/cutouts/$c.png" "$SET/$c-menubar.png"
  cat > "$SET/Contents.json" <<EOF
{
  "images" : [
    {
      "filename" : "$c-menubar.png",
      "idiom" : "universal",
      "scale" : "2x"
    }
  ],
  "info" : { "author" : "xcode", "version" : 1 },
  "properties" : { "template-rendering-intent" : "template" }
}
EOF
done
```

Expected: 3개 imageset 추가. `template-rendering-intent` 설정으로 macOS가 단색 처리.

- [ ] **Step 2: RubberDuckApp.swift에서 SF Symbol 대신 캐릭터별 asset 사용**

`RubberDuck/App/RubberDuckApp.swift` 변경:
```swift
import SwiftUI

@main
struct RubberDuckApp: App {
    @State private var appState = AppState()

    var body: some Scene {
        MenuBarExtra {
            PopoverView()
                .environment(appState)
        } label: {
            Image(appState.selectedCharacter.menubarAsset)
        }
        .menuBarExtraStyle(.window)
    }
}
```

- [ ] **Step 3: 빌드 + 실행 확인**

⌘R. 메뉴바 아이콘이 캐릭터별로 다르게 (단색 실루엣) 표시되는지 확인. 캐릭터를 바꾸면 메뉴바 아이콘도 즉시 교체.

라이트/다크 모드 둘 다에서 잘 보이는지 시스템 설정에서 토글하며 확인.

- [ ] **Step 4: Commit**

```bash
git add RubberDuck/App/RubberDuckApp.swift RubberDuck/Resources
git commit -m "feat: 메뉴바 아이콘 캐릭터별 동기화 (template image)"
```

---

## Task 16: SettingsMenu (⚙)

**Files:**
- Create: `RubberDuck/Views/SettingsMenu.swift`
- Modify: `RubberDuck/Views/PopoverView.swift`

LaunchAtLoginService는 다음 task에서 만들고, 일단 토글 UI만.

- [ ] **Step 1: SettingsMenu 작성 (자동시작 토글은 임시 @State)**

`RubberDuck/Views/SettingsMenu.swift`:
```swift
import SwiftUI

struct SettingsMenu: View {
    @State private var launchAtLogin = false  // Task 17에서 실제 서비스 연결

    var body: some View {
        Menu {
            Toggle("로그인 시 자동 시작", isOn: $launchAtLogin)
            Divider()
            Button("러버덕 종료") {
                NSApplication.shared.terminate(nil)
            }
        } label: {
            Image(systemName: "gearshape")
                .imageScale(.medium)
                .foregroundStyle(.secondary)
                .padding(8)
                .contentShape(Rectangle())
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
    }
}

#Preview { SettingsMenu() }
```

- [ ] **Step 2: PopoverView에서 사용**

`PopoverView.swift`에서 `Text("⚙")` 자리를 `SettingsMenu()` 로 교체.

- [ ] **Step 3: 실행 확인**

⌘R. ⚙ 클릭 시 메뉴 드롭다운에서 토글과 종료 항목 표시. 종료 클릭 시 앱이 종료되는지 확인.

- [ ] **Step 4: Commit**

```bash
git add RubberDuck/Views/SettingsMenu.swift RubberDuck/Views/PopoverView.swift
git commit -m "feat: SettingsMenu - 자동시작 토글(UI only) + 종료"
```

---

## Task 17: LaunchAtLoginService (SMAppService)

**Files:**
- Create: `RubberDuck/Services/LaunchAtLoginService.swift`
- Modify: `RubberDuck/Views/SettingsMenu.swift`

- [ ] **Step 1: LaunchAtLoginService 작성**

`RubberDuck/Services/LaunchAtLoginService.swift`:
```swift
import Foundation
import ServiceManagement

@Observable
final class LaunchAtLoginService {
    var isEnabled: Bool {
        didSet {
            guard oldValue != isEnabled else { return }
            apply(enabled: isEnabled)
        }
    }

    init() {
        self.isEnabled = (SMAppService.mainApp.status == .enabled)
    }

    private func apply(enabled: Bool) {
        do {
            if enabled {
                if SMAppService.mainApp.status != .enabled {
                    try SMAppService.mainApp.register()
                }
            } else {
                if SMAppService.mainApp.status == .enabled {
                    try SMAppService.mainApp.unregister()
                }
            }
        } catch {
            // 사용자가 시스템 설정에서 직접 끄거나, 권한 거부 시 발생.
            // 실패하면 상태를 실제 status로 되돌림 (무한 루프 방지를 위해 비교 가드 있음).
            isEnabled = (SMAppService.mainApp.status == .enabled)
        }
    }
}
```

- [ ] **Step 2: SettingsMenu에 연결**

`RubberDuck/Views/SettingsMenu.swift` 전체 교체:
```swift
import SwiftUI

struct SettingsMenu: View {
    @State private var launchService = LaunchAtLoginService()

    var body: some View {
        Menu {
            Toggle("로그인 시 자동 시작",
                   isOn: Binding(
                    get: { launchService.isEnabled },
                    set: { launchService.isEnabled = $0 }
                   ))
            Divider()
            Button("러버덕 종료") {
                NSApplication.shared.terminate(nil)
            }
        } label: {
            Image(systemName: "gearshape")
                .imageScale(.medium)
                .foregroundStyle(.secondary)
                .padding(8)
                .contentShape(Rectangle())
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
    }
}

#Preview { SettingsMenu() }
```

- [ ] **Step 3: 실행 + 수동 확인**

⌘R. ⚙ → 자동 시작 토글 ON → 시스템 설정 → 일반 → 로그인 시 열기 → "RubberDuck" 항목이 추가됐는지 확인. OFF로 토글 → 항목이 제거됐는지 확인.

(시뮬레이터 아닌 실제 빌드된 앱이어야 작동. 디버그 빌드여도 OK)

- [ ] **Step 4: Commit**

```bash
git add RubberDuck/Services/LaunchAtLoginService.swift RubberDuck/Views/SettingsMenu.swift
git commit -m "feat: LaunchAtLoginService - SMAppService로 자동시작 토글"
```

---

## Task 18: README + 최종 정리

**Files:**
- Create: `README.md`

- [ ] **Step 1: README 작성**

`README.md` (프로젝트 루트):
```markdown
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
open RubberDuck.xcodeproj
```
Xcode에서 ⌘R.

빌드 후 메뉴바에 캐릭터 실루엣이 등장. 클릭하면 풀바디 컬러 캐릭터가 idle 모션을 보여준다.

## 테스트
```bash
xcodebuild test -project RubberDuck.xcodeproj -scheme RubberDuck -destination 'platform=macOS'
```

## 디자인 스펙 / 구현 계획
- 디자인: [`docs/superpowers/specs/2026-05-14-rubberduck-design.md`](docs/superpowers/specs/2026-05-14-rubberduck-design.md)
- 구현: [`docs/superpowers/plans/2026-05-14-rubberduck-implementation.md`](docs/superpowers/plans/2026-05-14-rubberduck-implementation.md)

## 라이선스
TBD
```

- [ ] **Step 2: 5분 안정성 수동 테스트**

⌘R. 팝오버 열고 5분간 다른 작업하며 캐릭터를 곁눈으로 봄.
- 호흡이 끊김 없이 지속되는가?
- 깜빡임/갸웃/끄덕임이 적당한 간격으로 발생하는가?
- 시선을 빼앗기지 않는가?
- 팝오버 닫고 다시 열어도 모션이 정상 동작하는가?
- 캐릭터를 바꾸면 메뉴바 아이콘도 즉시 바뀌는가?
- 시스템 다크/라이트 모드 토글 시 메뉴바 아이콘이 자연스럽게 보이는가?

문제 있으면 해당 Task로 돌아가 수정.

- [ ] **Step 3: 모든 테스트 최종 실행**

```bash
xcodebuild test -project RubberDuck.xcodeproj -scheme RubberDuck -destination 'platform=macOS' 2>&1 | tail -30
```
Expected: 모든 테스트 PASS, 0 warnings.

- [ ] **Step 4: Commit**

```bash
git add README.md
git commit -m "docs: README 추가 + MVP 완료"
git push
```

---

## 구현 후 후속 작업 (이 plan 밖)

1. **실제 추가 포즈 에셋 생성** — `{character}-eyes-closed.png`, `{character}-mouth-open.png` 6장
   - placeholder를 실제 에셋으로 교체만 하면 모션이 시각적으로 살아남
   - NanoBanana API 셋업 또는 사용자가 처음 쓴 도구로 base 이미지 reference 첨부하여 생성
2. **메뉴바 단색 실루엣 SVG/PDF 별도 제작** — 현재 PNG를 템플릿 모드로 쓰면 작은 사이즈에서 흐릿할 수 있음. 디자이너 작업 또는 Figma에서 누끼 PNG 위에 트레이스
3. **앱 아이콘 (AppIcon.appiconset)** 추가
4. **Notarization / 배포 준비** — Apple Developer 멤버십, 코드사이닝, DMG 생성

---

## Self-Review 결과

- **스펙 커버리지:** 스펙 §2~§9의 모든 요구사항을 Task 1~18에 매핑함. §10 에셋 파이프라인은 Task 3, 15에 분산.
- **플레이스홀더 스캔:** 코드 내 `TBD` / `TODO` 없음. README 라이선스 한 곳만 TBD (의도적, 사용자 선택 필요).
- **타입/메서드 일관성 점검:**
  - `Character.{baseAsset, eyesClosedAsset, mouthOpenAsset, menubarAsset}` — Task 2 정의, Task 12·15에서 사용. 일치.
  - `MotionScheduler.{activeTilt, activeNod, pose}` — Task 9 정의, Task 10·11·12·13에서 사용. 일치.
  - `MotionScheduler.Pose.{base, eyesClosed, mouthOpen}` — Task 9 정의, Task 12 switch에서 사용. 일치.
  - `Motion.allCases` — `[blink, tilt, nod, yawn]` 4개 — Task 9 테스트와 일치.
  - `LaunchAtLoginService.isEnabled` — Task 17 정의, SettingsMenu binding에서 사용. 일치.
- **스코프:** 단일 macOS 앱, MVP 범위 명확. 분해 불필요.
