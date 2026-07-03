import Foundation
import SwiftData

@Model
public final class UserProfile {
    @Attribute(.unique) public var id: UUID
    public var email: String
    public var fullName: String
    public var passwordHash: String
    public var createdAt: Date
    public var lastLoginAt: Date?
    public var biometricEnabled: Bool

    public init(
        id: UUID = UUID(),
        email: String,
        fullName: String,
        passwordHash: String,
        createdAt: Date = .now,
        lastLoginAt: Date? = nil,
        biometricEnabled: Bool = false
    ) {
        self.id = id
        self.email = email
        self.fullName = fullName
        self.passwordHash = passwordHash
        self.createdAt = createdAt
        self.lastLoginAt = lastLoginAt
        self.biometricEnabled = biometricEnabled
    }
}
