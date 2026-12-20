import Foundation
import SentrySwift

struct MiniToolsSentryConfiguration: Equatable, Sendable {
    let dsn: String?
    let environment: String
    let release: String
    let sampleRate: Double
    let tracesSampleRate: Double

    static func from(
        info: [String: Any] = Bundle.main.infoDictionary ?? [:],
        environment: [String: String] = ProcessInfo.processInfo.environment
    ) -> Self {
        // Keep the DSN and overrides in the launching process environment only.
        // They must never become part of the app bundle or another persisted config.
        let dsn = firstNonEmpty(environment["SENTRY_DSN"])
        let configuredEnvironment = firstNonEmpty(environment["SENTRY_ENVIRONMENT"])
            ?? "production"
        let bundleIdentifier = (info["CFBundleIdentifier"] as? String) ?? "com.omzcj.minitools"
        let version = (info["CFBundleShortVersionString"] as? String) ?? "unknown"
        let release = firstNonEmpty(environment["SENTRY_RELEASE"])
            ?? "\(bundleIdentifier)@\(version)"

        return Self(
            dsn: dsn,
            environment: configuredEnvironment,
            release: release,
            sampleRate: 1.0,
            tracesSampleRate: 0.05
        )
    }

    func start() {
        guard let dsn else { return }
        SentrySDK.start { options in
            options.dsn = dsn
            options.environment = environment
            options.releaseName = release
            options.sampleRate = NSNumber(value: sampleRate)
            options.tracesSampleRate = NSNumber(value: tracesSampleRate)
            options.sendDefaultPii = false
            options.enableNetworkBreadcrumbs = false
            options.maxBreadcrumbs = 50
            options.beforeSend = { event in
                // Remove SDK-collected fields that could contain local paths, URLs,
                // clipboard text, or user identity.
                event.user = nil
                event.request = nil
                event.serverName = nil
                event.extra = nil
                event.breadcrumbs = nil
                event.tags = event.tags?.filter { key, _ in
                    key == "feature" || key == "source"
                }
                return event
            }
        }
    }

    private static func firstNonEmpty(_ value: String?) -> String? {
        guard let value else { return nil }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
