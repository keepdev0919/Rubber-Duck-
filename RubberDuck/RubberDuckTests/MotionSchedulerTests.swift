import Testing
import Foundation
@testable import RubberDuck

@Suite("MotionScheduler")
struct MotionSchedulerTests {
    @Test func blinkIntervalIsWithinRange() {
        for _ in 0..<100 {
            let interval = Motion.blink.nextInterval()
            #expect(interval >= 5.0)
            #expect(interval <= 10.0)
        }
    }

    @Test func tiltIntervalIsWithinRange() {
        for _ in 0..<100 {
            let interval = Motion.tilt.nextInterval()
            #expect(interval >= 10.0)
            #expect(interval <= 15.0)
        }
    }

    @Test func nodIntervalIsWithinRange() {
        for _ in 0..<100 {
            let interval = Motion.nod.nextInterval()
            #expect(interval >= 20.0)
            #expect(interval <= 40.0)
        }
    }

    @Test func yawnIntervalIsWithinRange() {
        for _ in 0..<100 {
            let interval = Motion.yawn.nextInterval()
            #expect(interval >= 50.0)
            #expect(interval <= 90.0)
        }
    }

    @Test func allCasesAreFour() {
        // breathing은 별도 (loop), MotionScheduler 대상은 4개
        #expect(Motion.allCases.count == 4)
    }
}
