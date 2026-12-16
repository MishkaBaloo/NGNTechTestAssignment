import XCTest

@MainActor
final class PaywallUITests: XCTestCase {
    private let presentationTimeout: TimeInterval = 5
    private let interactionTimeout: TimeInterval = 3

    private func launch(arguments: [String] = []) -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = arguments
        app.launch()
        XCTAssertTrue(app.staticTexts["Premium Bricks"].waitForExistence(timeout: presentationTimeout))
        return app
    }

    func testYearlyPurchase() {
        let app = launch()
        XCTAssertTrue(app.buttons["plan.Yearly"].isSelected)
        XCTAssertFalse(app.buttons["plan.Monthly"].isSelected)
        capture("Yearly")
        app.buttons["Continue"].tap()
        XCTAssertFalse(app.buttons["plan.Monthly"].isEnabled)
        dismissAlert("Subscription activated", in: app)
        XCTAssertTrue(app.buttons["plan.Monthly"].isEnabled)
    }

    func testTrialAndRestore() {
        let app = launch()
        app.buttons["Restore Purchases"].tap()
        dismissAlert("No purchases found", in: app)

        app.buttons["plan.Monthly"].tap()
        XCTAssertTrue(app.buttons["plan.Monthly"].isSelected)
        XCTAssertFalse(app.buttons["plan.Yearly"].isSelected)
        XCTAssertTrue(app.buttons["Start Free Trial"].waitForExistence(timeout: interactionTimeout))
        capture("Monthly")
        app.buttons["Start Free Trial"].tap()
        dismissAlert("Free trial started", in: app)

        app.buttons["plan.Yearly"].tap()
        XCTAssertTrue(app.buttons["Continue"].exists)
        app.buttons["Restore Purchases"].tap()
        dismissAlert("Purchases restored", in: app)
        XCTAssertTrue(app.buttons["plan.Monthly"].isSelected)
        XCTAssertTrue(app.buttons["Start Free Trial"].exists)
    }

    func testInformationAndCloseButtons() {
        let app = launch()
        app.buttons["Terms of Use"].tap()
        dismissAlert("Terms of Use", in: app)
        app.buttons["Privacy Policy"].tap()
        dismissAlert("Privacy Policy", in: app)
        app.buttons["Close"].tap()
        dismissAlert("Close paywall", in: app)
    }

    func testLargeTextKeepsActionsReachable() {
        let app = launch(arguments: ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryXXXL"])
        app.swipeUp()
        let privacy = app.buttons["Privacy Policy"]
        XCTAssertTrue(privacy.wait(for: \.isHittable, toEqual: true, timeout: interactionTimeout))
        app.buttons["plan.Monthly"].tap()
        let trial = app.buttons["Start Free Trial"]
        XCTAssertTrue(trial.wait(for: \.isHittable, toEqual: true, timeout: interactionTimeout))
        capture("Large text")
    }

    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func dismissAlert(_ title: String, in app: XCUIApplication) {
        let alert = app.alerts[title]
        XCTAssertTrue(alert.waitForExistence(timeout: presentationTimeout), "Expected alert: \(title)")
        alert.buttons.firstMatch.tap()
    }
}
