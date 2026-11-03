import Foundation
import HTTPTypes
import OpenAPIRuntime
import Testing

import OprotoSdkPublic

private struct FixedTokenProvider: OprotoTokenProvider {
    let token: String
    func getAccessToken() async throws -> String { token }
}

/// A fake network layer: remembers each request it receives and answers `200 {}`.
/// Lets the tests check the full client without any real network access.
private actor RecordingTransport: ClientTransport {
    private(set) var requests: [HTTPRequest] = []
    private(set) var baseURLs: [URL] = []

    func send(
        _ request: HTTPRequest,
        body: HTTPBody?,
        baseURL: URL,
        operationID: String
    ) async throws -> (HTTPResponse, HTTPBody?) {
        requests.append(request)
        baseURLs.append(baseURL)
        var fields = HTTPFields()
        fields[.contentType] = "application/json"
        return (HTTPResponse(status: .ok, headerFields: fields), HTTPBody("{}"))
    }
}

@Suite("OprotoClientFactory")
struct OprotoClientFactoryTests {
    @Test func defaultBaseURLIsProductionApi() {
        #expect(OprotoClientFactory.defaultBaseURL.absoluteString == "https://api.oproto.com")
    }

    @Test func createReturnsClient() {
        let client = OprotoClientFactory.create(tokenProvider: FixedTokenProvider(token: "t"))
        // Assigning to an explicitly typed constant checks the return type at compile time.
        let _: Client = client
    }

    @Test func clientSendsBearerTokenToDefaultBaseURL() async throws {
        let transport = RecordingTransport()
        let client = OprotoClientFactory.create(
            tokenProvider: FixedTokenProvider(token: "abc123"),
            transport: transport
        )

        // The response body is irrelevant here; only the outgoing request is checked.
        _ = try? await client.getJwks()

        let requests = await transport.requests
        let baseURLs = await transport.baseURLs
        #expect(requests.count == 1)
        #expect(requests.first?.headerFields[.authorization] == "Bearer abc123")
        #expect(baseURLs.first?.host == "api.oproto.com")
    }

    @Test func customBaseURLOverridesDefault() async throws {
        let transport = RecordingTransport()
        let client = OprotoClientFactory.create(
            tokenProvider: FixedTokenProvider(token: "abc123"),
            baseURL: URL(string: "https://api.staging.oproto.com")!,
            transport: transport
        )

        _ = try? await client.getJwks()

        let baseURLs = await transport.baseURLs
        #expect(baseURLs.first?.host == "api.staging.oproto.com")
    }
}
