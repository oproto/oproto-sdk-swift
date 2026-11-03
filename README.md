# OprotoSdkPublic

Swift SDK for the Oproto Public API. The API client and its types are generated from the
API's OpenAPI specification with Apple's
[swift-openapi-generator](https://github.com/apple/swift-openapi-generator). A small
hand-written layer adds OAuth Bearer token authentication.

> **This repository is generated.** It is a read-only copy of the Swift package, published
> automatically for each release (branch `main`, tags `X.Y.Z`) and for each development build
> (branch `dev`, tags `0.0.0-dev.<calver>`) from a private source repository. Changes pushed
> here are overwritten by the next publish. For issues and questions, contact: TODO (support channel
> to be decided by Oproto).

## Requirements

- Swift 6.2 or newer (Xcode 26 or newer on Apple platforms)
- macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, visionOS 1+, or Linux

## Installation

Add the package to the `dependencies` of your `Package.swift`:

<!-- PLACEHOLDER: public mirror repo, see .agents/tasks/swift-distribution.md in the private source repo -->
```swift
.package(url: "https://github.com/oproto/oproto-sdk-swift.git", from: "1.0.0")
```

Then add the product to your target:

```swift
.product(name: "OprotoSdkPublic", package: "oproto-sdk-swift")
```

In Xcode: File > Add Package Dependencies, then paste the repository URL.

### Using development builds

Every run of the regenerate pipeline (when the API spec changes) also publishes the Swift package as a development build. Dev builds may change whenever the API spec changes, so use them for testing, not production. To always follow the latest dev build, use the `dev` branch:

```swift
.package(url: "https://github.com/oproto/oproto-sdk-swift.git", branch: "dev")
```

To pin one dev build, use its tag (the date-based version of the regenerate run, shown on the repository's tags page):

```swift
.package(url: "https://github.com/oproto/oproto-sdk-swift.git", exact: "0.0.0-dev.<calver>")
```

Releases keep using `from: "X.Y.Z"` as shown above; version ranges never select dev builds. A package that depends on a branch cannot itself be used as a dependency by packages that use versions, so use the `dev` branch only in an app, not in a library.

## Usage

```swift
import OprotoSdkPublic

// Supply access tokens. The SDK calls this before every request.
struct MyTokenProvider: OprotoTokenProvider {
    func getAccessToken() async throws -> String {
        try await getTokenFromYourAuthSystem()
    }
}

let client = OprotoClientFactory.create(tokenProvider: MyTokenProvider())

let invoices = try await client.listInvoices().ok.body.json
let invoice = try await client.getInvoice(path: .init(id: "inv-123")).ok.body.json
```

To use another environment, pass `baseURL:` to `OprotoClientFactory.create`
(default: `https://api.oproto.com`).

## License

TODO: license not yet decided.
