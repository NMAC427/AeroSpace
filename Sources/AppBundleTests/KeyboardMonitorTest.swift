@testable import AppBundle
import AppKit
import XCTest

final class KeyboardMonitorTest: XCTestCase {
    func testEventActions() {
        assertEquals(KeyboardMonitor.action(for: .keyDown), .handle)
        assertEquals(KeyboardMonitor.action(for: .tapDisabledByTimeout), .reenable)
        assertEquals(KeyboardMonitor.action(for: .tapDisabledByUserInput), .reenable)
        assertEquals(KeyboardMonitor.action(for: .keyUp), .forward)
        assertEquals(KeyboardMonitor.action(for: .flagsChanged), .forward)
    }
}
