import Foundation
import HTTPTypes
import OpenAPIRuntime

/// Errors raised by the SDK's authentication layer.
public enum OprotoAuthenticationError: Error, Equatable, LocalizedError {
    /// The token provider returned an empty or whitespace-only token.
    case emptyToken

    public var errorDescription: String? {
        switch self {
        case .emptyToken:
            return "Token provider returned an empty or invalid token"
        }
    }
}

/// Adds an `Authorization: Bearer <token>` header to every outgoing request.
///
/// A *middleware* is a hook that sees each request before it is sent. The generated
/// `Client` runs its middlewares in order, then hands the request to the transport that
/// performs the HTTP call. This is the Swift counterpart of the request interceptor in
/// the TypeScript SDK.
///
/// Normally you do not create this yourself; ``OprotoClientFactory`` does it for you.
public struct AuthenticationMiddleware: ClientMiddleware {
    private let tokenProvider: any OprotoTokenProvider

    /// Creates the middleware.
    /// - Parameter tokenProvider: Asked for a token before every request.
    public init(tokenProvider: any OprotoTokenProvider) {
        self.tokenProvider = tokenProvider
    }

    public func intercept(
        _ request: HTTPRequest,
        body: HTTPBody?,
        baseURL: URL,
        operationID: String,
        next: @Sendable (HTTPRequest, HTTPBody?, URL) async throws -> (HTTPResponse, HTTPBody?)
    ) async throws -> (HTTPResponse, HTTPBody?) {
        // Ask the provider every time so that refreshed tokens are picked up.
        let token = try await tokenProvider.getAccessToken()
        guard !token.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw OprotoAuthenticationError.emptyToken
        }

        // The parameter is a copy, so make a mutable copy to change it.
        var request = request
        // Setting the field replaces any Authorization header already present.
        request.headerFields[.authorization] = "Bearer \(token)"
        return try await next(request, body, baseURL)
    }
}
