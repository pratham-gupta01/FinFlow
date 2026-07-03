import Foundation

public struct DashboardSummary: Sendable, Equatable {
    public let currentBalance: Decimal
    public let monthlyIncome: Decimal
    public let monthlyExpenses: Decimal
    public let totalSavings: Decimal
    public let savingsRate: Double
    public let financialHealthScore: Int
    public let budgetProgress: Double
    public let incomeChangePercent: Double
    public let expenseChangePercent: Double

    public init(
        currentBalance: Decimal,
        monthlyIncome: Decimal,
        monthlyExpenses: Decimal,
        totalSavings: Decimal,
        savingsRate: Double,
        financialHealthScore: Int,
        budgetProgress: Double,
        incomeChangePercent: Double,
        expenseChangePercent: Double
    ) {
        self.currentBalance = currentBalance
        self.monthlyIncome = monthlyIncome
        self.monthlyExpenses = monthlyExpenses
        self.totalSavings = totalSavings
        self.savingsRate = savingsRate
        self.financialHealthScore = financialHealthScore
        self.budgetProgress = budgetProgress
        self.incomeChangePercent = incomeChangePercent
        self.expenseChangePercent = expenseChangePercent
    }
}

public struct CategoryBreakdownItem: Sendable, Identifiable, Equatable {
    public let id: UUID
    public let name: String
    public let amount: Decimal
    public let colorHex: String
    public let iconName: String
    public let percentage: Double

    public init(id: UUID, name: String, amount: Decimal, colorHex: String, iconName: String, percentage: Double) {
        self.id = id
        self.name = name
        self.amount = amount
        self.colorHex = colorHex
        self.iconName = iconName
        self.percentage = percentage
    }
}

public struct MonthlyFinancialStory: Sendable, Equatable {
    public let headline: String
    public let insights: [String]

    public init(headline: String, insights: [String]) {
        self.headline = headline
        self.insights = insights
    }
}

public struct BudgetProgressItem: Sendable, Identifiable, Equatable {
    public let id: UUID
    public let categoryName: String
    public let spent: Decimal
    public let budget: Decimal
    public let colorHex: String
    public let iconName: String

    public var progress: Double {
        guard budget > 0 else { return 0 }
        let ratio = (spent as NSDecimalNumber).doubleValue / (budget as NSDecimalNumber).doubleValue
        return min(max(ratio, 0), 1)
    }

    public init(id: UUID, categoryName: String, spent: Decimal, budget: Decimal, colorHex: String, iconName: String) {
        self.id = id
        self.categoryName = categoryName
        self.spent = spent
        self.budget = budget
        self.colorHex = colorHex
        self.iconName = iconName
    }
}

public struct AuthSession: Sendable, Equatable {
    public let userID: UUID
    public let email: String
    public let fullName: String
    public let biometricEnabled: Bool

    public init(userID: UUID, email: String, fullName: String, biometricEnabled: Bool) {
        self.userID = userID
        self.email = email
        self.fullName = fullName
        self.biometricEnabled = biometricEnabled
    }
}

public enum AuthError: LocalizedError, Sendable {
    case invalidCredentials
    case emailAlreadyExists
    case weakPassword
    case userNotFound
    case biometricUnavailable

    public var errorDescription: String? {
        switch self {
        case .invalidCredentials: return "Invalid email or password."
        case .emailAlreadyExists: return "An account with this email already exists."
        case .weakPassword: return "Password must be at least 8 characters."
        case .userNotFound: return "No account found with this email."
        case .biometricUnavailable: return "Biometric authentication is not available."
        }
    }
}
