# Convene

**Work in progress.** The [iOS app](https://github.com/Ashrockzzz2003/convene-ios) runs on mock data. APIs are not integrated yet.

[convene-ios](https://github.com/Ashrockzzz2003/convene-ios) is the iOS client for **Convene** — one desk for a live event: venues, sessions, cabs, stay, money, and public-relations creatives. Built with SwiftUI.

## Related projects

These are my own repositories (not forks):

- **API** — [convene-api](https://github.com/Ashrockzzz2003/convene-api)
- **Web** — [convene-studio](https://github.com/Ashrockzzz2003/convene-studio)
- **Android** — [convene-android](https://github.com/Ashrockzzz2003/convene-android)
- **iOS** — [convene-ios](https://github.com/Ashrockzzz2003/convene-ios) (this repo)

## What the app is

Organizers use Convene on site. After sign-in, five tabs cover the desk:

| Tab | What you do there |
| --- | --- |
| **Hub** | Scan venues and upcoming events, then open one to staff it, update status, or notify people. |
| **Transport** | Track cab requests, assign a driver and vehicle, or book a new pickup. |
| **Stay** | See your allotted room and the hostel pools still filling. |
| **Finance** | Review procurement requests and bills. |
| **PR** | Move posters, banners, and other creatives through draft, review, and approval. |

Screenshots below are from the iOS 27 iPhone 18 Pro simulator. Lists are mock data.

### Welcome

Sign-in entry. The session is local (`MockAuthService`) until the API is wired.

![Welcome](docs/screenshots/welcome.png)

### Hub

Venues and events scroll sideways, two cards at a time, with **View All** for the full list.

![Hub](docs/screenshots/hub.png)

### Transport

Cab requests with pickup, driver, vehicle, and an assign action when a trip is still new.

![Transport](docs/screenshots/transport.png)

### Stay

Your allotted room, plus hostel pools and how full they are.

![Stay](docs/screenshots/stay.png)

### Finance

Procurement requests with amount, vendor, needed-by date, and review status. Bills sit on the other segment.

![Finance](docs/screenshots/finance.png)

### PR

Creative requests — banners, backdrops, standees — with version, files, and review status.

![PR](docs/screenshots/pr.png)

## What's Implemented

### Authentication
- Welcome screen with branded logo and sign-in entry
- Apple-style sign-in sheet (email + password)
- Forgot-password / OTP flows
- Session state via `AppState` (`MockAuthService` today)

### Design system
- Google Material–inspired palette (Google Blue accent, brand colors, gray surfaces)
- Shared tokens: `Theme`, semantic colors (`Color+Convene`), reusable components
- Elevated cards on Hub collections; flat bordered surfaces on forms (no drop shadows)
- Shared review UI (`ReviewProgressRail`, comment rows, timeline), notify history rows, form fields, primary buttons
- Consistent toolbar order (filter → add), pull-to-refresh on data screens, Stay-style inset-grouped lists across tabs

### Main shell
Bottom tabs: **Hub** · **Transport** · **Stay** · **Finance** · **PR**

Account and staff directory are reachable from Hub (not a separate Profile tab).

### Hub
- Horizontal venue and event carousels (two cards + peek of a third; scroll to see more)
- **View All** → full searchable vertical lists (`AllVenuesView` / `AllEventsView`)
- **Venue / event detail** — actionable ops: staff, status updates, notify, entries (events)
- Shared staff assignment and status timeline editors reused by other entities
- Mock venues: Main Auditorium, Media & Press Center, Food Court A, Platinum Lounge

### Transport
- Admin-style cab task list with status filter and toolbar “new” menu
- Book a cab, create & allot, assign fleet, detail, and notify
- Pull-to-refresh; models aligned with `convene-platform` user-requests / staff-allotment shapes (`MockCabService` / transport mocks)

### Stay
- Hostel pools, rooms, and allotments (the reference list UI for other tabs)
- Pool / room detail with status updates and room forms

### Finance
- Procurements and bills with Stay-style rows and toolbar status filter
- Procurement review UI shares components with PR poster review
- Status updates on procurement and bill detail

### PR (Public Relations)
- Poster / banner / creative requests — list with status strip, filters, and Stay-style rows
- Detail: progress rail, comments, timeline, attachments, status updates
- Create / edit request sheets

### Cross-cutting
- **Notify** — consistent compose + history UI (standalone and feature sheets)
- **Staff** — directory and per-entity assignments CRUD
- **Status updates** — shared timeline editor for venues, events, transport, stay, finance, PR, and staff allotments
- **Event entries** — add / edit / remove (ad-hoc or from registered attendees)

### Data layer (mock)

| Service | Purpose |
|---------|---------|
| `AuthService` | Sign-in / session |
| `VenueService` | Venues, upcoming events, venue detail |
| `EventService` | Event detail and entries |
| `CabService` / transport mocks | Cab requests, tasks, fleet assignment |
| `AccommodationService` | Stay pools, rooms, allotments |
| `FinanceService` | Procurements and bills |
| `PosterService` | PR requests, reviews, comments |
| `StaffService` | Staff directory and assignments |
| `StatusUpdateService` | Per-entity status timelines |
| `NotifyService` | Outbound notifications and history |

Stable mock IDs in `MockVenueCatalog` (and related mocks) for list → detail navigation and SwiftUI previews.

### Not yet wired
This build is a UI prototype. Nothing here talks to [convene-api](https://github.com/Ashrockzzz2003/convene-api) yet.

- Real API and auth
- RBAC (role-based tab and action visibility)
- Push notifications, offline sync, platform constants scaffold in Swift

## Requirements

- macOS with **Xcode 26.3+**
- iOS **26.5** deployment target (simulator or device)

## Getting Started

```bash
git clone git@github.com:Ashrockzzz2003/convene-ios.git
cd convene-ios
open convene.xcodeproj
```

Then in Xcode:

1. Select the **convene** scheme.
2. Choose a simulator (e.g. *iPhone Air*) or a connected device.
3. Press **Run** (`⌘R`).

## Build & Run from the Command Line

```bash
# Build
xcodebuild -project convene.xcodeproj -scheme convene \
  -destination 'platform=iOS Simulator,name=iPhone Air' build

# Run on a booted simulator
xcrun simctl boot "iPhone Air"
open -a Simulator
xcrun simctl install "iPhone Air" \
  "$(xcodebuild -project convene.xcodeproj -scheme convene -showBuildSettings \
     | awk '/ BUILT_PRODUCTS_DIR /{d=$3}/ FULL_PRODUCT_NAME /{n=$3}END{print d"/"n}')"
xcrun simctl launch "iPhone Air" com.ashapps.convene
```

## Project Structure

```
convene/
├── App/              # Entry point, RootView, AppState
├── Core/
│   ├── Components/   # Buttons, forms, review UI, notify rows, logo
│   ├── DesignSystem/ # Colors, Theme, AppInfo
│   ├── Extensions/
│   └── Services/     # Auth, venue, transport, stay, finance, PR, staff, status, notify (mock + protocols)
├── Models/           # Venues, events, transport, stay, finance, PR, status, hub routes, …
└── Screens/
    ├── Authentication/
    ├── Hub/          # Carousels, View All browse, venue detail
    ├── Transport/    # Cab tasks, book / allot / notify
    ├── Accommodation/# Stay pools, rooms, allotments
    ├── Finance/      # Procurements, bills, review
    ├── Posters/      # PR list, detail, forms
    ├── Event/        # Event detail, entries
    ├── Staff/        # Directory and assignments
    ├── Status/       # Shared status timeline editor
    ├── Notify/       # Shared notification compose / history
    ├── Main/         # Tab bar, account sheet
    └── Profile/
```

## License

Private. All rights reserved.

`Ashwin Narayanan S`
