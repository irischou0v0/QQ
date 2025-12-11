//
//  Models.swift
//  QQ
//

import Foundation

struct Friend {
    let name: String
    let status: String

    init(name: String, status: String) {
        self.name = name
        self.status = status
    }

    init?(dictionary: [String: Any]) {
        guard let name = dictionary["name"] as? String,
              let status = dictionary["status"] as? String else {
            return nil
        }
        self.name = name
        self.status = status
    }

    func toDictionary() -> [String: Any] {
        return [
            "name": name,
            "status": status
        ]
    }
}

struct User {
    let username: String
    let password: String
    let displayName: String
    let friends: [Friend]

    init(username: String, password: String, displayName: String, friends: [Friend]) {
        self.username = username
        self.password = password
        self.displayName = displayName
        self.friends = friends
    }

    init?(dictionary: [String: Any]) {
        guard let username = dictionary["username"] as? String,
              let password = dictionary["password"] as? String,
              let displayName = dictionary["displayName"] as? String,
              let friendDictionaries = dictionary["friends"] as? [[String: Any]] else {
            return nil
        }
        var parsedFriends: [Friend] = []
        for item in friendDictionaries {
            if let friend = Friend(dictionary: item) {
                parsedFriends.append(friend)
            }
        }
        self.username = username
        self.password = password
        self.displayName = displayName
        self.friends = parsedFriends
    }

    func toDictionary() -> [String: Any] {
        return [
            "username": username,
            "password": password,
            "displayName": displayName,
            "friends": friends.map { $0.toDictionary() }
        ]
    }
}
