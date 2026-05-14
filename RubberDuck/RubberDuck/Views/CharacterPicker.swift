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
