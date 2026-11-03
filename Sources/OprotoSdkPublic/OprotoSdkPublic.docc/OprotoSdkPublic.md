# ``OprotoSdkPublic``

A typed Swift client for the Oproto Public API.

## Overview

`OprotoSdkPublic` lets you call the Oproto Public API from Swift with `async`/`await`.
The request and response types and the ``Client`` are generated from the API's OpenAPI
specification using Apple's swift-openapi-generator. Authentication is handled by a small
hand-written layer: you supply an ``OprotoTokenProvider`` and the SDK adds the
`Authorization: Bearer` header to every request.

### Getting started

Write a token provider, create a client, and call an operation:

```swift
import OprotoSdkPublic

struct MyTokenProvider: OprotoTokenProvider {
    func getAccessToken() async throws -> String {
        // Return a valid OAuth access token from your own auth code.
        "my-access-token"
    }
}

let client = OprotoClientFactory.create(tokenProvider: MyTokenProvider())
let invoice = try await client.getInvoice(path: .init(id: "inv-123")).ok.body.json
```

## Topics

### Authentication

- ``OprotoTokenProvider``
- ``AuthenticationMiddleware``
- ``OprotoClientFactory``
- ``OprotoAuthenticationError``

### API client and generated types

- ``Client``
- ``Operations``
- ``Components``
