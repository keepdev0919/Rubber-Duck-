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
