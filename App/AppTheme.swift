import SwiftUI

enum AppTheme {
    static let background = Color(red: 0.035, green: 0.045, blue: 0.075)
    static let panel = Color(red: 0.075, green: 0.085, blue: 0.125)
    static let elevated = Color(red: 0.105, green: 0.115, blue: 0.16)
    static let crimson = Color(red: 0.95, green: 0.16, blue: 0.30)
    static let cyan = Color(red: 0.20, green: 0.82, blue: 0.92)
    static let muted = Color.white.opacity(0.58)
    static let border = Color.white.opacity(0.09)

    static let gradient = LinearGradient(
        colors: [crimson.opacity(0.95), Color(red: 0.55, green: 0.12, blue: 0.32)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

struct PanelModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(18)
            .background(AppTheme.panel, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(AppTheme.border, lineWidth: 1)
            }
    }
}

extension View {
    func appPanel() -> some View { modifier(PanelModifier()) }
}
