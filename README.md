# SAKINA — سكينة

A cinematic, Arabic-first, offline-first Flutter app for dhikr.

## Included
- Five Arabic RTL sections: home, tasbeeh, adhkar library, stats, settings.
- Dark emerald and muted-gold design, animated star field, glowing bead ring and gentle pulse.
- Working tap counter, selectable dhikr, optional targets (33 / 100 / 1000), reset.
- Local persistence for current session, lifetime total, today's total, selected dhikr and haptic preference.
- Optional haptic feedback; no account, ads, analytics, or network requirement.

## Build a release APK
Requires Flutter stable and Android SDK. On a computer or CI runner:

```bash
flutter create --platforms=android --org com.sakina --project-name sakina .
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

APK output: `build/app/outputs/flutter-apk/app-release.apk`.

A GitHub Actions workflow is included at `.github/workflows/android-apk.yml`. Upload this project to a GitHub repository; Actions will generate and attach the APK as a workflow artifact after the build and tests pass.

## Religious-content policy
The starter library is intentionally small. General dhikr is distinguished from claims about specific virtues or counts. Expand only after verifying exact Arabic wording, counts, and references from reliable sources. App goals are optional and are not presented as obligations or measures of acceptance.

## Build status
Source package only. No APK is claimed until an actual Android release build succeeds and is tested on a device.
