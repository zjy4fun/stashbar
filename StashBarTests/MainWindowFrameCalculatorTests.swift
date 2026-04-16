import AppKit
import Foundation
import Testing
@testable import StashBar

struct MainWindowFrameCalculatorTests {
    @Test func centersWindowWithinVisibleFrame() {
        let visibleFrame = NSRect(x: 100, y: 120, width: 1440, height: 900)
        let contentSize = NSSize(width: 1100, height: 760)

        let frame = MainWindowFrameCalculator.centeredFrame(in: visibleFrame, contentSize: contentSize)

        #expect(frame.width == contentSize.width)
        #expect(frame.height == contentSize.height)
        #expect(frame.origin.x == 270)
        #expect(frame.origin.y == 190)
    }

    @Test func clampsWindowSizeToVisibleFrame() {
        let visibleFrame = NSRect(x: 20, y: 30, width: 900, height: 700)
        let contentSize = NSSize(width: 1100, height: 760)

        let frame = MainWindowFrameCalculator.centeredFrame(in: visibleFrame, contentSize: contentSize)

        #expect(frame.width == 900)
        #expect(frame.height == 700)
        #expect(frame.origin.x == 20)
        #expect(frame.origin.y == 30)
    }
}
