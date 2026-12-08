import Foundation
import UIKit

struct DeviceSnapshot {
    let model: String
    let systemVersion: String
    let deviceName: String
    let batteryLevel: Float?

    static func current() -> DeviceSnapshot {
        UIDevice.current.isBatteryMonitoringEnabled = true
        let level = UIDevice.current.batteryLevel
        return DeviceSnapshot(
            model: UIDevice.current.model,
            systemVersion: UIDevice.current.systemVersion,
            deviceName: UIDevice.current.name,
            batteryLevel: level >= 0 ? level : nil
        )
    }
}

struct ChecklistItem: Identifiable {
    let id: String
    let title: String
    let detail: String

    static let preparation: [ChecklistItem] = [
        .init(id: "backup", title: "Create a current backup", detail: "Keep an encrypted computer backup or an up-to-date iCloud backup."),
        .init(id: "power", title: "Charge your iPad", detail: "Start with a comfortably charged battery and reliable power."),
        .init(id: "storage", title: "Check available storage", detail: "Make sure there is enough free space for normal device operation."),
        .init(id: "research", title: "Verify device-specific information", detail: "Check trusted documentation for your exact model and iPadOS version."),
        .init(id: "recovery", title: "Know your recovery options", detail: "Review Apple's supported restore process before making changes.")
    ]
}

enum AppSection: String, CaseIterable, Identifiable {
    case dashboard = "Dashboard"
    case compatibility = "Compatibility"
    case preparation = "Preparation"
    case security = "Security Center"
    case packages = "Package Notes"
    case recovery = "Recovery"
    case settings = "Settings"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .dashboard: "square.grid.2x2.fill"
        case .compatibility: "checkmark.shield"
        case .preparation: "checklist"
        case .security: "lock.shield"
        case .packages: "shippingbox"
        case .recovery: "lifepreserver"
        case .settings: "gearshape"
        }
    }
}
