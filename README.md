# Gym Assistant — Native Android / Flutter

This repository is the native Flutter Android source for Gym Assistant. The Android host is generated from the Flutter stable toolchain in CI, then `tool/patch_android.py` installs the Kotlin alarm/voice components and Android manifest permissions.

The complete native source snapshot is stored at [`source/gym-assistant-native-source.tar.gz`](source/gym-assistant-native-source.tar.gz). GitHub Actions extracts this exact snapshot before formatting, tests and APK build, so the checked-in source archive is the CI build source of truth.

## Included in this native source branch

- First-run profile setup: Male/Female, gender-aware Blue/Pink UI, fitness goal, muscle focus, experience, age, height, weight, workout style, activity level, multi-select food preferences and allergies.
- 76 exercise records loaded from local JSON, with per-level recommendations for sets, reps, estimated set time, rest and form cues.
- Workout player with set stopwatch, rest countdown, next-set flow and spoken coaching prompts.
- 45 local food records, Indian/International filters, multi-select Vegetarian/Eggetarian/Non-Vegetarian preferences, Omnivore shortcut, allergies filtering and conservative nutrition estimates.
- Diet safety gate: age under 18, medical-condition flags, pregnancy and breastfeeding pause personal calorie/meal generation; pregnancy/breastfeeding fields are shown only for Female profiles.
- Progress: weight log, body measurements, Before/After photo capture or gallery selection, local photo storage, deletion confirmation and workout history.
- Weekly day-by-day muscle split editor.
- Alarm Center with black/lime design for both genders; alarms/reminders persist in native Android storage, are restored after reboot/time/time-zone changes, use exact alarms when the user grants Alarms & reminders access, and fall back to inexact scheduling otherwise.
- TTS Voice Coach using Android's installed TextToSpeech engine in the foreground app (Flutter TTS) and Android native TextToSpeech inside a foreground media-playback service for alarm announcements. Hindi/English, speech rate and Male/Female pitch profile are configurable; actual voice availability depends on speech data installed on the device.
- GitHub Actions runs formatting, static analysis, unit tests and builds a release APK artifact.

## Build locally

```bash
flutter pub get
python3 tool/patch_android.py   # after `flutter create --platforms=android --org com.gymassistant --project-name gym_assistant .`
dart format lib test
flutter analyze --no-fatal-infos
flutter test
flutter build apk --release
```

## Android alarm permissions and behaviour

The app requests `SCHEDULE_EXACT_ALARM` access for user-created, time-specific reminders. On Android 12+ the user may need to enable **Settings → Apps → Special app access → Alarms & reminders**. When access is not granted the scheduler uses an inexact idle-allowed alarm, so delivery may be delayed. The Kotlin `BootReceiver` restores saved alarms after reboot, time changes and permission changes. Alarm speech runs in a visible Android foreground-service notification while the spoken reminder is active. Do not disable Gym Assistant notifications or force-stop the app if you expect background reminders.

The app does not request microphone, contacts, location or health-sensor permissions. It currently provides spoken TTS output and reminder announcements; it does not run an always-listening wake-word service or accept voice commands. Voice output uses installed Android TTS language data; it does not use a cloud TTS API. Exact alarm delivery, vendor battery-management behaviour, TTS language availability and service start restrictions must still be device-tested on Xiaomi/MIUI/HyperOS and other OEM devices.

## Nutrition safety

Food values are approximate reference values, not medical prescriptions. The app blocks automatic personalised diet generation for under-18 profiles and profiles with flagged conditions, pregnancy or breastfeeding. Users with medical needs should consult a registered dietitian/clinician. BMI and calorie calculations are estimates.

## Media note

The native branch contains the 76 exercise records and 45 food records as JSON. The AppMint bundle's large MP4/video and HD food-photo binaries are not yet mirrored in this Git branch; the native UI therefore shows local data and visual placeholders where a media file has not been added. Add those binary assets through Git LFS or a release/media upload workflow before claiming offline exercise video playback and all food photos are included in the native APK.
