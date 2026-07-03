import Foundation
import SwiftData

@Model
public final class Budget {
    @Attribute(.unique) public var id: UUID
    public var amount: Decimal
    public var month: Int
    public var year: Int
    public var alertThreshold: Double
    public var createdAt: Date

    public var category: Category?

    public init(
        id: UUID = UUID(),
        amount: Decimal,
        month: Int,
        year: Int,
        category: Category? = nil,
        alertThreshold: Double = 0.85,
        createdAt: Date = .now
    ) {
        self.id = id
        self.amount = amount
        self.month = month
        self.year = year
        self.category = category
        self.alertThreshold = alertThreshold
        self.createdAt = createdAt
    }
}
