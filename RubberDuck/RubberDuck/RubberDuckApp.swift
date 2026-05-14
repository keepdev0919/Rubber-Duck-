import SwiftUI

@main
struct RubberDuckApp: App {
    @State private var appState = AppState()

    var body: some Scene {
        MenuBarExtra {
            PopoverView()
                .environment(appState)
        } label: {
            Image(appState.selectedCharacter.menubarAsset)
        }
        .menuBarExtraStyle(.window)
    }
}
