import Testing
import Foundation
@testable import RubberDuck

@Suite("AppState")
struct AppStateTests {
    private func freshDefaults() -> UserDefaults {
        let name = "test-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        return d
    }

    @Test func defaultsToDuckWhenNothingSaved() {
        let state = AppState(defaults: freshDefaults())
        #expect(state.selectedCharacter == .duck)
    }

    @Test func persistsChangesToDefaults() {
        let defaults = freshDefaults()
        let state = AppState(defaults: defaults)
        state.selectedCharacter = .cat
        #expect(defaults.string(forKey: "selectedCharacter") == "cat")
    }

    @Test func restoresPersistedSelection() {
        let defaults = freshDefaults()
        defaults.set("dog", forKey: "selectedCharacter")
        let state = AppState(defaults: defaults)
        #expect(state.selectedCharacter == .dog)
    }

    @Test func ignoresInvalidPersistedValue() {
        let defaults = freshDefaults()
        defaults.set("dinosaur", forKey: "selectedCharacter")
        let state = AppState(defaults: defaults)
        #expect(state.selectedCharacter == .duck) // falls back to default
    }
}
