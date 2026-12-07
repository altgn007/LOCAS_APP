import SwiftUI

/// A post in the feed or on a venue/profile: author, place, photo, caption, comments.
struct PostRow: View {
    let post: Post
    @State private var showComments = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                AvatarView(username: post.author.username, size: 36)
                VStack(alignment: .leading, spacing: 2) {
                    Text(post.author.username).font(.headline)
                    Text("at \(post.venue.name) · \(post.createdAt.relative)")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
            }

            if let url = NetworkManager.shared.imageURL(post.photoUrl) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    case .failure:
                        Image(systemName: "photo").font(.largeTitle).foregroundStyle(.secondary)
                    default:
                        ProgressView()
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 260)
                .background(LocasTheme.fieldBackground)
                .clipped()
            }

            if !post.caption.isEmpty {
                Text(post.caption)
            }

            Button { showComments = true } label: {
                Label(post.commentCount == 1 ? "1 comment" : "\(post.commentCount) comments",
                      systemImage: "bubble.right")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)

            ThinDivider().padding(.top, 4)
        }
        .sheet(isPresented: $showComments) {
            NavigationStack { CommentsView(post: post) }
                .presentationDetents([.medium, .large])
        }
    }
}
