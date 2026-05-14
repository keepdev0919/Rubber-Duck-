import SwiftUI

@main
struct RubberDuckApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        // 모든 UI는 AppDelegate가 NSStatusItem과 NSPanel로 직접 관리.
        // Settings scene은 보이지 않지만 SwiftUI App에 최소 Scene이 필요해서 둠.
        Settings { EmptyView() }
    }
}
