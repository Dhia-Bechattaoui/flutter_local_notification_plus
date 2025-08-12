import XCTest
@testable import flutter_local_notification_plus

final class FlutterLocalNotificationPlusTests: XCTestCase {
    
    func testPluginInitialization() {
        // Test that the plugin can be initialized
        XCTAssertNotNil(FlutterLocalNotificationPlusPlugin())
    }
    
    func testPluginClassExists() {
        // Test that the plugin class exists and can be instantiated
        let plugin = FlutterLocalNotificationPlusPlugin()
        XCTAssertTrue(plugin is FlutterLocalNotificationPlusPlugin)
    }
    
    static var allTests = [
        ("testPluginInitialization", testPluginInitialization),
        ("testPluginClassExists", testPluginClassExists),
    ]
}
