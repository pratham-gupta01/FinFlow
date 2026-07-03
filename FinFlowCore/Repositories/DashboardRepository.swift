import Foundation
import SwiftData

public protocol DashboardRepositoryProtocol: Sendable {
    func fetchSummary(for date: Date) async throws -> DashboardSummary
    func fetchCategoryBreakdown(for date: Date) async throws -> [CategoryBreakdownItem]
    func fetchBudgetProgress(for date: Date) async throws -> [BudgetProgressItem]
    func fetchMonthlyStory(for date: Date) async throws -> MonthlyFinancialStory
}

@MainActor
public final class DashboardRepository: DashboardRepositoryProtocol {
    private let context: ModelContext

    public init(context: ModelContext) {
        self.context = context
    }

    public func fetchSummary(for date: Date = .now) async throws -> DashboardSummary {
        let calendar = Calendar.current
        let monthInterval = calendar.dateInterval(of: .month, for: date)!
        let previousMonth = calendar.date(byAdding: .month, value: -1, to: date)!
        let previousInterval = calendar.dateInterval(of: .month, for: previousMonth)!

        let accounts = try context.fetch(FetchDescriptor<Account>(predicate: #Predicate { !$0.isArchived }))
        let currentBalance = accounts.reduce(Decimal.zero) { $0 + $1.balance }

        let monthFinanceTransactions = try fetchFinanceTransactions(in: monthInterval)
        let previousFinanceTransactions = try fetchFinanceTransactions(in: previousInterval)

        let monthlyIncome = sum(monthFinanceTransactions, type: .income)
        let monthlyExpenses = sum(monthFinanceTransactions, type: .expense)
        let previousIncome = sum(previousFinanceTransactions, type: .income)
        let previousExpenses = sum(previousFinanceTransactions, type: .expense)

        let savingsAccounts = accounts.filter { $0.type == .savings }
        let totalSavings = savingsAccounts.reduce(Decimal.zero) { $0 + $1.balance }

        let savingsRate = monthlyIncome > 0
            ? max(0, ((monthlyIncome - monthlyExpenses) as NSDecimalNumber).doubleValue / (monthlyIncome as NSDecimalNumber).doubleValue)
            : 0

        let budgetProgress = try await averageBudgetProgress(for: date)
        let healthScore = FinancialHealthCalculator.score(
            savingsRate: savingsRate,
            budgetProgress: budgetProgress,
            monthlyIncome: monthlyIncome,
            monthlyExpenses: monthlyExpenses,
            goals: try context.fetch(FetchDescriptor<FinancialGoal>())
        )

        let incomeChange = percentChange(current: monthlyIncome, previous: previousIncome)
        let expenseChange = percentChange(current: monthlyExpenses, previous: previousExpenses)

        return DashboardSummary(
            currentBalance: currentBalance,
            monthlyIncome: monthlyIncome,
            monthlyExpenses: monthlyExpenses,
            totalSavings: totalSavings,
            savingsRate: savingsRate,
            financialHealthScore: healthScore,
            budgetProgress: budgetProgress,
            incomeChangePercent: incomeChange,
            expenseChangePercent: expenseChange
        )
    }

    public func fetchCategoryBreakdown(for date: Date = .now) async throws -> [CategoryBreakdownItem] {
        let calendar = Calendar.current
        guard let interval = calendar.dateInterval(of: .month, for: date) else { return [] }

        let transactions = try fetchFinanceTransactions(in: interval).filter { $0.type == .expense }
        let total = transactions.reduce(Decimal.zero) { $0 + $1.amount }
        guard total > 0 else { return [] }

        var grouped: [UUID: (Category, Decimal)] = [:]
        for transaction in transactions {
            guard let category = transaction.category else { continue }
            grouped[category.id, default: (category, 0)].1 += transaction.amount
        }

        return grouped.values
            .map { category, amount in
                CategoryBreakdownItem(
                    id: category.id,
                    name: category.name,
                    amount: amount,
                    colorHex: category.colorHex,
                    iconName: category.iconName,
                    percentage: (amount as NSDecimalNumber).doubleValue / (total as NSDecimalNumber).doubleValue
                )
            }
            .sorted { ($0.amount as NSDecimalNumber).doubleValue > ($1.amount as NSDecimalNumber).doubleValue }
    }

    public func fetchBudgetProgress(for date: Date = .now) async throws -> [BudgetProgressItem] {
        let calendar = Calendar.current
        let month = calendar.component(.month, from: date)
        let year = calendar.component(.year, from: date)
        guard let interval = calendar.dateInterval(of: .month, for: date) else { return [] }

        let descriptor = FetchDescriptor<Budget>(
            predicate: #Predicate { $0.month == month && $0.year == year }
        )
        let budgets = try context.fetch(descriptor)
        let transactions = try fetchFinanceTransactions(in: interval).filter { $0.type == .expense }

        return budgets.compactMap { budget in
            guard let category = budget.category else { return nil }
            let spent = transactions
                .filter { $0.category?.id == category.id }
                .reduce(Decimal.zero) { $0 + $1.amount }

            return BudgetProgressItem(
                id: budget.id,
                categoryName: category.name,
                spent: spent,
                budget: budget.amount,
                colorHex: category.colorHex,
                iconName: category.iconName
            )
        }
    }

    public func fetchMonthlyStory(for date: Date = .now) async throws -> MonthlyFinancialStory {
        let calendar = Calendar.current
        let currentInterval = calendar.dateInterval(of: .month, for: date)!
        let previousDate = calendar.date(byAdding: .month, value: -1, to: date)!
        let previousInterval = calendar.dateInterval(of: .month, for: previousDate)!

        let current = try fetchFinanceTransactions(in: currentInterval)
        let previous = try fetchFinanceTransactions(in: previousInterval)

        let currentExpenses = sum(current, type: .expense)
        let previousExpenses = sum(previous, type: .expense)
        let currentIncome = sum(current, type: .income)
        let saved = currentIncome - currentExpenses

        let expenseDiff = previousExpenses - currentExpenses
        let headline: String
        if expenseDiff > 0 {
            headline = "You spent \(CurrencyFormatter.shared.string(from: expenseDiff)) less than last month."
        } else if expenseDiff < 0 {
            headline = "You spent \(CurrencyFormatter.shared.string(from: abs(expenseDiff))) more than last month."
        } else {
            headline = "Your spending matched last month."
        }

        var insights: [String] = []
        if saved > 0 {
            insights.append("You saved \(CurrencyFormatter.shared.string(from: saved)) this month.")
        }

        let categoryChanges = categoryChangeInsights(current: current, previous: previous)
        insights.append(contentsOf: categoryChanges.prefix(3))

        let goals = try context.fetch(FetchDescriptor<FinancialGoal>(predicate: #Predicate { !$0.isCompleted }))
        for goal in goals.prefix(2) {
            let percent = Int(goal.progress * 100)
            insights.append("You're \(percent)% toward your \(goal.title) goal.")
        }

        return MonthlyFinancialStory(headline: headline, insights: insights)
    }

    private func fetchFinanceTransactions(in interval: DateInterval) throws -> [FinanceTransaction] {
        let start = interval.start
        let end = interval.end
        let descriptor = FetchDescriptor<FinanceTransaction>(
            predicate: #Predicate { $0.date >= start && $0.date <= end }
        )
        return try context.fetch(descriptor)
    }

    private func sum(_ transactions: [FinanceTransaction], type: TransactionType) -> Decimal {
        transactions.filter { $0.type == type }.reduce(Decimal.zero) { $0 + $1.amount }
    }

    private func percentChange(current: Decimal, previous: Decimal) -> Double {
        guard previous != 0 else { return 0 }
        let diff = (current - previous) as NSDecimalNumber
        let base = previous as NSDecimalNumber
        return diff.doubleValue / base.doubleValue * 100
    }

    private func averageBudgetProgress(for date: Date) async throws -> Double {
        let items = try await fetchBudgetProgress(for: date)
        guard !items.isEmpty else { return 0 }
        return items.map(\.progress).reduce(0, +) / Double(items.count)
    }

    private func categoryChangeInsights(current: [FinanceTransaction], previous: [FinanceTransaction]) -> [String] {
        func groupedExpenses(_ transactions: [FinanceTransaction]) -> [String: Decimal] {
            Dictionary(grouping: transactions.filter { $0.type == .expense }) { $0.category?.name ?? "Other" }
                .mapValues { $0.reduce(Decimal.zero) { $0 + $1.amount } }
        }

        let currentGroups = groupedExpenses(current)
        let previousGroups = groupedExpenses(previous)

        return currentGroups.compactMap { name, amount -> String? in
            guard let previousAmount = previousGroups[name], previousAmount > 0 else { return nil }
            let change = ((amount - previousAmount) as NSDecimalNumber).doubleValue / (previousAmount as NSDecimalNumber).doubleValue * 100
            guard abs(change) >= 5 else { return nil }
            let direction = change > 0 ? "increased" : "decreased"
            return "\(name) expenses \(direction) by \(abs(Int(change)))%."
        }
    }
}
