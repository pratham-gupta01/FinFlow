import Foundation
import SwiftData

public enum FinFlowData {
    public static let schema = Schema([
        UserProfile.self,
        Account.self,
        Category.self,
        FinanceTransaction.self,
        Budget.self,
        FinancialGoal.self,
        RecurringTransaction.self
    ])
}
