import SwiftUI

struct CharacterView: View {
    let character: Character
    let scheduler: MotionScheduler

    @State private var breathing = false

    var body: some View {
        Image(currentAsset)
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: 350, height: 350)
            .scaleEffect((breathing ? 1.02 : 1.00) * (scheduler.pose == .mouthOpen ? 1.05 : 1.00))
            .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true),
                       value: breathing)
            .animation(.easeOut(duration: 0.4), value: scheduler.pose)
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
}
