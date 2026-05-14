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

#Preview {
    CharacterView(character: .duck)
        .frame(width: 280, height: 240)
}
