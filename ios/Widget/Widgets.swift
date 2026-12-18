import SwiftUI
import WidgetKit

@main
struct GalaxiosWidgets: WidgetBundle {
    var body: some Widget {
        BatteryWidget()
        StepsWidget()
        ReadingsWidget()
        TrainingWidget()
        VerseWidget()
        PrayerWidget()
    }
}
