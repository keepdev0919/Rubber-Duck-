import Foundation
import CoreGraphics
import Observation

@Observable
final class AppState {
    private let defaults: UserDefaults
    private let charKey = "selectedCharacter"
    private let posXKey = "characterPosX"
    private let posYKey = "characterPosY"

    var selectedCharacter: Character {
        didSet {
            defaults.set(selectedCharacter.rawValue, forKey: charKey)
        }
    }

    /// 캐릭터 floating window의 마지막 화면 좌표. nil이면 기본 위치로 등장.
    var characterPosition: CGPoint? {
        didSet {
            if let p = characterPosition {
                defaults.set(p.x, forKey: posXKey)
                defaults.set(p.y, forKey: posYKey)
            }
        }
    }

    /// 현재 캐릭터가 데스크탑에 떠 있는지 (메모리만, 영속화 X)
    var isCharacterVisible: Bool = false

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        if let raw = defaults.string(forKey: charKey),
           let restored = Character(rawValue: raw) {
            self.selectedCharacter = restored
        } else {
            self.selectedCharacter = .duck
        }

        if defaults.object(forKey: posXKey) != nil {
            let x = defaults.double(forKey: posXKey)
            let y = defaults.double(forKey: posYKey)
            self.characterPosition = CGPoint(x: x, y: y)
        }
    }
}
