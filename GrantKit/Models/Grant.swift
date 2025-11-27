import Foundation

struct Grant: Codable, Identifiable {
    let id: String
    let userId: String?
    let name: String
    let foundation: String
    let program: String?
    let amountRequested: Int?
    let durationYears: Int?
    let deadline: String?
    let status: String
    let solicitationUrl: String?
    let repoUrl: String?
    let shareToken: String?
    let archivedAt: String?
    let archivedReason: String?
    let createdAt: String?
    let updatedAt: String?

    var isArchived: Bool { archivedAt != nil }

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case name
        case foundation
        case program
        case amountRequested = "amount_requested"
        case durationYears = "duration_years"
        case deadline
        case status
        case solicitationUrl = "solicitation_url"
        case repoUrl = "repo_url"
        case shareToken = "share_token"
        case archivedAt = "archived_at"
        case archivedReason = "archived_reason"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct Response: Codable, Identifiable {
    let id: String
    let grantId: String
    let key: String
    let title: String
    let question: String?
    let content: String?
    let wordLimit: Int?
    let charLimit: Int?
    let status: String
    let createdAt: String?
    let updatedAt: String?

    var wordCount: Int {
        guard let content = content else { return 0 }
        return content.trimmingCharacters(in: .whitespacesAndNewlines)
            .split(separator: " ")
            .filter { !$0.isEmpty }
            .count
    }

    var charCount: Int {
        content?.count ?? 0
    }

    var isOverLimit: Bool {
        if let wordLimit = wordLimit {
            return wordCount > wordLimit
        }
        if let charLimit = charLimit {
            return charCount > charLimit
        }
        return false
    }

    var percentage: Double {
        if let wordLimit = wordLimit, wordLimit > 0 {
            return Double(wordCount) / Double(wordLimit) * 100
        }
        if let charLimit = charLimit, charLimit > 0 {
            return Double(charCount) / Double(charLimit) * 100
        }
        return 0
    }

    enum CodingKeys: String, CodingKey {
        case id
        case grantId = "grant_id"
        case key
        case title
        case question
        case content
        case wordLimit = "word_limit"
        case charLimit = "char_limit"
        case status
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct InternalDocument: Codable, Identifiable {
    let id: String
    let grantId: String
    let docType: String
    let title: String
    let recipient: String?
    let content: String?
    let status: String
    let createdAt: String?
    let updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case grantId = "grant_id"
        case docType = "doc_type"
        case title
        case recipient
        case content
        case status
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}
