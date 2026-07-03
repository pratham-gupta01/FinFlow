import XCTest

final class FinFlowUITests: XCTestCase {
    func testLaunchShowsLoginScreen() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["Welcome back"].waitForExistence(timeout: 5))
    }
}
