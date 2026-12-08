# #LOCAS — iOS app

A social cafe discovery app for iPhone: find cafes nearby, see how crowded they
are right now, check in automatically when you arrive, and see which cafe your
friends are at.

![Swift 5](https://img.shields.io/badge/Swift-5-orange)
![iOS 17.5+](https://img.shields.io/badge/iOS-17.5%2B-black)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-blue)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)

The API lives in [LOCAS_APP-Backend](https://github.com/altgn007/LOCAS_APP-Backend).

> **History.** #LOCAS started in 2024 as my internship project at Migros: the
> splash, onboarding, sign-in and sign-up screens. I completed it later as a
> portfolio project, keeping that original black-on-white design for every new
> screen.

## Screenshots

<p align="center">
  <img src="docs/screenshots/splash.png" width="250" alt="Launch animation: the pin icon, the LOCAS title, then the onboarding screen with moving bars">
  <br><sub>Launch: splash, title, onboarding</sub>
</p>

| Sign in | Map | Venue |
|:-------:|:---:|:-----:|
| <img src="docs/screenshots/signin.png" width="250" alt="Sign-in screen"> | <img src="docs/screenshots/map.png" width="250" alt="Map of cafes with crowd meters"> | <img src="docs/screenshots/venue.png" width="250" alt="Cafe page with crowd level and friends there"> |

| Home | Search | Profile |
|:----:|:------:|:-------:|
| <img src="docs/screenshots/home.png" width="250" alt="Home with friends now and the feed"> | <img src="docs/screenshots/search.png" width="250" alt="Cafes nearest first"> | <img src="docs/screenshots/profile.png" width="250" alt="Profile with stats and most visited cafes"> |

*Mockups rendered from the SwiftUI layouts with live demo data from the API
(see [how](docs/screenshots/source/README.md)); simulator screenshots will
replace them.*

## Features

- **Sign in and sign up** with live checks for taken emails and usernames, a
  password checklist, "Remember me" (token in the Keychain), and password reset
  with an emailed code.
- **Map** of nearby cafes, each with a four-bar crowd meter; switch to a list
  sorted by distance.
- **Venue page** — how full it is ("22 of 25 here"), friends there now, check
  in / check out, posts from that cafe.
- **Automatic check-in** — the 20 nearest cafes become geofences; arriving
  checks you in and leaving checks you out, even when the app is closed.
- **Home** — friends checked in right now and a feed of your and your friends'
  posts, with comments.
- **Share** a photo and caption from the cafe you are at.
- **Search** people and places; send, accept or cancel friend requests.
- **Profile** — check-ins, places, friends, most visited cafes, incoming
  requests.
- **Notifications** — an in-app list with an unread badge, and banners for
  friend requests, friends' check-ins and comments.

## Architecture

```mermaid
flowchart LR
    subgraph app["iOS app"]
        views["SwiftUI views<br/>(Tab/, Venue/, Feed/, Profile/)"]
        state["AppState<br/>session"]
        loc["LocationManager<br/>location + geofences"]
        poll["NotificationPoller<br/>local notifications"]
        net["NetworkManager<br/>async/await + JWT"]
        kc[("Keychain")]
    end
    api["#LOCAS API<br/>NestJS"]

    views --> state
    views --> net
    views --> loc
    loc -- "enter / exit cafe" --> net
    poll --> net
    state --> kc
    net -- "HTTPS + Bearer token" --> api
```

- **`NetworkManager`** — one generic `request` function with typed
  `Codable` models; every endpoint is a small method in `LocasAPI.swift`. A
  `401` posts `sessionExpired`, and `AppState` signs the user out.
- **`AppState`** — who is signed in; restores the session from the Keychain.
- **`LocationManager`** — created at launch, because iOS may start the app in
  the background just to deliver a geofence event.
- **`NotificationPoller`** — real push (APNs) needs a paid Apple Developer
  account, so the app asks the API every 30 seconds while open and whenever a
  geofence wakes it, and shows new items as local notifications.
- **`Theme/LocasTheme.swift`** — the design tokens of the original screens,
  shared by every new one.

## Tech stack

SwiftUI · Swift Concurrency (async/await) · MapKit · Core Location (region
monitoring) · UserNotifications · PhotosUI · Keychain Services. No third-party
dependencies.

## Running it

You need a Mac with Xcode 15.4 or newer, and the [backend](https://github.com/altgn007/LOCAS_APP-Backend)
running (with `SEED_DEMO=true` for demo data).

1. Open `#LOCAS/#LOCAS.xcodeproj`.
2. If the API is not at `http://localhost:3000`, set it in **Product → Scheme →
   Edit Scheme → Run → Arguments → Environment Variables**:
   `LOCAS_API_URL = http://localhost:3100`. On a real iPhone use your Mac's
   network address, e.g. `http://192.168.1.20:3000`.
3. Choose an iPhone simulator and run (⌘R).
4. Sign in as **`demo`** with the backend's `DEMO_PASSWORD`.
5. To try automatic check-in, set the simulator's location to a cafe:
   **Features → Location → Custom Location** `41.0256, 28.9744`.

Password reset codes arrive in the backend's Mailpit inbox at
http://localhost:8025.

## Project structure

```
#LOCAS/#LOCAS/
  _LOCASApp.swift       app entry, AppDelegate, root screen switch
  AppState.swift        session
  NetworkManager.swift  HTTP client
  Networking/           models, API calls, Keychain
  Location/             location and geofences
  Notifications/        polling and the notification list
  Theme/                design tokens and shared views
  Tab/                  tab bar and the five tabs
  Venue/, Feed/, Profile/
  SignIn.swift, SignUP.swift, CreateUsernameView.swift, ForgotView.swift, …
docs/ios-change-log.md  every change since 2024, with how to verify it
```

## License

[MIT](LICENSE) © 2024 Mehmet Ali Atagün
