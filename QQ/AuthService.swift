//
//  AuthService.swift
//  QQ
//

import Foundation

enum AuthError: Error {
    case missingFields
    case userExists
    case invalidCredentials
}

final class AuthService {
    static let shared = AuthService()

    private let usersKey = "qq_users"
    private let activeUserKey = "qq_active_user"

    private var users: [User] = []
    private(set) var currentUser: User?

    private init() {
        loadUsers()
        loadActiveUser()
    }

    func register(username: String, password: String, displayName: String?) throws {
        let trimmedUsername = username.trimmingCharacters(in: CharacterSet.whitespaces)
        let trimmedPassword = password.trimmingCharacters(in: CharacterSet.whitespaces)

        if trimmedUsername.isEmpty || trimmedPassword.isEmpty {
            throw AuthError.missingFields
        }

        if users.contains(where: { $0.username == trimmedUsername }) {
            throw AuthError.userExists
        }

        let finalDisplayName = (displayName ?? "").trimmingCharacters(in: CharacterSet.whitespaces)
        let resolvedDisplayName = finalDisplayName.isEmpty ? trimmedUsername : finalDisplayName
        let newUser = User(username: trimmedUsername,
                           password: trimmedPassword,
                           displayName: resolvedDisplayName,
                           friends: AuthService.defaultFriends())
        users.append(newUser)
        saveUsers()
    }

    func login(username: String, password: String) throws -> User {
        let trimmedUsername = username.trimmingCharacters(in: CharacterSet.whitespaces)
        guard let foundUser = users.first(where: { $0.username == trimmedUsername }) else {
            throw AuthError.invalidCredentials
        }
        if foundUser.password != password {
            throw AuthError.invalidCredentials
        }
        currentUser = foundUser
        UserDefaults.standard.set(trimmedUsername, forKey: activeUserKey)
        return foundUser
    }

    func logout() {
        currentUser = nil
        UserDefaults.standard.removeObject(forKey: activeUserKey)
    }

    // MARK: - Persistence

    private func loadUsers() {
        guard let stored = UserDefaults.standard.array(forKey: usersKey) as? [[String: Any]] else {
            users = []
            return
        }
        var parsed: [User] = []
        for item in stored {
            if let user = User(dictionary: item) {
                parsed.append(user)
            }
        }
        users = parsed
    }

    private func loadActiveUser() {
        guard let savedUsername = UserDefaults.standard.string(forKey: activeUserKey) else {
            currentUser = nil
            return
        }
        currentUser = users.first(where: { $0.username == savedUsername })
    }

    private func saveUsers() {
        let payload = users.map { $0.toDictionary() }
        UserDefaults.standard.set(payload, forKey: usersKey)
        if let active = currentUser {
            UserDefaults.standard.set(active.username, forKey: activeUserKey)
        }
    }

    // MARK: - Sample data

    static func defaultFriends() -> [Friend] {
        return [
            Friend(name: "Ming", status: "Online"),
            Friend(name: "Hong", status: "Away"),
            Friend(name: "Gang", status: "Busy"),
            Friend(name: "Jack", status: "Online"),
            Friend(name: "Lucy", status: "Hidden")
        ]
    }
}
