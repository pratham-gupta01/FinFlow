import CryptoKit
import Foundation
import SwiftData

public protocol AuthServiceProtocol: Sendable {
    func register(email: String, fullName: String, password: String) async throws -> AuthSession
    func login(email: String, password: String) async throws -> AuthSession
    func resetPassword(email: String) async throws
    func restoreSession() async throws -> AuthSession?
    func enableBiometric(for userID: UUID) async throws
    func logout() async
}

@MainActor
public final class AuthService: AuthServiceProtocol {
    private let context: ModelContext
    private let sessionKey = "finflow.auth.session"

    public init(context: ModelContext) {
        self.context = context
    }

    public func register(email: String, fullName: String, password: String) async throws -> AuthSession {
        guard password.count >= 8 else { throw AuthError.weakPassword }

        let normalizedEmail = email.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        let existing = try context.fetch(
            FetchDescriptor<UserProfile>(predicate: #Predicate { $0.email == normalizedEmail })
        )
        guard existing.isEmpty else { throw AuthError.emailAlreadyExists }

        let user = UserProfile(
            email: normalizedEmail,
            fullName: fullName.trimmingCharacters(in: .whitespacesAndNewlines),
            passwordHash: hash(password)
        )
        context.insert(user)
        try context.save()

        let session = makeSession(from: user)
        persist(session)
        return session
    }

    public func login(email: String, password: String) async throws -> AuthSession {
        let normalizedEmail = email.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        guard let user = try context.fetch(
            FetchDescriptor<UserProfile>(predicate: #Predicate { $0.email == normalizedEmail })
        ).first else {
            throw AuthError.invalidCredentials
        }

        guard user.passwordHash == hash(password) else {
            throw AuthError.invalidCredentials
        }

        user.lastLoginAt = .now
        try context.save()

        let session = makeSession(from: user)
        persist(session)
        return session
    }

    public func resetPassword(email: String) async throws {
        let normalizedEmail = email.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        let users = try context.fetch(
            FetchDescriptor<UserProfile>(predicate: #Predicate { $0.email == normalizedEmail })
        )
        guard !users.isEmpty else { throw AuthError.userNotFound }
        // Mock reset — in production this would trigger email flow
    }

    public func restoreSession() async throws -> AuthSession? {
        guard
            let data = UserDefaults.standard.data(forKey: sessionKey),
            let session = try? JSONDecoder().decode(PersistedSession.self, from: data)
        else { return nil }

        guard let user = try context.fetch(
            FetchDescriptor<UserProfile>(predicate: #Predicate { $0.id == session.userID })
        ).first else {
            clearSession()
            return nil
        }

        return makeSession(from: user)
    }

    public func enableBiometric(for userID: UUID) async throws {
        guard let user = try context.fetch(
            FetchDescriptor<UserProfile>(predicate: #Predicate { $0.id == userID })
        ).first else { return }

        user.biometricEnabled = true
        try context.save()
    }

    public func logout() async {
        clearSession()
    }

    private func makeSession(from user: UserProfile) -> AuthSession {
        AuthSession(
            userID: user.id,
            email: user.email,
            fullName: user.fullName,
            biometricEnabled: user.biometricEnabled
        )
    }

    private func persist(_ session: AuthSession) {
        let persisted = PersistedSession(
            userID: session.userID,
            email: session.email,
            fullName: session.fullName,
            biometricEnabled: session.biometricEnabled
        )
        if let data = try? JSONEncoder().encode(persisted) {
            UserDefaults.standard.set(data, forKey: sessionKey)
        }
    }

    private func clearSession() {
        UserDefaults.standard.removeObject(forKey: sessionKey)
    }

    private func hash(_ value: String) -> String {
        let digest = SHA256.hash(data: Data(value.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}

private struct PersistedSession: Codable {
    let userID: UUID
    let email: String
    let fullName: String
    let biometricEnabled: Bool
}
