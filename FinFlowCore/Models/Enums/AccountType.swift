import Foundation

public enum AccountType: String, Codable, CaseIterable, Sendable {
    case cash
    case savings
    case checking
    case creditCard
    case investment
    case wallet
    case business

    public var displayName: String {
        switch self {
        case .cash: return "Cash"
        case .savings: return "Savings"
        case .checking: return "Checking"
        case .creditCard: return "Credit Card"
        case .investment: return "Investment"
        case .wallet: return "Wallet"
        case .business: return "Business"
        }
    }

    public var systemImage: String {
        switch self {
        case .cash: return "banknote.fill"
        case .savings: return "building.columns.fill"
        case .checking: return "creditcard.fill"
        case .creditCard: return "creditcard.and.123"
        case .investment: return "chart.line.uptrend.xyaxis"
        case .wallet: return "wallet.pass.fill"
        case .business: return "briefcase.fill"
        }
    }
}
