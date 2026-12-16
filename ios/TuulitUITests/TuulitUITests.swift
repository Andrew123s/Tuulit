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
        app.buttons["onboarding.start"].tapWhenStill()
        app.buttons["I'm not sure"].tapWhenStill()
        XCTAssertTrue(app.staticTexts["How long are your cycles, usually?"].waitForExistence(timeout: 20))
        app.buttons["onboarding.continue"].tapWhenStill()
        XCTAssertTrue(app.staticTexts["Your data stays on this phone."].waitForExistence(timeout: 20))
        // Reminders are off until the person asks for them, so no permission prompt appears here.
        app.buttons["onboarding.finish"].tapWhenStill()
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
        app.buttons["tab.cycle"].tapWhenStill()
        XCTAssertTrue(app.staticTexts["Let's begin"].waitForExistence(timeout: 20))
        app.buttons["tab.care"].tapWhenStill()
        XCTAssertTrue(app.staticTexts["Find what you need"].waitForExistence(timeout: 20))
        app.buttons["tab.ask"].tapWhenStill()
        XCTAssertTrue(app.staticTexts["What's on your mind?"].waitForExistence(timeout: 20))
        app.buttons["tab.today"].tapWhenStill()
        XCTAssertTrue(app.buttons["today.periodStarted"].waitForExistence(timeout: 20))
    }

    func testLoggingAPeriodFillsTheRing() {
        finishOnboarding()
        let start = app.buttons["today.periodStarted"]
        XCTAssertTrue(start.waitForExistence(timeout: 20), "Today offers to log a period")
        start.tapWhenStill()
        let began = Date()
        // What lasts first: the period is stored and the ring shows it. The message only stays for seconds.
        XCTAssertTrue(element(containing: "Cycle day 1").waitForExistence(timeout: 20), "one tap logs the period")
        XCTAssertTrue(element(containing: "Period logged").exists, "the message with Undo shows (looked after \(Date().timeIntervalSince(began)) s)")
    }

    func testLogSheetOpensAndSaves() {
        finishOnboarding()
        app.buttons["tab.log"].tapWhenStill()
        XCTAssertTrue(app.buttons["log.done"].waitForExistence(timeout: 20))
        XCTAssertTrue(element(containing: "saves as you tap").waitForExistence(timeout: 20))
        // The sheet is still rising on a slow simulator; a tap aimed at a moving button can miss it.
        let settled = expectation(for: NSPredicate(format: "isHittable == true"), evaluatedWith: app.buttons["log.done"])
        wait(for: [settled], timeout: 10)
        app.buttons["log.done"].tapWhenStill()
        XCTAssertTrue(app.staticTexts["Let's get to know your cycle."].waitForExistence(timeout: 20))
    }

    func testLogSheetKeepsADayAndCanUndoClearing() {
        finishOnboarding()
        app.buttons["tab.log"].tapWhenStill()
        XCTAssertTrue(app.buttons["Medium flow"].waitForExistence(timeout: 20))
        app.buttons["Medium flow"].tapWhenStill()
        XCTAssertTrue(element(containing: "Saved").waitForExistence(timeout: 20))
        // Another day and back: the first day is still there.
        app.buttons["Previous day"].tapWhenStill()
        XCTAssertTrue(element(containing: "Yesterday").waitForExistence(timeout: 20))
        XCTAssertFalse(app.buttons["Medium flow"].isSelected)
        app.buttons["Next day"].tapWhenStill()
        XCTAssertTrue(element(containing: "Today").waitForExistence(timeout: 20))
        XCTAssertTrue(app.buttons["Medium flow"].isSelected)
        XCTAssertFalse(app.buttons["Next day"].isEnabled, "the future can't be logged")
        // Clearing can be undone.
        let clear = app.buttons["log.clear"]
        clear.swipeUpUntilHittable(in: app)
        clear.tapWhenStill()
        XCTAssertTrue(app.buttons["log.undo"].waitForExistence(timeout: 20))
        app.buttons["log.undo"].tapWhenStill()
        XCTAssertTrue(app.buttons["log.clear"].waitForExistence(timeout: 20))
        app.buttons["log.done"].tapWhenStill()
        XCTAssertTrue(element(containing: "Cycle day 1").waitForExistence(timeout: 20))
    }

    func testSettingsHelpShowsSourcesAndLegalLinks() {
        finishOnboarding()
        app.buttons["Profile and settings"].tapWhenStill()
        let help = element(containing: "Help and about")
        XCTAssertTrue(help.waitForExistence(timeout: 20))
        help.swipeUpUntilHittable(in: app)
        help.tapWhenStill()
        for text in ["Cycle length, ovulation", "Contact support", "Privacy Policy", "Terms of Use"] {
            XCTAssertTrue(element(containing: text).waitForExistence(timeout: 20), text)
        }
        app.navigationBars.buttons.firstMatch.tapWhenStill()
        XCTAssertTrue(element(containing: "Privacy and security").waitForExistence(timeout: 20), "the system back button works")
    }

    func testNotNowNeverAsksForPermissions() {
        finishOnboarding()
        XCTAssertFalse(XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.firstMatch.waitForExistence(timeout: 2),
                       "no permission is requested before the feature that needs it")
    }

    func testStressSmashPlaysAndFinishes() {
        finishOnboarding()
        app.buttons["tab.care"].tapWhenStill()
        app.buttons["Play"].tapWhenStill()
        let game = app.buttons["game.stress_smash"]
        game.swipeUpUntilHittable(in: app)
        game.tapWhenStill()
        app.buttons["Tile"].firstMatch.tap()
        app.buttons["I feel better"].tapWhenStill()
        XCTAssertTrue(app.buttons["Play again"].waitForExistence(timeout: 20))
    }
}

extension XCUIElement {
    /// Taps once the element has stopped moving. On a slow simulator a screen can still be sliding in,
    /// and a tap aimed at the moving position lands beside the button.
    func tapWhenStill(timeout: TimeInterval = 20) {
        _ = waitForExistence(timeout: timeout)
        let end = Date().addingTimeInterval(timeout)
        var last = CGRect.null
        while Date() < end {
            let now = exists ? frame : .null
            if !now.isNull, now == last, isHittable { break }
            last = now
            Thread.sleep(forTimeInterval: 0.25)
        }
        tap()
    }

    func swipeUpUntilHittable(in app: XCUIApplication, attempts: Int = 6) {
        var n = 0
        while !isHittable && n < attempts { app.swipeUp(); n += 1 }
    }
}
