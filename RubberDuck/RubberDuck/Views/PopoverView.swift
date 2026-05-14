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
