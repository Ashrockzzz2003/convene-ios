# Convene

iOS client for **Convene** — conference operations (venues, events, transport, and more). Built with SwiftUI. My first big iOS App.

## Related Projects

- **Backend** — [convene-platform](https://github.com/IAmRiteshKoushik/convene-platform)
- **Android** — [convene-mobile](https://github.com/IAmRiteshKoushik/convene-mobile)
- **Web** — [convene-studio](https://github.com/IAmRiteshKoushik/convene-studio)

## What's Implemented

### Authentication
- Welcome screen with branded logo and sign-in entry
- Apple-style sign-in sheet (email + password)
- Forgot-password flow
- Session state via `AppState` (`MockAuthService` today)

### Design system
- Google Material–inspired palette (Google Blue accent, brand colors, gray surfaces)
- Shared tokens: `Theme`, semantic colors (`Color+Convene`), reusable components
- Elevated cards on Hub lists; flat bordered surfaces on forms (no drop shadows)
- `PrimaryButton`, `FieldCard` / `FieldRow`, `FormField`, `FormSectionCard`

### Main shell
Bottom tabs: **Hub** · **Transport** · **Profile**

### Hub
- **Venues** — horizontal scrolling venue cards; tap to open venue detail
- **Events** — upcoming hall events from mock catalog; tap for event detail
- **Venue detail** — status banner, stat chips, drill-down sections:
  - Events (hall venues)
  - Staff allotments, procurements, design assets
  - Status updates
- Child screens under `Screens/Venue/` and `Screens/Event/`
- Mock venues: Main Auditorium, Media & Press Center, Food Court A, Platinum Lounge

### Transport
- **Cabs** — list of transport staff-allotment tasks (admin-style view; RBAC later)
- **+ Book** FAB — opens cab request bottom sheet
- **Book a cab** sheet — pickup location (`AIRPORT` / `RAILWAY_STATION` / `GOOGLE_MAPS_URL`), expected arrival, optional maps URL and notes
- One request per guest; shows existing request status when already submitted
- **Assign cab** sheet — fleet fields (reg no, driver, car type, etc.) aligned with backend meta
- Models and request shapes mirror `convene-platform` user-requests / staff-allotment APIs (`MockCabService` today)

### Profile
- Signed-in user email and sign out

### Data layer (mock)
| Service | Purpose |
|---------|---------|
| `AuthService` | Sign-in |
| `VenueService` | Venues, events, venue detail |
| `CabService` | Cab requests, transport tasks, fleet assignment |

Stable mock IDs in `MockVenueCatalog` for list → detail navigation and SwiftUI previews.

### Not yet wired
- Real API / auth against `convene-platform`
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
│   ├── Components/   # Buttons, cards, form fields, logo
│   ├── DesignSystem/ # Colors, Theme, AppInfo
│   ├── Extensions/
│   └── Services/     # Auth, Venue, Cab (mock + protocols)
├── Models/           # Venue, events, transport meta, verticals, …
│   └── Transport/    # Cab request / fleet types
└── Screens/
    ├── Authentication/
    ├── Hub/          # Hub, venues, events, venue detail
    ├── Transport/    # Cabs list, book sheet, assign cab
    ├── Event/        # Event detail
    ├── Venue/        # Staff, procurement, design, status drill-downs
    ├── Main/         # Tab bar
    └── Profile/
```

## License

Private. All rights reserved.

`Ashwin Narayanan S`
