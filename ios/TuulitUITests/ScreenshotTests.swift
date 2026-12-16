import XCTest

/// Takes the App Store screenshots and the design-review shots from the real app with sample logs
/// (`-demo`, debug builds only). CI exports them from the result bundle.
final class ScreenshotTests: XCTestCase {
    private func launch(_ extra: [String] = []) -> XCUIApplication {
        continueAfterFailure = true
        let app = XCUIApplication()
        app.launchArguments = ["-uitest", "-demo"] + extra
        app.launch()
        XCTAssertTrue(app.buttons["tab.log"].waitForExistence(timeout: 15))
        return app
    }

    private func shot(_ name: String) {
        Thread.sleep(forTimeInterval: 0.9)
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name
        a.lifetime = .keepAlways
        add(a)
    }

    private func tour(_ app: XCUIApplication, _ prefix: String) {
        shot("\(prefix)-01-today")
        app.buttons["tab.log"].tapWhenStill()
        XCTAssertTrue(app.buttons["log.done"].waitForExistence(timeout: 5))
        shot("\(prefix)-02-log")
        app.swipeUp()
        shot("\(prefix)-03-log-scrolled")
        app.buttons["log.done"].tapWhenStill()
        shot("\(prefix)-04-toast")
        app.buttons["tab.cycle"].tapWhenStill()
        shot("\(prefix)-05-cycle")
        app.buttons["tab.care"].tapWhenStill()
        shot("\(prefix)-06-care")
        app.buttons["Play"].firstMatch.tapWhenStill()
        shot("\(prefix)-07-play")
        app.buttons["tab.ask"].tapWhenStill()
        shot("\(prefix)-08-ask")
        app.buttons["tab.today"].tapWhenStill()
        app.buttons["Profile and settings"].tapWhenStill()
        shot("\(prefix)-09-you")
    }

    func testLight() { tour(launch(), "light") }
    func testDark() { tour(launch(["-demo-dark"]), "dark") }

    /// Large accessibility text: nothing may be cut off or overlap.
    func testLargeText() { tour(launch(["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"]), "large") }

    func testOnboarding() {
        let app = XCUIApplication()
        app.launchArguments = ["-uitest"]
        app.launch()
        shot("first-01-welcome")
        app.buttons["onboarding.start"].tapWhenStill()
        shot("first-02-period")
        app.buttons["I'm not sure"].tapWhenStill()
        shot("first-03-cycle")
        app.buttons["onboarding.continue"].tapWhenStill()
        shot("first-04-privacy")
    }
}
