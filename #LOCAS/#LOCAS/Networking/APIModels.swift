import Foundation

// Mirrors the backend DTOs (see LOCAS_APP-Backend/src/**/dto). Keep field names in sync.

/// The signed-in user, as returned by /auth/* and /users/me.
struct CurrentUser: Codable, Equatable, Identifiable {
    let id: Int
    let username: String
    let email: String
    let createdAt: Date
}

/// Another user's public profile: never includes the email.
struct PublicUser: Codable, Equatable, Identifiable, Hashable {
    let id: Int
    let username: String
    let createdAt: Date
}

struct AuthResponse: Codable {
    let accessToken: String
    let user: CurrentUser
}

struct AvailabilityResponse: Codable {
    let available: Bool
}

struct LoginRequest: Encodable {
    let emailOrUsername: String
    let password: String
}

struct RegisterRequest: Encodable {
    let email: String
    let password: String
    let username: String
}

struct CheckEmailRequest: Encodable {
    let email: String
}

struct CheckUsernameRequest: Encodable {
    let username: String
}

/// Nest's error body: `message` is a string, or an array of validation messages.
struct APIErrorBody: Decodable {
    let statusCode: Int?
    let message: String

    private enum CodingKeys: String, CodingKey { case statusCode, message }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        statusCode = try container.decodeIfPresent(Int.self, forKey: .statusCode)
        if let list = try? container.decode([String].self, forKey: .message) {
            message = list.joined(separator: "\n")
        } else {
            message = (try? container.decode(String.self, forKey: .message)) ?? "Something went wrong."
        }
    }
}
