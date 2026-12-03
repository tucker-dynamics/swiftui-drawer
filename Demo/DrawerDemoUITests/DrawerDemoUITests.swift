import XCTest

@MainActor final class DrawerDemoUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    private var groceryChat: XCUIElement { app.buttons["Grocery list"] }

    func testButtonOpensDrawerAndChoosingAChatClosesIt() {
        XCTAssertFalse(groceryChat.exists, "The closed drawer should be hidden from accessibility.")

        app.buttons["Chats"].tap()
        XCTAssertTrue(groceryChat.waitForExistence(timeout: 2))

        groceryChat.tap()
        XCTAssertTrue(app.navigationBars["Grocery list"].waitForExistence(timeout: 2))
        XCTAssertTrue(waitForNonexistence(of: groceryChat))
    }

    func testSwipeOpensDrawerAndTappingContentClosesIt() {
        app.swipeRight()
        XCTAssertTrue(groceryChat.waitForExistence(timeout: 2))

        // The main content's visible strip sits at the trailing edge while the drawer is open.
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5)).tap()
        XCTAssertTrue(waitForNonexistence(of: groceryChat))
    }

    func testSwipeClosesDrawer() {
        app.buttons["Chats"].tap()
        XCTAssertTrue(groceryChat.waitForExistence(timeout: 2))

        app.swipeLeft()
        XCTAssertTrue(waitForNonexistence(of: groceryChat))
    }

    func testVerticalScrollDoesNotOpenDrawer() {
        app.swipeUp()
        app.swipeDown()
        XCTAssertFalse(groceryChat.exists)
    }

    private func waitForNonexistence(of element: XCUIElement) -> Bool {
        let gone = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: element)
        return XCTWaiter().wait(for: [gone], timeout: 2) == .completed
    }
}
