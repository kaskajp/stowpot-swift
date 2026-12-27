# Stowpot Swift SDK

A Swift 6 client for the Stowpot REST API with no external package dependencies.

## Install

Add the SwiftPM dependency:

```swift
.package(url: "https://github.com/kaskajp/stowpot-swift.git", from: "0.2.0")
```

Add `.product(name: "Stowpot", package: "stowpot-swift")` to your target dependencies.

```swift
import Foundation
import Stowpot

let environment = ProcessInfo.processInfo.environment
guard let origin = environment["STOWPOT_URL"],
      let token = environment["STOWPOT_TOKEN"] else {
    fatalError("Set STOWPOT_URL and STOWPOT_TOKEN.")
}

let client = try StowpotClient(baseURL: origin, token: token)
let page = try await client.listItems(.init(page: .init(limit: 20)))
for item in page.items {
    print(item.title)
}
```

Use a read-scoped credential for listing. For a server-rendered app, keep the credential in the server environment. The client accepts HTTPS origins and loopback HTTP for local development.

Pass `nextCursor` as `PageOptions.cursor` to read another page. Supply the current revision when revising an item. Use `.clear` to remove its content type. For repeatable creates, use the same idempotency key and input when retrying. `StowpotAPIError` exposes the HTTP status, message, and any API error code and field.

## Blog example

The [Vapor blog starter](Examples/VaporBlog) serves only published posts and keeps the read-scoped Stowpot token on the server.

## Verify the package

Run `swift test` from the package root.

This release comes from [Stowpot source commit `495188d9552d`](https://github.com/kaskajp/stowpot/tree/495188d9552d6b6b0e5c4c30458551de91211480/sdks/swift).
