import Foundation

enum APIError: LocalizedError {
    /// The server answered with an error status; `message` is its human-readable reason.
    case server(status: Int, message: String)
    case unauthorized(message: String)
    case invalidResponse
    case decoding(Error)
    case transport(Error)

    var errorDescription: String? {
        switch self {
        case .server(_, let message), .unauthorized(let message):
            return message
        case .invalidResponse:
            return "Invalid response from server."
        case .decoding:
            return "Unexpected data from server."
        case .transport(let error):
            return (error as? URLError)?.code == .notConnectedToInternet
                ? "You appear to be offline."
                : "Could not reach the server."
        }
    }
}

extension Notification.Name {
    /// Posted when an authorized request gets 401: the token expired or the account is gone.
    static let sessionExpired = Notification.Name("LOCAS.sessionExpired")
}

/// Thin async/await HTTP client for the LOCAS backend.
final class NetworkManager {
    static let shared = NetworkManager()

    /// Override with the `LOCAS_API_URL` environment variable in the Xcode scheme,
    /// e.g. your Mac's LAN address when running on a physical device.
    let baseURL: URL = {
        if let override = ProcessInfo.processInfo.environment["LOCAS_API_URL"],
           let url = URL(string: override) {
            return url
        }
        return URL(string: "http://localhost:3000")!
    }()

    /// Set by AppState when the user signs in or out.
    var accessToken: String?

    private let session: URLSession = .shared

    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        // The API sends ISO 8601 dates with milliseconds: 2026-12-07T12:23:07.384Z
        let withFraction = ISO8601DateFormatter()
        withFraction.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let plain = ISO8601DateFormatter()
        decoder.dateDecodingStrategy = .custom { decoder in
            let string = try decoder.singleValueContainer().decode(String.self)
            if let date = withFraction.date(from: string) ?? plain.date(from: string) {
                return date
            }
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
                                                    debugDescription: "Bad date: \(string)"))
        }
        return decoder
    }()

    private init() {}

    // MARK: - Auth

    func login(emailOrUsername: String, password: String) async throws -> AuthResponse {
        try await request("POST", "/auth/login",
                          body: LoginRequest(emailOrUsername: emailOrUsername, password: password),
                          authorized: false)
    }

    func signup(email: String, password: String, username: String) async throws -> AuthResponse {
        try await request("POST", "/auth/register",
                          body: RegisterRequest(email: email, password: password, username: username),
                          authorized: false)
    }

    func isEmailAvailable(_ email: String) async throws -> Bool {
        let response: AvailabilityResponse = try await request(
            "POST", "/auth/check-email", body: CheckEmailRequest(email: email), authorized: false)
        return response.available
    }

    func isUsernameAvailable(_ username: String) async throws -> Bool {
        let response: AvailabilityResponse = try await request(
            "POST", "/auth/check-username", body: CheckUsernameRequest(username: username), authorized: false)
        return response.available
    }

    func me() async throws -> CurrentUser {
        try await request("GET", "/users/me")
    }

    // MARK: - Core

    /// Sends a request and decodes the JSON response.
    func request<Response: Decodable>(
        _ method: String,
        _ path: String,
        query: [URLQueryItem] = [],
        body: (any Encodable)? = nil,
        rawBody: Data? = nil,
        contentType: String? = nil,
        authorized: Bool = true
    ) async throws -> Response {
        let data = try await send(method, path, query: query, body: body, rawBody: rawBody,
                                  contentType: contentType, authorized: authorized)
        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            throw APIError.decoding(error)
        }
    }

    /// Sends a request whose response has no body worth decoding (e.g. 204).
    @discardableResult
    func send(
        _ method: String,
        _ path: String,
        query: [URLQueryItem] = [],
        body: (any Encodable)? = nil,
        rawBody: Data? = nil,
        contentType: String? = nil,
        authorized: Bool = true
    ) async throws -> Data {
        var components = URLComponents(url: baseURL.appendingPathComponent(path),
                                       resolvingAgainstBaseURL: false)
        if !query.isEmpty { components?.queryItems = query }
        guard let url = components?.url else { throw APIError.invalidResponse }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(body)
        } else if let rawBody {
            request.setValue(contentType, forHTTPHeaderField: "Content-Type")
            request.httpBody = rawBody
        }
        if authorized, let token = accessToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let result: (Data, URLResponse)
        do {
            result = try await session.data(for: request)
        } catch {
            throw APIError.transport(error)
        }
        let (data, response) = result
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200...299).contains(http.statusCode) else {
            let message = (try? decoder.decode(APIErrorBody.self, from: data))?.message
                ?? HTTPURLResponse.localizedString(forStatusCode: http.statusCode).capitalized
            if http.statusCode == 401 {
                if authorized {
                    NotificationCenter.default.post(name: .sessionExpired, object: nil)
                }
                throw APIError.unauthorized(message: message)
            }
            throw APIError.server(status: http.statusCode, message: message)
        }
        return data
    }
}
