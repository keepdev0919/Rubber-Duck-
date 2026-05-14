import Foundation
import ServiceManagement

@Observable
final class LaunchAtLoginService {
    var isEnabled: Bool {
        didSet {
            guard oldValue != isEnabled else { return }
            apply(enabled: isEnabled)
        }
    }

    init() {
        self.isEnabled = (SMAppService.mainApp.status == .enabled)
    }

    private func apply(enabled: Bool) {
        do {
            if enabled {
                if SMAppService.mainApp.status != .enabled {
                    try SMAppService.mainApp.register()
                }
            } else {
                if SMAppService.mainApp.status == .enabled {
                    try SMAppService.mainApp.unregister()
                }
            }
        } catch {
            // 사용자가 시스템 설정에서 직접 끄거나, 권한 거부 시 발생.
            // 실패하면 상태를 실제 status로 되돌림 (무한 루프 방지를 위해 비교 가드 있음).
            isEnabled = (SMAppService.mainApp.status == .enabled)
        }
    }
}
