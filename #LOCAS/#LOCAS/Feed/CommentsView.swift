import SwiftUI

struct CommentsView: View {
    let post: Post
    @Environment(\.dismiss) private var dismiss
    @State private var comments: [Comment] = []
    @State private var text = ""
    @State private var errorMessage: String?
    @State private var isSending = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 14) {
                    if comments.isEmpty {
                        EmptyStateView(systemImage: "bubble.right", text: "No comments yet.")
                    }
                    ForEach(comments) { comment in
                        HStack(alignment: .top, spacing: 10) {
                            AvatarView(username: comment.author.username, size: 30)
                            VStack(alignment: .leading, spacing: 2) {
                                HStack {
                                    Text(comment.author.username).font(.subheadline.bold())
                                    Text(comment.createdAt.relative)
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                                Text(comment.text)
                            }
                        }
                    }
                }
                .padding(LocasTheme.screenPadding)
            }

            ErrorText(message: errorMessage)
            HStack(spacing: 8) {
                TextField("Add a comment", text: $text, axis: .vertical)
                    .lineLimit(1...4)
                    .locasField()
                PillButton(title: "Send") { send() }
                    .disabled(isSending || text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(LocasTheme.screenPadding)
        }
        .navigationTitle("Comments")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Close") { dismiss() }.tint(.primary)
            }
        }
        .task { await load() }
    }

    private func load() async {
        do {
            let result = try await NetworkManager.shared.comments(postId: post.id)
            await MainActor.run { comments = result }
        } catch {
            await MainActor.run { errorMessage = error.localizedDescription }
        }
    }

    private func send() {
        let body = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !body.isEmpty else { return }
        isSending = true
        Task { @MainActor in
            defer { isSending = false }
            do {
                let comment = try await NetworkManager.shared.addComment(postId: post.id, text: body)
                comments.append(comment)
                text = ""
                errorMessage = nil
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}
