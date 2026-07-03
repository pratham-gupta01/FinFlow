import Foundation
import SwiftData

public protocol SeedDataServiceProtocol: Sendable {
    func seedIfNeeded() async throws
}

@MainActor
public final class SeedDataService: SeedDataServiceProtocol {
    private let context: ModelContext
    private let seededKey = "finflow.seed.completed"

    public init(context: ModelContext) {
        self.context = context
    }

    public func seedIfNeeded() async throws {
        guard !UserDefaults.standard.bool(forKey: seededKey) else { return }

        let categories = DefaultCategories.all
        categories.forEach { context.insert($0) }

        let checking = Account(name: "Primary Checking", type: .checking, balance: 125_000, colorHex: "#007AFF", iconName: "creditcard.fill")
        let savings = Account(name: "Emergency Fund", type: .savings, balance: 250_000, colorHex: "#34C759", iconName: "building.columns.fill")
        let wallet = Account(name: "Cash Wallet", type: .wallet, balance: 8_500, colorHex: "#FF9500", iconName: "wallet.pass.fill")
        let credit = Account(name: "Credit Card", type: .creditCard, balance: -18_000, colorHex: "#FF3B30", iconName: "creditcard.and.123")

        [checking, savings, wallet, credit].forEach { context.insert($0) }

        let food = categories.first { $0.name == "Food" }!
        let travel = categories.first { $0.name == "Travel" }!
        let shopping = categories.first { $0.name == "Shopping" }!
        let salary = categories.first { $0.name == "Salary" }!
        let utilities = categories.first { $0.name == "Utilities" }!
        let entertainment = categories.first { $0.name == "Entertainment" }!

        let calendar = Calendar.current
        let now = Date.now

        let sampleFinanceTransactions: [FinanceTransaction] = [
            FinanceTransaction(title: "Monthly Salary", amount: 95_000, type: .income, date: calendar.date(byAdding: .day, value: -2, to: now)!, account: checking, category: salary),
            FinanceTransaction(title: "Grocery Run", amount: 3_200, type: .expense, date: calendar.date(byAdding: .day, value: -1, to: now)!, merchant: "BigBasket", account: checking, category: food),
            FinanceTransaction(title: "Uber Ride", amount: 450, type: .expense, date: calendar.date(byAdding: .day, value: -1, to: now)!, merchant: "Uber", account: wallet, category: travel),
            FinanceTransaction(title: "Amazon Purchase", amount: 5_999, type: .expense, date: calendar.date(byAdding: .day, value: -3, to: now)!, merchant: "Amazon", account: credit, category: shopping),
            FinanceTransaction(title: "Electricity Bill", amount: 2_800, type: .expense, date: calendar.date(byAdding: .day, value: -5, to: now)!, account: checking, category: utilities),
            FinanceTransaction(title: "Netflix", amount: 649, type: .expense, date: calendar.date(byAdding: .day, value: -7, to: now)!, merchant: "Netflix", account: credit, category: entertainment),
            FinanceTransaction(title: "Savings Transfer", amount: 15_000, type: .transfer, date: calendar.date(byAdding: .day, value: -4, to: now)!, account: checking, transferToAccount: savings),
            FinanceTransaction(title: "Freelance Project", amount: 25_000, type: .income, date: calendar.date(byAdding: .day, value: -10, to: now)!, account: checking, category: categories.first { $0.name == "Freelancing" }!),
            FinanceTransaction(title: "Restaurant Dinner", amount: 1_850, type: .expense, date: calendar.date(byAdding: .day, value: -2, to: now)!, merchant: "Social", account: wallet, category: food),
            FinanceTransaction(title: "Fuel", amount: 3_500, type: .expense, date: calendar.date(byAdding: .day, value: -6, to: now)!, merchant: "Indian Oil", account: wallet, category: categories.first { $0.name == "Fuel" }!)
        ]
        sampleFinanceTransactions.forEach { context.insert($0) }

        let budgets = [
            Budget(amount: 10_000, month: calendar.component(.month, from: now), year: calendar.component(.year, from: now), category: food),
            Budget(amount: 5_000, month: calendar.component(.month, from: now), year: calendar.component(.year, from: now), category: shopping),
            Budget(amount: 7_000, month: calendar.component(.month, from: now), year: calendar.component(.year, from: now), category: travel)
        ]
        budgets.forEach { context.insert($0) }

        let goals = [
            FinancialGoal(title: "MacBook Pro", targetAmount: 180_000, currentAmount: 95_000, targetDate: calendar.date(byAdding: .month, value: 4, to: now)!, monthlyContribution: 20_000, iconName: "laptopcomputer", colorHex: "#5856D6"),
            FinancialGoal(title: "Vacation to Goa", targetAmount: 60_000, currentAmount: 22_000, targetDate: calendar.date(byAdding: .month, value: 3, to: now)!, monthlyContribution: 12_000, iconName: "airplane", colorHex: "#FF9500"),
            FinancialGoal(title: "Emergency Fund", targetAmount: 500_000, currentAmount: 250_000, targetDate: calendar.date(byAdding: .year, value: 1, to: now)!, monthlyContribution: 20_000, iconName: "shield.fill", colorHex: "#34C759")
        ]
        goals.forEach { context.insert($0) }

        let recurring = [
            RecurringTransaction(title: "Rent", amount: 25_000, type: .expense, frequency: .monthly, nextDueDate: calendar.date(byAdding: .day, value: 5, to: now)!, account: checking, category: categories.first { $0.name == "Bills" }!),
            RecurringTransaction(title: "Netflix", amount: 649, type: .expense, frequency: .monthly, nextDueDate: calendar.date(byAdding: .day, value: 12, to: now)!, isSubscription: true, account: credit, category: entertainment),
            RecurringTransaction(title: "Spotify", amount: 119, type: .expense, frequency: .monthly, nextDueDate: calendar.date(byAdding: .day, value: 18, to: now)!, isSubscription: true, account: credit, category: entertainment),
            RecurringTransaction(title: "Internet", amount: 999, type: .expense, frequency: .monthly, nextDueDate: calendar.date(byAdding: .day, value: 8, to: now)!, isSubscription: true, account: checking, category: utilities)
        ]
        recurring.forEach { context.insert($0) }

        try context.save()
        UserDefaults.standard.set(true, forKey: seededKey)
    }
}

public enum DefaultCategories {
    public static let all: [Category] = [
        Category(name: "Food", iconName: "fork.knife", colorHex: "#FF9500", type: .expense, isDefault: true, sortOrder: 1),
        Category(name: "Travel", iconName: "car.fill", colorHex: "#5856D6", type: .expense, isDefault: true, sortOrder: 2),
        Category(name: "Fuel", iconName: "fuelpump.fill", colorHex: "#FF3B30", type: .expense, isDefault: true, sortOrder: 3),
        Category(name: "Shopping", iconName: "bag.fill", colorHex: "#FF2D55", type: .expense, isDefault: true, sortOrder: 4),
        Category(name: "Entertainment", iconName: "tv.fill", colorHex: "#AF52DE", type: .expense, isDefault: true, sortOrder: 5),
        Category(name: "Healthcare", iconName: "heart.fill", colorHex: "#FF375F", type: .expense, isDefault: true, sortOrder: 6),
        Category(name: "Education", iconName: "book.fill", colorHex: "#5AC8FA", type: .expense, isDefault: true, sortOrder: 7),
        Category(name: "Utilities", iconName: "bolt.fill", colorHex: "#FFD60A", type: .expense, isDefault: true, sortOrder: 8),
        Category(name: "Bills", iconName: "doc.text.fill", colorHex: "#8E8E93", type: .expense, isDefault: true, sortOrder: 9),
        Category(name: "Investment", iconName: "chart.line.uptrend.xyaxis", colorHex: "#34C759", type: .expense, isDefault: true, sortOrder: 10),
        Category(name: "Salary", iconName: "indianrupeesign.circle.fill", colorHex: "#34C759", type: .income, isDefault: true, sortOrder: 11),
        Category(name: "Freelancing", iconName: "briefcase.fill", colorHex: "#007AFF", type: .income, isDefault: true, sortOrder: 12)
    ]
}
