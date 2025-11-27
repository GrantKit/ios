import Foundation
import Supabase

@MainActor
class SupabaseService: ObservableObject {
    static let shared = SupabaseService()

    let client: SupabaseClient

    @Published var isAuthenticated = false
    @Published var userEmail: String?

    private init() {
        client = SupabaseClient(
            supabaseURL: Config.supabaseURL,
            supabaseKey: Config.supabaseAnonKey
        )

        Task {
            await checkSession()
        }
    }

    func checkSession() async {
        do {
            let session = try await client.auth.session
            isAuthenticated = true
            userEmail = session.user.email
        } catch {
            isAuthenticated = false
            userEmail = nil
        }
    }

    func signInWithGoogle() async throws {
        try await client.auth.signInWithOAuth(
            provider: .google,
            redirectTo: URL(string: "\(Config.redirectScheme)://auth-callback")
        )
    }

    func signOut() async throws {
        try await client.auth.signOut()
        isAuthenticated = false
        userEmail = nil
    }

    func handleAuthCallback(url: URL) async {
        do {
            try await client.auth.session(from: url)
            await checkSession()
        } catch {
            print("Auth callback error: \(error)")
        }
    }

    // MARK: - Grants

    func getActiveGrants() async throws -> [Grant] {
        try await client.from("grants")
            .select()
            .is("archived_at", value: nil as String?)
            .order("deadline", ascending: true)
            .execute()
            .value
    }

    func getArchivedGrants() async throws -> [Grant] {
        try await client.from("grants")
            .select()
            .not("archived_at", operator: .is, value: nil as String?)
            .order("archived_at", ascending: false)
            .execute()
            .value
    }

    func getGrant(id: String) async throws -> Grant {
        try await client.from("grants")
            .select()
            .eq("id", value: id)
            .single()
            .execute()
            .value
    }

    func archiveGrant(id: String, reason: String = "other") async throws {
        try await client.from("grants")
            .update([
                "archived_at": ISO8601DateFormatter().string(from: Date()),
                "archived_reason": reason,
                "status": "archived"
            ])
            .eq("id", value: id)
            .execute()
    }

    func restoreGrant(id: String, newStatus: String = "draft") async throws {
        try await client.from("grants")
            .update([
                "archived_at": nil as String?,
                "archived_reason": nil as String?,
                "status": newStatus
            ])
            .eq("id", value: id)
            .execute()
    }

    // MARK: - Responses

    func getResponses(grantId: String) async throws -> [Response] {
        try await client.from("responses")
            .select()
            .eq("grant_id", value: grantId)
            .order("key", ascending: true)
            .execute()
            .value
    }

    func updateResponse(id: String, content: String, status: String) async throws {
        try await client.from("responses")
            .update([
                "content": content,
                "status": status
            ])
            .eq("id", value: id)
            .execute()
    }

    // MARK: - Internal Documents

    func getInternalDocuments(grantId: String) async throws -> [InternalDocument] {
        try await client.from("internal_documents")
            .select()
            .eq("grant_id", value: grantId)
            .order("created_at", ascending: false)
            .execute()
            .value
    }
}
