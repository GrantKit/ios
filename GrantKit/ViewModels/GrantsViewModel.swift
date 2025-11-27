import Foundation

@MainActor
class GrantsViewModel: ObservableObject {
    @Published var grants: [Grant] = []
    @Published var selectedGrant: Grant?
    @Published var responses: [Response] = []
    @Published var isLoading = false
    @Published var showArchived = false
    @Published var errorMessage: String?

    private let supabase = SupabaseService.shared

    func loadGrants() async {
        isLoading = true
        errorMessage = nil

        do {
            grants = showArchived
                ? try await supabase.getArchivedGrants()
                : try await supabase.getActiveGrants()
        } catch {
            errorMessage = error.localizedDescription
            grants = []
        }

        isLoading = false
    }

    func loadGrant(id: String) async {
        isLoading = true
        errorMessage = nil

        do {
            selectedGrant = try await supabase.getGrant(id: id)
            responses = try await supabase.getResponses(grantId: id)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func archiveGrant(id: String, reason: String = "other") async {
        do {
            try await supabase.archiveGrant(id: id, reason: reason)
            await loadGrants()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func restoreGrant(id: String) async {
        do {
            try await supabase.restoreGrant(id: id)
            await loadGrants()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggleArchiveView() {
        showArchived.toggle()
        Task {
            await loadGrants()
        }
    }
}
