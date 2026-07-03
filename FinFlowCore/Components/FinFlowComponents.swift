import SwiftUI

public struct FinFlowCard<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        content
            .padding(FinFlowSpacing.md)
            .background(FinFlowColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: FinFlowRadius.lg, style: .continuous))
            .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
    }
}

public struct MetricCard: View {
    let title: String
    let value: String
    let subtitle: String?
    let trend: Double?
    let accent: Color

    public init(title: String, value: String, subtitle: String? = nil, trend: Double? = nil, accent: Color = .primary) {
        self.title = title
        self.value = value
        self.subtitle = subtitle
        self.trend = trend
        self.accent = accent
    }

    public var body: some View {
        FinFlowCard {
            VStack(alignment: .leading, spacing: FinFlowSpacing.sm) {
                Text(title)
                    .font(FinFlowTypography.caption())
                    .foregroundStyle(.secondary)

                Text(value)
                    .font(FinFlowTypography.metric())
                    .foregroundStyle(accent)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)

                if let subtitle {
                    Text(subtitle)
                        .font(FinFlowTypography.caption())
                        .foregroundStyle(.secondary)
                }

                if let trend {
                    HStack(spacing: 4) {
                        Image(systemName: trend >= 0 ? "arrow.up.right" : "arrow.down.right")
                        Text(String(format: "%.1f%%", abs(trend)))
                    }
                    .font(FinFlowTypography.caption())
                    .foregroundStyle(trend >= 0 ? FinFlowColors.income : FinFlowColors.expense)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}

public struct ProgressRing: View {
    let progress: Double
    let lineWidth: CGFloat
    let color: Color

    public init(progress: Double, lineWidth: CGFloat = 10, color: Color = .accentColor) {
        self.progress = min(max(progress, 0), 1)
        self.lineWidth = lineWidth
        self.color = color
    }

    public var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.15), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.6), value: progress)
        }
        .accessibilityLabel("Progress")
        .accessibilityValue("\(Int(progress * 100)) percent")
    }
}

public struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String

    public init(icon: String, title: String, message: String) {
        self.icon = icon
        self.title = title
        self.message = message
    }

    public var body: some View {
        VStack(spacing: FinFlowSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text(title)
                .font(FinFlowTypography.title())
            Text(message)
                .font(FinFlowTypography.body())
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(FinFlowSpacing.xl)
    }
}

public struct PrimaryButton: View {
    let title: String
    let isLoading: Bool
    let action: () -> Void

    public init(_ title: String, isLoading: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.isLoading = isLoading
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Group {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text(title)
                        .font(FinFlowTypography.headline())
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, FinFlowSpacing.md)
        }
        .buttonStyle(.borderedProminent)
        .clipShape(RoundedRectangle(cornerRadius: FinFlowRadius.md, style: .continuous))
        .disabled(isLoading)
    }
}

public struct TransactionRowView: View {
    let title: String
    let subtitle: String
    let amount: String
    let iconName: String
    let colorHex: String
    let isIncome: Bool

    public init(title: String, subtitle: String, amount: String, iconName: String, colorHex: String, isIncome: Bool) {
        self.title = title
        self.subtitle = subtitle
        self.amount = amount
        self.iconName = iconName
        self.colorHex = colorHex
        self.isIncome = isIncome
    }

    public var body: some View {
        HStack(spacing: FinFlowSpacing.md) {
            ZStack {
                Circle()
                    .fill(FinFlowColors.fromHex(colorHex).opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: iconName)
                    .foregroundStyle(FinFlowColors.fromHex(colorHex))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(FinFlowTypography.headline())
                Text(subtitle)
                    .font(FinFlowTypography.caption())
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(amount)
                .font(FinFlowTypography.headline())
                .foregroundStyle(isIncome ? FinFlowColors.income : FinFlowColors.expense)
        }
        .accessibilityElement(children: .combine)
    }
}
