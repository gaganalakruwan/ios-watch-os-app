# Socca Referee — Apple Watch App

Apple Watch companion app for Leisure Leagues referees. Pairs with the **Leisure Leagues Referee** iPhone app to receive an auth token, then makes independent API calls to manage match appointments and log match events directly from the wrist.

> **Agentic Development**
> This app was built using AI-assisted (agentic) development. The entire Swift/SwiftUI codebase was derived from the existing **Kotlin/Wear OS** watch app ([RefereeWatchAndroid](../RefereeWatchAndroid)) — the agent studied the Android architecture, screens, data layer, and phone connectivity logic, then produced the equivalent iOS implementation in Swift with no manual porting. Structure, naming conventions, API endpoints, and the WatchConnectivity token flow all mirror the Kotlin original.

---

## Requirements

- Xcode 16+
- watchOS 10+
- iOS 17+ on the paired iPhone
- Apple Developer account (same team as the iPhone app)

---

## Bundle ID

| Target | Bundle ID |
|---|---|
| Watch App | `com.youplaynetball.umpiredev.watchkitapp` |

Must remain a child of the iPhone app bundle ID (`com.youplaynetball.umpiredev`) for WatchConnectivity to work.

---

## Features

- **Connect** — pairs with the iPhone app via WatchConnectivity to receive a JWT token
- **Home** — overview screen after connecting
- **Appointments** — browse referee appointments by month
- **Fixtures** — view fixtures for a selected appointment
- **Match Details** — manage scores, half times, kit colours, and pitch
- **Match Events** — log goals, yellow cards, red cards, and penalties
- **Pitch Selection** — choose the pitch for a fixture

---

## Project Structure

```
SoccaRefereeIosWatch Watch App/
├── SoccaRefereeIosWatchApp.swift       # App entry point
├── ContentView.swift
├── PhoneConnectivityManager.swift      # WCSession delegate — token request/receive
│
├── Data/
│   ├── Local/
│   │   └── TokenStore.swift            # UserDefaults wrapper for token + userId
│   ├── Remote/
│   │   ├── APIConfig.swift             # Base URL
│   │   ├── APIClient.swift             # URLSession HTTP client
│   │   ├── APIService.swift            # Typed endpoint methods
│   │   ├── APIError.swift
│   │   ├── HTTPMethod.swift
│   │   ├── FlexibleBool.swift
│   │   └── DTO/                        # Codable response models
│   └── Repository/
│       ├── AppointmentRepository.swift
│       └── CommonRepository.swift
│
└── Presentation/
    ├── AppStore.swift                  # Shared app state
    ├── Theme/                          # Colours + app theme
    ├── Navigation/                     # Route definitions + navigation
    ├── Components/                     # Reusable views
    └── Screens/
        ├── Welcome/                    # Connect screen
        ├── Home/
        ├── Fixtures/
        ├── MatchDetails/
        ├── MatchEvents/
        └── Pitch/
```

---

## Phone Connectivity

The watch cannot log in independently. It uses WatchConnectivity to request a token from the paired iPhone app:

```
[Watch]                          [iPhone — Leisure Leagues Referee]
   |                                          |
   |  tap "Connect"                           |
   |---- sendMessage("/get-token") ---------> |
   |                                          |  reads stored JWT
   |<--- sendMessage("/token-response") ----- |
   |                                          |
   | saves token + decodes user_id from JWT   |
   | navigates to Home                        |
```

**Key file:** `PhoneConnectivityManager.swift` — singleton `WCSessionDelegate` that handles sending the request and receiving the reply.

---

## API

**Base URL:** `https://dev.leisureleagues.net/api/`

| Endpoint | Description |
|---|---|
| `GET referee/appointments/{year}/{month}` | Monthly appointments |
| `GET referee/appointment/{id}/fixtures` | Fixtures for an appointment |
| `GET referee/appointment/{appointmentId}/fixture/{fixtureId}` | Match details |
| `POST referee/appointment/{appointmentId}/fixture/{fixtureId}` | Submit match result |
| `GET base/kits` | Available kit colours |
| `GET referee/settings` | App settings |
| `GET fixture/events/1` | Match event types |

All requests require `Authorization: Bearer <token>`.

---

## Setup

1. Open `SoccaRefereeIosWatch.xcodeproj` in Xcode
2. Set your Apple Developer team under **Signing & Capabilities** for the Watch App target
3. Ensure the bundle ID is `com.youplaynetball.umpiredev.watchkitapp`
4. Build and run on an Apple Watch paired with an iPhone that has the Leisure Leagues Referee app installed

---

## First Use

1. Open the **Leisure Leagues Referee** iPhone app and log in
2. Open this Watch app
3. Tap **Connect** on the Welcome screen
4. The token transfers automatically from the iPhone
5. The app navigates to Home once connected
