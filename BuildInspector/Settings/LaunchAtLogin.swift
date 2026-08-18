import ServiceManagement

/// Thin wrapper around `SMAppService.mainApp` for "launch at login".
enum LaunchAtLogin {
    static func setEnabled(_ enabled: Bool) {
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
            // Non-fatal: launch-at-login is a convenience, not core function.
            // Surfaced only via console logging for v0.
            print("LaunchAtLogin: failed to update registration — \(error)")
        }
    }
}
