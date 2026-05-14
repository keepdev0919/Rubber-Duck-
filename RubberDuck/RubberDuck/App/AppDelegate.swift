import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let appState = AppState()
    let scheduler = MotionScheduler()
    let launchService = LaunchAtLoginService()

    private var statusItem: NSStatusItem!
    private var floatingWindow: FloatingCharacterWindow!

    private var characterObservation: NSKeyValueObservation?

    func applicationDidFinishLaunching(_ notification: Notification) {
        floatingWindow = FloatingCharacterWindow(appState: appState, scheduler: scheduler)

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.target = self
        statusItem.button?.action = #selector(statusItemClicked(_:))
        statusItem.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])

        applyStatusItemIcon()

        // selectedCharacter 변화 추적 (Observation으로)
        withObservationTracking {
            _ = appState.selectedCharacter
        } onChange: { [weak self] in
            Task { @MainActor in
                self?.applyStatusItemIcon()
            }
        }
    }

    @objc private func statusItemClicked(_ sender: NSStatusBarButton) {
        guard let event = NSApp.currentEvent else { return }
        if event.type == .rightMouseUp {
            showContextMenu()
        } else {
            floatingWindow.toggle()
        }
    }

    private func applyStatusItemIcon() {
        let name = appState.selectedCharacter.menubarAsset
        if let img = NSImage(named: name) {
            img.isTemplate = true
            img.size = NSSize(width: 18, height: 18)
            statusItem.button?.image = img
        }
        // 캐릭터 변화 다시 관찰
        withObservationTracking {
            _ = appState.selectedCharacter
        } onChange: { [weak self] in
            Task { @MainActor in
                self?.applyStatusItemIcon()
            }
        }
    }

    private func showContextMenu() {
        let menu = NSMenu()

        // 캐릭터 선택
        for c in Character.allCases {
            let item = NSMenuItem(title: c.displayName,
                                  action: #selector(selectCharacter(_:)),
                                  keyEquivalent: "")
            item.target = self
            item.representedObject = c.rawValue
            item.state = (c == appState.selectedCharacter) ? .on : .off
            menu.addItem(item)
        }

        menu.addItem(.separator())

        let launchItem = NSMenuItem(title: "로그인 시 자동 시작",
                                    action: #selector(toggleLaunchAtLogin),
                                    keyEquivalent: "")
        launchItem.target = self
        launchItem.state = launchService.isEnabled ? .on : .off
        menu.addItem(launchItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "러버덕 종료",
                                  action: #selector(quit),
                                  keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        // 메뉴 표시 (한 번만)
        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    @objc private func selectCharacter(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let c = Character(rawValue: raw) else { return }
        appState.selectedCharacter = c
        applyStatusItemIcon()
    }

    @objc private func toggleLaunchAtLogin() {
        launchService.isEnabled.toggle()
    }

    @objc private func quit() {
        NSApplication.shared.terminate(nil)
    }
}
