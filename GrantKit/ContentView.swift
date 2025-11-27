import SwiftUI

struct ContentView: View {
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var grantsViewModel = GrantsViewModel()
    @ObservedObject private var supabase = SupabaseService.shared

    var body: some View {
        Group {
            if supabase.isAuthenticated {
                if authViewModel.isAllowedEmail {
                    GrantsListView(viewModel: grantsViewModel, authViewModel: authViewModel)
                } else {
                    // Non-PolicyEngine users
                    VStack(spacing: 24) {
                        Image(systemName: "envelope.badge")
                            .font(.system(size: 48))
                            .foregroundColor(Color.primary600)

                        Text("Thanks for your interest!")
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("GrantKit is currently in private beta for PolicyEngine team members.")
                            .multilineTextAlignment(.center)
                            .foregroundColor(Color.secondary500)

                        Button("Sign out") {
                            Task {
                                await authViewModel.signOut()
                            }
                        }
                        .foregroundColor(Color.primary600)
                    }
                    .padding(32)
                }
            } else {
                LoginView(viewModel: authViewModel)
            }
        }
    }
}

#Preview {
    ContentView()
}
