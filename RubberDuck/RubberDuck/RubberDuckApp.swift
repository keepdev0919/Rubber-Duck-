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
