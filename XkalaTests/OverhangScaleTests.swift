import XCTest
@testable import Xkala

final class OverhangScaleTests: XCTestCase {

    func testValuesRangeStepAndLabels() {
        XCTAssertEqual(OverhangScale.minDegrees, -15)
        XCTAssertEqual(OverhangScale.maxDegrees, 90)
        XCTAssertEqual(OverhangScale.step, 5)
        XCTAssertEqual(OverhangScale.values.count, 22)
        XCTAssertEqual(OverhangScale.values.first, -15)
        XCTAssertEqual(OverhangScale.values.last, 90)
        XCTAssertEqual(OverhangScale.label(for: -10), "-10°")
        XCTAssertEqual(OverhangScale.label(for: 0), "0°")
        XCTAssertEqual(OverhangScale.label(for: 25), "25°")
    }
}