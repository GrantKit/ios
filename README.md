# GrantKit iOS

Native iOS app for GrantKit - grant application management.

## Features

- Google Sign-In authentication (restricted to @policyengine.org)
- View active and archived grants
- Grant details with response progress tracking
- Archive/restore grants
- Copy response content to clipboard
- Open solicitation and repository links
- Pull to refresh

## Tech Stack

- **Swift 5** - Primary language
- **SwiftUI** - Modern declarative UI
- **Supabase Swift** - Backend (auth + database)
- **iOS 17+** - Minimum deployment target

## Setup

### Prerequisites

- Xcode 15 or newer
- iOS 17+ device or simulator
- Apple Developer account (for device testing)

### Configuration

1. Open `GrantKit.xcodeproj` in Xcode
2. Wait for Swift Package Manager to resolve dependencies (Supabase)
3. Select your development team in Signing & Capabilities
4. Build and run

### Supabase Configuration

Add the iOS redirect URL to Supabase:

1. Go to Supabase Dashboard > Authentication > URL Configuration
2. Add redirect URL: `io.grantkit.ios://auth-callback`
3. Save

## Project Structure

```
GrantKit/
├── GrantKitApp.swift         # App entry point
├── ContentView.swift         # Root view with auth routing
├── Config.swift              # Supabase configuration
├── Info.plist                # URL scheme configuration
├── Models/
│   └── Grant.swift           # Data models
├── Views/
│   ├── LoginView.swift       # Sign-in screen
│   ├── GrantsListView.swift  # Grants list
│   ├── GrantDetailView.swift # Grant details
│   └── Theme.swift           # Colors and styles
├── ViewModels/
│   ├── AuthViewModel.swift   # Authentication state
│   └── GrantsViewModel.swift # Grants data
├── Services/
│   └── SupabaseService.swift # Supabase API client
└── Assets.xcassets/          # App icons and colors
```

## Building

```bash
# Open in Xcode
open GrantKit.xcodeproj

# Or build from command line
xcodebuild -project GrantKit.xcodeproj -scheme GrantKit -destination 'platform=iOS Simulator,name=iPhone 15'
```

## License

MIT
