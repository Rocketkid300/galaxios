import SwiftUI
import WidgetKit

struct TrainingEntry: TimelineEntry {
    let date: Date
    let training: TrainingSnapshot?
}

struct TrainingProvider: TimelineProvider {
    func placeholder(in context: Context) -> TrainingEntry { TrainingEntry(date: .now, training: .example) }

    func getSnapshot(in context: Context, completion: @escaping (TrainingEntry) -> Void) {
        completion(TrainingEntry(date: .now, training: TrainingSnapshot.load() ?? (context.isPreview ? .example : nil)))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TrainingEntry>) -> Void) {
        let midnight = Calendar.current.startOfDay(for: .now.addingTimeInterval(86_400))
        let entry = TrainingEntry(date: .now, training: TrainingSnapshot.load())
        completion(Timeline(entries: [entry], policy: .after(midnight)))
    }
}

struct TrainingWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: TrainingSnapshot.widgetKind, provider: TrainingProvider()) { entry in
            TrainingView(training: entry.training, now: entry.date)
                .background(Color(uiColor: .systemBackground))
        }
        .configurationDisplayName("Training")
        .description("Your workouts of the last seven days.")
        .supportedFamilies([.systemMedium])
    }
}
