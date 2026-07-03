import SwiftUI

public enum FinFlowColors {
    public static let accent = Color.accentColor
    public static let income = Color.green
    public static let expense = Color.red
    public static let transfer = Color.blue
    public static let cardBackground = Color(.secondarySystemGroupedBackground)
    public static let groupedBackground = Color(.systemGroupedBackground)

    public static func fromHex(_ hex: String) -> Color {
        let sanitized = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: sanitized).scanHexInt64(&int)

        let r, g, b: Double
        switch sanitized.count {
        case 6:
            r = Double((int >> 16) & 0xFF) / 255
            g = Double((int >> 8) & 0xFF) / 255
            b = Double(int & 0xFF) / 255
        default:
            r = 0; g = 0; b = 0
        }
        return Color(red: r, green: g, blue: b)
    }
}

public enum FinFlowTypography {
    public static func largeTitle() -> Font { .system(.largeTitle, design: .rounded).weight(.bold) }
    public static func title() -> Font { .system(.title2, design: .rounded).weight(.semibold) }
    public static func headline() -> Font { .system(.headline, design: .rounded).weight(.semibold) }
    public static func body() -> Font { .system(.body, design: .rounded) }
    public static func caption() -> Font { .system(.caption, design: .rounded) }
    public static func metric() -> Font { .system(size: 28, weight: .bold, design: .rounded) }
}

public enum FinFlowSpacing {
    public static let xs: CGFloat = 4
    public static let sm: CGFloat = 8
    public static let md: CGFloat = 16
    public static let lg: CGFloat = 24
    public static let xl: CGFloat = 32
}

public enum FinFlowRadius {
    public static let sm: CGFloat = 12
    public static let md: CGFloat = 16
    public static let lg: CGFloat = 24
}
