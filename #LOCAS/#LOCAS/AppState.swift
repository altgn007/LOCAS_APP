//
//  AppState.swift
//  #LOCAS
//
//  Created by Mehmet Ali Atagun on 13.08.2024.
//

import Foundation

/// App-wide session state: who is signed in and which root screen to show.
/// Mutating methods are called from the main thread (views, main-actor tasks).
final class AppState: ObservableObject {

    @Published private(set) var isSignedIn = false
    /// Shows the "Welcome back" screen between sign-in and the main tabs.
    @Published private(set) var showWelcome = false
    @Published private(set) var currentUser: CurrentUser?

    private static let tokenAccount = "accessToken"
    private var expiryObserver: NSObjectProtocol?

    init() {
        // A token saved with "Remember" restores the session on launch.
        if let token = KeychainStore.read(Self.tokenAccount) {
            NetworkManager.shared.accessToken = token
            isSignedIn = true
            Task { @MainActor in await self.refreshCurrentUser() }
        }
        expiryObserver = NotificationCenter.default.addObserver(
            forName: .sessionExpired, object: nil, queue: .main
        ) { [weak self] _ in
            self?.signOut()
        }
    }

    /// - Parameters:
    ///   - remember: keep the token in the Keychain so the next launch is signed in.
    ///   - welcome: show the "Welcome back" screen first (sign-in, not sign-up).
    func signIn(with auth: AuthResponse, remember: Bool, welcome: Bool) {
        NetworkManager.shared.accessToken = auth.accessToken
        if remember {
            KeychainStore.save(auth.accessToken, for: Self.tokenAccount)
        } else {
            KeychainStore.delete(Self.tokenAccount)
        }
        currentUser = auth.user
        showWelcome = welcome
        isSignedIn = true
    }

    func finishWelcome() {
        showWelcome = false
    }

    func signOut() {
        KeychainStore.delete(Self.tokenAccount)
        NetworkManager.shared.accessToken = nil
        currentUser = nil
        showWelcome = false
        isSignedIn = false
    }

    /// Validates a restored token; a 401 signs out via the sessionExpired notification.
    @MainActor
    func refreshCurrentUser() async {
        if let user = try? await NetworkManager.shared.me() {
            currentUser = user
        }
    }
}
