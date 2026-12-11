# Gym Assistant

An original, offline-first Flutter workout coach for Android.

## Included in this starter build

- First-run setup for goal (six-pack/abs, chest, muscle gain, fat loss, general fitness), training level, equipment, weekly days and kg/lb.
- Exercise library with search, muscle-group filters and form tips.
- Guided workout flow with a 30-second preparation countdown, three-set structure and 30-second rest intervals.
- Spoken exercise prompts through Android text-to-speech, with Hindi and English voice selection.
- Local preference storage with SharedPreferences. No cloud database, AI API or Render backend.

## Build and download

Every push to `main` runs the GitHub Actions Android build. When the build succeeds, the release APK is published under **Releases** and as a workflow artifact.

- [Download latest APK](https://github.com/wowkeetharsh-ux/Gym-Assistant/releases/latest)
- [Build history](https://github.com/wowkeetharsh-ux/Gym-Assistant/actions)
- [Source code](https://github.com/wowkeetharsh-ux/Gym-Assistant)

## Next integrations

The starter UI reserves room for custom ElevenLabs audio and a scheduled morning greeting. Those features are not active in this first source build yet; user-supplied MP3 recordings and native alarm integration need to be added before claiming them as functional.

## Local build

```bash
flutter pub get
flutter test
flutter build apk --release
```
