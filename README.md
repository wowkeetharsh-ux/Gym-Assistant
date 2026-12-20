# Gym Assistant — Native Android / Flutter

Native Flutter Android source for Gym Assistant. The native app source snapshot is stored as nine small Base64 chunks under `source/chunks/`. GitHub Actions reassembles and extracts those exact bytes before running the Flutter build.

## Included in this native source branch

- First-run profile setup: Male/Female, gender-aware Blue/Pink UI, fitness goal, muscle focus, experience, equipment, age, height, weight, activity level, food preferences and allergies.
- Local JSON exercise library (76 records) with level-aware sets, reps, estimated set time, rest and form cues.
- Workout player with rep/set flow, set stopwatch, time-based exercise countdown, rest timer and spoken coaching cues.
- Local JSON food library (45 records), Indian/International filters, Vegetarian/Eggetarian/Non-Vegetarian multi-select, Omnivore shortcut, allergy filtering and estimated nutrition.
- Diet safety gate for under-18 profiles and flagged health conditions; pregnancy and breastfeeding fields are shown only for Female profiles. Personalised diet generation is paused for safety flags.
- Progress tracking: weight, measurements, Before/After photos via Camera or Gallery, local photo storage, delete confirmation and workout history.
- Day-by-day weekly workout planner.
- Alarm Center uses a consistent black/lime theme for both genders. Alarms are persisted in native Android storage, restored after reboot/time/time-zone changes, scheduled with exact alarms when the user grants special access, and scheduled inexactly otherwise.
- Native Android TextToSpeech for alarm announcements in a foreground media-playback service with a visible stop/snooze notification. Flutter TTS handles in-app Hindi/English voice coaching, rate/pitch and short event-based announcements.
- GitHub Actions performs Flutter format, analysis, tests and release APK build.

## Build locally

```bash
cat source/chunks/part*.b64 | base64 --decode | tar -xz -C .
flutter create --platforms=android --org com.gymassistant --project-name gym_assistant .
python3 tool/patch_android.py
flutter pub get
dart format lib test
flutter analyze --no-fatal-infos
flutter test
flutter build apk --release
```

## Background alarm behaviour

The app requests `SCHEDULE_EXACT_ALARM` access for exact user-scheduled reminders. On Android 12+ users may need to enable **Settings → Apps → Special app access → Alarms & reminders**. If that access is not granted, alarms use an inexact idle-allowed fallback and may be delayed. The BootReceiver restores saved reminders after reboot, time changes, timezone changes and exact-alarm permission changes. Alarm speech uses a visible Android foreground-service notification while playing. Do not force-stop the app or disable its notifications if background reminders are expected.

The app does not request microphone, contacts, location or health-sensor permissions. It currently provides spoken TTS output and scheduled reminder announcements; it does not run an always-listening wake-word engine and does not accept voice commands. Voice availability depends on installed Android TTS language data. Alarm precision and vendor battery-management behaviour still require device testing on Xiaomi/HyperOS and other OEMs.

## Nutrition safety

Food values are approximate reference estimates, not medical prescriptions. Personal diet generation is blocked for under-18 users and profiles with flagged conditions, pregnancy or breastfeeding. Users with health conditions should consult a registered dietitian/clinician.

## Media assets not yet mirrored

This native branch currently includes the 76 exercise records and 45 food records as JSON, but does not yet include the AppMint package's full 25 MP4 files or 45 HD food-photo binaries. Until those binary media assets are added, the native UI uses placeholders in places where a corresponding local image/video is unavailable. The AppMint ZIP remains a separate HTML/WebView build.
