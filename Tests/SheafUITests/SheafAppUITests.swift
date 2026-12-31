#if canImport(XCTest) && os(iOS)
import XCTest

@MainActor
final class SheafAppUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testStage4WelcomeLibraryFolderSearchAndTrashFlow() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        app.launch()

        // 1. Welcome screen
        XCTAssertTrue(app.staticTexts["sheaf.welcome.title"].waitForExistence(timeout: 10))
        captureScreenshot(name: "01-welcome")
        app.buttons["sheaf.welcome.getStarted"].tap()

        // 2. Populated Library
        XCTAssertTrue(app.navigationBars["Sheaf"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["Receipts"].waitForExistence(timeout: 5))
        captureScreenshot(name: "02-library-populated")

        // 3. Open Receipts folder and verify FAB subtitle
        app.staticTexts["Receipts"].tap()
        XCTAssertTrue(app.navigationBars["Receipts"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["into Receipts"].waitForExistence(timeout: 5))
        captureScreenshot(name: "03-folder-receipts")
        app.navigationBars.buttons.element(boundBy: 0).tap()

        // 4. Open More menu -> Recently Deleted
        let moreButton = app.buttons["sheaf.library.more"]
        XCTAssertTrue(moreButton.waitForExistence(timeout: 5))
        moreButton.tap()
        let trashItem = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Recently Deleted")).firstMatch
        XCTAssertTrue(trashItem.waitForExistence(timeout: 5))
        trashItem.tap()
        XCTAssertTrue(app.navigationBars["Recently Deleted"].waitForExistence(timeout: 5))
        captureScreenshot(name: "04-recently-deleted")
        app.navigationBars.buttons.element(boundBy: 0).tap()

        // 5. Open Scan Source Sheet from ScanFAB
        let scanFAB = app.buttons["sheaf.scan.fab"]
        XCTAssertTrue(scanFAB.waitForExistence(timeout: 5))
        scanFAB.tap()
        XCTAssertTrue(app.navigationBars["New Scan"].waitForExistence(timeout: 5))
        captureScreenshot(name: "05-scan-source-sheet")
        app.buttons["sheaf.scanSheet.close"].tap()
        sleep(1)

        // 6. Sort menu
        let sortButton = app.buttons["sheaf.library.sort"]
        XCTAssertTrue(sortButton.waitForExistence(timeout: 5))
        sortButton.tap()
        sleep(1)
        captureScreenshot(name: "06-sort-menu")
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
