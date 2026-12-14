import Foundation

/// Histórico de tests por capacidad física (derivado, sin persistencia).
struct CapacityTestHistoryCalculator {

    static func snapshot(for capacity: TestCapacity, in workouts: [WorkoutDay]) -> CapacityTestHistorySnapshot {
        let exercises = distinctTestExercises(for: capacity, in: workouts)
        guard !exercises.isEmpty else {
            return .empty(for: capacity)
        }

        var rows: [CapacityTestHistorySnapshot.Row] = []
        var seriesList: [CapacityTestHistorySnapshot.TestSeries] = []

        for exercise in exercises.sorted(by: { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }) {
            let sessions = TestResultCalculator.sessions(for: exercise, in: workouts)
            guard !sessions.isEmpty else { continue }

            let placeholder = WorkoutEntry(exercise: exercise)
            let summary = TestResultCalculator.snapshot(for: placeholder, in: workouts)
            guard summary.hasData else { continue }

            let key = exerciseKey(exercise)
            let chartPoints = sessions.map {
                CapacityTestHistorySnapshot.TestSeries.ChartPoint(
                    date: $0.workoutDate,
                    chartValue: $0.chartValue,
                    resultText: $0.resultText,
                    order: $0.order
                )
            }

            seriesList.append(
                CapacityTestHistorySnapshot.TestSeries(
                    exerciseKey: key,
                    testName: exercise.name,
                    lastResultText: summary.lastResultText,
                    bestResultText: summary.bestResultText,
                    chartPoints: chartPoints,
                    isChartable: sessions.count >= 2
                )
            )

            for session in sessions {
                rows.append(
                    CapacityTestHistorySnapshot.Row(
                        date: session.workoutDate,
                        testName: exercise.name,
                        resultText: session.resultText,
                        order: session.order
                    )
                )
            }
        }

        guard !rows.isEmpty else {
            return .empty(for: capacity)
        }

        let sortedRows = rows.sorted { a, b in
            if a.date != b.date { return a.date < b.date }
            if a.order != b.order { return a.order < b.order }
            return a.testName.localizedCaseInsensitiveCompare(b.testName) == .orderedAscending
        }

        return CapacityTestHistorySnapshot(
            capacity: capacity,
            chronologicalRows: sortedRows,
            testSeries: seriesList
        )
    }

    // MARK: - Helpers

    private static func distinctTestExercises(for capacity: TestCapacity, in workouts: [WorkoutDay]) -> [Exercise] {
        var seen = Set<String>()
        var result: [Exercise] = []

        for workout in workouts {
            for entry in workout.entries where entry.isDone {
                let exercise = entry.exercise
                guard exercise.isTestExercise else { continue }
                guard exercise.testCapacity == capacity else { continue }

                let key = exerciseKey(exercise)
                guard !seen.contains(key) else { continue }
                seen.insert(key)
                result.append(exercise)
            }
        }

        return result
    }

    private static func exerciseKey(_ exercise: Exercise) -> String {
        "\(exercise.name)|\(exercise.category)"
    }
}