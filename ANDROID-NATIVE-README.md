# Gym Assistant v15.35 — Native Android wrapper

This Android project wraps the **original Gym Assistant AppMint v15.35 web app** in a local Android WebView. The existing `index.html`, `assets/`, `data/`, screenshots, images, exercise records, local MP4 demonstrations, Diet module, Progress module, workout planner, onboarding and male/female UI are retained as the source of truth.

## What was changed

- No screen redesign or feature replacement was made. The WebView loads the same `index.html` and bundled assets from `file:///android_asset/www/`.
- A small JavaScript bridge syncs the existing Alarm Center's local alarm records and settings to Android.
- Android `AlarmManager` schedules alarms when the app is backgrounded or closed. Exact alarms are used only after the user grants Android's **Alarms & reminders** special access; otherwise the OS inexact idle-allowed fallback is used and may be delayed.
- Android alarm notifications provide Snooze and Dismiss actions. The BootReceiver restores enabled alarms after reboot, time change, time-zone change and exact-alarm permission changes.
- A foreground media-playback service plays the alarm audio, vibrates when enabled, and speaks the reminder label using Android TextToSpeech. User-uploaded audio is copied from the existing HTML alarm audio store into app-private native storage so it can still play when the WebView is closed.
- The existing browser/WebAudio alarm behavior remains as fallback when opened outside this native Android wrapper.

## Build

Open the `android/` folder in Android Studio, or use Gradle 8.13 and Java 17:

```bash
cd android
gradle :app:assembleDebug
# Release APK:
gradle :app:assembleRelease
```

The Gradle `preBuild` task copies the unchanged root `index.html`, `assets/`, and `data/` into the Android app's local WebView assets. Do not manually edit the generated `android/app/src/main/assets/www/` copy; edit the source files at project root.

## First-run Android permissions

1. Allow notifications for Gym Assistant.
2. In Alarm Center → Settings → Enable Notifications, allow the Android **Alarms & reminders** special access when prompted.
3. On Xiaomi/HyperOS, allow background auto-start and remove battery restrictions for Gym Assistant if the OS delays alarms.

If exact-alarm access is not allowed, alarms use Android's inexact fallback and can ring later than the chosen minute. Full-screen alarm display is subject to Android notification/full-screen-intent permissions and device policy. Test alarm behavior on the target device.

## Scope and limitations

- This package does not add an always-listening wake-word engine or voice-command microphone feature. Alarm announcements use the Android TTS engine already installed on the device.
- Voice selection changes the native TTS pitch; the actual voice/language is provided by the Android TTS engine and installed language packs.
- LocalStorage and IndexedDB remain the app's local profile/alarm/audio stores. Clearing app data or uninstalling removes them.
- The YMove MP4 clips remain embedded as part of the exercise experience. Their source terms permit use within the app but prohibit standalone resale or redistribution as a separate video library; keep the license file with the project.
- Real-device verification is required for alarm permission flow, custom uploaded audio in background, reboot restoration, notification actions, Xiaomi/HyperOS battery behavior, image-picker access and local MP4 playback.
