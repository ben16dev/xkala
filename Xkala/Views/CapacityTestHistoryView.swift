import Charts
import SwiftData
import SwiftUI

/// Histórico de tests de una capacidad física (métricas derivadas).
struct CapacityTestHistoryView: View {
    let capacity: TestCapacity

    @Query(sort: \WorkoutDay.date, order: .reverse) private var workouts: [WorkoutDay]

    private let chartHeight: CGFloat = 200
    private let chartRange: StatsRange = .threeMonths

    private var snapshot: CapacityTestHistorySnapshot {
        CapacityTestHistoryCalculator.snapshot(for: capacity, in: workouts)
    }

    private var rowsNewestFirst: [CapacityTestHistorySnapshot.Row] {
        snapshot.chronologicalRows.reversed()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if !snapshot.hasData {
                    emptyStateCard
                } else {
                    summarySection
                    chartsSection
                    if snapshot.chronologicalRows.count == 1 {
                        singleSessionHint
                    }
                    historySection
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .xkalaScreenBackground(.calendar)
        .navigationTitle(capacity.displayName)
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Empty

    private var emptyStateCard: some View {
        Text("Sin registros todavía")
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .xkalaCard()
    }

    private var singleSessionHint: some View {
        Text("Añade otro test para ver tendencia")
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Resumen por test

    private var summarySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Resumen")
                .font(.headline)

            VStack(alignment: .leading, spacing: 16) {
                ForEach(snapshot.testSeries) { series in
                    testSummaryBlock(series)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .xkalaCard()
        }
    }

    private func testSummaryBlock(_ series: CapacityTestHistorySnapshot.TestSeries) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(series.testName)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)

            CapacityTestMetricRow(
                title: "Último test",
                value: lastResultSummary(for: series)
            )
            CapacityTestMetricRow(title: "Mejor marca", value: series.bestResultText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func lastResultSummary(for series: CapacityTestHistorySnapshot.TestSeries) -> String {
        guard let last = series.chartPoints.last else {
            return series.lastResultText
        }
        let dateLabel = last.date.formatted(date: .abbreviated, time: .omitted)
        return "\(series.lastResultText) · \(dateLabel)"
    }

    // MARK: - Gráficos

    @ViewBuilder
    private var chartsSection: some View {
        ForEach(snapshot.testSeries) { series in
            if showsChart(for: series) {
                testChartCard(series)
            }
        }
    }

    private func showsChart(for series: CapacityTestHistorySnapshot.TestSeries) -> Bool {
        series.isChartable && isHomogeneousChartSeries(series.chartPoints)
    }

    private func testChartCard(_ series: CapacityTestHistorySnapshot.TestSeries) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(series.testName)
                .font(.headline)

            Text(chartSubtitle(for: series.chartPoints))
                .font(.caption)
                .foregroundStyle(.secondary)

            testChart(series.chartPoints, yAxisTitle: yAxisTitle(for: series.chartPoints))
                .frame(maxWidth: .infinity)
                .frame(height: chartHeight)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .xkalaCard()
    }

    private func chartSubtitle(for points: [CapacityTestHistorySnapshot.TestSeries.ChartPoint]) -> String {
        "Evolución · \(yAxisTitle(for: points))"
    }

    private func testChart(
        _ points: [CapacityTestHistorySnapshot.TestSeries.ChartPoint],
        yAxisTitle: String
    ) -> some View {
        let ordered = chartPointsIndexed(points)
        let xDomain = InsightsChartAxisFormatting.chartXDomain(bucketCount: ordered.count, range: chartRange)
        let maxValue = ordered.map(\.chartValue).max() ?? 0
        let yTicks = InsightsChartAxisFormatting.sessionAxisTickValues(maxCount: max(1, Int(ceil(maxValue))))
        let yMax = Double(yTicks.last ?? 1)
        let lineColor = XkalaTheme.chartSessions

        return Chart {
            ForEach(ordered) { point in
                LineMark(
                    x: .value("Sesión", point.chronologicalIndex),
                    y: .value(yAxisTitle, point.chartValue)
                )
                .interpolationMethod(InsightsChartAxisFormatting.lineInterpolation)
                .foregroundStyle(lineColor.opacity(0.96))
                .lineStyle(
                    StrokeStyle(
                        lineWidth: InsightsChartAxisFormatting.lineWidth,
                        lineCap: .round,
                        lineJoin: .round
                    )
                )

                PointMark(
                    x: .value("Sesión", point.chronologicalIndex),
                    y: .value(yAxisTitle, point.chartValue)
                )
                .foregroundStyle(lineColor)
                .symbolSize(InsightsChartAxisFormatting.pointSize)
            }
        }
        .chartXScale(domain: xDomain)
        .chartYScale(domain: 0...yMax)
        .chartPlotStyle { plotArea in
            plotArea.padding(InsightsChartAxisFormatting.chartPlotPadding(for: chartRange))
        }
        .chartXAxis(.hidden)
        .insightsChartAxisOverlay(
            axisLabels: ordered.map(\.axisLabel),
            bucketCount: ordered.count,
            range: chartRange
        )
        .chartYAxis {
            AxisMarks(position: .leading, values: yTicks.map(Double.init)) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: InsightsChartAxisFormatting.horizontalGuideLineWidth))
                    .foregroundStyle(InsightsChartAxisFormatting.horizontalGuideColor)
                AxisValueLabel {
                    if let n = value.as(Double.self) {
                        Text(yAxisLabelText(n))
                            .font(.caption2.monospacedDigit().weight(.medium))
                    }
                }
                .foregroundStyle(InsightsChartAxisFormatting.timeAxisLabelColor.opacity(0.85))
            }
        }
    }

    // MARK: - Historial

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Historial")
                .font(.headline)

            VStack(alignment: .leading, spacing: 12) {
                ForEach(rowsNewestFirst) { row in
                    historyRow(row)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .xkalaCard()
        }
    }

    private func historyRow(_ row: CapacityTestHistorySnapshot.Row) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(row.date.formatted(date: .abbreviated, time: .omitted))
                .font(.caption)
                .foregroundStyle(.tertiary)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(row.testName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 8)
                Text(row.resultText)
                    .font(.subheadline.weight(.semibold))
                    .multilineTextAlignment(.trailing)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Chart helpers

    private struct IndexedChartPoint: Identifiable {
        let id: String
        let chronologicalIndex: Int
        let chartValue: Double
        let axisLabel: String
    }

    private func chartPointsIndexed(
        _ points: [CapacityTestHistorySnapshot.TestSeries.ChartPoint]
    ) -> [IndexedChartPoint] {
        points.enumerated().map { index, point in
            IndexedChartPoint(
                id: point.id,
                chronologicalIndex: index,
                chartValue: point.chartValue,
                axisLabel: point.date.formatted(date: .abbreviated, time: .omitted)
            )
        }
    }

    private enum ChartMetricKind: Equatable {
        case loadKg
        case reps
        case seconds
        case rounds
    }

    private func chartMetricKind(for resultText: String) -> ChartMetricKind {
        if resultText.contains("rondas") {
            return resultText.contains("kg") ? .loadKg : .rounds
        }
        if resultText.contains("kg"), resultText.contains("reps") { return .loadKg }
        if resultText.contains("kg") { return .loadKg }
        if resultText.contains("reps") { return .reps }
        return .seconds
    }

    private func isHomogeneousChartSeries(
        _ points: [CapacityTestHistorySnapshot.TestSeries.ChartPoint]
    ) -> Bool {
        guard let first = points.first else { return false }
        let kind = chartMetricKind(for: first.resultText)
        return points.allSatisfy { chartMetricKind(for: $0.resultText) == kind }
    }

    private func yAxisTitle(for points: [CapacityTestHistorySnapshot.TestSeries.ChartPoint]) -> String {
        guard let first = points.first else { return "" }
        switch chartMetricKind(for: first.resultText) {
        case .loadKg: return "kg"
        case .reps: return "Reps"
        case .seconds: return "Tiempo (s)"
        case .rounds: return "Rondas"
        }
    }

    private func yAxisLabelText(_ value: Double) -> String {
        let isWhole = abs(value - value.rounded()) < 0.0001
        if isWhole { return String(Int(value.rounded())) }
        return String(format: "%.1f", value)
    }
}

// MARK: - Métricas

private struct CapacityTestMetricRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: 12) {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.trailing)
        }
    }
}