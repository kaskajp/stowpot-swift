import Foundation

public struct SkillDependency: Codable, Sendable {
    private enum CodingKeys: String, CodingKey {
        case contentTypeID = "contentTypeId"
        case reviewedVersion, fields
    }

    public let contentTypeID: UUID
    public let reviewedVersion: Int
    public let fields: [Field]

    public init(contentTypeID: UUID, reviewedVersion: Int, fields: [Field]) {
        self.contentTypeID = contentTypeID
        self.reviewedVersion = reviewedVersion
        self.fields = fields
    }
}

public struct SkillDraft: Encodable, Sendable {
    public let name: String
    public let description: String
    public let instructions: String
    public let dependencies: [SkillDependency]?
    public let id: UUID?
    public let expectedRevision: Int?

    public init(
        name: String,
        description: String,
        instructions: String,
        dependencies: [SkillDependency]? = nil,
        id: UUID? = nil,
        expectedRevision: Int? = nil
    ) {
        self.name = name
        self.description = description
        self.instructions = instructions
        self.dependencies = dependencies
        self.id = id
        self.expectedRevision = expectedRevision
    }
}

public struct SkillSummary: Decodable, Sendable {
    public let id: UUID
    public let name: String
    public let description: String
    public let revision: Int
    public let published: Bool
    public let archived: Bool
    public let issues: [String]
}

public struct Skill: Decodable, Sendable {
    public let id: UUID
    public let name: String
    public let description: String
    public let revision: Int
    public let published: Bool
    public let archived: Bool
    public let issues: [String]
    public let instructions: String
    public let dependencies: [SkillDependency]
    public let schemas: [ContentType]
}
