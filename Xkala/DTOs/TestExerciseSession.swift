import Foundation

/// Una sesión válida de un ejercicio Test (derivada; no persistida).
struct TestExerciseSession: Equatable, Sendable {
    let workoutDate: Date
    let resultText: String
    /// Valor para gráfico; prioridad alineada con `TestResultCalculator` / `isGreater`.
    let chartValue: Double
    /// Posición estable de la entrada en el recorrido global `workouts` → `entries`.
    let order: Int
}