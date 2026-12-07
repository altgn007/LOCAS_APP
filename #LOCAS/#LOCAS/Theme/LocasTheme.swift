import SwiftUI

/// Design tokens taken from the original 2024 screens (sign-in, sign-up,
/// onboarding) so new screens look the same: black on white, grey input
/// fields, near-square corners, black full-width buttons.
enum LocasTheme {
    static let fieldBackground = Color.gray.opacity(0.3)
    static let divider = Color.gray.opacity(0.3)
    static let cornerRadius: CGFloat = 1
    static let fieldHeight: CGFloat = 55
    static let screenPadding: CGFloat = 16
}

extension View {
    /// The grey input style of InfoTF / PasswordTF.
    func locasField() -> some View {
        self
            .padding(.leading)
            .frame(maxWidth: .infinity)
            .frame(height: LocasTheme.fieldHeight)
            .background(LocasTheme.fieldBackground, in: .rect(cornerRadius: LocasTheme.cornerRadius))
    }
}

/// Bold section heading, like TopView's title but one step smaller.
struct SectionTitle: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.title3.bold())
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Outlined counterpart of SignButton for secondary actions.
struct OutlineButton: View {
    let title: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title).font(.headline)
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .overlay(Rectangle().stroke(.primary, lineWidth: 1.5))
        }
        .tint(.primary)
    }
}

/// Small black/outlined pill for compact actions (Accept, Add friend).
struct PillButton: View {
    let title: String
    var filled = true
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title).font(.subheadline.bold())
                .padding(.horizontal, 14)
                .frame(height: 32)
                .foregroundStyle(filled ? Color.white : Color.primary)
                .background(filled ? Color.primary : Color.clear, in: .rect(cornerRadius: LocasTheme.cornerRadius))
                .overlay(Rectangle().stroke(Color.primary, lineWidth: filled ? 0 : 1.5))
        }
        .buttonStyle(.plain)
    }
}

/// Crowdedness as four rising bars, echoing the animated lines of the onboarding screen.
struct CrowdMeter: View {
    let level: CrowdLevel
    var showLabel = true
    var body: some View {
        HStack(alignment: .bottom, spacing: 3) {
            ForEach(1...4, id: \.self) { bar in
                Rectangle()
                    .fill(bar <= level.bars ? Color.primary : LocasTheme.divider)
                    .frame(width: 4, height: CGFloat(4 + bar * 4))
            }
            if showLabel {
                Text(level.label).font(.footnote.bold()).padding(.leading, 4)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Crowd: \(level.label)")
    }
}

/// Circle with the user's initial: there are no profile photos yet.
struct AvatarView: View {
    let username: String
    var size: CGFloat = 40
    var body: some View {
        Text(username.prefix(1).uppercased())
            .font(.system(size: size * 0.45, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(Color.primary, in: Circle())
    }
}

struct EmptyStateView: View {
    let systemImage: String
    let text: String
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: systemImage).font(.largeTitle)
            Text(text).multilineTextAlignment(.center)
        }
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

struct ThinDivider: View {
    var body: some View {
        Rectangle().fill(LocasTheme.divider).frame(height: 1.5)
    }
}

/// Red inline error text, as on the sign-in screen.
struct ErrorText: View {
    let message: String?
    var body: some View {
        if let message {
            Text(message)
                .foregroundColor(.red)
                .multilineTextAlignment(.center)
                .padding(.vertical, 4)
        }
    }
}

extension Date {
    /// "5 min. ago", "2 hr. ago".
    var relative: String {
        RelativeDateTimeFormatter().localizedString(for: self, relativeTo: .now)
    }
}

extension Int {
    /// 420 m / 1.3 km
    var distanceText: String {
        self < 1000 ? "\(self) m" : String(format: "%.1f km", Double(self) / 1000)
    }
}
