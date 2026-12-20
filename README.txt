GYM ASSISTANT v15.35 — NATIVE ANDROID ADDENDUM

This combined project keeps the original v15.35 AppMint/WebView application and adds a native Android host in the android/ folder. The Android host loads the same root index.html and the same assets/ and data/ folders locally; it does not replace the app screens, exercise/diet rules or visual design. Native Android additions are limited to background alarm scheduling, alarm notifications, reboot/time restoration, foreground alarm audio, uploaded custom alarm audio playback and Android TextToSpeech announcements. See ANDROID-NATIVE-README.md for build and device-permission instructions.

The AppMint import instructions below continue to apply when importing the original HTML package by itself. Use the android/ project when building the native Android version.

---

GYM ASSISTANT - APPMINT PACKAGE v15.35

v15.35 FIX:
- Fixed an initialization error that prevented onboarding click handlers from being registered.
- Fitness Level cards (Beginner / Intermediate / Advanced) now select correctly, show a selected state, and enable Next.
- Workout Player Back / Exit return handler restored.
- Full onboarding interaction tested in a desktop browser emulating a touch device.
- This remains an AppMint HTML/WebView package; no native Android or GitHub integration is included.

GYM ASSISTANT - APPMINT PACKAGE v15.32 (updated from v15.31)

Import this ZIP into AppMint as a web / HTML project.
The index.html file is at the ZIP root.

Onboarding flow included:
1) Gender selection (Male / Female; currently used for the visual theme)
2) Age selection (13-80)
3) Main fitness goal
4) Gender-themed front/back muscle focus map with selected-zone overlays
5) Height measurement (cm / ft)
6) Weight measurement (kg / lbs) with BMI display and age-aware interpretation note
7) Fitness level: Beginner, Intermediate, Advanced
8) Workout frequency: 2, 3, 4, 5, 6, or 7 days per week, plus week-start day selection (Sunday-Saturday)
9) Specific workout days: select the exact number of days chosen in the frequency step
10) Workout location: Home Workout or Gym Workout

Profile data is saved locally in WebView localStorage under gymAssistantOnboarding.
Saved fields include gender, goal, focus areas, height, weight, BMI, fitness level, weekly frequency, week-start day, selected workout days, and workout location.

Interaction rules:
- Each selection is visibly highlighted in blue.
- Weekday selection is multi-select and capped at the selected weekly frequency.
- The Next button stays disabled until the required selection(s) for the current step are complete.
- The final Finish action saves the complete profile and weekly schedule locally.

No backend, database, Firebase, AI API, or Render service is required.


VERSION 15.2 - SAVE PROFILE AND RESUME ROUTINE
- Based on the original Gym Assistant AppMint Version 15 onboarding project.
- Existing onboarding screens and selections are retained.
- Pressing Finish saves the complete profile and selected weekly days locally.
- Shows a saved confirmation, then a routine-ready screen with Day 1 starting tomorrow.
- The weekly routine dashboard shows today's workout/rest status and the selected weekly schedule.
- On later app launches, a completed profile skips onboarding and opens the routine dashboard.
- Storage: device WebView localStorage. App data clearing or uninstalling can remove saved data.


Version 15.3 update:
- Replaced the plain "Your Data Is Saved" confirmation page with the user-provided blue setup-complete visual direction.
- Cropped the hero artwork from the supplied first reference image and bundled it locally.
- Routine progress animates from 0% to 100% quickly with staged status text.
- "Start Your Journey" remains hidden until progress reaches 100%, then opens the saved routine dashboard.
- Existing onboarding steps, data collection, persistence, and dashboard are preserved from v15.2.


Version 15.5 Home Screen update:
- Original Version 15 onboarding and existing setup screens are preserved.
- After setup progress reaches 100%, Start Your Journey opens the gender-specific Home screen.
- Male and Female profiles use separate home hero images and gender accent themes.
- Home includes header, Ready to Workout banner, Start Workout CTA, four quick tiles, Goal/Progress card, six More Features tiles, and five-item bottom navigation.
- Home tiles/navigation are visual placeholders only; no destination or action is wired yet, per request.
- Once journey is started, closing and reopening the app restores the Home screen from localStorage without repeating onboarding.
- Profile and all original onboarding fields remain in the local gymAssistantOnboarding record.


Version 15.6 Home dashboard refresh:
- Enlarged Home header, branding, hero banner, Start Workout CTA, quick tiles, goal/progress card, feature cards, and bottom navigation to match the supplied reference proportions.
- Replaced text glyph icons with crisp inline SVG icons.
- Added new wide HD male and female hero banners; both use the same blue Gym Assistant design language, with gender-specific athlete artwork.
- Home controls remain visual placeholders and do not navigate anywhere yet.
- Existing onboarding, setup completion flow, saved profile persistence, and other screens remain unchanged.


Version 15.7 update:
- Added a Change Preferences control to the Home screen.
- Change Preferences clears the current saved onboarding profile on this device and restarts at Gender selection.
- Re-select Gender, goal, focus areas, height, weight, fitness level, weekly schedule, and Home/Gym location.
- Female Home now uses a pink/magenta theme and matching pink HD hero banner; Male Home remains blue.
- Other Home tiles and navigation remain visual placeholders as requested.


Version 15.8 update:
- Moved Settings from the More Features grid into the fixed bottom navigation, after Profile.
- Bottom navigation now has six items: Home, Workout, Diet, Progress, Profile, Settings.
- Kept the Settings and other Home controls as UI-only placeholders with no destination/action, as requested.
- Kept existing male blue and female pink themes, Change Preferences control, onboarding, and local saved-profile flow unchanged.


Version 15.9 update:
- Added an Age Selection screen immediately after Gender selection.
- Male profiles use the supplied male age-screen athlete artwork and blue theme.
- Female profiles use the supplied female age-screen athlete artwork and pink theme.
- Age can be adjusted with +/- controls or by scrolling the vertical age ruler; the starting value is 19.
- Age is saved as part of the existing local profile record.
- Kept the remaining onboarding screens, selections, Home, persistence, and UI-only Home tiles unchanged.


Version 15.10 update:
- Removed the visible “Step 2 of 12” counter from the Age Selection header.
- Added an on/off sound toggle in the onboarding header.
- Added quiet offline synthesized sounds to buttons, choices, Next/Back actions, and age/height/weight ruler changes.
- Sound preference is saved locally; sound effects are generated on-device using Web Audio and do not require network access or external audio files.
- Improved the Male age-screen athlete image using a high-resolution full-body portrait and upscaled/sharpened the Female full-body portrait.
- Existing onboarding order, age saving, profile persistence, Home screen, and other features remain unchanged.


Version 15.11 update:
- Added a dark navy/blue Male Home dashboard based on the supplied reference image.
- Female Home screen remains on its previous design.
- Male dashboard workout heading and Muscle Focus cards are generated from saved onboarding focus areas.
- Added muscle-focus thumbnail assets for Back, Shoulders, Biceps/Arms, Chest, Abs, Glutes, Legs and Full Body, derived from the bundled anatomy maps.
- Muscle focus now supports multiple selected areas (e.g. Legs + Abs); Full Body is mutually exclusive.
- Added profile-based goal, BMI, weight, height, fitness level, workout location, date and routine-day values.
- Kept all Male Home controls as visual placeholders except Change Preferences, which restarts setup as before.
- Existing onboarding, saved profile, age screen, sound effects, and Female Home retained.


Version 15.12 update:
- Added a Female Home dashboard matching the new Male dynamic dashboard layout, using a soft white/pink/magenta theme.
- Added a high-resolution female gym hero image and female-specific pink anatomical muscle thumbnails.
- Female workout heading and Muscle Focus cards are generated from the same saved onboarding focus areas as Male Home.
- Supports multiple muscle areas; Full Body remains mutually exclusive.
- Female Voice Coach is selected by default on Female Home.
- Added a Female Change Preferences control that restarts the existing onboarding flow.
- Existing Male Home dashboard, onboarding flow, age screen, sound effects, profile persistence, and UI-only feature tiles are retained.


Version 15.13 update:
- Added a Back Workout exercise-list screen matching the supplied reference layout.
- The screen opens only when the saved profile is exactly Male + Back (Back only) + Beginner + Home Workout and the Male Home Start Workout button is tapped.
- The list contains Inverted Row, Back Extension On Floor, Supine Floor Row, Superman, and Shrug; each shows 3 Sets x 12 Reps.
- Added the blue back-muscle hero illustration and local exercise demonstration thumbnails.
- Added a back-to-Home control. Other onboarding screens, the Male/Female Home dashboards, the Female Start Workout button, and all other profile combinations keep their previous behavior.
- At v15.13, the exercise preview, Start Workout, Regenerate and Edit controls were placeholders; v15.14 now wires Inverted Row preview and Start Workout to the guided Inverted Row session, while Regenerate and Edit remain placeholders.


Version 15.14 update:
- Added a guided Inverted Row workout session for the existing Male + Back only + Beginner + Home Workout route.
- Embedded the user-supplied Inverted Row demonstration video, cropped out its top and bottom black bars, and configured it to autoplay and loop with a still poster fallback.
- Added a guided target of 3 sets x 12 reps (36 total reps for Inverted Row).
- Added a live set timer, workout elapsed timer, and 60-second rest countdown between sets.
- Added a Rep Complete control. Each tap confirms one real repetition and updates an on-screen message such as “Rep 1 complete”; the 12th rep completes the set.
- After each set, the rest countdown runs and advances to the next set when it reaches zero; users can skip rest.
- The app does not automatically detect the user's physical repetitions from the demonstration video; the user taps Rep Complete after each completed rep.
- Existing onboarding, Home dashboards, and the other four exercise list entries are retained.


VERSION 15.15 - 57-EXERCISE PERSONALIZED LIBRARY
- Preserves the v15.14 onboarding, age, height/weight, saved profile, gender-specific Home screens, UI sounds, and the existing Male + Back only + Beginner + Home Workout custom five-exercise screen.
- Added the supplied 57-exercise CC0 library metadata and 57 generated local preview posters.
- Workout lists are generated from the saved muscle focus, fitness level, Home/Gym selection, and chosen goal. Age below 18 caps the generated library level at Intermediate and shows a supervision note. Height and weight remain profile/measurement context; they do not independently prescribe exercises.
- Male and Female profiles use the same exercise demo because this supplied 57-video library has one video per exercise, not separate male/female recordings.
- Strength routine defaults to 3 sets x 12 reps. Rest time follows selected level: Beginner 60s, Intermediate 75s, Advanced 90s. Actual reps are user-confirmed with the Rep Complete button; the app does not claim camera-based rep detection.
- Mobility/recovery movements are listed separately as optional demos rather than prescribing them as 3 x 12 strength sets.
- To keep the AppMint package small, MP4 files are not bundled into the app. Videos stream on demand from the source library's jsDelivr v2.0.0 path; a user can save the current demo into device IndexedDB for offline playback. Internet is required for the first stream/download of a demo.
- The source repository README and LICENSE declare the videos, metadata and code CC0 1.0. Source: https://github.com/namnq/workout-free-videos/tree/v2.0.0


Version 15.15 implementation notes and limitations:
- The source exercise catalogue contains 57 exercises and references 57 shared demo clips; this AppMint ZIP does not bundle all 57 MP4s. It contains the local Inverted Row MP4 and uses the version-pinned CDN references for the other library demos.
- The source project's referenced clips are 1280×720 (720p), H.264 MP4, 4–8 seconds, muted looping demonstrations. The same movement demo is reused in male- and female-themed profiles; there are no separate gender-specific video variants.
- The exercise list filters using selected muscle focus, difficulty level, goal preference, and Home/Gym location. It prefers a direct primary-muscle match and falls back to a clearly marked secondary-muscle assist if this small library has no eligible primary demo for a selected muscle. Full Body sessions balance lower, upper, and core regions. Home mode excludes machine, cable, and dip-bar equipment; each card displays the equipment required. Because the current onboarding does not collect an exact equipment inventory, users should check the equipment label before starting.
- This was the previous v15.15 behavior. In v15.16, height and weight still remain profile/BMI context and do not independently prescribe exercises. Under-18 users are now limited to Beginner-level library movements with technique-first and adult-supervision messaging.
- The supplied catalogue is a small strength, mobility, and recovery set; it does not contain a comprehensive cardio catalogue. Weight-loss, health, and sports goals are retained and used as preference context, but this dataset alone is not a complete goal-specific training science plan.
- Previous v15.15 used a generic 3 sets × 12 reps target. v15.16 replaces it with goal-, level-, age- and movement-type starting prescriptions; all values remain app defaults, not values supplied by the source dataset. Mobility/recovery clips are presented separately as gentle optional movements.
- The MP4 clips are not bundled in the AppMint ZIP. They stream from the version-pinned jsDelivr URL documented by the source project. First playback requires internet. The Save Demo Video for Offline control attempts to store the selected clip in device IndexedDB; offline storage capability and CDN availability depend on the AppMint WebView/device.
- v15.16 routes all profiles through the weekly planner and profile-filtered 57-exercise list. The older special five-item Back-only list is retained in the HTML as a legacy screen but is no longer the default Start Workout route.
- The new exercise-library view uses a blue theme for Male and a pink theme for Female.


VERSION 15.16 - AGE-AWARE WEEKLY TRAINING PLANNER
- Preserves the v15.15 AppMint HTML project, its gender-themed UI, onboarding, saved profile, 57-exercise metadata library, 57 preview posters, and existing guided exercise-session controls.
- Expanded the age ruler from the old 15-to-25+ bucket to selectable ages 13-80. The BMI screen no longer applies adult BMI category messaging below age 20; it tells users that age- and sex-specific growth charts are needed. BMI remains informational and does not choose exercises.
- Added a real weekly training split based on the exact selected workout weekdays. Two or three days use rotating Full Body A/B/C sessions; four- and five-day plans use upper/lower splits when both regions are selected; six- and seven-day plans include lighter recovery sessions, with advanced six-day adult plans using Push/Pull/Legs A/B. Under-18 and 65+ plans use no more than three strength sessions per week by default, with remaining selected days shown as lighter recovery sessions. If the selected focus only covers one body region, the app uses Focus Session A/B/C/D labels rather than inventing an unrelated upper/lower split.
- Exercise choices for all selected training days are allocated together. The generator prefers different exercises across the week and rotates the selection from week to week when the 57-item library contains enough alternatives. Consecutive full-body or single-region strength days are converted to lighter recovery where required. Repetition can still occur when a selected muscle, level and Home/Gym filter leave only a small number of matching exercises.
- Added goal- and level-aware starting prescriptions. Beginner profiles use 2 sets; Intermediate/Advanced profiles use 3 sets, except under-18 and age-65+ defaults use 2 sets. Strength/performance goals use lower rep targets and longer rest; muscle-gain, general-health and lean/weight goals use different target reps/rest. Age under 18 is restricted to beginner-level library movements with 2 x 10 defaults and an adult-supervision note. Age 65+ is limited to Beginner/Intermediate library movements with 2 x 8 defaults and a conservative-start note. These are conservative defaults, not medical prescriptions. These are conservative app defaults, not medical prescriptions; users should adjust based on ability, technique and qualified advice.
- Guided sessions now receive the exercise card's sets, reps and rest time, including when the user advances to the next exercise in a session. The set-progress dots adapt when a plan uses two sets.
- The Daily Routine / My Plan shortcuts and Workout navigation now open the weekly schedule or today's generated session. Rest days do not start strength workouts; active recovery days offer optional gentle mobility.
- Height and weight remain saved profile/BMI context; they are not used to prescribe exercise selection. Gender currently controls visual theme, not different exercise prescriptions. The app does not collect an exact inventory of home equipment; the Home filter excludes machine, cable and dip-bar exercises, but cards can still list dumbbells, benches or barbells, so users must check equipment before starting.
- The 57-exercise source library has strength, mobility and recovery demonstrations, but it is not a complete cardio catalogue. A fat-loss or sports goal is not a promise of a complete cardio/performance programme. The app should be treated as a starter planner, not a substitute for a qualified coach or clinician.
- No exercise API or backend was added. The source exercise data is bundled as local JSON. Existing library videos still use the version-pinned jsDelivr file CDN for first playback and can be cached one at a time in IndexedDB. The ZIP includes the single local Inverted Row MP4 but does not bundle all 57 library MP4 files; first playback/offline saving of those demos still requires network access and a working CDN.
- Existing localStorage schema remains compatible with saved v15.15 profiles. Users should open Change Preferences once after updating if they need to confirm their exact age, because the previous 25+ age bucket was stored as the number 25.


VERSION 15.17 - START-TODAY + 4-5 EXERCISE DAILY PLAN
- Based on v15.16; keeps the existing AppMint Web/HTML package, 57-exercise static library, 57 preview posters, blue Male theme, pink Female theme, onboarding, home screens and guided workout session.
- New routines now start on the current local date. The user does not have to wait until tomorrow or until the selected week-start weekday. The week-start choice only controls weekly calendar ordering.
- Existing v15.16 saved profiles with a future routineStartDate are migrated to today's date on app restore; future start dates are clamped to today in the workout generator as a second safeguard.
- On the first day, if today is not one of the recurring selected weekdays or the generated slot is a light recovery slot, the first planned strength session is offered as a one-time kickoff today. The recurring selected weekday schedule remains unchanged after the kickoff.
- Strength workout sessions select up to five relevant exercises and aim for at least four when the 57-item library contains enough suitable movements. The selector covers each chosen focus area first; Full Body sessions spread choices across lower body, push, pull and core. A limited-library note is shown when fewer than four suitable movements exist rather than inserting unrelated or unsuitable filler.
- Adult Beginner profiles (18-64) may receive an Intermediate-level movement only when the selected focus does not otherwise provide four suitable options; the card labels it as a progression option and says to start light. Under-18 profiles remain limited to Beginner-level movements, and 65+ profiles retain their conservative level cap.
- Recovery-day plans display up to four gentle recovery movements in their own section. The optional mobility section is hidden on regular strength days and rest days, keeping the main workout list focused. Recovery items are counted separately from strength exercises.
- The dashboard and workout list resolve a first session for today; the former "Routine Starts Soon" / tomorrow gate is removed for fresh and migrated profiles.
- 57 exercise entries and 57 posters remain unchanged. This is still a starter library, not a 300-400 exercise catalogue. No API or backend was added.
- Video limitation remains unchanged: one MP4 is bundled locally (Inverted Row); other demos use the pinned jsDelivr CDN and can be saved one at a time to IndexedDB when the AppMint WebView and network allow it. They are not all embedded in this ZIP.
- Health and age notes remain informational, not medical prescriptions. For ages 13-17 and 65+, the generator does not relax the training-level cap just to reach four exercises; where the 57-item catalogue lacks enough suitable movements, it displays a notice.

INSTALL / UPDATE
Import this ZIP into AppMint as a Web / HTML project. The entry point is index.html at the ZIP root. Existing localStorage profiles are preserved; a future v15.16 start date is automatically moved to today. On the device, verify today's first session, a selected weekday session, a recovery day, a rest day, the 4-5 exercise count, and one full guided workout before publishing.


Version 15.18 exercise media update:
- Adds 24 locally bundled YMove demonstration MP4 clips (15 male model, 9 female model).
- Adds 19 new unique exercise records and updates 5 exact existing matches, bringing the library to 76 exercises.
- New records include descriptions, technique cues, equipment, Home/Gym availability and model-gender labels.
- 8 dumbbell/kettlebell clips are Home + Gym; 16 barbell/cable/machine clips are Gym-only for the app location selector.
- Videos are included locally and do not require an exercise API or CDN.
- See data/ymove-video-inventory.csv and YMove-Free-Videos-LICENSE.txt. The source terms allow commercial use but prohibit standalone resale/redistribution.

V15.19 — YOUR PLANS / CUSTOM ROUTINE BUILDER

Open the Exercises item in the Home bottom navigation to browse the complete 76-exercise catalogue. The list includes Male and Female demonstration models as well as earlier exercises whose demonstrator gender is not tagged. Demo gender is a display label only; it does not restrict who may select an exercise.

Use the search field and filters to find movements by name, muscle, Home/Gym location, demo model or difficulty. Tap Add on any exercise to include it in a routine. Open Create Plan to name the routine and set each selected exercise's sets (1–5), reps (1–100) and rest (0–300 seconds). Save Routine stores the plan on the device. Saved Plans allows editing, deleting and starting a plan; sessions move through the selected exercises in order.

Custom plans are stored in this WebView's localStorage under gymAssistantCustomPlansV1. They stay on this device and are not synchronized to an account or server. Clearing app/WebView data can erase saved plans. Demo video playback uses the existing local MP4 when bundled; other demos may still need the network unless previously saved offline.


V15.20 — HOME CUSTOM WORKOUT ENTRY
The Home screen now places “Create Your Workout” under the official “Start Workout” button for both Male and Female dashboards. After the user saves a custom plan, the second button becomes “Your Workout” and opens Saved Plans. The official Start Workout remains independent and continues to launch the app-generated routine. The button uses the existing blue (Male) and pink (Female) theme styles.


V15.21 — DAY-BY-DAY WEEKLY PLAN BUILDER
Open Your Plans → Weekly Plan → Create Day-by-Day Plan. Screen 1 sets plan name, Home/Gym/Mixed style and goal. Screen 2 assigns a training focus or Rest for each weekday. Screen 3 selects exercises for the chosen day and allows per-exercise Sets, Reps and Rest. Save Weekly Plan to store it locally. Open Your Plans → Saved Plans to start a specific day, edit or delete a weekly plan. Male uses blue styling and Female uses pink styling. This weekly planner is separate from the app-generated Start Workout and the existing Quick Plan builder.


V15.23 — REFERENCE-MATCHED THREE-SCREEN WEEKLY PLAN BUILDER

The Home Create Plan entry and Your Plans → Weekly Plan entry now open the same reference-matched three-screen flow. Screen 1 sets the plan name, plan type, workout style and goal. Screen 2 uses illustrated day cards to assign a focus or rest/recovery to each weekday. The initial schedule is seeded from the saved onboarding workout days and selected focus areas where available. Screen 3 provides search, horizontal muscle chips, Male/Female/Standard demo filtering, demo preview, exercise selection, per-exercise Sets/Reps/Rest, and an Add Custom Exercise form. Save Plan stores the full week locally; saved days can be started, edited or deleted from Saved Plans. Male uses blue styling and male muscle illustrations; Female uses pink styling and female muscle illustrations. The exercise library, existing custom routine builder, app-generated Start Workout, Home actions and existing media remain in place.

QA note: JavaScript syntax, HTML IDs, library count, presence of all three screens, and ZIP integrity were checked. Import and real-device interaction in AppMint still need to be tested on the target tablet.


VERSION 15.24 — SMART DIET SYSTEM
GYM ASSISTANT v15.24 — SMART DIET SYSTEM

Added a complete offline-first Diet & Nutrition module to the v15.23 project.

Screens: Diet & Nutrition intro; Diet Setup (profile); Diet Setup (goal, food preferences, budget, allergies and medical note); My Diet Dashboard; Meal Details; Food Library (Indian + International); Replace Meal; Weekly Diet Plan; Grocery List; Nutrition Progress; Diet Preferences.

Functionality: diet profile is prefilled from the existing onboarding age, height, weight and gender. Adult energy estimates use a locally calculated Mifflin-St Jeor BMR estimate and selected activity level; goal adjustments are conservative. Under-18 users are not given adult calorie targets or weight-loss prescriptions. Medical/special conditions suppress personalized calorie/macronutrient targets and show a professional-guidance warning. Meal suggestions filter vegetarian/eggetarian/non-vegetarian preferences and entered common allergens.

Meal plans: 7-day meal rotation; editable meal times; meal details with gram quantities; live macro recalculation; mark meal complete; replace meal; add Food Library items to the selected meal; regenerate full plan/day; weekly ingredient aggregation; grocery checklist; basic weekly completed-meal nutrition chart; local persistence.

Images: food photos used in the Diet intro, Food Library and Meal screens are crops from the exact user-approved Diet UI reference collage. No substitute food images were generated. Some source thumbnails are small because the approved composite image is a collage.

Nutrition data: food values are rounded generic estimates per 100 g. Ingredient values are representative composition references; prepared Indian dish values (e.g. roti, poha, idli, dal) are recipe estimates, not laboratory or brand-specific values. Use package labels for branded products. USDA FoodData Central publishes its data under CC0 and requests source acknowledgement (https://fdc.nal.usda.gov/api-guide/). The ICMR-NIN Indian Food Composition Tables 2017 were not republished in this app because its publication notes restrict electronic-format storage/reproduction for product creation without prior written permission.

Limitations: not medical nutrition therapy; no barcode scan, camera food recognition, cloud sync, backend or third-party API. Diet profile and plans are stored in WebView localStorage and may be removed if app data is cleared. Nutrition estimates should be reviewed before any public or clinical release.

INSTALL: Import this ZIP into AppMint as a Web / HTML project. Entry point is index.html at ZIP root.



BASELINE FEATURES: v15.28 — PROGRESS CENTER + SEX-AWARE DIET SAFETY

This AppMint Web / HTML project includes the original onboarding and gender-specific Home dashboards; app-generated workouts; Create Your Workout and day-by-day Weekly Plan; 76 exercise records and 25 locally bundled MP4 videos; and the offline-first Smart Diet module with 45 Indian + International food records and local food photography. v15.28 adds a full Progress Center (Overview, Body Stats, Workout, Nutrition, History, progress photos, weight/measurement logging, goal editor, achievements and export) with Male blue and Female pink themes. Diet Setup now shows pregnancy/breastfeeding status only for Female profiles; general medical conditions are screened for everyone. Automatic personal calorie/macronutrient targets and personalized meal generation are paused for selected risk conditions and unsupported profiles. Nutrition values and exercise calorie expenditure are estimates, not exact measurements or medical prescriptions. See CHANGELOG-v15.28.txt, QA-REPORT-v15.28.txt, data/FOOD-DATA-SOURCES.txt and EXERCISE-LIBRARY-LICENSE-CC0-1.0.txt for details and limitations.


Version 15.29 update — Progress Edit / Save / Delete + Before / After Management
- Before and After progress photo slots can each be added, changed, edited, replaced and deleted.
- Selected photos now show a preview with date, photo role and note fields before Save Photo / Cancel.
- Before / After weight and body-measurement comparisons are shown from the earliest and latest dated records.
- Weight, measurements, workout history and goals have record-level Edit / Save / Cancel / Delete controls.
- Profile height/current weight can be edited and saved with validation.
- Water Intake and daily water target can be changed and saved; Reset requires confirmation.
- Meal Progress links to the Diet Plan where meal completion can be changed.
- Male Blue and Female Pink themes and existing app sections are retained.
- See CHANGELOG-v15.29.txt and QA-REPORT-v15.29.txt for details and test limitations.

Version 15.30 Progress Photo Source Picker:
- Add / Change Before and After Photo now offers Take Photo (Camera) or Choose from Gallery.
- Edit Details > Replace Image offers the same Camera / Gallery options.
- Camera capture is requested with capture="environment"; Gallery uses a separate image picker input.
- Selected photos still go through Preview, Date, Photo Type, Note, Save Photo or Cancel.
- Actual camera/gallery launch behavior must be validated in AppMint on the target Android device.

============================================================
VERSION 15.31 — ALARM CENTER (BLUE MALE / PINK FEMALE)
============================================================

Alarm Center is available from Home > Quick Access > Alarm.
It includes Alarm Home, Add/Edit Alarm, repeat-day selection, purpose,
sound choices, uploaded audio preview, assistant voice preview, snooze,
gradual-volume option, vibration option, auto-stop, skip-next, ringing
screen, dismiss/snooze/skip actions, Alarm History, Settings and optional
workout/water/meal/bedtime reminder toggles.

The same Alarm screens use Electric Blue for Male profiles and Pink for
Female profiles. The ringing screen also uses separate 1080x1920 male and
female gym artwork. The 10 source Full-HD Alarm UI reference screens are
kept in assets/alarm/reference/.

Alarms and history are stored locally. The HTML/WebView version can check
alarms while the app is running and use Web Audio, Web Notifications and
vibration where available. Reliable ringing after the app is fully closed
requires native Android alarm scheduling support and any required Android
permissions; this must be verified in the AppMint APK on the device.


============================================================
VERSION 15.32 — APPMINT ALARM CSS RENDERING FIX
============================================================

Fixed the Alarm Center CSS placement from v15.31. The entire Alarm
stylesheet is now inside a dedicated <style> element in the document
head, so CSS rules are not rendered as visible page text in AppMint.
Male Blue and Female Pink themes, alarm screens, images, actions and
local storage behavior are retained.

This is still an AppMint Web / HTML project. Native Android AlarmManager,
closed-app scheduling, GitHub integration and backend services are not
included in this release.

See CHANGELOG-v15.32.txt and QA-REPORT-v15.32.txt.

Gym Assistant v15.34 — Workout Player refresh
- The guided workout player now follows the supplied reference layout with demo video, exercise and target-muscle labels, How to Perform instructions, reps/sets/timer display, progress, rest controls and next/skip actions.
- Male player theme is blue; Female player theme is pink.
- Rep-based lifts use reps + sets + elapsed set time. Timed mobility/recovery/carry movements use exercise-specific countdowns and side-switch behavior where needed.
- The bundled demo video duration is not treated as the exercise duration.
- Import this ZIP into AppMint as a Web / HTML project. The index.html file is at the ZIP root.

LATEST v15.34 — Reference-Style Guided Workout Player
- Import as a Web / HTML project in AppMint.
- Set Complete confirms one full rep-based set after the user performs the displayed reps; no automatic rep sensor is claimed.
- Timed mobility/recovery movements use countdowns; normal resistance movements use reps, sets and rest.
