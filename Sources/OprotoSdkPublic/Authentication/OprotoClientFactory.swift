import Foundation
import OpenAPIRuntime
import OpenAPIURLSession

/// Creates ready-to-use, authenticated Oproto API clients.
///
/// This is an `enum` with no cases: Swift's way of making a namespace that holds only
/// static members and can never be instantiated.
public enum OprotoClientFactory {
    /// The default base URL of the Oproto Public API.
    ///
    /// The force-unwrap (`!`) is safe because the string is a constant, valid URL.
    public static let defaultBaseURL = URL(string: "https://api.oproto.com")!

    /// Creates a client that sends a Bearer token with every request.
    ///
    /// ```swift
    /// let client = OprotoClientFactory.create(tokenProvider: MyTokenProvider())
    /// let response = try await client.listInvoices()
    /// ```
    ///
    /// - Parameters:
    ///   - tokenProvider: Supplies the access token. Called before every request.
    ///   - baseURL: The API address. Defaults to ``defaultBaseURL``; pass another URL for staging.
    ///   - transport: What actually sends the HTTP requests. The default uses `URLSession`.
    ///     Pass your own to use a custom `URLSession` configuration or to stub the network in tests.
    /// - Returns: A generated ``Client`` with the authentication middleware installed.
    public static func create(
        tokenProvider: any OprotoTokenProvider,
        baseURL: URL = defaultBaseURL,
        transport: any ClientTransport = URLSessionTransport()
    ) -> Client {
        Client(
            serverURL: baseURL,
            transport: transport,
            middlewares: [AuthenticationMiddleware(tokenProvider: tokenProvider)]
        )
    }
}
