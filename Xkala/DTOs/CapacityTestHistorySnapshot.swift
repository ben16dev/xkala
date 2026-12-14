import Foundation

/// Histórico derivado de tests agrupado por capacidad física (sin persistencia).
struct CapacityTestHistorySnapshot: Equatable, Sendable {
    let capacity: TestCapacity
    /// Todas las sesiones de la capacidad, orden cronológico ascendente.
    let chronologicalRows: [Row]
    /// Una serie por ejercicio test distinto en la capacidad.
    let testSeries: [TestSeries]

    struct Row: Equatable, Sendable, Identifiable {
        var id: String {
            "\(date.timeIntervalSince1970)-\(order)"
        }

        let date: Date
        let testName: String
        let resultText: String
        let order: Int
    }

    struct TestSeries: Equatable, Sendable, Identifiable {
        var id: String { exerciseKey }

        /// Clave estable `name|category`.
        let exerciseKey: String
        let testName: String
        let lastResultText: String
        let bestResultText: String
        let chartPoints: [ChartPoint]
        /// `true` si hay al menos dos sesiones válidas para este test.
        let isChartable: Bool

        struct ChartPoint: Equatable, Sendable, Identifiable {
            var id: String {
                "\(date.timeIntervalSince1970)-\(order)"
            }

            let date: Date
            let chartValue: Double
            let resultText: String
            let order: Int
        }
    }

    var hasData: Bool {
        !chronologicalRows.isEmpty
    }

    static func empty(for capacity: TestCapacity) -> CapacityTestHistorySnapshot {
        CapacityTestHistorySnapshot(capacity: capacity, chronologicalRows: [], testSeries: [])
    }
}