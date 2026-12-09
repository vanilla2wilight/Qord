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

    internal static func mapServiceStatus(
        _ status: SMAppService.Status,
        isBundledApp: Bool
    ) -> LaunchAtLoginStatus {
        guard isBundledApp else {
            return .unavailable
        }
        switch status {
        case .enabled:
            return .enabled
        case .notRegistered, .notFound:
            return .notRegistered
        case .requiresApproval:
            return .requiresApproval
        @unknown default:
            return .notRegistered
        }
    }

    public func currentStatus() -> LaunchAtLoginStatus {
        Self.mapServiceStatus(SMAppService.mainApp.status, isBundledApp: isRunningFromAppBundle)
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
