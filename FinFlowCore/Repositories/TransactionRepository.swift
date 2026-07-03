import Foundation
import SwiftData

public protocol TransactionRepositoryProtocol: Sendable {
    func fetchAll(limit: Int?) async throws -> [FinanceTransaction]
    func fetch(in dateInterval: DateInterval, type: TransactionType?) async throws -> [FinanceTransaction]
    func search(query: String, filters: TransactionSearchFilters) async throws -> [FinanceTransaction]
    func save(_ transaction: FinanceTransaction) async throws
    func delete(_ transaction: FinanceTransaction) async throws
}

public struct TransactionSearchFilters: Sendable {
    public var type: TransactionType?
    public var accountID: UUID?
    public var categoryID: UUID?
    public var minAmount: Decimal?
    public var maxAmount: Decimal?
    public var dateInterval: DateInterval?

    public init(
        type: TransactionType? = nil,
        accountID: UUID? = nil,
        categoryID: UUID? = nil,
        minAmount: Decimal? = nil,
        maxAmount: Decimal? = nil,
        dateInterval: DateInterval? = nil
    ) {
        self.type = type
        self.accountID = accountID
        self.categoryID = categoryID
        self.minAmount = minAmount
        self.maxAmount = maxAmount
        self.dateInterval = dateInterval
    }
}

@MainActor
public final class TransactionRepository: TransactionRepositoryProtocol {
    private let context: ModelContext

    public init(context: ModelContext) {
        self.context = context
    }

    public func fetchAll(limit: Int? = nil) async throws -> [FinanceTransaction] {
        var descriptor = FetchDescriptor<FinanceTransaction>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        if let limit {
            descriptor.fetchLimit = limit
        }
        return try context.fetch(descriptor)
    }

    public func fetch(in dateInterval: DateInterval, type: TransactionType? = nil) async throws -> [FinanceTransaction] {
        let start = dateInterval.start
        let end = dateInterval.end
        let typeRaw = type?.rawValue

        let predicate: Predicate<FinanceTransaction>
        if let typeRaw {
            predicate = #Predicate { transaction in
                transaction.date >= start &&
                transaction.date <= end &&
                transaction.typeRaw == typeRaw
            }
        } else {
            predicate = #Predicate { transaction in
                transaction.date >= start && transaction.date <= end
            }
        }

        let descriptor = FetchDescriptor<FinanceTransaction>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }

    public func search(query: String, filters: TransactionSearchFilters) async throws -> [FinanceTransaction] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let all = try await fetchAll(limit: nil)

        return all.filter { transaction in
            let matchesQuery: Bool
            if trimmed.isEmpty {
                matchesQuery = true
            } else {
                matchesQuery =
                    transaction.title.lowercased().contains(trimmed) ||
                    transaction.notes.lowercased().contains(trimmed) ||
                    transaction.merchant.lowercased().contains(trimmed) ||
                    transaction.tags.contains { $0.lowercased().contains(trimmed) } ||
                    transaction.category?.name.lowercased().contains(trimmed) == true
            }

            guard matchesQuery else { return false }
            if let type = filters.type, transaction.type != type { return false }
            if let accountID = filters.accountID, transaction.account?.id != accountID { return false }
            if let categoryID = filters.categoryID, transaction.category?.id != categoryID { return false }
            if let minAmount = filters.minAmount, transaction.amount < minAmount { return false }
            if let maxAmount = filters.maxAmount, transaction.amount > maxAmount { return false }
            if let interval = filters.dateInterval,
               transaction.date < interval.start || transaction.date > interval.end {
                return false
            }
            return true
        }
    }

    public func save(_ transaction: FinanceTransaction) async throws {
        transaction.updatedAt = .now
        context.insert(transaction)
        try context.save()
    }

    public func delete(_ transaction: FinanceTransaction) async throws {
        context.delete(transaction)
        try context.save()
    }
}
