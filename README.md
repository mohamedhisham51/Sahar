# سَحَر (Sahar)

A minimal Android Flutter app in Arabic (RTL) with a cozy night mood that shows when the last third of the night begins for the next 30 nights, and keeps a silent ongoing countdown notification until Fajr.

## Features

- Single screen listing 30 consecutive nights starting with tonight, with tonight highlighted.
- Shows each night's evening date, last-third start time, and Fajr time in 12-hour Arabic format with Western digits.
- Silent ongoing Android notification (`ongoing: true`) with a live chronometer countdown to Fajr that auto-dismisses at Fajr (`timeoutAfter`).
- If opened during tonight's last third, the ongoing notification appears immediately for the remaining duration until Fajr.
- Uses `geolocator` for device coordinates and falls back to Cairo (`30.0444, 31.2357`) if location is denied or unavailable, showing a notice on screen.
- Reschedules the next 30 nights on every app launch without duplicates, handles notification and exact-alarm permissions, and preserves scheduled notifications after reboot.

## Calculation

All prayer times are computed offline using the [`adhan`](https://pub.dev/packages/adhan) package with the Egyptian calculation method (`CalculationMethod.egyptian`):

```text
last_third_start = next_fajr - (next_fajr - maghrib) / 3
```

- `maghrib` is computed on the evening's date.
- `next_fajr` is computed on the following calendar day.
- If the app is opened after midnight and before that day's Fajr, **tonight** resolves to the night that started the previous evening.

## Custom Drawings

The top illustration slot lives in [`lib/night_illustration.dart`](lib/night_illustration.dart). Replace the `CustomPaint` child inside `NightIllustration` with your own `Image.asset(...)` when ready.

## Run & Test

```bash
flutter pub get
flutter run
flutter analyze
flutter test
```
