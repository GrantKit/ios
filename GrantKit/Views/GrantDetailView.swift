import SwiftUI

struct GrantDetailView: View {
    let grantId: String
    @ObservedObject var viewModel: GrantsViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showingCopiedToast = false

    private var formattedAmount: String {
        guard let amount = viewModel.selectedGrant?.amountRequested else { return "" }
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? ""
    }

    var body: some View {
        ZStack {
            Color.secondary50.ignoresSafeArea()

            if viewModel.isLoading {
                ProgressView()
            } else if let grant = viewModel.selectedGrant {
                ScrollView {
                    VStack(spacing: 16) {
                        // Header card
                        headerCard(grant: grant)

                        // Responses
                        if !viewModel.responses.isEmpty {
                            responsesSection
                        }
                    }
                    .padding()
                }
            } else {
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 48))
                        .foregroundColor(Color.secondary300)
                    Text("Grant not found")
                        .foregroundColor(Color.secondary500)
                }
            }

            // Copied toast
            if showingCopiedToast {
                VStack {
                    Spacer()
                    Text("Copied to clipboard")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Color.secondary800)
                        .cornerRadius(24)
                        .padding(.bottom, 32)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .animation(.spring(), value: showingCopiedToast)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 8) {
                    // Archive/Restore button
                    if let grant = viewModel.selectedGrant {
                        Button {
                            Task {
                                if grant.isArchived {
                                    await viewModel.restoreGrant(id: grantId)
                                } else {
                                    await viewModel.archiveGrant(id: grantId)
                                }
                                dismiss()
                            }
                        } label: {
                            Image(systemName: grant.isArchived ? "arrow.uturn.backward" : "archivebox")
                        }
                    }

                    // External links menu
                    if let grant = viewModel.selectedGrant,
                       (grant.solicitationUrl != nil || grant.repoUrl != nil) {
                        Menu {
                            if let url = grant.solicitationUrl, let linkUrl = URL(string: url) {
                                Link(destination: linkUrl) {
                                    Label("Open Solicitation", systemImage: "doc.text")
                                }
                            }
                            if let url = grant.repoUrl, let linkUrl = URL(string: url) {
                                Link(destination: linkUrl) {
                                    Label("Open Repository", systemImage: "chevron.left.forwardslash.chevron.right")
                                }
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
            }
        }
        .task {
            await viewModel.loadGrant(id: grantId)
        }
    }

    private func headerCard(grant: Grant) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(grant.name)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color.secondary900)

                HStack {
                    Text(grant.foundation)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.primary700)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.primary100)
                        .cornerRadius(8)

                    if let program = grant.program {
                        Text(program)
                            .font(.subheadline)
                            .foregroundColor(Color.secondary500)
                    }
                }
            }

            Divider()

            HStack {
                if grant.amountRequested != nil {
                    StatItem(label: "REQUESTED", value: formattedAmount)
                }
                if let years = grant.durationYears {
                    StatItem(label: "DURATION", value: "\(years) years")
                }
                if let deadline = grant.deadline {
                    StatItem(label: "DEADLINE", value: deadline)
                }
                StatItem(label: "STATUS", value: grant.status.capitalized)
            }
        }
        .padding(20)
        .cardStyle()
    }

    private var responsesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Application Responses")
                .font(.headline)
                .foregroundColor(Color.secondary800)
                .padding(.top, 8)

            ForEach(viewModel.responses) { response in
                ResponseCard(response: response, onCopy: {
                    UIPasteboard.general.string = response.content ?? ""
                    showCopiedToast()
                })
            }
        }
    }

    private func showCopiedToast() {
        showingCopiedToast = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            showingCopiedToast = false
        }
    }
}

struct StatItem: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundColor(Color.secondary400)

            Text(value)
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundColor(Color.secondary900)
        }
        .frame(maxWidth: .infinity)
    }
}

struct ResponseCard: View {
    let response: Response
    let onCopy: () -> Void

    private var borderColor: Color {
        if response.isOverLimit { return Color.error }
        if response.wordCount == 0 { return Color.warning }
        return Color.primary500
    }

    private var statusText: String {
        if response.isOverLimit { return "Over Limit" }
        if response.wordCount == 0 { return "Empty" }
        return "Draft"
    }

    private var limitText: String {
        if let wordLimit = response.wordLimit {
            return "\(response.wordCount) / \(wordLimit) words"
        }
        if let charLimit = response.charLimit {
            return "\(response.charCount) / \(charLimit) chars"
        }
        return "\(response.wordCount) words"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                Text(response.title)
                    .font(.headline)
                    .foregroundColor(Color.secondary900)

                Spacer()

                Button(action: onCopy) {
                    Image(systemName: "doc.on.doc")
                        .font(.subheadline)
                        .foregroundColor(Color.secondary400)
                }
            }

            // Progress
            if response.wordLimit != nil || response.charLimit != nil {
                VStack(spacing: 4) {
                    HStack {
                        Text(limitText)
                            .font(.caption)
                            .foregroundColor(Color.secondary500)
                        Spacer()
                        Text("\(Int(response.percentage))%")
                            .font(.caption)
                            .foregroundColor(Color.secondary500)
                    }

                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(borderColor.opacity(0.15))
                                .frame(height: 6)

                            RoundedRectangle(cornerRadius: 3)
                                .fill(borderColor)
                                .frame(width: geometry.size.width * min(CGFloat(response.percentage) / 100, 1.0), height: 6)
                        }
                    }
                    .frame(height: 6)
                }
            }

            // Status chip
            HStack(spacing: 6) {
                Image(systemName: response.isOverLimit ? "exclamationmark.triangle.fill" :
                        response.wordCount == 0 ? "circle" : "checkmark.circle.fill")
                    .font(.caption)
                Text(statusText)
                    .font(.caption)
                    .fontWeight(.semibold)
            }
            .foregroundColor(borderColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(borderColor.opacity(0.15))
            .cornerRadius(8)
        }
        .padding(16)
        .cardStyle()
    }
}

#Preview {
    NavigationStack {
        GrantDetailView(grantId: "test", viewModel: GrantsViewModel())
    }
}
