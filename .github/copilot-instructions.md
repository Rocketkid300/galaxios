# iOS 15 Backport Copilot Instructions

## Target
- iOS 15.0 minimum deployment target (Dopamine rootless jailbroken device).
- All Swift files must compile under iOS 15 SDK without iOS 16+ APIs.

## API Guard Rules
- **Never chain `.fontWeight(...)` on generic Views.** Use `.font(.system(size:weight:))` or `Font.body.weight(...)` instead.
- Guard/replace: AppIntents, Charts, PhotosUI, CoreTransferable, NavigationStack, ContentUnavailableView, Gauge, ShareLink, containerBackground, `@Observable`, SwiftData, two-parameter `onChange(of:initial:_:)`, `Task.sleep(for:)`, `LabeledContent`, `Color(.background)`.
- `FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!` is iOS 15-safe (not `.applicationSupportDirectory` property).
- `Locale.current.usesMetricSystem` is iOS 15-safe (not `.measurementSystem`).
- `UnitTemperature()` is unavailable; use `Locale.current.usesMetricSystem` for Celsius/Fahrenheit checks.
- `MKMapConfiguration`/`MKStandardMapConfiguration` are iOS 16+. Use plain `MKMapSnapshotter.Options()` without configuration.

## Build Workflow
- `.github/workflows/ios15.yml` builds the IPA.
- Trigger with: `gh workflow run ios15.yml --ref ios15-backport --repo Rocketkid300/galaxios`
- Fix ALL compiler errors per run; rewrite Swift files cleanly — do not use sed hacks.
- Upload fixes via `gh api PUT repos/Rocketkid300/galaxios/contents/<path>` (fetch sha first).
- Do NOT use `git push` (git-remote-http is broken).

## Repository
- REPO: Rocketkid300/galaxios
- Branch: ios15-backport
- Source: /var/mobile/Documents/galaxios-src
- Target IPA: /var/mobile/Documents/Galaxios-iOS15.ipa
