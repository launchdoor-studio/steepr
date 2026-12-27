import Foundation

/// Anonymous usage events, sent to PostHog's US servers only after the user agrees.
/// Tea names the user typed, notes, and ratings must never be passed in here.
enum Analytics {
    /// The public project API key. While it is empty, release builds never ask or send.
    static let projectKey = "phc_Di4qgScxgsUxnNDNFAQsVY6gqbzFdaWfDBLhBxxPGoso"

    static let consentKey = "analyticsConsent"
    static var defaults = UserDefaults.standard

    private static let anonymousIDKey = "analyticsAnonymousID"
    private static let endpoint = URL(string: "https://us.i.posthog.com/i/v0/e/")!

    enum Consent: String {
        case notAsked, allowed, declined
    }

    enum Event: String {
        case appOpened = "app_opened"
        case onboardingFinished = "onboarding_finished"
        case brewStarted = "brew_started"
        case brewCompleted = "brew_completed"
        case brewCancelled = "brew_cancelled"
        case paywallViewed = "paywall_viewed"
        case proPurchased = "pro_purchased"
        case ratioCalculatorUsed = "ratio_calculator_used"
    }

    static var isAvailable: Bool {
        #if DEBUG
        return true
        #else
        return !projectKey.isEmpty
        #endif
    }

    static var consent: Consent {
        defaults.string(forKey: consentKey).flatMap(Consent.init) ?? .notAsked
    }

    static func setConsent(_ consent: Consent) {
        defaults.set(consent.rawValue, forKey: consentKey)
        if consent != .allowed {
            defaults.removeObject(forKey: anonymousIDKey)
        }
    }

    static func capture(_ event: Event, _ properties: [String: Any] = [:]) {
        guard isAvailable, let body = payload(for: event, properties) else { return }

        #if DEBUG
        print("Analytics (not sent in debug): \(event.rawValue) \(body["properties"] ?? "")")
        #else
        guard let data = try? JSONSerialization.data(withJSONObject: body) else { return }
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = data
        URLSession.shared.dataTask(with: request).resume()
        #endif
    }

    /// Returns nil unless the user has agreed.
    static func payload(for event: Event, _ properties: [String: Any] = [:]) -> [String: Any]? {
        guard consent == .allowed else { return nil }

        var allProperties = properties
        allProperties["$process_person_profile"] = false
        allProperties["$geoip_disable"] = true
        allProperties["app_version"] = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "unknown"

        return [
            "api_key": projectKey,
            "event": event.rawValue,
            "distinct_id": anonymousID,
            "properties": allProperties
        ]
    }

    /// Identifies built-in teas only. Anything the user added is just "custom".
    static func teaLabel(_ tea: Tea) -> String {
        Tea.builtIns.first { $0.id == tea.id }?.name ?? "custom"
    }

    private static var anonymousID: String {
        if let id = defaults.string(forKey: anonymousIDKey) { return id }
        let id = UUID().uuidString
        defaults.set(id, forKey: anonymousIDKey)
        return id
    }
}
