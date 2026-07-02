# TimeCube

A Flutter app that replicates the physical TimeCube — a tactile interval timer. Tap one of four preset tiles and a countdown starts immediately.

## Features

- **4 preset tiles** — tap to start instantly, no menus
- **Countdown ring** — animated circular progress with color shift near end
- **Pause / Restart / Stop** controls
- **Settings** — change any preset duration (quick-picks or custom input), choose alert mode (Sound / Vibrate / Both / Silent)
- **Android home-screen widget** — shows live countdown and lets you start any preset without opening the app
- **Web** — works in browser, deployable on GitHub Pages or localhost

## Getting started

```bash
# Install dependencies
flutter pub get

# Run on a connected device / emulator
flutter run

# Run on web (localhost)
flutter run -d chrome

# Build web release
flutter build web --release

# Build Android APK
flutter build apk --release
```

## Web deployment (GitHub Pages)

The `deploy-web.yml` GitHub Actions workflow automatically builds and deploys to GitHub Pages on every push to `main`.

Enable GitHub Pages in repo Settings → Pages → Source: GitHub Actions.

## Project structure

```
lib/
  main.dart               # App entry point
  models/
    timer_preset.dart     # TimerPreset + RingMode
  providers/
    timer_provider.dart   # Timer engine (ChangeNotifier)
  screens/
    home_screen.dart      # 4-tile grid + animated switch to countdown
    settings_screen.dart  # Preset & alert-mode customization
  services/
    widget_service.dart   # Android widget bridge (home_widget)
  theme/
    app_theme.dart        # Material 3 seed theme
  widgets/
    countdown_display.dart
    preset_tile.dart

android/
  app/src/main/kotlin/.../TimecubeWidgetProvider.kt  # Android widget
  app/src/main/res/layout/timecube_widget.xml
  app/src/main/res/xml/timecube_widget_info.xml
```

## Branch strategy

| Branch | Description |
|---|---|
| `main` | Stable, deployable |
| `feature/core-timer` | Timer UI, countdown logic, 4 tiles |
| `feature/settings` | Settings screen |
| `feature/android-widget` | Android home-screen widget |
| `feature/web-support` | PWA manifest, GitHub Actions deploy |
