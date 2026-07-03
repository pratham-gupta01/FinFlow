import XCTest
@testable import FinFlowCore

final class FinancialHealthCalculatorTests: XCTestCase {
    func testExcellentScoreWithStrongMetrics() {
        let score = FinancialHealthCalculator.score(
            savingsRate: 0.4,
            budgetProgress: 0.5,
            monthlyIncome: 100_000,
            monthlyExpenses: 60_000,
            goals: [makeGoal(progress: 0.8)]
        )

        XCTAssertGreaterThanOrEqual(score, 70)
    }

    func testLowScoreWithPoorMetrics() {
        let score = FinancialHealthCalculator.score(
            savingsRate: 0,
            budgetProgress: 1.2,
            monthlyIncome: 0,
            monthlyExpenses: 50_000,
            goals: []
        )

        XCTAssertLessThan(score, 40)
    }

    func testRecommendationsForLowScore() {
        let recommendations = FinancialHealthCalculator.recommendations(for: 30)
        XCTAssertFalse(recommendations.isEmpty)
        XCTAssertTrue(recommendations.contains(where: { $0.contains("emergency fund") }))
    }

    private func makeGoal(progress: Double) -> FinancialGoal {
        FinancialGoal(
            title: "Test",
            targetAmount: 100,
            currentAmount: Decimal(progress * 100),
            targetDate: .now
        )
    }
}

final class CurrencyFormatterTests: XCTestCase {
    func testFormatsINRWithoutDecimals() {
        let formatted = CurrencyFormatter.shared.string(from: Decimal(12500))
        XCTAssertTrue(formatted.contains("12"))
        XCTAssertTrue(formatted.contains("500") || formatted.contains("12,500") || formatted.contains("12500"))
    }
}
