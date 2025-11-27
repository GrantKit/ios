import Foundation
import Combine

@MainActor
class AuthViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let supabase = SupabaseService.shared

    var isAuthenticated: Bool {
        supabase.isAuthenticated
    }

    var userEmail: String? {
        supabase.userEmail
    }

    var isAllowedEmail: Bool {
        guard let email = userEmail else { return false }
        return email.hasSuffix("@policyengine.org")
    }

    func signInWithGoogle() async {
        isLoading = true
        errorMessage = nil

        do {
            try await supabase.signInWithGoogle()
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func signOut() async {
        isLoading = true
        do {
            try await supabase.signOut()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func handleAuthCallback(url: URL) async {
        await supabase.handleAuthCallback(url: url)
    }
}
