import SwiftUI

struct GrantsListView: View {
    @ObservedObject var viewModel: GrantsViewModel
    @ObservedObject var authViewModel: AuthViewModel
    @State private var showingMenu = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.secondary50.ignoresSafeArea()

                if viewModel.isLoading && viewModel.grants.isEmpty {
                    ProgressView()
                } else if viewModel.grants.isEmpty {
                    emptyState
                } else {
                    grantsList
                }
            }
            .navigationTitle("GrantKit")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 8) {
                        // Archive toggle
                        Button {
                            viewModel.toggleArchiveView()
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: viewModel.showArchived ? "archivebox.fill" : "folder.fill")
                                    .font(.caption)
                                Text(viewModel.showArchived ? "Archived" : "Active")
                                    .font(.caption)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(viewModel.showArchived ? Color.primary100 : Color.secondary100)
                            .foregroundColor(viewModel.showArchived ? Color.primary700 : Color.secondary600)
                            .cornerRadius(8)
                        }

                        // Menu
                        Menu {
                            Section {
                                Text(authViewModel.userEmail ?? "")
                            }
                            Button(role: .destructive) {
                                Task {
                                    await authViewModel.signOut()
                                }
                            } label: {
                                Label("Sign out", systemImage: "rectangle.portrait.and.arrow.right")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                                .font(.title3)
                        }
                    }
                }
            }
        }
        .task {
            await viewModel.loadGrants()
        }
        .refreshable {
            await viewModel.loadGrants()
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: viewModel.showArchived ? "archivebox" : "doc.text")
                .font(.system(size: 48))
                .foregroundColor(Color.secondary300)

            Text(viewModel.showArchived ? "No archived grants" : "No active grants")
                .font(.body)
                .foregroundColor(Color.secondary500)
        }
    }

    private var grantsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.grants) { grant in
                    NavigationLink(value: grant) {
                        GrantCard(grant: grant)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .navigationDestination(for: Grant.self) { grant in
            GrantDetailView(grantId: grant.id, viewModel: viewModel)
        }
    }
}

struct GrantCard: View {
    let grant: Grant

    private var formattedAmount: String {
        guard let amount = grant.amountRequested else { return "" }
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? ""
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(grant.name)
                        .font(.headline)
                        .foregroundColor(Color.secondary900)
                        .lineLimit(2)

                    Text(grant.foundation)
                        .font(.subheadline)
                        .foregroundColor(Color.secondary500)
                }

                Spacer()

                StatusChip(status: grant.status)
            }

            Divider()

            HStack {
                if let _ = grant.amountRequested {
                    InfoItem(label: "Requested", value: formattedAmount)
                }
                if let years = grant.durationYears {
                    InfoItem(label: "Duration", value: "\(years) years")
                }
                if let deadline = grant.deadline {
                    InfoItem(label: "Deadline", value: deadline)
                }
            }
        }
        .padding(16)
        .cardStyle()
    }
}

struct StatusChip: View {
    let status: String

    private var backgroundColor: Color {
        switch status {
        case "submitted", "completed": return Color.primary100
        case "active": return Color.primary50
        case "draft": return Color.secondary100
        case "archived": return Color.secondary200
        default: return Color.warning.opacity(0.15)
        }
    }

    private var textColor: Color {
        switch status {
        case "submitted", "completed": return Color.primary700
        case "active": return Color.primary600
        case "draft", "archived": return Color.secondary600
        default: return Color.warning
        }
    }

    var body: some View {
        Text(status.capitalized)
            .font(.caption)
            .fontWeight(.semibold)
            .foregroundColor(textColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(backgroundColor)
            .cornerRadius(8)
    }
}

struct InfoItem: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption2)
                .foregroundColor(Color.secondary400)
                .fontWeight(.medium)

            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(Color.secondary900)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    GrantsListView(viewModel: GrantsViewModel(), authViewModel: AuthViewModel())
}
