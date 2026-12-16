import XCTest

/// End-to-end flows on the simulator with an in-memory store (`-uitest`), run on several iPhone
/// sizes by CI: onboarding, the four tabs, the Log sheet and a game.
final class TuulitUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-uitest"]
        app.launch()
    }

    /// Keeps a picture of the screen when a test fails; CI uploads it.
    override func record(_ issue: XCTIssue) {
        var i = issue
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = "failure"; shot.lifetime = .keepAlways
        i.add(shot)
        super.record(i)
    }

    private func finishOnboarding() {
        app.buttons["onboarding.start"].tap()
        app.buttons["I'm not sure"].tap()
        XCTAssertTrue(app.staticTexts["How long are your cycles, usually?"].waitForExistence(timeout: 20))
        app.buttons["onboarding.continue"].tap()
        XCTAssertTrue(app.staticTexts["Your data stays on this phone."].waitForExistence(timeout: 20))
        // Reminders are off until the person asks for them, so no permission prompt appears here.
        app.buttons["onboarding.finish"].tap()
    }

    private func element(containing text: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch
    }

    func testOnboardingLeadsToToday() {
        finishOnboarding()
        XCTAssertTrue(app.staticTexts["Let's get to know your cycle."].waitForExistence(timeout: 20))
        XCTAssertTrue(app.buttons["today.periodStarted"].exists)
    }

    func testTabsNavigate() {
        finishOnboarding()
        app.buttons["tab.cycle"].tap()
        XCTAssertTrue(app.staticTexts["Let's begin"].waitForExistence(timeout: 20))
        app.buttons["tab.care"].tap()
        XCTAssertTrue(app.staticTexts["Find what you need"].waitForExistence(timeout: 20))
        app.buttons["tab.ask"].tap()
        XCTAssertTrue(app.staticTexts["What's on your mind?"].waitForExistence(timeout: 20))
        app.buttons["tab.today"].tap()
        XCTAssertTrue(app.buttons["today.periodStarted"].waitForExistence(timeout: 20))
    }

    func testLoggingAPeriodFillsTheRing() {
        finishOnboarding()
        let start = app.buttons["today.periodStarted"]
        XCTAssertTrue(start.waitForExistence(timeout: 20), "Today offers to log a period")
        start.tap()
        let began = Date()
        // What lasts first: the period is stored and the ring shows it. The message only stays for seconds.
        XCTAssertTrue(element(containing: "Cycle day 1").waitForExistence(timeout: 20), "one tap logs the period")
        XCTAssertTrue(element(containing: "Period logged").exists, "the message with Undo shows (looked after \(Date().timeIntervalSince(began)) s)")
    }

    func testLogSheetOpensAndSaves() {
        finishOnboarding()
        app.buttons["tab.log"].tap()
        XCTAssertTrue(app.buttons["log.done"].waitForExistence(timeout: 20))
        XCTAssertTrue(element(containing: "saves as you tap").waitForExistence(timeout: 20))
        // The sheet is still rising on a slow simulator; a tap aimed at a moving button can miss it.
        let settled = expectation(for: NSPredicate(format: "isHittable == true"), evaluatedWith: app.buttons["log.done"])
        wait(for: [settled], timeout: 10)
        app.buttons["log.done"].tap()
        XCTAssertTrue(app.staticTexts["Let's get to know your cycle."].waitForExistence(timeout: 20))
    }

    func testLogSheetKeepsADayAndCanUndoClearing() {
        finishOnboarding()
        app.buttons["tab.log"].tap()
        XCTAssertTrue(app.buttons["Medium flow"].waitForExistence(timeout: 20))
        app.buttons["Medium flow"].tap()
        XCTAssertTrue(element(containing: "Saved").waitForExistence(timeout: 20))
        // Another day and back: the first day is still there.
        app.buttons["Previous day"].tap()
        XCTAssertTrue(element(containing: "Yesterday").waitForExistence(timeout: 20))
        XCTAssertFalse(app.buttons["Medium flow"].isSelected)
        app.buttons["Next day"].tap()
        XCTAssertTrue(element(containing: "Today").waitForExistence(timeout: 20))
        XCTAssertTrue(app.buttons["Medium flow"].isSelected)
        XCTAssertFalse(app.buttons["Next day"].isEnabled, "the future can't be logged")
        // Clearing can be undone.
        let clear = app.buttons["log.clear"]
        clear.swipeUpUntilHittable(in: app)
        clear.tap()
        XCTAssertTrue(app.buttons["log.undo"].waitForExistence(timeout: 20))
        app.buttons["log.undo"].tap()
        XCTAssertTrue(app.buttons["log.clear"].waitForExistence(timeout: 20))
        app.buttons["log.done"].tap()
        XCTAssertTrue(element(containing: "Cycle day 1").waitForExistence(timeout: 20))
    }

    func testSettingsHelpShowsSourcesAndLegalLinks() {
        finishOnboarding()
        app.buttons["Profile and settings"].tap()
        let help = element(containing: "Help and about")
        XCTAssertTrue(help.waitForExistence(timeout: 20))
        help.swipeUpUntilHittable(in: app)
        help.tap()
        for text in ["Cycle length, ovulation", "Contact support", "Privacy Policy", "Terms of Use"] {
            XCTAssertTrue(element(containing: text).waitForExistence(timeout: 20), text)
        }
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(element(containing: "Privacy and security").waitForExistence(timeout: 20), "the system back button works")
    }

    func testNotNowNeverAsksForPermissions() {
        finishOnboarding()
        XCTAssertFalse(XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.firstMatch.waitForExistence(timeout: 2),
                       "no permission is requested before the feature that needs it")
    }

    func testStressSmashPlaysAndFinishes() {
        finishOnboarding()
        app.buttons["tab.care"].tap()
        app.buttons["Play"].tap()
        let game = app.buttons["game.stress_smash"]
        game.swipeUpUntilHittable(in: app)
        game.tap()
        app.buttons["Tile"].firstMatch.tap()
        app.buttons["I feel better"].tap()
        XCTAssertTrue(app.buttons["Play again"].waitForExistence(timeout: 20))
    }
}

private extension XCUIElement {
    func swipeUpUntilHittable(in app: XCUIApplication, attempts: Int = 6) {
        var n = 0
        while !isHittable && n < attempts { app.swipeUp(); n += 1 }
    }
}
