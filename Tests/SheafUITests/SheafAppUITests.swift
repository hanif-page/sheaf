#if canImport(XCTest) && os(iOS)
import XCTest

@MainActor
final class SheafAppUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testCompleteAppFlowWithScreenshots() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        app.launch()

        // 1. Welcome
        XCTAssertTrue(app.staticTexts["sheaf.welcome.title"].waitForExistence(timeout: 10))
        captureScreenshot(name: "01-welcome")
        app.buttons["sheaf.welcome.getStarted"].tap()

        // 2. Library populated
        XCTAssertTrue(app.navigationBars["Sheaf"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["Receipts"].waitForExistence(timeout: 5))
        captureScreenshot(name: "02-library")

        // 3. Scan Source Sheet -> Quick Scan Settings
        let scanFAB = app.buttons["sheaf.scan.fab"]
        XCTAssertTrue(scanFAB.waitForExistence(timeout: 5))
        scanFAB.tap()
        XCTAssertTrue(app.navigationBars["New Scan"].waitForExistence(timeout: 5))
        captureScreenshot(name: "03-scan-source")
        app.staticTexts["Photos"].tap()
        XCTAssertTrue(app.navigationBars["Scan Settings"].waitForExistence(timeout: 5))
        captureScreenshot(name: "04-quick-scan-settings")
        app.navigationBars["Scan Settings"].buttons["Cancel"].tap()
        sleep(1)

        // 4. Folder detail
        app.staticTexts["Receipts"].tap()
        XCTAssertTrue(app.navigationBars["Receipts"].waitForExistence(timeout: 5))
        captureScreenshot(name: "05-folder-receipts")
        app.navigationBars.buttons.element(boundBy: 0).tap()

        // 5. More menu -> Settings -> Open-Source Licenses
        let moreButton = app.buttons["sheaf.library.more"]
        XCTAssertTrue(moreButton.waitForExistence(timeout: 5))
        moreButton.tap()
        app.buttons["Settings"].tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 5))
        captureScreenshot(name: "06-settings")
        let licensesButton = app.buttons["Open-Source Licenses"]
        if !licensesButton.exists {
            app.swipeUp()
            sleep(1)
        }
        if !licensesButton.exists {
            app.swipeUp()
            sleep(1)
        }
        XCTAssertTrue(licensesButton.waitForExistence(timeout: 5))
        licensesButton.tap()
        XCTAssertTrue(app.navigationBars["Open-Source Licenses"].waitForExistence(timeout: 5))
        captureScreenshot(name: "07-licenses")
        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()

        // 6. More menu -> Recently Deleted
        moreButton.tap()
        let trashItem = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Recently Deleted")).firstMatch
        XCTAssertTrue(trashItem.waitForExistence(timeout: 5))
        trashItem.tap()
        XCTAssertTrue(app.navigationBars["Recently Deleted"].waitForExistence(timeout: 5))
        captureScreenshot(name: "08-recently-deleted")
    }

    private func captureScreenshot(name: String) {
        let screenshot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
#endif
