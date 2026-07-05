# Convene

An iOS app built with SwiftUI.

## Related Projects

- **Backend** — [convene-platform](https://github.com/IAmRiteshKoushik/convene-platform)
- **Android** — [convene-mobile](https://github.com/IAmRiteshKoushik/convene-mobile)
- **Web** — [convene-studio](https://github.com/IAmRiteshKoushik/convene-studio)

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
├── App/          # App entry point, root routing, global state
├── Core/         # Design system, reusable components, services, extensions
├── Models/       # Domain models
└── Screens/      # Feature screens (grouped by area)
```

## License

Private. All rights reserved.
