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

Known gaps after Phase 3: "Forgot password?" still had no backend (fixed in Phase 4, row 12).

## Phase 4 — features

None of this has been compiled yet. Build first and note any errors here.
Run the backend with demo data (`SEED_DEMO=true`) and sign in as `demo`: the
seed gives that account friends, check-ins and posts, so every screen has content.
Simulator location: **Features → Location → Custom Location** `41.0256, 28.9744`
(Galata, next to the busiest seeded cafe).

| # | File(s) | Change | How to verify |
|---|---------|--------|---------------|
| 1 | `Networking/DomainModels.swift`, `Networking/LocasAPI.swift` (new) | Models and one function per new endpoint (venues, check-ins, friends, posts, comments, uploads, notifications, password reset). | Project builds; screens below load data. |
| 2 | `NetworkManager.swift` | `request`/`send` accept a raw body and content type (multipart photo upload). | Sharing a post with a photo works (row 8). |
| 3 | `Theme/LocasTheme.swift` (new) | Design tokens and small shared views taken from the 2024 screens (grey fields, near-square corners, black buttons, crowd bars, initial avatars). | New screens look like sign-in/sign-up. |
| 4 | `Location/LocationManager.swift` (new) | Location + automatic check-in: the 20 nearest cafes become 100 m geofences; entering checks in, leaving checks out, also when the app is closed. | Toggle *Automatic check-in* on the map tab, allow "Always", then simulate moving into a cafe (GPX or custom location): the profile shows "You are at …". |
| 5 | `Notifications/NotificationPoller.swift` (new) | No APNs (needs a paid developer account): polls `/notifications` every 30 s while open and on geofence wake-ups, and shows new items as local notifications. | Sign in on the simulator, have another account send a friend request via Swagger (`/docs`): a banner appears within 30 s. |
| 6 | `_LOCASApp.swift` | `AppDelegate` creates the location manager at launch (geofence relaunch), shows banners in the foreground, starts/stops polling with the app state. | Banners appear while the app is open. |
| 7 | `Tab/SubViews/LocationView.swift` | Map (MapKit, iOS 17 API) with a crowd marker per cafe, Map/List switch, automatic check-in toggle. | Pins show 1–4 bars; Galata Kule Altı is "Packed". Tap a pin → venue sheet. |
| 8 | `Tab/SubViews/CreateView.swift` | Share a post: photo from the library (resized to 1600 px JPEG), cafe picker (defaults to the current check-in), caption. | Share with and without a photo; it appears at the top of Home. |
| 9 | `Tab/SubViews/HouseView.swift`, `Feed/PostRow.swift`, `Feed/CommentsView.swift` (new) | Home: "Friends now" strip, feed of your and your friends' posts, comments sheet, notifications bell with unread badge. | Pull to refresh; open comments and add one. |
| 10 | `Tab/SubViews/SearchView.swift` | Search people or places (debounced 300 ms). | Type "ze" → zeynep; switch to Places → type "moda". |
| 11 | `Tab/SubViews/ProfileView.swift`, `Profile/ProfileComponents.swift`, `Profile/UserProfileView.swift` (new) | Own profile: check-ins / places / friends counters, current check-in with Check out, friend requests (Accept/Decline), most visited, friends, Sign out. Other users: Add / Cancel / Accept / Remove friend; stats only for friends. | Send a request from one account, accept it from the other; the counters update. |
| 12 | `ForgotView.swift` | Two steps on the original layout: email → 6-digit code + new password. The text said "link"; it now says "code". | Request a code, read it in Mailpit (`http://localhost:8025`), reset, sign in with the new password. |
| 13 | `Notifications/NotificationsView.swift` (new) | List of notifications; opening it marks them read. | Badge on the bell disappears after opening. |
| 14 | `Venue/VenueDetailView.swift` (new) | Cafe sheet: crowd level, "X of Y here", Check in / Check out, friends here, posts from the cafe. | Check in → count goes up by one; check out → down. |
| 15 | `project.pbxproj` | New files and groups added; location permission texts (`NSLocationWhenInUseUsageDescription`, `NSLocationAlwaysAndWhenInUseUsageDescription`). | Permission prompts show the texts. |

Notes for the Mac:
- Things most likely to need a small compiler fix: the `Map` content builder in `LocationView`, `async let` tuples, and `switch` expressions returning strings in `NotificationsView`.
- Camera capture is not included (the simulator has no camera); posts use the photo library.
