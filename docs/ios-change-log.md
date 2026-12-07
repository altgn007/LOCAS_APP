# iOS change log & Mac test plan

The 2025-2026 completion work was written on Windows without Xcode, so every
Swift change below still needs a build and a run on a Mac. Work through this
list top to bottom, ticking items as they pass.

## Setup on the Mac

1. Start the backend: `docker compose up --build` in `LOCAS_APP-Backend`.
2. Open `#LOCAS/#LOCAS.xcodeproj` in Xcode 15.4 or newer (iOS 17.5 deployment target).
3. If the API is not on port 3000, set it in **Product → Scheme → Edit Scheme → Run →
   Arguments → Environment Variables**: `LOCAS_API_URL = http://localhost:3100`.
   On a physical iPhone use the Mac's LAN address, e.g. `http://192.168.1.20:3100`.
4. Build (⌘B). Fix any compiler errors first and note them here.

## Phase 3 — bug fixes and security

| # | File(s) | Change | How to verify |
|---|---------|--------|---------------|
| 1 | `Networking/APIModels.swift` (new), `Networking/KeychainStore.swift` (new), `project.pbxproj` | New files added to the project by editing `project.pbxproj` by hand. | Both files appear under the *Networking* group and the project builds. |
| 2 | `NetworkManager.swift` | Rewritten with async/await; calls the new `/auth/*` routes; shows the server's error message instead of "Invalid response from server."; base URL from `LOCAS_API_URL`. | Wrong password shows "Invalid username/email or password." Backend stopped → "Could not reach the server." |
| 3 | `AppState.swift` | Holds the session: token in Keychain when **Remember** is ticked, current user, sign-out, automatic sign-out on 401. | Sign in with Remember → kill app → reopen → still signed in. Without Remember → reopen → signed out. |
| 4 | `_LOCASApp.swift` | Root switches between Splash, Welcome and Main based on `AppState`; app locked to light mode. | Dark mode on the device does not turn text/buttons white. |
| 5 | `SignIn.swift` | Fixed `AppState()` bug (created a new state, so the welcome screen never showed). Sign-in now shows "Welcome back", then the tabs. Social buttons show a "Coming soon" alert instead of doing nothing. | Sign in → "Welcome back" animation → tab bar. Tap Apple/mail/globe → alert. |
| 6 | `HomeView.swift` | Removed dead login closure and the alert that printed the raw token. | — |
| 7 | `SignUP.swift`, `CreateUsernameView.swift` | Email/password validated on the device; "email taken" and "username taken" messages now actually appear (server used to answer 409, which the app treated as a generic error); sign-up returns a token and signs in. | Register a new account end to end; try a taken email and a taken username. |
| 8 | `PasswordCheckField.swift` | Shared `PasswordRules` (same rule as the backend). Fulfilled checklist rows were white on white; now black. | Type a password: rows turn black with a filled check as rules are met. |
| 9 | `SignIn.swift` (`InfoTF`), `PasswordTF.swift`, `PasswordCheckField.swift` | Floating field label turned white on focus (invisible on the white form); now black. | Tap a field: the label moves up and stays readable. |
| 10 | `SignInWelcomeView.swift` | Hands control back to the root instead of embedding `MainView` inside the login scroll view. | Tab bar is full screen after the welcome animation. |
| 11 | `Tab/MainView.swift` | `NavigationView` → `NavigationStack`; removed unused state. | Tabs look as before. |
| 12 | `Tab/SubViews/ProfileView.swift` | Removed the blue placeholder background; shows "Welcome, *username*" and a Sign out button. | Sign out returns to the splash/login flow. |
| 13 | `project.pbxproj` | iPhone limited to portrait (screens were designed for portrait only). | Rotating the phone does not rotate the app. |

Known gaps after Phase 3: "Forgot password?" still has no backend (no e-mail service).
