import SwiftUI

@main
struct GrantKitApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onOpenURL { url in
                    // Handle OAuth callback
                    Task {
                        await SupabaseService.shared.handleAuthCallback(url: url)
                    }
                }
        }
    }
}
