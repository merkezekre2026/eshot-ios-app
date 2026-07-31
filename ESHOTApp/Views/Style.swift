import SwiftUI

enum ESHOTStyle {
    static let blue = Color(red: 0.0, green: 0.28, blue: 0.62)
    static let cyan = Color(red: 0.0, green: 0.64, blue: 0.84)
    static let background = Color(.systemGroupedBackground)
}

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        self.init(
            red: Double((rgb >> 16) & 0xFF) / 255,
            green: Double((rgb >> 8) & 0xFF) / 255,
            blue: Double(rgb & 0xFF) / 255
        )
    }
}

struct LineBadge: View {
    let number: String
    let colorHex: String

    var body: some View {
        Text(number)
            .font(.headline.monospacedDigit())
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(Color(hex: colorHex), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .accessibilityLabel("Hat \(number)")
    }
}

struct EmptyStateView: View {
    let systemImage: String
    let title: String
    let message: String

    var body: some View {
        ContentUnavailableView(title, systemImage: systemImage, description: Text(message))
    }
}
