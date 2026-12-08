import SwiftUI

struct ContentView: View {
    @AppStorage("completedPreparation") private var completedPreparation = ""
    @AppStorage("appearanceMode") private var appearanceMode = "system"
    @State private var selection: AppSection? = .dashboard
    @State private var device = DeviceSnapshot.current()

    private var completedIDs: Set<String> {
        Set(completedPreparation.split(separator: ",").map(String.init))
    }

    var body: some View {
        NavigationSplitView {
            List(AppSection.allCases, selection: $selection) { section in
                Label(section.rawValue, systemImage: section.symbol)
                    .tag(section as AppSection?)
            }
            .navigationTitle("MY APPLICATION")
            .listStyle(.sidebar)
            .scrollContentBackground(.hidden)
            .background(AppTheme.background)
        } detail: {
            Group {
                switch selection ?? .dashboard {
                case .dashboard: dashboard
                case .compatibility: CompatibilityView(device: device)
                case .preparation: PreparationView(completed: completedIDs, onToggle: toggle)
                case .security: SecurityView()
                case .packages: PackagesView()
                case .recovery: RecoveryView()
                case .settings:
                    SettingsView(appearanceMode: $appearanceMode)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppTheme.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        device = DeviceSnapshot.current()
                    } label: {
                        Label("Refresh", systemImage: "arrow.clockwise")
                    }
                    .tint(AppTheme.cyan)
                }
            }
        }
        .tint(AppTheme.crimson)
        .preferredColorScheme(appearanceMode == "light" ? .light : appearanceMode == "dark" ? .dark : nil)
    }

    private var dashboard: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 210), spacing: 14)], spacing: 14) {
                    MetricCard(title: "DEVICE", value: device.model, subtitle: device.deviceName, symbol: "ipad")
                    MetricCard(title: "IPADOS", value: device.systemVersion, subtitle: "Installed system version", symbol: "gear")
                    MetricCard(title: "BATTERY", value: device.batteryLevel.map { "\(Int($0 * 100))%" } ?? "Unavailable", subtitle: "Reported by iPadOS", symbol: "battery.75")
                    MetricCard(title: "PREPARATION", value: "\(completedIDs.count)/\(ChecklistItem.preparation.count)", subtitle: "Checklist items completed", symbol: "checkmark.circle")
                }
                VStack(alignment: .leading, spacing: 12) {
                    Text("SYSTEM STATUS").font(.headline).tracking(1.4)
                    Label("Device information is read using public iPadOS APIs.", systemImage: "checkmark.shield.fill")
                        .foregroundStyle(AppTheme.cyan)
                    Label("Jailbreak state cannot be reliably determined by this sandboxed app.", systemImage: "info.circle.fill")
                        .foregroundStyle(AppTheme.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .appPanel()
                VStack(alignment: .leading, spacing: 8) {
                    Text("QUICK ACCESS").font(.headline).tracking(1.4)
                    Text("Use the sidebar to review preparation, security guidance, package notes, and recovery information.")
                        .foregroundStyle(AppTheme.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .appPanel()
            }
            .padding(24)
            .frame(maxWidth: 1100)
            .frame(maxWidth: .infinity)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("CONTROL // CENTER")
                .font(.system(.caption, design: .monospaced, weight: .bold))
                .tracking(3)
                .foregroundStyle(AppTheme.cyan)
            Text("Welcome back.")
                .font(.system(size: 36, weight: .bold, design: .rounded))
            Text("Your iPad companion dashboard")
                .foregroundStyle(AppTheme.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 8)
    }

    private func toggle(_ id: String) {
        var values = completedIDs
        if values.contains(id) { values.remove(id) } else { values.insert(id) }
        completedPreparation = values.sorted().joined(separator: ",")
    }
}

private struct MetricCard: View {
    let title: String
    let value: String
    let subtitle: String
    let symbol: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: symbol).foregroundStyle(AppTheme.cyan)
                Spacer()
                Text(title).font(.system(.caption2, design: .monospaced, weight: .bold)).tracking(1.2).foregroundStyle(AppTheme.muted)
            }
            Text(value).font(.system(size: 25, weight: .bold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.75)
            Text(subtitle).font(.subheadline).foregroundStyle(AppTheme.muted).lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appPanel()
    }
}

private struct CompatibilityView: View {
    let device: DeviceSnapshot
    var body: some View {
        ScreenScaffold(title: "Compatibility", eyebrow: "DEVICE // PROFILE") {
            InfoPanel(title: "Detected device") {
                InfoLine(label: "Device family", value: device.model)
                InfoLine(label: "iPadOS version", value: device.systemVersion)
                InfoLine(label: "Device name", value: device.deviceName)
            }
            InfoPanel(title: "Compatibility status") {
                Label("Manual verification required", systemImage: "questionmark.circle.fill").foregroundStyle(AppTheme.cyan)
                Text("This app does not test exploits or probe system security. Compatibility depends on the exact hardware identifier, iPadOS build, and the documentation for any tool you are researching.")
                    .foregroundStyle(AppTheme.muted)
            }
            InfoPanel(title: "Research checklist") {
                Text("Confirm the exact model identifier, full iPadOS build number, supported device list, release notes, and known limitations from the tool's official documentation.")
                    .foregroundStyle(AppTheme.muted)
            }
        }
    }
}

private struct PreparationView: View {
    let completed: Set<String>
    let onToggle: (String) -> Void
    var body: some View {
        ScreenScaffold(title: "Preparation", eyebrow: "READINESS // CHECKLIST") {
            InfoPanel(title: "Before you proceed") {
                Text("Complete these general device-care steps before any major system change.")
                    .foregroundStyle(AppTheme.muted)
                ProgressView(value: Double(completed.count), total: Double(ChecklistItem.preparation.count))
                    .tint(AppTheme.crimson)
                Text("\(completed.count) of \(ChecklistItem.preparation.count) completed")
                    .font(.caption).foregroundStyle(AppTheme.muted)
            }
            ForEach(ChecklistItem.preparation) { item in
                Button { onToggle(item.id) } label: {
                    HStack(alignment: .top, spacing: 14) {
                        Image(systemName: completed.contains(item.id) ? "checkmark.circle.fill" : "circle")
                            .font(.title2).foregroundStyle(completed.contains(item.id) ? AppTheme.cyan : AppTheme.muted)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.title).fontWeight(.semibold).foregroundStyle(.primary)
                            Text(item.detail).font(.subheadline).foregroundStyle(AppTheme.muted)
                        }
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .appPanel()
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct SecurityView: View {
    var body: some View {
        ScreenScaffold(title: "Security Center", eyebrow: "DEFENSE // FIRST") {
            InfoPanel(title: "Protect your data") {
                GuidanceRow(symbol: "lock.fill", title: "Use a strong passcode", detail: "Keep device access protected and do not share your passcode.")
                GuidanceRow(symbol: "externaldrive.fill", title: "Maintain backups", detail: "Verify that backups complete and that you know how to restore them.")
                GuidanceRow(symbol: "checkmark.seal.fill", title: "Trust official sources", detail: "Avoid unknown profiles, certificates, repositories, and downloads.")
                GuidanceRow(symbol: "arrow.up.circle.fill", title: "Review security updates", detail: "Understand the security trade-offs before delaying an iPadOS update.")
            }
            InfoPanel(title: "Important") {
                Text("Never enter your Apple Account credentials into an untrusted utility or install configuration profiles from sources you cannot verify.")
                    .foregroundStyle(AppTheme.muted)
            }
        }
    }
}

private struct PackagesView: View {
    var body: some View {
        ScreenScaffold(title: "Package Notes", eyebrow: "REFERENCE // ONLY") {
            InfoPanel(title: "Package manager concepts") {
                Text("This screen is a reference area only. MyApplication does not add repositories, download packages, or install software.")
                    .foregroundStyle(AppTheme.muted)
            }
            InfoPanel(title: "Evaluate a source") {
                GuidanceRow(symbol: "person.crop.circle.badge.checkmark", title: "Maintainer identity", detail: "Check who maintains the project and whether releases are signed.")
                GuidanceRow(symbol: "doc.text.magnifyingglass", title: "Source transparency", detail: "Review source code, release history, and issue discussions.")
                GuidanceRow(symbol: "exclamationmark.triangle", title: "Risk assessment", detail: "Understand permissions, dependencies, and potential device impact.")
            }
        }
    }
}

private struct RecoveryView: View {
    var body: some View {
        ScreenScaffold(title: "Recovery", eyebrow: "RESTORE // PLAN") {
            InfoPanel(title: "If something goes wrong") {
                GuidanceRow(symbol: "1.circle.fill", title: "Stop and assess", detail: "Avoid repeatedly trying unverified fixes or installing additional tools.")
                GuidanceRow(symbol: "2.circle.fill", title: "Use trusted guidance", detail: "Follow Apple's current instructions for your iPad model.")
                GuidanceRow(symbol: "3.circle.fill", title: "Restore from backup", detail: "If a restore is required, use a known-good backup where possible.")
                GuidanceRow(symbol: "4.circle.fill", title: "Verify your data", detail: "After recovery, confirm that important files and account access are intact.")
            }
            InfoPanel(title: "Official support") {
                Link(destination: URL(string: "https://support.apple.com/ipad/restore")!) {
                    Label("Apple iPad restore support", systemImage: "arrow.up.right.square")
                }
            }
        }
    }
}

private struct SettingsView: View {
    @Binding var appearanceMode: String
    var body: some View {
        ScreenScaffold(title: "Settings", eyebrow: "PREFERENCES // LOCAL") {
            InfoPanel(title: "Appearance") {
                Picker("Appearance", selection: $appearanceMode) {
                    Text("System").tag("system")
                    Text("Dark").tag("dark")
                    Text("Light").tag("light")
                }
                .pickerStyle(.segmented)
            }
            InfoPanel(title: "About MyApplication") {
                InfoLine(label: "Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                InfoLine(label: "Platform", value: "iPadOS 17+")
                Text("An independent informational companion. No jailbreak or system modification functionality is included.")
                    .font(.footnote).foregroundStyle(AppTheme.muted)
            }
        }
    }
}

private struct ScreenScaffold<Content: View>: View {
    let title: String
    let eyebrow: String
    @ViewBuilder let content: Content
    init(title: String, eyebrow: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.eyebrow = eyebrow
        self.content = content()
    }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(eyebrow).font(.system(.caption, design: .monospaced, weight: .bold)).tracking(2).foregroundStyle(AppTheme.cyan)
                    Text(title).font(.system(size: 34, weight: .bold, design: .rounded))
                }
                content
            }
            .padding(24)
            .frame(maxWidth: 950)
            .frame(maxWidth: .infinity)
        }
    }
}

private struct InfoPanel<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title).font(.headline)
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appPanel()
    }
}

private struct InfoLine: View {
    let label: String
    let value: String
    var body: some View {
        HStack {
            Text(label).foregroundStyle(AppTheme.muted)
            Spacer()
            Text(value).fontWeight(.medium).multilineTextAlignment(.trailing)
        }
    }
}

private struct GuidanceRow: View {
    let symbol: String
    let title: String
    let detail: String
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol).foregroundStyle(AppTheme.cyan).frame(width: 24)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).fontWeight(.semibold)
                Text(detail).font(.subheadline).foregroundStyle(AppTheme.muted)
            }
        }
    }
}
