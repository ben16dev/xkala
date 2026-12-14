import Foundation

/// Inclinación de pared respecto a la vertical (`WorkoutEntry.climbOverhangDegrees`).
/// `nil` = sin indicar; `0` = vertical explícita.
enum OverhangScale {
    static let minDegrees = -15
    static let maxDegrees = 90
    static let step = 5

    static let values: [Int] = stride(from: minDegrees, through: maxDegrees, by: step).map { $0 }

    static func label(for degrees: Int) -> String {
        "\(degrees)°"
    }
}