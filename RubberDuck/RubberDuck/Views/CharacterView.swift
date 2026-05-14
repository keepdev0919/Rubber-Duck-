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
