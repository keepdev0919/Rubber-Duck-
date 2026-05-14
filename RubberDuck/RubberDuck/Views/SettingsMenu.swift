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
