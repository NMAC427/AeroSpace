@testable import AppBundle
import Common
import XCTest

extension CGEventFlags: @retroactive Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(rawValue)
    }
}

@MainActor
final class HotkeyBindingTest: XCTestCase {
    func testExpandCGEventFlagsVariants() {
        assertEquals(
            Set(
                CGEventFlags([.maskShift])
                    .expandVariants(),
            ),
            Set([
                CGEventFlags([.maskShift]),
                CGEventFlags([.maskShiftL]),
                CGEventFlags([.maskShiftR]),
                CGEventFlags([.maskShiftL, .maskShiftR]),
            ]),
        )

        assertEquals(
            Set(
                CGEventFlags([.maskAlphaShift, .maskControl])
                    .expandVariants(),
            ),
            Set([
                CGEventFlags([.maskAlphaShift, .maskControl]),
                CGEventFlags([.maskAlphaShift, .maskControlL]),
                CGEventFlags([.maskAlphaShift, .maskControlR]),
                CGEventFlags([.maskAlphaShift, .maskControlL, .maskControlR]),
            ]),
        )

        assertEquals(
            CGEventFlags([.maskAlternateL, .maskAlternateR]).expandVariants(),
            [CGEventFlags([.maskAlternateL, .maskAlternateR])],
        )
    }

    func testToString() {
        assertEquals(
            CGEventFlags([.maskShiftL, .maskControl, .maskCommandR, .maskSecondaryFn]).toString(),
            "ctrl-fn-lshift-rcmd",
        )
    }
}
