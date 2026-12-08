import Foundation

enum StatsCalculator {
    static func snapshot(
        from workouts: [WorkoutDay],
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> GlobalStatsSnapshot {
        guard !workouts.isEmpty else { return .empty }

        let totalWorkouts = workouts.count
        // Mismo criterio vigente: ventana abierta hacia atrás desde `now` (sin startOfDay ni tope superior).
        let cutoff30Days = calendar.date(byAdding: .day, value: -30, to: now) ?? now
        let workoutsLast30Days = workouts.filter { $0.date >= cutoff30Days }.count
        // Periodo anterior contiguo y sin solape: [now-60d, now-30d).
        let cutoff60Days = calendar.date(byAdding: .day, value: -60, to: now) ?? now
        let workoutsPrevious30Days = workouts.filter { $0.date >= cutoff60Days && $0.date < cutoff30Days }.count
        let workoutsLast30DaysDelta = workoutsLast30Days - workoutsPrevious30Days

        // Volumen realizado: todas las entradas marcadas como hechas, sin filtrar por éxito en bloque/travesía.
        let completedEntries = workouts
            .flatMap(\.entries)
            .filter(\.isDone)
        let totalCompletedExercises = completedEntries.count

        let favoriteCategory = favoriteCategory(from: completedEntries)
        let totalTrainingTime = totalValidTrainingTime(from: workouts)
        let sessionLoadLast7Days = totalSessionLoad(workouts: workouts, dayCount: 7, now: now, calendar: calendar)
        let sessionLoadLast30Days = totalSessionLoad(workouts: workouts, dayCount: 30, now: now, calendar: calendar)
        let sessionLoadPrevious30Days = previousPeriodSessionLoad(
            workouts: workouts,
            dayCount: 30,
            now: now,
            calendar: calendar
        )
        let sessionLoadLast30DaysDelta = sessionLoadLast30Days.map { $0 - sessionLoadPrevious30Days }
        let lastTrainingMethod = lastTrainingMethod(
            workouts: workouts,
            now: now
        )
        let climbingStats = climbingStats(from: workouts)

        return GlobalStatsSnapshot(
            totalWorkouts: totalWorkouts,
            workoutsLast30Days: workoutsLast30Days,
            workoutsLast30DaysDelta: workoutsLast30DaysDelta,
            totalCompletedExercises: totalCompletedExercises,
            favoriteCategory: favoriteCategory,
            totalTrainingTime: totalTrainingTime,
            sessionLoadLast7Days: sessionLoadLast7Days,
            sessionLoadLast30Days: sessionLoadLast30Days,
            sessionLoadLast30DaysDelta: sessionLoadLast30DaysDelta,
            lastTrainingMethod: lastTrainingMethod,
            climbingStats: climbingStats
        )
    }

    // MARK: - Escalada (bloques, travesías y vías)

    static func climbingStats(from workouts: [WorkoutDay]) -> ClimbingStatsSnapshot? {
        let entries = workouts.flatMap(\.entries)
        // Una vía nunca cuenta como bloque ni travesía.
        let routeEntries = entries.filter(\.isRoute)
        let blockEntries = entries.filter { $0.isBlock && !$0.isRoute }
        let traverseEntries = entries.filter { $0.isTraverse && !$0.isRoute }

        let blocksTotal = blockEntries.count
        let blocksSuccess = blockEntries.filter { $0.climbSuccess == true }.count
        let traversesTotal = traverseEntries.count
        let traversesSuccess = traverseEntries.filter { $0.climbSuccess == true }.count

        let routesTotal = routeEntries.count
        let sentRoutes = routeEntries.filter { $0.climbSuccess == true }
        let routesSuccess = sentRoutes.count
        let bestSentRouteGrade = sentRoutes
            .compactMap { entry -> (rank: Int, grade: String)? in
                guard let rank = RouteGradeScale.rank(of: entry.climbIdentifier) else { return nil }
                return (rank, RouteGradeScale.scale[rank])
            }
            .max { $0.rank < $1.rank }?
            .grade

        let snapshot = ClimbingStatsSnapshot(
            blocksTotal: blocksTotal,
            blocksSuccess: blocksSuccess,
            traversesTotal: traversesTotal,
            traversesSuccess: traversesSuccess,
            routesTotal: routesTotal,
            routesSuccess: routesSuccess,
            bestSentRouteGrade: bestSentRouteGrade
        )
        return snapshot.isEmpty ? nil : snapshot
    }

    // MARK: - Carga de sesión (planificación)


    static func totalSessionLoad(
        workouts: [WorkoutDay],
        dayCount: Int,
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> Int? {
        guard dayCount > 0,
              let windowStart = calendar.date(
                byAdding: .day,
                value: -(dayCount - 1),
                to: calendar.startOfDay(for: now)
              )
        else { return nil }

        let loads = workouts
            .filter { $0.date >= windowStart && $0.date <= now }
            .compactMap(\.sessionLoad)

        guard !loads.isEmpty else { return nil }
        return loads.reduce(0, +)
    }

    /// Carga del periodo de `dayCount` días inmediatamente anterior a la ventana de `totalSessionLoad`.
    /// Misma base (`startOfDay(now)`), mismo `sessionLoad`; vacío → 0 (para delta).
    private static func previousPeriodSessionLoad(
        workouts: [WorkoutDay],
        dayCount: Int,
        now: Date,
        calendar: Calendar
    ) -> Int {
        guard dayCount > 0,
              let currentStart = calendar.date(
                byAdding: .day,
                value: -(dayCount - 1),
                to: calendar.startOfDay(for: now)
              ),
              let previousStart = calendar.date(
                byAdding: .day,
                value: -dayCount,
                to: currentStart
              )
        else { return 0 }

        let loads = workouts
            .filter { $0.date >= previousStart && $0.date < currentStart }
            .compactMap(\.sessionLoad)

        return loads.reduce(0, +)
    }

    static func lastTrainingMethod(
        workouts: [WorkoutDay],
        now: Date = Date()
    ) -> TrainingMethod? {
        workouts
            .filter { workout in
                guard workout.date <= now else { return false }
                if let endedAt = workout.endedAt, endedAt > now { return false }
                guard !AvatarMoodResolver.isImportedSession(workout) else { return false }
                return workout.trainingMethod != nil
            }
            .sorted { $0.date > $1.date }
            .first?
            .trainingMethod
    }

    private static func favoriteCategory(from entries: [WorkoutEntry]) -> String {
        var countsByCategory: [String: Int] = [:]
        var displayNameByKey: [String: String] = [:]

        for entry in entries {
            let key = entry.exercise.exerciseCategoryKeyForSemantics
            guard !key.isEmpty else { continue }

            countsByCategory[key, default: 0] += 1
            if displayNameByKey[key] == nil {
                displayNameByKey[key] = entry.exercise.displayCategoryLabel
            }
        }

        guard let maxCount = countsByCategory.values.max(), maxCount > 0 else {
            return "Sin datos"
        }

        let topKeys = countsByCategory
            .filter { $0.value == maxCount }
            .map(\.key)
            .sorted()

        guard let winnerKey = topKeys.first, topKeys.count == 1 else {
            return "Sin datos"
        }

        return displayNameByKey[winnerKey] ?? "Sin datos"
    }

    private static func totalValidTrainingTime(from workouts: [WorkoutDay]) -> TimeInterval {
        workouts.reduce(0) { partial, workout in
            guard
                let startedAt = workout.startedAt,
                let endedAt = workout.endedAt,
                endedAt > startedAt
            else {
                return partial
            }
            return partial + endedAt.timeIntervalSince(startedAt)
        }
    }
}
