import XCTest
@testable import MiniTools

final class SentryConfigurationTests: XCTestCase {
    func testConfigurationUsesSafeDefaultsWithoutInjectedDSN() {
        let configuration = MiniToolsSentryConfiguration.from(
            info: [
                "CFBundleIdentifier": "com.omzcj.minitools",
                "CFBundleShortVersionString": "2026.11.24.3",
                "SentryDSN": ""
            ],
            environment: [:]
        )

        XCTAssertNil(configuration.dsn)
        XCTAssertEqual(configuration.environment, "production")
        XCTAssertEqual(configuration.release, "com.omzcj.minitools@2026.11.24.3")
        XCTAssertEqual(configuration.sampleRate, 1.0)
        XCTAssertEqual(configuration.tracesSampleRate, 0.05)
    }

    func testEnvironmentInjectionOverridesPlistWithoutPersistingTheDSN() {
        let configuration = MiniToolsSentryConfiguration.from(
            info: [
                "CFBundleIdentifier": "com.omzcj.minitools",
                "CFBundleShortVersionString": "2026.11.24.3",
                "SentryDSN": "plist-value",
                "SentryEnvironment": "production"
            ],
            environment: [
                "SENTRY_DSN": "environment-value",
                "SENTRY_ENVIRONMENT": "staging",
                "SENTRY_RELEASE": "test-release"
            ]
        )

        XCTAssertEqual(configuration.dsn, "environment-value")
        XCTAssertEqual(configuration.environment, "staging")
        XCTAssertEqual(configuration.release, "test-release")
    }

    func testWhitespaceOnlyInjectionIsDisabled() {
        let configuration = MiniToolsSentryConfiguration.from(
            info: [
                "SentryDSN": " \n\t ",
                "SentryEnvironment": " \n\t "
            ],
            environment: [:]
        )

        XCTAssertNil(configuration.dsn)
        XCTAssertEqual(configuration.environment, "production")
    }
}
