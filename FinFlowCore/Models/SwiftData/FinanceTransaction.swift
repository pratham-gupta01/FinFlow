import Foundation
import SwiftData

@Model
public final class FinanceTransaction {
    @Attribute(.unique) public var id: UUID
    public var title: String
    public var amount: Decimal
    public var typeRaw: String
    public var date: Date
    public var notes: String
    public var tags: [String]
    public var paymentMethod: String
    public var merchant: String
    public var createdAt: Date
    public var updatedAt: Date

    public var account: Account?
    public var category: Category?
    public var transferToAccount: Account?

    public var type: TransactionType {
        get { TransactionType(rawValue: typeRaw) ?? .expense }
        set { typeRaw = newValue.rawValue }
    }

    public init(
        id: UUID = UUID(),
        title: String,
        amount: Decimal,
        type: TransactionType,
        date: Date = .now,
        notes: String = "",
        tags: [String] = [],
        paymentMethod: String = "Cash",
        merchant: String = "",
        account: Account? = nil,
        category: Category? = nil,
        transferToAccount: Account? = nil,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.typeRaw = type.rawValue
        self.date = date
        self.notes = notes
        self.tags = tags
        self.paymentMethod = paymentMethod
        self.merchant = merchant
        self.account = account
        self.category = category
        self.transferToAccount = transferToAccount
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
