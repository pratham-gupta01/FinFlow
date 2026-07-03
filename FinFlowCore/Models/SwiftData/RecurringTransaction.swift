import Foundation
import SwiftData

@Model
public final class RecurringTransaction {
    @Attribute(.unique) public var id: UUID
    public var title: String
    public var amount: Decimal
    public var typeRaw: String
    public var frequencyRaw: String
    public var nextDueDate: Date
    public var isSubscription: Bool
    public var isActive: Bool
    public var reminderEnabled: Bool
    public var notes: String
    public var createdAt: Date

    public var account: Account?
    public var category: Category?

    public var type: TransactionType {
        get { TransactionType(rawValue: typeRaw) ?? .expense }
        set { typeRaw = newValue.rawValue }
    }

    public var frequency: RecurrenceFrequency {
        get { RecurrenceFrequency(rawValue: frequencyRaw) ?? .monthly }
        set { frequencyRaw = newValue.rawValue }
    }

    public init(
        id: UUID = UUID(),
        title: String,
        amount: Decimal,
        type: TransactionType,
        frequency: RecurrenceFrequency,
        nextDueDate: Date,
        isSubscription: Bool = false,
        isActive: Bool = true,
        reminderEnabled: Bool = true,
        notes: String = "",
        account: Account? = nil,
        category: Category? = nil,
        createdAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.typeRaw = type.rawValue
        self.frequencyRaw = frequency.rawValue
        self.nextDueDate = nextDueDate
        self.isSubscription = isSubscription
        self.isActive = isActive
        self.reminderEnabled = reminderEnabled
        self.notes = notes
        self.account = account
        self.category = category
        self.createdAt = createdAt
    }
}
