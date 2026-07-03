import Foundation
import SwiftData

@Model
public final class Category {
    @Attribute(.unique) public var id: UUID
    public var name: String
    public var iconName: String
    public var colorHex: String
    public var typeRaw: String
    public var isDefault: Bool
    public var isArchived: Bool
    public var sortOrder: Int

    @Relationship(deleteRule: .nullify, inverse: \FinanceTransaction.category)
    public var transactions: [FinanceTransaction]?

    @Relationship(deleteRule: .nullify, inverse: \Budget.category)
    public var budgets: [Budget]?

    public var type: TransactionType {
        get { TransactionType(rawValue: typeRaw) ?? .expense }
        set { typeRaw = newValue.rawValue }
    }

    public init(
        id: UUID = UUID(),
        name: String,
        iconName: String,
        colorHex: String,
        type: TransactionType,
        isDefault: Bool = false,
        isArchived: Bool = false,
        sortOrder: Int = 0
    ) {
        self.id = id
        self.name = name
        self.iconName = iconName
        self.colorHex = colorHex
        self.typeRaw = type.rawValue
        self.isDefault = isDefault
        self.isArchived = isArchived
        self.sortOrder = sortOrder
    }
}
