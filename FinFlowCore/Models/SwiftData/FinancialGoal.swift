import Foundation
import SwiftData

@Model
public final class FinancialGoal {
    @Attribute(.unique) public var id: UUID
    public var title: String
    public var targetAmount: Decimal
    public var currentAmount: Decimal
    public var targetDate: Date
    public var monthlyContribution: Decimal
    public var iconName: String
    public var colorHex: String
    public var isCompleted: Bool
    public var completedAt: Date?
    public var createdAt: Date

    public var progress: Double {
        guard targetAmount > 0 else { return 0 }
        let ratio = (currentAmount as NSDecimalNumber).doubleValue / (targetAmount as NSDecimalNumber).doubleValue
        return min(max(ratio, 0), 1)
    }

    public init(
        id: UUID = UUID(),
        title: String,
        targetAmount: Decimal,
        currentAmount: Decimal = 0,
        targetDate: Date,
        monthlyContribution: Decimal = 0,
        iconName: String = "target",
        colorHex: String = "#34C759",
        isCompleted: Bool = false,
        completedAt: Date? = nil,
        createdAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.targetAmount = targetAmount
        self.currentAmount = currentAmount
        self.targetDate = targetDate
        self.monthlyContribution = monthlyContribution
        self.iconName = iconName
        self.colorHex = colorHex
        self.isCompleted = isCompleted
        self.completedAt = completedAt
        self.createdAt = createdAt
    }
}
