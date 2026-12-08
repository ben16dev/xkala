import Foundation

/// Métricas de bloques, travesías y vías derivadas de `WorkoutDay.entries` (sin persistencia).
struct ClimbingStatsSnapshot: Equatable {
    let blocksTotal: Int
    let blocksSuccess: Int
    let traversesTotal: Int
    let traversesSuccess: Int
    let routesTotal: Int
    let routesSuccess: Int
    /// Mayor grado de `RouteGradeScale` entre vías con `climbSuccess == true`; `nil` si no hay ninguna válida.
    let bestSentRouteGrade: String?

    init(
        blocksTotal: Int,
        blocksSuccess: Int,
        traversesTotal: Int,
        traversesSuccess: Int,
        routesTotal: Int = 0,
        routesSuccess: Int = 0,
        bestSentRouteGrade: String? = nil
    ) {
        self.blocksTotal = blocksTotal
        self.blocksSuccess = blocksSuccess
        self.traversesTotal = traversesTotal
        self.traversesSuccess = traversesSuccess
        self.routesTotal = routesTotal
        self.routesSuccess = routesSuccess
        self.bestSentRouteGrade = bestSentRouteGrade
    }

    var isEmpty: Bool {
        blocksTotal == 0 && traversesTotal == 0 && routesTotal == 0
    }

    /// Porcentaje entero de bloques con `climbSuccess == true`; `nil` si no hay bloques.
    var blockSuccessRateText: String? {
        successRateText(success: blocksSuccess, total: blocksTotal)
    }

    /// Porcentaje entero de travesías con `climbSuccess == true`; `nil` si no hay travesías.
    var traverseSuccessRateText: String? {
        successRateText(success: traversesSuccess, total: traversesTotal)
    }

    /// Porcentaje entero de vías con `climbSuccess == true`; `nil` si no hay vías.
    var routeSuccessRateText: String? {
        successRateText(success: routesSuccess, total: routesTotal)
    }

    private func successRateText(success: Int, total: Int) -> String? {
        guard total > 0 else { return nil }
        let percent = Int((Double(success) / Double(total) * 100).rounded())
        return "\(percent)%"
    }
}
