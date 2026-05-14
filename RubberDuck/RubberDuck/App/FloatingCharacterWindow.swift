import AppKit
import SwiftUI

/// 데스크탑 위에 떠 있는 캐릭터 윈도우.
/// borderless, transparent, always-on-top, drag-anywhere.
@MainActor
final class FloatingCharacterWindow: NSObject, NSWindowDelegate {
    private let appState: AppState
    private let scheduler: MotionScheduler
    private var panel: NSPanel?

    private static let panelSize = NSSize(width: 360, height: 360)

    init(appState: AppState, scheduler: MotionScheduler) {
        self.appState = appState
        self.scheduler = scheduler
        super.init()
    }

    func toggle() {
        if appState.isCharacterVisible {
            hide()
        } else {
            show()
        }
    }

    func show() {
        if panel == nil {
            createPanel()
        }
        panel?.makeKeyAndOrderFront(nil)
        appState.isCharacterVisible = true
        scheduler.start()
    }

    func hide() {
        panel?.orderOut(nil)
        appState.isCharacterVisible = false
        scheduler.stop()
    }

    private func createPanel() {
        let origin = appState.characterPosition ?? defaultOrigin()
        let frame = NSRect(origin: origin, size: Self.panelSize)

        let panel = NSPanel(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.isMovableByWindowBackground = true
        panel.hidesOnDeactivate = false
        panel.delegate = self

        // SwiftUI가 캐릭터를 다시 그리도록 AppState 변화 관찰하는 root view 사용
        let host = NSHostingView(rootView: CharacterFloatingRoot(appState: appState, scheduler: scheduler))
        host.frame = NSRect(origin: .zero, size: Self.panelSize)
        panel.contentView = host

        self.panel = panel
    }

    private func defaultOrigin() -> CGPoint {
        guard let screen = NSScreen.main else { return .zero }
        let visible = screen.visibleFrame
        let x = visible.maxX - Self.panelSize.width - 40
        let y = visible.minY + 40
        return CGPoint(x: x, y: y)
    }

    // MARK: - NSWindowDelegate

    func windowDidMove(_ notification: Notification) {
        guard let panel = notification.object as? NSPanel else { return }
        appState.characterPosition = panel.frame.origin
    }
}

/// 캐릭터를 감싸는 SwiftUI root — AppState 변화를 추적하여 캐릭터 교체 반영.
private struct CharacterFloatingRoot: View {
    @Bindable var appState: AppState
    let scheduler: MotionScheduler

    var body: some View {
        CharacterView(character: appState.selectedCharacter,
                      scheduler: scheduler)
            .frame(width: 360, height: 360)
            .background(Color.clear)
    }
}
