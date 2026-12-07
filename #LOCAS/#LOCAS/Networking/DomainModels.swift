import CoreLocation
import Foundation

// Mirrors the backend DTOs for venues, check-ins, friends, posts and
// notifications (LOCAS_APP-Backend/src/**/dto). Keep field names in sync.

enum CrowdLevel: String, Codable, CaseIterable {
    case quiet, moderate, busy, packed

    /// 1...4, drawn as filled bars.
    var bars: Int {
        switch self {
        case .quiet: 1
        case .moderate: 2
        case .busy: 3
        case .packed: 4
        }
    }

    var label: String { rawValue.capitalized }
}

struct Venue: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
    let category: String
    let address: String
    let district: String
    let latitude: Double
    let longitude: Double
    let capacity: Int
    let activeCheckIns: Int
    let occupancy: Double
    let crowdLevel: CrowdLevel
    let distanceMeters: Int?

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

struct VenueSummary: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
    let district: String
}

struct CheckIn: Codable, Identifiable, Hashable {
    let id: Int
    let user: PublicUser
    let venue: VenueSummary
    let source: String
    let createdAt: Date
    let expiresAt: Date
    let active: Bool
}

struct VenueDetail: Codable {
    let id: Int
    let name: String
    let category: String
    let address: String
    let district: String
    let latitude: Double
    let longitude: Double
    let capacity: Int
    let activeCheckIns: Int
    let occupancy: Double
    let crowdLevel: CrowdLevel
    let friendsHere: [CheckIn]
    let checkedIn: Bool
}

struct CurrentCheckInResponse: Codable {
    let checkIn: CheckIn?
}

struct CheckInRequest: Encodable {
    enum Source: String, Encodable { case manual, geofence }
    let venueId: Int
    let source: Source
}

struct Post: Codable, Identifiable, Hashable {
    let id: Int
    let caption: String
    let photoUrl: String?
    let createdAt: Date
    let author: PublicUser
    let venue: VenueSummary
    let commentCount: Int
}

struct CreatePostRequest: Encodable {
    let venueId: Int
    let caption: String
    let photoUrl: String?
}

struct Comment: Codable, Identifiable, Hashable {
    let id: Int
    let postId: Int
    let text: String
    let createdAt: Date
    let author: PublicUser
}

struct CommentRequest: Encodable {
    let text: String
}

struct UploadResult: Codable {
    let url: String
}

struct FriendRequest: Codable, Identifiable, Hashable {
    let id: Int
    let from: PublicUser
    let to: PublicUser
    let createdAt: Date
}

struct FriendRequests: Codable {
    let incoming: [FriendRequest]
    let outgoing: [FriendRequest]
}

struct Relationship: Codable {
    enum Status: String, Codable {
        case me = "self", stranger = "none", friends, outgoing, incoming
    }
    let status: Status
    let requestId: Int?
}

struct SendFriendRequest: Encodable {
    let userId: Int
}

struct VenueVisitCount: Codable, Hashable {
    let venue: VenueSummary
    let visits: Int
}

struct UserStats: Codable {
    let totalCheckIns: Int
    let distinctVenues: Int
    let friendCount: Int
    let topVenues: [VenueVisitCount]
}

struct AppNotification: Codable, Identifiable, Hashable {
    let id: Int
    let type: String
    let actor: PublicUser
    let venue: NotificationVenue?
    let postId: Int?
    let read: Bool
    let createdAt: Date
    let text: String
}

struct NotificationVenue: Codable, Hashable {
    let id: Int
    let name: String
}

struct UnreadCount: Codable {
    let count: Int
}

struct MarkReadRequest: Encodable {
    let ids: [Int]?
}

struct ForgotPasswordRequest: Encodable {
    let email: String
}

struct ResetPasswordRequest: Encodable {
    let email: String
    let code: String
    let newPassword: String
}

struct MessageResponse: Codable {
    let message: String
}
