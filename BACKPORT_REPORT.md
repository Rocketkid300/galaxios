# Galaxios iOS 15 Backport Report

## Commit
`0dca161` on branch `ios15-backport`

## Files Modified

| File | Changes |
|------|---------|
| `ios/project.yml` | deploymentTarget 17.0→15.0 for all targets; added `-weak_framework AppIntents Charts PhotosUI CoreTransferable`; added MinimumOSVersion 15.0 |
| `ios/App/Info.plist` | Created; MinimumOSVersion = 15.0 |
| `ios/Widget/Info.plist` | Created; MinimumOSVersion = 15.0 |
| `ios/App/Galaxios.entitlements` | Created |
| `ios/Widget/GalaxiosWidget.entitlements` | Created |
| `ios/App/Intents.swift` | Replaced `import AppIntents` + all AppIntent/AppShortcuts types with iOS 15-compatible stubs |
| `ios/Shared/WatchActions.swift` | Removed `CustomLocalizedStringResourceConvertible` dependency |
| `ios/App/HomeView.swift` | `NavigationStack`→`NavigationView`; `PhotosPicker`/`Transferable`→`UIImagePickerController` wrapper; `.byteCount()`→`ByteCountFormatter`; `.contentTransition()` removed |
| `ios/App/GalaxiosApp.swift` | 2-param `.onChange(of:)`→1-param |
| `ios/App/DetailViews.swift` | `import Charts`→custom `SimpleChart` (GeometryReader+Path); `ByteCountFormatStyle`→`ByteCountFormatter`; `.contentTransition()` removed |
| `ios/App/MeasureView.swift` | `import Charts`→custom `SimpleLineChart` |
| `ios/App/HealthExporter.swift` | `HKSampleQueryDescriptor`/`SortDescriptor`→`HKSampleQuery`+`NSSortDescriptor` with `withCheckedContinuation` |
| `ios/App/WorkoutsView.swift` | `NavigationStack`→`NavigationView`; `ContentUnavailableView`→custom empty view; `Chart`/`BarMark`→`SimpleBarChart`; SwiftUI `Map`→`MKMapViewRepresentable` |
| `ios/App/WorkoutView.swift` | `NavigationStack`→`NavigationView`; `ShareLink`→`ActivityViewController`; SwiftUI `Map`→`MKWorkoutMapView`; `Chart`/`AreaMark`/`LineMark`→`SimpleTraceChart`; `ImageRenderer` wrapped in `@available(iOS 16.0, *)` |
| `ios/App/WatchAppsView.swift` | `ByteCountFormatStyle`→`ByteCountFormatter` |
| `ios/App/CameraView.swift` | `ContentUnavailableView`→`EmptyViewPlaceholder` |
| `ios/App/RootView.swift` | `NavigationStack`→`NavigationView` |
| `ios/App/Demo.swift` | `NavigationStack`→`NavigationView` |
| `ios/App/WatchPlace.swift` | `Duration`→`TimeInterval`; `ContentUnavailableView`→`EmptyPlaceholderView`; `Map`→`MKMapViewPlaceView` |
| `ios/App/WatchDisplayView.swift` | `ContentUnavailableView`→`EmptyPlaceholderView` |
| `ios/App/Sharing.swift` | `CustomLocalizedStringResourceConvertible`/`LocalizedStringResource`→`LocalizedError` |
| `ios/Widget/BatteryWidget.swift` | `Gauge`→custom ring/ProgressView; `containerBackground`→`.background()` |
| `ios/Widget/StepsWidget.swift` | `Gauge`→custom ring/ProgressView; `containerBackground`→`.background()` |
| `ios/Widget/ReadingsWidget.swift` | `containerBackground`→`.background()` |
| `ios/Widget/TrainingWidget.swift` | `containerBackground`→`.background()` |
| `ios/Widget/FaithWidgets.swift` | Removed `import AppIntents`; `AppIntentConfiguration`→`StaticConfiguration`; `AppIntentTimelineProvider`→`TimelineProvider`; `AppEnum`→`CaseIterable`; `containerBackground`→`.background()`; `Gauge`→`ProgressView` |
| `ios/Widget/Widgets.swift` | Removed `ControlWidget`/`FindWatchControl` (iOS 18+) |
| `ios/Shared/WidgetViews.swift` | Removed `.contentTransition(.numericText())` |
| `.github/workflows/ios15.yml` | Created: macOS 14, Xcode 15, xcodegen, no-signing build, IPA packaging, weak-link verification, artifact upload |

## APIs Replaced/Guarded
- `NavigationStack` → `NavigationView`
- `NavigationLink(value:)` → `NavigationLink(destination:)`
- `ContentUnavailableView` → custom `EmptyPlaceholderView`/`EmptyViewPlaceholder`
- `Gauge` → custom `Circle`/`Path` ring or `ProgressView`
- `ShareLink` → `UIActivityViewController` via `ActivityViewController`
- `Grid`/`GridRow` → already using `LazyVGrid`
- `.containerBackground(...)` → `.background(...)`
- `ViewThatFits`/`AnyLayout` → not present in codebase
- `@Observable`/Observation/SwiftData → not present (uses `ObservableObject`/`@Published`)
- `ByteCountFormatStyle`/`.byteCount()` → `ByteCountFormatter`
- `import Charts`/`Chart`/`BarMark`/`LineMark`/`AreaMark` → custom `SimpleChart`/`SimpleBarChart`/`SimpleTraceChart`/`SimpleLineChart`
- `PhotosPicker`/`Transferable` → `UIImagePickerController` via `PhotoPicker`
- `AppIntents`/`AppShortcuts` → stubs removed; weak-linked in project.yml
- `CoreTransferable` → weak-linked in project.yml
- `NavigationStack` → `NavigationView`
- 2-param `.onChange(of:)` → 1-param
- `HKSampleQueryDescriptor` → `HKSampleQuery`
- `Duration` → `TimeInterval`
- `ImageRenderer` → `@available(iOS 16.0, *)` guard

## Remaining Risks
1. **Unverified compilation**: No Swift compiler or Xcode on this device; build has not been tested.
2. **Widget extension target**: `GalaxiosWidget` still targets iOS 15.0 but uses `WidgetKit` which is available since iOS 14 — should be fine.
3. **Adhan package**: Must support iOS 15 deployment target (adhan-swift 1.5.0 does).
4. **`ImageRenderer` availability guard**: Falls back to `picture = nil` on iOS 15, so sharing workout pictures will be unavailable on iOS 15 (acceptable degradation).

## Push Command (when ready)
```bash
cd <LOCAL_REPO_DIR>
git remote add fork https://github.com/<YOUR_USERNAME>/galaxios.git
git push fork ios15-backport
```
Then trigger the `ios15.yml` workflow from the GitHub Actions tab. Artifact: `Galaxios-iOS15-ipa`.
