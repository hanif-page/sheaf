#if canImport(XCTest) && os(iOS)
import XCTest

@MainActor
final class SheafAppUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testLaunchInUITestingModeDisplaysRootScreen() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        app.launch()

        let title = app.staticTexts["sheaf.root.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 10), "Expected Sheaf root title on launch")
        XCTAssertEqual(title.label, "Sheaf")

        let subtitle = app.staticTexts["sheaf.root.subtitle"]
        XCTAssertTrue(subtitle.exists, "Expected subtitle element in UI testing mode")
    }
}
#endif
