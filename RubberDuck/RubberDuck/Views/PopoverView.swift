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
