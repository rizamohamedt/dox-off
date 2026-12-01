import Combine
import ServiceManagement

@MainActor
final class LaunchAtLogin: ObservableObject {
    @Published private(set) var enabled = SMAppService.mainApp.status == .enabled
    @Published private(set) var errorMessage: String?

    func setEnabled(_ value: Bool) {
        do {
            if value {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            enabled = SMAppService.mainApp.status == .enabled
            errorMessage = nil
        } catch {
            enabled = SMAppService.mainApp.status == .enabled
            errorMessage = error.localizedDescription
        }
    }

    func refresh() {
        enabled = SMAppService.mainApp.status == .enabled
    }
}
