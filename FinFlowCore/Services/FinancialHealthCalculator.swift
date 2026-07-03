import Foundation

public enum FinancialHealthCalculator {
    public static func score(
        savingsRate: Double,
        budgetProgress: Double,
        monthlyIncome: Decimal,
        monthlyExpenses: Decimal,
        goals: [FinancialGoal]
    ) -> Int {
        var score = 0.0

        // Savings rate (0-30)
        score += min(max(savingsRate, 0), 0.5) / 0.5 * 30

        // Budget discipline (0-25) — lower usage is better up to 100%
        let budgetScore = budgetProgress <= 1 ? (1 - budgetProgress) * 25 : max(0, 25 - (budgetProgress - 1) * 50)
        score += budgetScore

        // Expense stability (0-15)
        if monthlyIncome > 0 {
            let expenseRatio = (monthlyExpenses as NSDecimalNumber).doubleValue / (monthlyIncome as NSDecimalNumber).doubleValue
            score += max(0, 15 - max(0, expenseRatio - 0.7) * 30)
        }

        // Goal progress (0-20)
        if !goals.isEmpty {
            let avgProgress = goals.map(\.progress).reduce(0, +) / Double(goals.count)
            score += avgProgress * 20
        } else {
            score += 10
        }

        // Income consistency baseline (0-10)
        score += monthlyIncome > 0 ? 10 : 0

        return Int(min(max(score.rounded(), 0), 100))
    }

    public static func recommendations(for score: Int) -> [String] {
        switch score {
        case 80...100:
            return [
                "Excellent financial health. Keep maintaining your savings rate.",
                "Consider increasing investments or accelerating goal contributions."
            ]
        case 60..<80:
            return [
                "You're on a solid path. Review categories where spending increased.",
                "Try automating monthly savings to improve consistency."
            ]
        case 40..<60:
            return [
                "Focus on reducing discretionary spending this month.",
                "Set realistic budgets for your top 3 expense categories."
            ]
        default:
            return [
                "Build an emergency fund covering at least one month of expenses.",
                "Track every transaction for two weeks to identify quick wins.",
                "Pause non-essential subscriptions temporarily."
            ]
        }
    }
}
