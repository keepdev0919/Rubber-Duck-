import Foundation
import Observation

@Observable
final class AppState {
    private let defaults: UserDefaults
    private let key = "selectedCharacter"

    var selectedCharacter: Character {
        didSet {
            defaults.set(selectedCharacter.rawValue, forKey: key)
        }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let raw = defaults.string(forKey: key),
           let restored = Character(rawValue: raw) {
            self.selectedCharacter = restored
        } else {
            self.selectedCharacter = .duck
        }
    }
}
