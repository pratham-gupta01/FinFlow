import Foundation
import SwiftData

public protocol AccountRepositoryProtocol: Sendable {
    func fetchAll(includeArchived: Bool) async throws -> [Account]
    func save(_ account: Account) async throws
    func delete(_ account: Account) async throws
    func transfer(from source: Account, to destination: Account, amount: Decimal, title: String) async throws
}

@MainActor
public final class AccountRepository: AccountRepositoryProtocol {
    private let context: ModelContext

    public init(context: ModelContext) {
        self.context = context
    }

    public func fetchAll(includeArchived: Bool = false) async throws -> [Account] {
        let descriptor: FetchDescriptor<Account>
        if includeArchived {
            descriptor = FetchDescriptor<Account>(sortBy: [SortDescriptor(\.name)])
        } else {
            descriptor = FetchDescriptor<Account>(
                predicate: #Predicate { !$0.isArchived },
                sortBy: [SortDescriptor(\.name)]
            )
        }
        return try context.fetch(descriptor)
    }

    public func save(_ account: Account) async throws {
        account.updatedAt = .now
        context.insert(account)
        try context.save()
    }

    public func delete(_ account: Account) async throws {
        context.delete(account)
        try context.save()
    }

    public func transfer(from source: Account, to destination: Account, amount: Decimal, title: String) async throws {
        guard amount > 0 else { return }
        guard source.id != destination.id else { return }

        source.balance -= amount
        destination.balance += amount
        source.updatedAt = .now
        destination.updatedAt = .now

        let transfer = FinanceTransaction(
            title: title.isEmpty ? "Transfer" : title,
            amount: amount,
            type: .transfer,
            account: source,
            transferToAccount: destination
        )
        context.insert(transfer)
        try context.save()
    }
}
