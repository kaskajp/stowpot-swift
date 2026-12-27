import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import Stowpot

let arguments = Array(CommandLine.arguments.dropFirst())
precondition(arguments.count == 2, "Pass the fixture origin and item UUID.")
let origin = arguments[0]
let id = UUID(uuidString: arguments[1])!
let client = try StowpotClient(baseURL: origin, token: "fixture")
let item = ItemInput(title: "Desk lamp", content: .markdown("In the study"))

_ = try await client.listItems(.init(page: .init(limit: 5), query: "desk lamp", archived: false))
let created = try await client.createItem(item, idempotencyKey: "lamp-1")
precondition(created.id == id)
do {
    _ = try await client.reviseItem(id, expectedRevision: 1, item: item)
    preconditionFailure("Expected a revision conflict.")
} catch let error as StowpotAPIError {
    precondition(error.status == 409 && error.code == "conflict" && error.message == "Stale revision")
}

let filters = [FieldFilter(field: "due", op: .gte, value: .string("2026-01-01"))]
let resolve = ["owner.team"]
let page = try await client.listItems(.init(contentTypeID: id, filters: filters, resolve: resolve))
precondition(page.items[0].references?.first?.title == "Design")
let resolved = try await client.getItem(id, revision: 1, resolve: resolve)
precondition(resolved.references?.first?.revision == 3)
let summary = try await client.aggregateItems(.init(contentTypeID: id, filters: filters, groupBy: "owner", sum: "price"))
precondition(summary.truncated && summary.groups[0].sum == "9007199254740993.50")
let batch = try await client.writeItems([
    .init(key: "new", item: item), .init(key: "edit", item: item, id: id, expectedRevision: 1)
])
precondition(batch.results[0].id == id && batch.results[1].error?.code == "conflict")
let catalog = try await client.listSkills(cursor: id, drafts: true)
let skill = try await client.getSkill(catalog.items[0].id, revision: 2)
precondition(skill.schemas[0].fields[0].type == .date)
let saved = try await client.saveSkill(.init(
    name: skill.name, description: skill.description, instructions: skill.instructions, dependencies: skill.dependencies
))
let published = try await client.publishSkill(id, expectedRevision: saved.revision)
precondition(published.published)
let archived = try await client.archiveSkill(id, expectedRevision: saved.revision)
precondition(archived.archived)

_ = try await client.listItems(.init(query: "A+B & café"))
do {
    _ = try await client.listItems(.init(query: "redirect"))
    preconditionFailure("Expected the client to decline the redirect.")
} catch let error as StowpotAPIError {
    precondition(error.status == 307)
}

let pending = Task { try await client.listItems(.init(query: "wait for cancellation")) }
let ready = URL(string: origin + "/cancellation-ready")!
let (_, readiness) = try await URLSession.shared.data(from: ready)
precondition((readiness as? HTTPURLResponse)?.statusCode == 204)
pending.cancel()
do {
    _ = try await pending.value
    preconditionFailure("Expected the in-flight request to be cancelled.")
} catch is CancellationError {}
