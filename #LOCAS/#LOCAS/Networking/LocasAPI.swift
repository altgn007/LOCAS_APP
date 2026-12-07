import Foundation

/// One function per backend endpoint used by the app (see Swagger at /docs).
extension NetworkManager {

    /// Photos come back as paths like /uploads/<id>.jpg, relative to the API.
    func imageURL(_ path: String?) -> URL? {
        guard let path, !path.isEmpty else { return nil }
        return URL(string: path, relativeTo: baseURL)?.absoluteURL
    }

    // MARK: Password reset

    func requestPasswordReset(email: String) async throws {
        let _: MessageResponse = try await request(
            "POST", "/auth/forgot-password", body: ForgotPasswordRequest(email: email), authorized: false)
    }

    func resetPassword(email: String, code: String, newPassword: String) async throws {
        try await send("POST", "/auth/reset-password",
                       body: ResetPasswordRequest(email: email, code: code, newPassword: newPassword),
                       authorized: false)
    }

    // MARK: Venues

    func venues(near location: (lat: Double, lng: Double)? = nil, query: String? = nil) async throws -> [Venue] {
        var items: [URLQueryItem] = []
        if let location {
            items.append(URLQueryItem(name: "lat", value: String(location.lat)))
            items.append(URLQueryItem(name: "lng", value: String(location.lng)))
        }
        if let query, !query.isEmpty { items.append(URLQueryItem(name: "q", value: query)) }
        return try await request("GET", "/venues", query: items)
    }

    func venue(_ id: Int) async throws -> VenueDetail {
        try await request("GET", "/venues/\(id)")
    }

    // MARK: Check-ins

    @discardableResult
    func checkIn(venueId: Int, source: CheckInRequest.Source = .manual) async throws -> CheckIn {
        try await request("POST", "/checkins", body: CheckInRequest(venueId: venueId, source: source))
    }

    /// With `venueId`, only checks out if currently checked in there (geofence exit).
    func checkOut(venueId: Int? = nil) async throws {
        let query = venueId.map { [URLQueryItem(name: "venueId", value: String($0))] } ?? []
        try await send("DELETE", "/checkins/current", query: query)
    }

    func currentCheckIn() async throws -> CheckIn? {
        let response: CurrentCheckInResponse = try await request("GET", "/checkins/current")
        return response.checkIn
    }

    func friendsCheckedIn() async throws -> [CheckIn] {
        try await request("GET", "/checkins/friends")
    }

    func stats(userId: Int) async throws -> UserStats {
        try await request("GET", "/users/\(userId)/stats")
    }

    // MARK: Posts & comments

    func feed(beforeId: Int? = nil) async throws -> [Post] {
        let query = beforeId.map { [URLQueryItem(name: "beforeId", value: String($0))] } ?? []
        return try await request("GET", "/posts/feed", query: query)
    }

    func posts(venueId: Int? = nil, authorId: Int? = nil) async throws -> [Post] {
        var query: [URLQueryItem] = []
        if let venueId { query.append(URLQueryItem(name: "venueId", value: String(venueId))) }
        if let authorId { query.append(URLQueryItem(name: "authorId", value: String(authorId))) }
        return try await request("GET", "/posts", query: query)
    }

    func createPost(venueId: Int, caption: String, photoUrl: String?) async throws -> Post {
        try await request("POST", "/posts",
                          body: CreatePostRequest(venueId: venueId, caption: caption, photoUrl: photoUrl))
    }

    func deletePost(_ id: Int) async throws {
        try await send("DELETE", "/posts/\(id)")
    }

    func comments(postId: Int) async throws -> [Comment] {
        try await request("GET", "/posts/\(postId)/comments")
    }

    func addComment(postId: Int, text: String) async throws -> Comment {
        try await request("POST", "/posts/\(postId)/comments", body: CommentRequest(text: text))
    }

    /// Uploads JPEG data as multipart/form-data and returns its /uploads/... path.
    func uploadPhoto(_ jpeg: Data) async throws -> String {
        let boundary = "LOCAS-\(UUID().uuidString)"
        var body = Data()
        body.append(Data("--\(boundary)\r\n".utf8))
        body.append(Data("Content-Disposition: form-data; name=\"photo\"; filename=\"photo.jpg\"\r\n".utf8))
        body.append(Data("Content-Type: image/jpeg\r\n\r\n".utf8))
        body.append(jpeg)
        body.append(Data("\r\n--\(boundary)--\r\n".utf8))
        let result: UploadResult = try await request(
            "POST", "/uploads/photos", rawBody: body,
            contentType: "multipart/form-data; boundary=\(boundary)")
        return result.url
    }

    // MARK: Users & friends

    func searchUsers(_ query: String) async throws -> [PublicUser] {
        try await request("GET", "/users", query: [URLQueryItem(name: "q", value: query)])
    }

    func user(_ id: Int) async throws -> PublicUser {
        try await request("GET", "/users/\(id)")
    }

    func friends() async throws -> [PublicUser] {
        try await request("GET", "/friends")
    }

    func friendRequests() async throws -> FriendRequests {
        try await request("GET", "/friends/requests")
    }

    func relationship(with userId: Int) async throws -> Relationship {
        try await request("GET", "/friends/status/\(userId)")
    }

    func sendFriendRequest(to userId: Int) async throws -> Relationship {
        try await request("POST", "/friends/requests", body: SendFriendRequest(userId: userId))
    }

    func acceptFriendRequest(_ id: Int) async throws {
        try await send("POST", "/friends/requests/\(id)/accept")
    }

    /// Declines a received request or cancels a sent one.
    func removeFriendRequest(_ id: Int) async throws {
        try await send("DELETE", "/friends/requests/\(id)")
    }

    func unfriend(_ userId: Int) async throws {
        try await send("DELETE", "/friends/\(userId)")
    }

    // MARK: Notifications

    func notifications(afterId: Int? = nil) async throws -> [AppNotification] {
        let query = afterId.map { [URLQueryItem(name: "afterId", value: String($0))] } ?? []
        return try await request("GET", "/notifications", query: query)
    }

    func unreadNotificationCount() async throws -> Int {
        let response: UnreadCount = try await request("GET", "/notifications/unread-count")
        return response.count
    }

    func markAllNotificationsRead() async throws {
        try await send("POST", "/notifications/read", body: MarkReadRequest(ids: nil))
    }
}
