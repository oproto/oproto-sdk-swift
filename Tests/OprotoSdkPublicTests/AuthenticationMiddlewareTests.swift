import Foundation
import HTTPTypes
import OpenAPIRuntime
import Testing

import OprotoSdkPublic

// These tests use Swift Testing (`import Testing`), which ships with the Swift toolchain.
// Each function marked @Test is one test; `#expect(...)` is the assertion.

/// A token provider for tests that returns a fixed token (or fails) and counts its calls.
/// An `actor` is a type that safely handles concurrent access to its own state.
private actor StubTokenProvider: OprotoTokenProvider {
    private let result: Result<String, any Error>
    private(set) var callCount = 0

    init(token: String) { result = .success(token) }
    init(error: any Error) { result = .failure(error) }

    func getAccessToken() async throws -> String {
        callCount += 1
        return try result.get()
    }
}

private struct ProviderFailure: Error, Equatable {}

/// Remembers the requests that reached the "next" step of the middleware chain.
private actor RequestRecorder {
    private(set) var requests: [HTTPRequest] = []
    func record(_ request: HTTPRequest) { requests.append(request) }
}

private let testBaseURL = URL(string: "https://api.oproto.com")!

/// Runs `middleware.intercept` with a fake "next" step that records the request and answers 200.
private func send(
    through middleware: AuthenticationMiddleware,
    request: HTTPRequest = HTTPRequest(method: .get, scheme: nil, authority: nil, path: "/invoices"),
    recorder: RequestRecorder
) async throws -> HTTPResponse {
    let (response, _) = try await middleware.intercept(
        request,
        body: nil,
        baseURL: testBaseURL,
        operationID: "test"
    ) { forwarded, _, _ in
        await recorder.record(forwarded)
        return (HTTPResponse(status: .ok), nil)
    }
    return response
}

@Suite("AuthenticationMiddleware")
struct AuthenticationMiddlewareTests {
    @Test func addsBearerHeader() async throws {
        let recorder = RequestRecorder()
        let middleware = AuthenticationMiddleware(tokenProvider: StubTokenProvider(token: "abc123"))

        _ = try await send(through: middleware, recorder: recorder)

        let requests = await recorder.requests
        #expect(requests.count == 1)
        #expect(requests.first?.headerFields[.authorization] == "Bearer abc123")
    }

    @Test func replacesExistingAuthorizationHeader() async throws {
        let recorder = RequestRecorder()
        var request = HTTPRequest(method: .get, scheme: nil, authority: nil, path: "/invoices")
        request.headerFields[.authorization] = "Bearer old"
        let middleware = AuthenticationMiddleware(tokenProvider: StubTokenProvider(token: "new"))

        _ = try await send(through: middleware, request: request, recorder: recorder)

        let requests = await recorder.requests
        #expect(requests.first?.headerFields[.authorization] == "Bearer new")
    }

    @Test func asksProviderOnEveryRequest() async throws {
        let recorder = RequestRecorder()
        let provider = StubTokenProvider(token: "abc123")
        let middleware = AuthenticationMiddleware(tokenProvider: provider)

        for _ in 0..<3 {
            _ = try await send(through: middleware, recorder: recorder)
        }

        #expect(await provider.callCount == 3)
    }

    @Test(arguments: ["", "   ", "\n\t"])
    func rejectsEmptyOrWhitespaceToken(token: String) async throws {
        let recorder = RequestRecorder()
        let middleware = AuthenticationMiddleware(tokenProvider: StubTokenProvider(token: token))

        await #expect(throws: OprotoAuthenticationError.emptyToken) {
            _ = try await send(through: middleware, recorder: recorder)
        }
        // The request must never be forwarded without a valid token.
        #expect(await recorder.requests.isEmpty)
    }

    @Test func propagatesProviderError() async throws {
        let recorder = RequestRecorder()
        let middleware = AuthenticationMiddleware(tokenProvider: StubTokenProvider(error: ProviderFailure()))

        await #expect(throws: ProviderFailure()) {
            _ = try await send(through: middleware, recorder: recorder)
        }
        #expect(await recorder.requests.isEmpty)
    }

    @Test func returnsResponseFromNextUnchanged() async throws {
        let recorder = RequestRecorder()
        let middleware = AuthenticationMiddleware(tokenProvider: StubTokenProvider(token: "abc123"))

        let response = try await send(through: middleware, recorder: recorder)

        #expect(response.status == .ok)
    }

    @Test func emptyTokenErrorHasReadableMessage() {
        #expect(
            OprotoAuthenticationError.emptyToken.errorDescription
                == "Token provider returned an empty or invalid token"
        )
    }
}
