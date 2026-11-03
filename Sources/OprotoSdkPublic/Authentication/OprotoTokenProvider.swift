/// Supplies OAuth access tokens to the Oproto SDK.
///
/// Implement this protocol to give the SDK a way to obtain a token. A Swift `protocol`
/// is the same idea as an interface in TypeScript or C#: it lists the methods a type
/// must have, and you write your own type that provides them.
///
/// The SDK calls ``getAccessToken()`` before **every** request, so your implementation
/// can return a cached token and refresh it when it expires.
///
/// The protocol requires `Sendable`, which is Swift's compiler-checked promise that a
/// value is safe to use from several concurrent tasks. A `struct` holding only
/// immutable values is automatically `Sendable`; a class or actor needs care.
///
/// ```swift
/// struct MyTokenProvider: OprotoTokenProvider {
///     func getAccessToken() async throws -> String {
///         try await myAuthService.currentToken()
///     }
/// }
/// ```
public protocol OprotoTokenProvider: Sendable {
    /// Returns an access token for authenticating an API request.
    ///
    /// `async` means the function can suspend while it waits (for example on a network
    /// call to refresh a token). `throws` means it can fail. Callers write
    /// `try await provider.getAccessToken()`. Any error you throw is passed on to the
    /// code that made the API call.
    ///
    /// - Returns: The raw token, without the `Bearer ` prefix.
    func getAccessToken() async throws -> String
}
