#if canImport(XCTest) && os(iOS)
import XCTest

@MainActor
final class SheafAppUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testDesignSystemFlowLightAndDarkWithScreenshots() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        app.launch()

        // 1. Library section (Light)
        XCTAssertTrue(app.navigationBars["Sheaf"].waitForExistence(timeout: 10))
        captureScreenshot(name: "01-library-light")

        // 2. Scan Source Sheet via ScanFAB
        let scanFAB = app.buttons["sheaf.scan.fab"]
        XCTAssertTrue(scanFAB.waitForExistence(timeout: 5))
        scanFAB.tap()
        XCTAssertTrue(app.navigationBars["New Scan"].waitForExistence(timeout: 5))
        captureScreenshot(name: "02-scan-source-sheet")
        app.buttons["sheaf.scanSheet.close"].tap()
        sleep(1)

        // 3. Pages grid (warm paper canvas)
        let pagesButton = app.segmentedControls.buttons["Pages"]
        XCTAssertTrue(pagesButton.waitForExistence(timeout: 5))
        pagesButton.tap()
        sleep(1)
        captureScreenshot(name: "03-pages-grid-light")

        // 4. Controls section
        app.segmentedControls.buttons["Controls"].tap()
        sleep(1)
        captureScreenshot(name: "04-controls-light")

        // 5. Switch to Dark Mode and revisit Library + Pages
        let themeToggle = app.buttons["sheaf.preview.themeToggle"]
        XCTAssertTrue(themeToggle.waitForExistence(timeout: 5))
        themeToggle.tap()
        sleep(1)
        app.segmentedControls.buttons["Library"].tap()
        sleep(1)
        captureScreenshot(name: "05-library-dark")

        app.segmentedControls.buttons["Pages"].tap()
        sleep(1)
        captureScreenshot(name: "06-pages-grid-dark")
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
