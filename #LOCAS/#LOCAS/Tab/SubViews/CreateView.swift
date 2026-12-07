import PhotosUI
import SwiftUI

/// Share a post from a cafe: optional photo, the place, and a caption.
struct CreateView: View {
    @EnvironmentObject var location: LocationManager
    @State private var venues: [Venue] = []
    @State private var venueId: Int?
    @State private var caption = ""
    @State private var photoItem: PhotosPickerItem?
    @State private var photo: UIImage?
    @State private var errorMessage: String?
    @State private var isSharing = false
    @State private var shared = false

    private static let maxCaption = 500

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                PhotosPicker(selection: $photoItem, matching: .images) {
                    ZStack {
                        if let photo {
                            Image(uiImage: photo).resizable().scaledToFill()
                        } else {
                            VStack(spacing: 8) {
                                Image(systemName: "camera").font(.largeTitle)
                                Text("Add a photo").font(.headline)
                            }
                            .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 260)
                    .background(LocasTheme.fieldBackground, in: .rect(cornerRadius: LocasTheme.cornerRadius))
                    .clipped()
                }
                .buttonStyle(.plain)

                Menu {
                    ForEach(venues) { venue in
                        Button(venue.name) { venueId = venue.id }
                    }
                } label: {
                    HStack {
                        Text(selectedVenueName ?? "Choose a cafe")
                            .foregroundStyle(selectedVenueName == nil ? .secondary : .primary)
                        Spacer()
                        Image(systemName: "chevron.down").foregroundStyle(.secondary)
                    }
                    .padding(.trailing)
                    .locasField()
                }
                .tint(.primary)

                TextField("Write a caption", text: $caption, axis: .vertical)
                    .lineLimit(3...6)
                    .padding(.vertical)
                    .locasField()
                    .frame(minHeight: LocasTheme.fieldHeight)
                    .onChange(of: caption) { _, value in
                        if value.count > Self.maxCaption { caption = String(value.prefix(Self.maxCaption)) }
                    }

                ErrorText(message: errorMessage)
                if shared {
                    Text("Shared! It is on your friends' feeds now.")
                        .foregroundStyle(.secondary)
                }

                SignButton(title: isSharing ? "Sharing…" : "Share", action: share)
                    .disabled(isSharing)
            }
            .padding(LocasTheme.screenPadding)
        }
        .onChange(of: photoItem) { _, item in
            Task { @MainActor in
                guard let item, let data = try? await item.loadTransferable(type: Data.self) else { return }
                photo = UIImage(data: data)
            }
        }
        .task { await loadVenues() }
    }

    private var selectedVenueName: String? {
        venues.first { $0.id == venueId }?.name
    }

    private func loadVenues() async {
        let here = location.location.map { (lat: $0.coordinate.latitude, lng: $0.coordinate.longitude) }
        do {
            let result = try await NetworkManager.shared.venues(near: here)
            // Default to where the user is checked in, so sharing is one tap.
            let current = try? await NetworkManager.shared.currentCheckIn()
            await MainActor.run {
                venues = result
                if venueId == nil { venueId = current?.venue.id }
            }
        } catch {
            await MainActor.run { errorMessage = error.localizedDescription }
        }
    }

    private func share() {
        guard let venueId else {
            errorMessage = "Choose the cafe you are posting from."
            return
        }
        let text = caption.trimmingCharacters(in: .whitespacesAndNewlines)
        // The API requires a caption (1–500 characters); the photo is optional.
        guard !text.isEmpty else {
            errorMessage = "Write a caption."
            return
        }
        isSharing = true
        shared = false
        Task { @MainActor in
            defer { isSharing = false }
            do {
                var photoUrl: String?
                if let photo, let jpeg = photo.jpegForUpload() {
                    photoUrl = try await NetworkManager.shared.uploadPhoto(jpeg)
                }
                _ = try await NetworkManager.shared.createPost(venueId: venueId, caption: text, photoUrl: photoUrl)
                caption = ""
                photo = nil
                photoItem = nil
                errorMessage = nil
                shared = true
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

private extension UIImage {
    /// Scales down to at most 1600 px on the long side so uploads stay well under the 5 MB limit.
    func jpegForUpload(maxSide: CGFloat = 1600) -> Data? {
        let longest = max(size.width, size.height)
        let scale = longest > maxSide ? maxSide / longest : 1
        let target = CGSize(width: size.width * scale, height: size.height * scale)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let resized = UIGraphicsImageRenderer(size: target, format: format).image { _ in
            draw(in: CGRect(origin: .zero, size: target))
        }
        return resized.jpegData(compressionQuality: 0.8)
    }
}

#Preview {
    NavigationStack { CreateView() }
        .environmentObject(LocationManager.shared)
}
