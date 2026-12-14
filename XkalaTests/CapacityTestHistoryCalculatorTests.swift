import XCTest
@testable import Xkala

@MainActor
final class CapacityTestHistoryCalculatorTests: XCTestCase {

    private let dayOld = Date(timeIntervalSince1970: 0)
    private let dayMid = Date(timeIntervalSince1970: 86_400)
    private let dayNew = Date(timeIntervalSince1970: 172_800)

    // MARK: - Helpers

    private func makeExercise(
        name: String,
        category: String = "Test",
        mode: String = "reps",
        loadAllowed: Bool = false
    ) -> Exercise {
        Exercise(name: name, category: category, mode: mode, loadAllowed: loadAllowed)
    }

    private func makeEntry(
        exercise: Exercise,
        reps: Int? = nil,
        seconds: Int? = nil,
        loadKg: Double? = nil,
        isDone: Bool = true
    ) -> WorkoutEntry {
        WorkoutEntry(
            exercise: exercise,
            isDone: isDone,
            sets: [SetRecord(reps: reps, seconds: seconds, loadKg: loadKg)]
        )
    }

    private func makeWorkout(date: Date, entries: [WorkoutEntry]) -> WorkoutDay {
        WorkoutDay(date: date, entries: entries)
    }

    // MARK: - Sin datos

    func test_snapshot_noWorkouts_isEmpty() {
        let snapshot = CapacityTestHistoryCalculator.snapshot(for: .fingerStrength, in: [])

        XCTAssertFalse(snapshot.hasData)
        XCTAssertTrue(snapshot.chronologicalRows.isEmpty)
        XCTAssertTrue(snapshot.testSeries.isEmpty)
        XCTAssertEqual(snapshot.capacity, .fingerStrength)
    }

    func test_snapshot_noMatchingCapacity_isEmpty() {
        let exercise = makeExercise(name: "Test de press banca", loadAllowed: true)
        let entry = makeEntry(exercise: exercise, reps: 3, loadKg: 80)
        let workouts = [makeWorkout(date: dayNew, entries: [entry])]

        let snapshot = CapacityTestHistoryCalculator.snapshot(for: .fingerStrength, in: workouts)

        XCTAssertFalse(snapshot.hasData)
    }

    // MARK: - Un test, varias fechas

    func test_snapshot_singleTest_multipleDates_chronologicalRowsAndChartableSeries() {
        let exercise = makeExercise(name: "Test de hangboard con lastre", mode: "seconds", loadAllowed: true)
        let older = makeEntry(exercise: exercise, seconds: 50, loadKg: 10)
        let newer = makeEntry(exercise: exercise, seconds: 60, loadKg: 12)
        let workouts = [
            makeWorkout(date: dayOld, entries: [older]),
            makeWorkout(date: dayNew, entries: [newer]),
        ]

        let snapshot = CapacityTestHistoryCalculator.snapshot(for: .fingerStrength, in: workouts)

        XCTAssertTrue(snapshot.hasData)
        XCTAssertEqual(snapshot.chronologicalRows.count, 2)
        XCTAssertEqual(snapshot.chronologicalRows[0].date, dayOld)
        XCTAssertEqual(snapshot.chronologicalRows[1].date, dayNew)
        XCTAssertEqual(snapshot.testSeries.count, 1)

        let series = snapshot.testSeries[0]
        XCTAssertEqual(series.testName, "Test de hangboard con lastre")
        XCTAssertTrue(series.isChartable)
        XCTAssertEqual(series.chartPoints.count, 2)
        XCTAssertEqual(series.chartPoints[0].chartValue, 10)
        XCTAssertEqual(series.chartPoints[1].chartValue, 12)
        XCTAssertEqual(series.lastResultText, "+12 kg · 1:00")
        XCTAssertEqual(series.bestResultText, "+12 kg · 1:00")
    }

    // MARK: - Dos tests, series separadas

    func test_snapshot_twoTestsInSameCapacity_separateSeries() {
        let weighted = makeExercise(name: "Test de dominadas con lastre", loadAllowed: true)
        let weightedNeg = makeExercise(name: "Test de dominadas con lastre negativo", loadAllowed: true)

        let pullOld = makeEntry(exercise: weighted, reps: 3, loadKg: 30)
        let negNew = makeEntry(exercise: weightedNeg, reps: 2, loadKg: 35)
        let workouts = [
            makeWorkout(date: dayOld, entries: [pullOld]),
            makeWorkout(date: dayNew, entries: [negNew]),
        ]

        let snapshot = CapacityTestHistoryCalculator.snapshot(for: .pullingStrength, in: workouts)

        XCTAssertEqual(snapshot.testSeries.count, 2)
        XCTAssertEqual(snapshot.chronologicalRows.count, 2)
        let names = Set(snapshot.testSeries.map(\.testName))
        XCTAssertTrue(names.contains("Test de dominadas con lastre"))
        XCTAssertTrue(names.contains("Test de dominadas con lastre negativo"))
        XCTAssertFalse(snapshot.testSeries[0].isChartable)
        XCTAssertFalse(snapshot.testSeries[1].isChartable)
    }

    // MARK: - Exclusión

    func test_snapshot_excludesNotDoneAndInvalidSets() {
        let exercise = makeExercise(name: "Test de dominadas libres")
        let valid = makeEntry(exercise: exercise, reps: 12)
        let notDone = makeEntry(exercise: exercise, reps: 20, isDone: false)
        let zeroReps = makeEntry(exercise: exercise, reps: 0)
        let workouts = [makeWorkout(date: dayNew, entries: [valid, notDone, zeroReps])]

        let snapshot = CapacityTestHistoryCalculator.snapshot(for: .pullingEndurance, in: workouts)

        XCTAssertEqual(snapshot.chronologicalRows.count, 1)
        XCTAssertEqual(snapshot.chronologicalRows[0].resultText, "12 reps")
    }

    // MARK: - Mismo día, dos entradas

    func test_snapshot_sameDayTwoEntries_twoRowsStableOrder() {
        let exercise = makeExercise(name: "Test de dominadas libres")
        let first = makeEntry(exercise: exercise, reps: 10)
        let second = makeEntry(exercise: exercise, reps: 15)
        let workouts = [makeWorkout(date: dayMid, entries: [first, second])]

        let snapshot = CapacityTestHistoryCalculator.snapshot(for: .pullingEndurance, in: workouts)

        XCTAssertEqual(snapshot.chronologicalRows.count, 2)
        XCTAssertEqual(snapshot.chronologicalRows[0].date, dayMid)
        XCTAssertEqual(snapshot.chronologicalRows[1].date, dayMid)
        XCTAssertEqual(snapshot.chronologicalRows[0].resultText, "10 reps")
        XCTAssertEqual(snapshot.chronologicalRows[1].resultText, "15 reps")
        XCTAssertLessThan(snapshot.chronologicalRows[0].order, snapshot.chronologicalRows[1].order)

        let sessions = TestResultCalculator.sessions(for: exercise, in: workouts)
        XCTAssertEqual(sessions.map(\.resultText), ["10 reps", "15 reps"])
        XCTAssertEqual(sessions.map(\.order), [0, 1])

        XCTAssertEqual(snapshot.testSeries[0].chartPoints.map(\.order), [0, 1])
        XCTAssertTrue(snapshot.testSeries[0].isChartable)
    }
}