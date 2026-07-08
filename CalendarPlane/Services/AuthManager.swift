import AuthenticationServices
import Foundation

struct OAuthTokens: Codable {
    let accessToken: String
    let refreshToken: String?
    let expiresAt: Date
}

@MainActor
final class AuthManager: NSObject, ObservableObject {
    @Published private(set) var tokens: OAuthTokens?
    @Published private(set) var isAuthenticated = false

    private let keychainAccount = "google-oauth"
    private var authSession: ASWebAuthenticationSession?

    override init() {
        super.init()
        loadTokens()
    }

    func signIn() async throws {
        let authURL = try buildAuthURL()
        let callbackURL = try await authorize(url: authURL)

        guard let code = URLComponents(url: callbackURL, resolvingAgainstBaseURL: false)?
            .queryItems?.first(where: { $0.name == "code" })?.value else {
            throw URLError(.badServerResponse)
        }

        let newTokens = try await exchangeCodeForTokens(code: code)
        try persist(tokens: newTokens)
        tokens = newTokens
        isAuthenticated = true
    }

    func signOut() {
        KeychainService.delete(account: keychainAccount)
        tokens = nil
        isAuthenticated = false
    }

    func validAccessToken() async throws -> String {
        guard var current = tokens else { throw URLError(.userAuthenticationRequired) }
        if current.expiresAt > Date().addingTimeInterval(60) {
            return current.accessToken
        }
        guard let refreshToken = current.refreshToken else {
            throw URLError(.userAuthenticationRequired)
        }

        current = try await refreshTokens(refreshToken: refreshToken)
        try persist(tokens: current)
        tokens = current
        return current.accessToken
    }

    private func loadTokens() {
        guard let data = try? KeychainService.load(account: keychainAccount),
              let decoded = try? JSONDecoder().decode(OAuthTokens.self, from: data) else {
            return
        }
        tokens = decoded
        isAuthenticated = true
    }

    private func persist(tokens: OAuthTokens) throws {
        let data = try JSONEncoder().encode(tokens)
        try KeychainService.save(data, account: keychainAccount)
    }

    private func buildAuthURL() throws -> URL {
        var components = URLComponents(string: "https://accounts.google.com/o/oauth2/v2/auth")
        components?.queryItems = [
            URLQueryItem(name: "client_id", value: Config.googleClientID),
            URLQueryItem(name: "redirect_uri", value: Config.redirectURI),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope", value: Config.calendarScope),
            URLQueryItem(name: "access_type", value: "offline"),
            URLQueryItem(name: "prompt", value: "consent"),
        ]
        guard let url = components?.url else { throw URLError(.badURL) }
        return url
    }

    private func authorize(url: URL) async throws -> URL {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<URL, Error>) in
            let session = ASWebAuthenticationSession(
                url: url,
                callbackURLScheme: Config.callbackScheme
            ) { callbackURL, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                guard let callbackURL else {
                    continuation.resume(throwing: URLError(.badServerResponse))
                    return
                }
                continuation.resume(returning: callbackURL)
            }
            session.presentationContextProvider = self
            session.prefersEphemeralWebBrowserSession = false
            authSession = session
            _ = session.start()
        }
    }

    private func exchangeCodeForTokens(code: String) async throws -> OAuthTokens {
        var request = URLRequest(url: URL(string: "https://oauth2.googleapis.com/token")!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        let body = [
            "code": code,
            "client_id": Config.googleClientID,
            "redirect_uri": Config.redirectURI,
            "grant_type": "authorization_code",
        ]
        request.httpBody = body
            .map { key, value in
                "\(key)=\(value.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"
            }
            .joined(separator: "&")
            .data(using: .utf8)

        let (data, _) = try await URLSession.shared.data(for: request)
        return try parseTokenResponse(data: data, fallbackRefreshToken: nil)
    }

    private func refreshTokens(refreshToken: String) async throws -> OAuthTokens {
        var request = URLRequest(url: URL(string: "https://oauth2.googleapis.com/token")!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = "client_id=\(Config.googleClientID)&refresh_token=\(refreshToken)&grant_type=refresh_token"
            .data(using: .utf8)

        let (data, _) = try await URLSession.shared.data(for: request)
        return try parseTokenResponse(data: data, fallbackRefreshToken: refreshToken)
    }

    private func parseTokenResponse(data: Data, fallbackRefreshToken: String?) throws -> OAuthTokens {
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        guard let accessToken = json?["access_token"] as? String,
              let expiresIn = json?["expires_in"] as? TimeInterval else {
            throw URLError(.badServerResponse)
        }
        return OAuthTokens(
            accessToken: accessToken,
            refreshToken: (json?["refresh_token"] as? String) ?? fallbackRefreshToken,
            expiresAt: Date().addingTimeInterval(expiresIn)
        )
    }
}

extension AuthManager: ASWebAuthenticationPresentationContextProviding {
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        NSApplication.shared.windows.first ?? ASPresentationAnchor()
    }
}
