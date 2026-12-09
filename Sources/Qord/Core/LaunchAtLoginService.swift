import Foundation
import ServiceManagement

public enum LaunchAtLoginStatus: Equatable, Sendable {
    case enabled
    case notRegistered
    case requiresApproval
    case unavailable

    public var isEnabled: Bool {
        self == .enabled
    }
}

public enum LaunchAtLoginError: LocalizedError, Equatable {
    case notBundledApp

    public var errorDescription: String? {
        switch self {
        case .notBundledApp:
            return "请从 Qord.app 应用包启动后再设置开机自启"
        }
    }
}

public protocol LaunchAtLoginManaging: Sendable {
    func currentStatus() -> LaunchAtLoginStatus
    func register() throws
    func unregister() throws
    func openSystemSettingsLoginItems()
}

public struct SystemLaunchAtLoginManager: LaunchAtLoginManaging {
    public init() {}

    private var isRunningFromAppBundle: Bool {
        Bundle.main.bundleURL.pathExtension.lowercased() == "app"
    }

    public func currentStatus() -> LaunchAtLoginStatus {
        guard isRunningFromAppBundle else {
            return .unavailable
        }
        switch SMAppService.mainApp.status {
        case .enabled:
            return .enabled
        case .notRegistered:
            return .notRegistered
        case .requiresApproval:
            return .requiresApproval
        case .notFound:
            return .unavailable
        @unknown default:
            return .notRegistered
        }
    }

    public func register() throws {
        guard isRunningFromAppBundle else {
            throw LaunchAtLoginError.notBundledApp
        }
        try SMAppService.mainApp.register()
    }

    public func unregister() throws {
        guard isRunningFromAppBundle else {
            throw LaunchAtLoginError.notBundledApp
        }
        try SMAppService.mainApp.unregister()
    }

    public func openSystemSettingsLoginItems() {
        SMAppService.openSystemSettingsLoginItems()
    }
}
