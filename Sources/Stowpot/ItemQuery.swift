import Foundation

public struct ItemReference: Decodable, Sendable {
    public let path: String
    public let id: UUID
    public let revision: Int
    public let title: String
}

public struct FieldFilter: Encodable, Sendable {
    public enum Operator: String, Encodable, Sendable { case eq, gt, gte, lt, lte }

    public let field: String
    public let op: Operator
    public let value: JSONValue

    public init(field: String, op: Operator, value: JSONValue) {
        self.field = field
        self.op = op
        self.value = value
    }
}

public struct AggregateInput: Encodable, Sendable {
    public let contentTypeID: UUID
    public let q: String?
    public let archived: Bool?
    public let filters: [FieldFilter]?
    public let groupBy: String?
    public let sum: String?

    public init(
        contentTypeID: UUID,
        q: String? = nil,
        archived: Bool? = nil,
        filters: [FieldFilter]? = nil,
        groupBy: String? = nil,
        sum: String? = nil
    ) {
        self.contentTypeID = contentTypeID
        self.q = q
        self.archived = archived
        self.filters = filters
        self.groupBy = groupBy
        self.sum = sum
    }
}

public struct AggregateGroup: Decodable, Sendable {
    public let key: JSONValue
    public let count: Int
    public let sum: String?
}

public struct AggregateResult: Decodable, Sendable {
    public let groups: [AggregateGroup]
    public let truncated: Bool
}

public struct BatchEntry: Encodable, Sendable {
    public let key: String
    public let item: ItemInput
    public let id: UUID?
    public let expectedRevision: Int?

    public init(key: String, item: ItemInput, id: UUID? = nil, expectedRevision: Int? = nil) {
        self.key = key
        self.item = item
        self.id = id
        self.expectedRevision = expectedRevision
    }
}

public struct BatchError: Decodable, Sendable {
    public let code: String
    public let message: String
    public let field: String?
}

public struct BatchOutcome: Decodable, Sendable {
    public let key: String
    public let id: UUID?
    public let revision: Int?
    public let error: BatchError?
}

public struct BatchResult: Decodable, Sendable {
    public let results: [BatchOutcome]
}
