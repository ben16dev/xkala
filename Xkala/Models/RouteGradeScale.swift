import Foundation

/// Escala de grados de vías (valor guardado en `WorkoutEntry.climbIdentifier`).
enum RouteGradeScale {
    static let scale = [
        "3", "4", "4+", "5", "5+",
        "6a", "6a+", "6b", "6b+", "6c", "6c+",
        "7a", "7a+", "7b", "7b+", "7c", "7c+",
        "8a"
    ]

    /// Posición del grado en la escala (mayor = más difícil); `nil` si no pertenece a la escala.
    static func rank(of grade: String?) -> Int? {
        guard let grade else { return nil }
        let normalized = grade.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return scale.firstIndex(of: normalized)
    }
}
