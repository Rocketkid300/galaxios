import SwiftUI

// iOS 15 backport: no Charts. Replaced with custom bar/line views using GeometryReader + Path.

// MARK: - MetricView

struct MetricView: View {
    enum Period: String, CaseIterable, Identifiable {
        case day = "D", week = "W", month = "M"
        var id: Self { self }
    }

    @EnvironmentObject private var link: WatchLink
    @EnvironmentObject private var companion: Companion
    @State private var period: Period
    @State private var touched: Date?
    let metric: Metric

    init(metric: Metric) {
        self.metric = metric
        _period = State(initialValue: metric == .sleep ? .week : .day)
    }

    var body: some View {
        let values = values
        let shown = touched.flatMap { touched in values.last { $0.date <= touched && touched < end(of: $0) } }
        List {
            Section {
                VStack(alignment: .leading, spacing: 16) {
                    Picker("Period", selection: $period) {
                        ForEach(Period.allCases.filter { metric != .sleep || $0 != .day }) { Text($0.rawValue) }
                    }
                    .pickerStyle(.segmented)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(shown.map(title) ?? summaryTitle).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text(shown.map { summary([$0], isOne: true) } ?? summary(values))
                                .font(.system(.largeTitle, design: .rounded))
                                .fontWeight(.semibold)
                            Text(metric.unit).font(.headline).foregroundStyle(.secondary)
                        }
                    }
                    SimpleChart(values: values, metric: metric, touched: $touched).frame(height: 240)
                }
                .padding(.vertical, 8)
            } footer: {
                if metric == .energy {
                    Text("Everything you burned, including at rest. It isn't saved to Apple Health, which keeps active and resting energy apart.")
                }
            }
            trends
        }
        .navigationTitle(metric.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder private var trends: some View {
        let recent = link.archive.weeklyAverage(metric, ago: 1)
        let before = link.archive.weeklyAverage(metric, ago: 8)
        if let recent {
            Section {
                HStack {
                    Text("Resting Rate, Last 7 Days").foregroundStyle(.secondary).font(.caption)
                    Spacer()
                    Text(text(recent)).font(.caption)
                }
                if let before {
                    HStack {
                        Text("7 Days Before").foregroundStyle(.secondary).font(.caption)
                        Spacer()
                        Text(text(before)).font(.caption)
                    }
                    if before > 0 {
                        let change = (recent - before) / before
                        let symbol = abs(change) < 0.005 ? "equal" : change > 0 ? "arrow.up" : "arrow.down"
                        HStack {
                            Text("Change").foregroundStyle(.secondary).font(.caption)
                            Spacer()
                            Text("\(Image(systemName: symbol)) \(abs(change).formatted(.number.precision(.fractionLength(0))))")
                        }
                    }
                }
                if metric == .steps {
                    let days = link.archive.daily(.steps, days: 7, ago: 1)
                    HStack {
                        Text("Goal Reached").foregroundStyle(.secondary).font(.caption)
                        Spacer()
                        Text("\(days.filter { $0.high >= Double(companion.stepGoal) }.count) of 7 days").font(.caption)
                    }
                }
            } header: {
                Text("Trends")
            } footer: {
                Text(metric == .heartRate
                    ? "An estimate from each day's lowest readings. It isn't medical advice."
                    : "Daily averages, without today.")
            }
        }
    }

    private func text(_ value: Double) -> String { "\(metric.text(value)) \(metric.unit)" }

    private func end(of value: ChartValue) -> Date {
        Calendar.current.date(byAdding: period == .day ? .hour : .day, value: 1, to: value.date)!
    }

    private func title(_ value: ChartValue) -> String {
        period == .day
            ? value.date.formatted(.dateTime.hour()).uppercased()
            : value.date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated)).uppercased()
    }

    private var values: [ChartValue] {
        switch period {
        case .day: link.archive.hourly(metric, on: .now)
        case .week: link.archive.daily(metric, days: 7)
        case .month: link.archive.daily(metric, days: 30)
        }
    }

    private var summaryTitle: String {
        if metric == .heartRate { return "RANGE" }
        return period == .day ? "TOTAL" : "DAILY AVERAGE"
    }

    private func summary(_ values: [ChartValue], isOne: Bool = false) -> String {
        guard !values.isEmpty else { return "--" }
        if metric == .heartRate {
            let low = values.map(\.low).min()!, high = values.map(\.high).max()!
            return "\(metric.text(low))–\(metric.text(high))"
        }
        let total = values.reduce(0) { $0 + $1.high }
        return metric.text(period == .day || isOne ? total : total / Double(values.count))
    }

    private var domain: ClosedRange<Date> {
        let calendar = Calendar.current, today = calendar.startOfDay(for: .now)
        let end = calendar.date(byAdding: .day, value: 1, to: today)!
        let days = period == .day ? 0 : period == .week ? 6 : 29
        return calendar.date(byAdding: .day, value: -days, to: today)!...end
    }
}

// MARK: - SimpleChart (iOS 15 replacement for Charts)

struct SimpleChart: View {
    let values: [ChartValue]
    let metric: Metric
    @Binding var touched: Date?

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            guard !values.isEmpty else {
                Text("No Data").font(.headline).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                return
            }

            let dates = values.map(\.date)
            let dateRange = dates.min()! ... dates.max()!
            let lowValues = values.map(\.low)
            let highValues = values.map(\.high)
            let yLow = lowValues.min() ?? 0
            let yHigh = highValues.max() ?? 1
            let yRange = yLow ... max(yHigh, yLow + 1)

            ZStack {
                // Bars
                ForEach(Array(values.enumerated()), id: \.offset) { index, value in
                    let x = CGFloat(index) / CGFloat(max(values.count - 1, 1)) * width
                    let barWidth = width / CGFloat(values.count) * 0.7
                    let yBottom = height * 0.9
                    let yTop = height * 0.9 - CGFloat((value.high - yRange.lowerBound) / (yRange.upperBound - yRange.lowerBound)) * height * 0.8
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(metric.color.gradient)
                        .frame(width: barWidth, height: max(yBottom - yTop, 2))
                        .position(x: x + barWidth / 2, y: (yTop + yBottom) / 2)
                }

                // Goal line for steps
                if metric == .steps {
                    let goalY = height * 0.9 - CGFloat((Double(companion.stepGoal) - yRange.lowerBound) / (yRange.upperBound - yRange.lowerBound)) * height * 0.8
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: goalY))
                        path.addLine(to: CGPoint(x: width, y: goalY))
                    }
                    .stroke(.secondary, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                }
            }
        }
        .overlay {
            if values.isEmpty { Text("No Data").font(.headline).foregroundStyle(.secondary) }
        }
    }
}

// MARK: - WatchDetailsView

struct WatchDetailsView: View {
    @EnvironmentObject private var link: WatchLink

    var body: some View {
        List {
            Section {
                VStack(spacing: 10) {
                    BatteryRing(battery: link.watch?.battery, isCharging: link.watch?.isCharging ?? false, lineWidth: 11)
                        .frame(width: 130, height: 130)
                    Text(link.watch?.battery.map { "\($0)%" } ?? "--")
                        .font(.system(.largeTitle, design: .rounded))
                        .fontWeight(.semibold)
                    Text(link.link.text).font(.subheadline).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
            .listRowBackground(Color.clear)

            Section("Status") {
                row("Charging", yesNo(link.watch?.isCharging))
                row("On Wrist", yesNo(link.watch?.isOnWrist))
                row("Power Saving", onOff(link.watch?.isBatterySaverOn))
                row("Recording Health", onOff(link.watch?.isRecording))
                row("Battery Temperature", link.details?.batteryC.map { "\(Int($0.rounded())) °C" })
                row("Last Update", link.watch.map { relativeDate($0.updatedAt) })
            }
            Section {
                row("Model", link.details?.model)
                row("Android Version", link.details?.android)
                row("Galaxios Version", link.details?.app)
                row("Storage Available", storage)
                row("Last Restart", link.details?.uptimeS.map {
                    Date.now.addingTimeInterval(-Double($0)).formatted(.relative(presentation: .named))
                })
            } header: {
                Text("About")
            } footer: {
                if Signing.groupContainer == nil {
                    Text("This install can't share data with its widget, so the widget stays empty. Sign the app with a tool that supports App Groups, such as SideStore or AltStore.")
                }
            }
        }
        .navigationTitle(link.watch?.name ?? "Galaxy Watch")
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { link.refresh() }
    }

    private var storage: String? {
        guard let free = link.details?.freeMB, let total = link.details?.totalMB else { return nil }
        func size(_ megabytes: Int) -> String {
            byteCountFormatter.string(fromByteCount: Int64(megabytes) * 1_048_576)
        }
        return "\(size(free)) of \(size(total))"
    }

    private func yesNo(_ value: Bool?) -> String? { value.map { $0 ? "Yes" : "No" } }
    private func onOff(_ value: Bool?) -> String? { value.map { $0 ? "On" : "Off" } }

    private func row(_ title: String, _ value: String?) -> some View {
        HStack { Text(title).foregroundStyle(.secondary).font(.caption); Spacer(); Text(value ?? "--").font(.caption) }
    }

    private func relativeDate(_ date: Date) -> String {
        relativeFormatter.localizedString(for: date, relativeTo: .now)
    }
}

// MARK: - Shared formatters

private let relativeFormatter: RelativeDateTimeFormatter = {
    let f = RelativeDateTimeFormatter()
    f.dateTimeStyle = .named
    return f
}()

private let byteCountFormatter: ByteCountFormatter = {
    let f = ByteCountFormatter()
    f.allowedUnits = [.useBytes, .useKB, .useMB, .useGB]
    f.countStyle = .file
    return f
}()
