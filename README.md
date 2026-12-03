# Diet & Exercise: a home workout guide

A small website I use on my iPhone during workouts. It shows today's session, plays a short silent demo of each exercise, counts rounds, times the rest, and works with no internet once it's on the phone.

It is plain HTML, CSS and JavaScript: no framework, no build step and no server code. All the workout content lives in one file, `exercises.json`.

**Live:** <https://roshanoscarsah.github.io/diet-and-exercise/>

Alongside it, `app/` holds a Flutter iPhone app for logging each day. See [The logbook app](#the-logbook-app).

## What it does

- **Today first.** The home page opens on today's session, picked from the weekday.
- **Two strength circuits** (A and B) for one 7 kg dumbbell, with 60 s rest between rounds.
- **Run and walk days** show their blocks, for example 15 min walk, 30 min run, 15 min walk.
- **Each exercise shows:**
  - a demo clip that plays muted and loops, with no controls;
  - the reps or time;
  - three form cues;
  - a link to its MuscleWiki form guide;
  - a large **Done** tick.
- **Hold timer.** Held exercises, such as the plank and the side plank, get their own timer:
  - **Start** counts down from the exercise's time.
  - **Stop** pauses it, and **Start** carries on from where it stopped.
  - **Reset** puts it back to full.
  - At zero it chimes. Finishing a round resets it.
- **The round flow:**
  - Ticking Done takes you to the next exercise.
  - After the last one, it takes you to the rounds panel.
  - Tapping **+** logs the round, clears the ticks and starts the rest timer.
- **Rest timer.** It counts down 60 s, then chimes. Android phones also vibrate; iPhone doesn't let websites vibrate. When you scroll away from the timer, a small floating countdown stays on screen.
- **Screen stays on.** During a strength session the screen doesn't lock, so it won't go dark mid-plank. Run and walk days don't do this.
- **Numbered weeks.** Each session shows which week of the plan it is in, such as *Week 1*. A list at the bottom shows the current week, headed *The first week* for now. Tap any day to see its session.
- **A plan that can grow.** Later weeks can change the reps, times or schedule in `exercises.json` without touching the code. See [Weeks](#weeks).
- **Daily reset.** Ticks, rounds and the timer are saved on the phone and clear on a new day.
- **Installable and offline.** Add it to the Home Screen and it opens full screen like an app. It keeps a full copy on the phone, clips included, so it works with no connection.

## The first week

| Day | Session |
|---|---|
| Mon, Wed, Fri | Strength, alternating A and B |
| Tue, Thu, Sat | Run block: 15 min walk, 30 min run, 15 min walk |
| Sun | Easy walk, 45–60 min |

| Strength A | Strength B |
|---|---|
| Goblet squat, 15 reps | Reverse lunge, dumbbell in one hand, 12 per leg |
| Push-ups, stop 2 reps before failure | One-arm row, 12 per side |
| One-arm overhead press, 12 per side | Romanian deadlift, both hands on the dumbbell, 15 reps |
| Plank, 45 s | Side plank, 30 s per side |
| Concentration curl, 12 per arm (finisher) | Concentration curl, 12 per arm (finisher) |

Strength days alternate across the whole calendar, not just within a week, so one week runs A, B, A and the next runs B, A, B. The count starts at `startDate` in `exercises.json`, which gets the first session in `strengthOrder` (Strength A). To swap which workout comes up today, move that date to the previous or next strength day.

## Weeks

The plan is counted in weeks, Monday to Sunday.

- **Week 1** is the week that contains `startDate` (2 December 2026), so it runs from 30 November to 6 December. The weeks after it are numbered 2, 3, 4 and so on.
- **The `weeks` list** in `exercises.json` is where later weeks change the plan. Each entry names its week number and what changes:

  ```json
  "weeks": [
    { "week": 1, "name": "The first week" },
    { "week": 3, "exercises": { "plank": { "dose": "60 s", "timer": 60 } } },
    { "week": 5, "exercises": { "goblet-squat": { "dose": "20 reps" } } }
  ]
  ```

  In this example the plank goes up to 60 s from week 3, and the squats go up to 20 reps from week 5.
- **Changes carry forward.** A change stays until a later week changes it again, so the week-3 plank above stays at 60 s in weeks 4, 5 and after.
- **What a week can change:**
  - `exercises`: any field of an exercise, such as `dose`, `timer` or `cues`. Only the fields you list change; the rest stay as they are.
  - `schedule`: a whole new weekly schedule, written the same way as the main `schedule`.
  - `name`: a heading for the week list. It applies to that week only. Weeks without one are headed *Week 4* and so on.
- **Weeks with no entry** use the plan as it stands after the last change.

Changing `startDate` renumbers every week, so set it once and leave it.

## How a strength session goes

1. Open the app. It shows today's circuit.
2. Do the first exercise along with its clip, then tap **Done**. The page moves to the next exercise.
3. For the plank, tap **Start** on its timer as you get into position. Tap **Stop** if you need a break, then **Start** to carry on. It chimes at zero.
4. After the fifth exercise, the page moves to the rounds panel. The **+** button lights up.
5. Tap **+**. The round is counted, the ticks and the plank timer reset, and the 60 s rest starts.
6. Tap **Back to the first exercise**. A floating countdown follows you.
7. When the rest ends, the phone chimes. Start the next round.

## Put it on your phone

**iPhone (Safari):** open the site, tap **Share**, then **Add to Home Screen**. In iOS 26, Share is inside the menu button beside the address, and Add to Home Screen is under **View More**. Leave **Open as Web App** on. The icon is a dumbbell named **Workout**.

**Android (Chrome):** open the site, then choose **Install app** or **Add to Home screen** from the menu.

Then **open it once from the Home Screen while you're online.** A Home Screen app keeps its own storage, separate from the browser's, so it downloads its own offline copy on that first launch. The footer shows the progress, then **✓ Saved on this phone: works offline, videos included.**

The Home Screen app and the browser also keep separate ticks and rounds.

## How offline works

`sw.js` is a service worker. It is a small script the browser keeps running for the site, and it can answer the site's requests from a copy saved on the phone.

- **What's saved:**
  - the page, styles, script, icons and `exercises.json`;
  - every clip listed in `exercises.json`;
  - the Lora font.

  That's about 5.5 MB.
- **When it saves:** each time the page opens, it asks the worker to download anything still missing. A new exercise's clip is therefore saved the next time you open the app online.
- **Fresh content first:** the page, script, styles and `exercises.json` come from the network when there is one, so edits show up on the next open. The saved copy is used when there's no connection, or when the network takes more than 4 seconds.
- **Clips and font:** these always come from the saved copy once it exists. iPhone Safari asks for video in byte ranges, and the worker answers those from the saved file. Without that, clips wouldn't play offline.
- **Replacing a clip under the same file name:** change `CACHE` at the top of `sw.js` (for example `v1` to `v2`). Phones then fetch the new clip instead of keeping the old one. Renaming the file works too.
- **Keeping the copy:**
  - The app asks the browser to keep the copy even when storage runs low.
  - Safari may still clear a website's data after a few weeks without a visit. A Home Screen app is not cleared that way, which is one more reason to install it.

Service workers only run on `https://` sites and on `localhost`. A plain `http://` address on your local network shows the site, but without offline support.

## The logbook app

`app/` is a Flutter iOS app, **Diet & Exercise**: a personal logbook for training and food, with the website's in-workout guide built in. The day gets logged, checked against the rules and copied out for the coach. It is for one person on one iPhone, with no account and no server.

### Phases

| Phase | What | State |
|---|---|---|
| 1 | Daily check-in, rule checks, coach exports, backup and restore | Built |
| 2 | Charts, streaks, personal bests, progress photos | Built |
| 3 | Apple Health, read only: steps, exercise minutes, Move, sleep, weight | Built |
| 4 | The website's in-workout guide moved into the app | Built |

### The daily check-in

One screen per day, today first. Arrows step back through earlier days. Every tap saves at once; there is no Save button.

- **Session.** The plan's session for the day, from the same `exercises.json` the website reads, so both agree on A/B and week numbers.
  - A circuit shows one cell per round for each exercise. An empty cell shows last time's number faintly: one tap takes it, and a tap on a filled cell opens a keypad.
  - **Last time: 7, 6, 5** in rust under each exercise is the number to beat.
  - Effort per exercise: Easy, About right or Hit failure.
  - Runs and walks have a single **Mark done**. **Change** logs a different session.
- **Start workout** (today's circuit only) opens the [workout screen](#the-workout-screen).
- **Body.** Morning weight (one decimal), waist (weekly), and the Watch's Move calories. With [Apple Health](#apple-health) connected, these fill in by themselves and say "from Health"; a typed value always wins. Waist ÷ height is shown against the three bands, with the centimetres to the next one. Height comes from the first-launch screen, never from the repository.
- **Steps and exercise minutes** from Apple Health, when connected. Pull down to read Health again.
- **Sleep.** Bed and wake times, or Health's night; hours are worked out. **Same as the night before** fills both.
- **Food.** Quick-add chips with protein and calories. Tapping adds; the eaten list removes. Protein and calories stay large at the top against 120 g and 1,800 kcal. A free-text box takes anything else. **Edit chips** adds, changes, hides and reorders them.
- **Diet.** Three yes/no answers: half rice, anything deep-fried, ate out or drank.
- **Note.**
- **Missed sessions.** On the first launch after a scheduled session with no entry, the app asks once: skipped, or did it and forgot to log; then why: travel, work, tired, unwell, no reason.
- **Rules.** Plain ✓ or ✗ per rule, never a score: protein (with the gap), calories, deficit, scheduled session, sleep, and half rice · no fried · no eating out. A rule with nothing logged shows –. Today's session shows – until it's done.

- **New best.** Under each exercise, **Best: 15** in grey, or **New best: 16 (was 15)** in rust once a round beats it.
- The header has **Week** (the schedule), **Progress** and **Settings**.

### The workout screen

The website's guide, in the app. One exercise per page, swipe or **Next**:

- The silent demo clip loops (tap to pause). It never stops music playing in another app.
- Held exercises (plank, side plank) have a timer: **Start**, **Stop**, **Reset**. At zero it chimes and buzzes, or only buzzes on silent.
- The round's cells, the same as the check-in: what's logged here is the check-in. The cell for the round you're on is outlined.
- The cues.
- At the bottom: the round you're on, **Rest 60 s**, and on the last exercise **Round done**, which counts the round, starts the rest and goes back to the first exercise. After the last round it says **Finish**.
- Rest and hold timers run against the clock, so they stay right if the phone locks. The screen stays on while the workout screen is open.

### The week

The Monday-to-Sunday schedule: each day's session with ✓ done, ½ part done, ✗ missed, or nothing for rest and days to come. A different session logged instead is noted. Tap a day to open its check-in.

### Progress

- **Weight and waist** as 7-day averages: each point averages the 7 days ending on it, and a week with no measurement leaves a gap. The waist chart shows the three WHtR bands.
- **Sessions** per week for the last 8 weeks, and the current streak of scheduled sessions done in a row.
- **Personal bests** for each exercise, with the day set and what it beat; **NEW** for a week.
- **Progress photos**: front, side and back, asked for every 30 days (`photoEveryDays` in targets.json; **Remind me tomorrow** snoozes). Each angle is shown side by side with last month's set, with the date and that day's weight on the photo. Long-press a photo to delete it.
  - Photos are files in the app's private folder, named `YYYY-MM-DD_front.jpg`. They are never uploaded, never in the clipboard export or the JSON backup, and left out of the phone's iCloud backup. **Export everything** copies them into its folder; that is the only copy made.

### Apple Health

Settings › Apple Health › **Connect Apple Health** asks iOS for read access to steps, active energy (Move), exercise minutes, sleep and weight. The app never writes to Health.

- Health values go in their own columns, so exports, rules and backups work from the database alone. A typed value is never overwritten and always wins.
- Weight is the day's first weighing. The night's sleep is the first falling asleep to the last waking between 6 PM the evening before and 2 PM, so naps don't count.
- iOS never tells an app what was allowed. If access is refused, nothing comes back and the app works as before. Turn types on again in the Health app: your profile › Apps › Diet & Exercise.

#### The deficit

```text
deficit = resting energy + Move × factor − calories eaten
resting energy = 10 × weight + 6.25 × height − 5 × age + 5   (men; −161 for women)
```

Resting energy is Mifflin–St Jeor from the latest weight (typed, else Health's). Apple Watch active calories run 20–40 % high, so only part of Move counts: 0.75 by default. Settings shows that factor with that explanation and lets you change it.

### Coach exports

At the foot of the check-in:

- **Copy this day** copies the CHECK-IN block below.
- **Copy the last 7 days** copies seven of them, oldest first, with a blank line between.
- **Copy the weekly review** copies the 7-day summary.

The CHECK-IN format is fixed, because a coach parses it:

```text
CHECK-IN 2026-12-04
Weight 70.4 kg · Waist 96.0 cm (WHtR 0.571)
Sleep 23:00–06:30 (7.5 h)
Session: Strength B — 3 rounds
  Reverse lunge 12/12/12
  One-arm row 12/12/12
  Romanian deadlift 15/15/15
  Side plank 30/30/30 s
  Concentration curl 12/12/10
Effort: lunge right · row easy · RDL right · side plank failure · curl right
Protein 118 g · Calories 1,790 (target 120 / 1,800)
Deficit ~430 kcal
Half rice ✓ · Fried ✗ · Ate out ✗
Steps 9,120 · Exercise 74 min · Move 640 kcal
Food: scoop+banana; green tea+chana; veg khana half rice+2 eggs; fruit+tea;
  2 eggs; chicken khana half rice
Missed: Tue run — skipped, travel
Notes: knee felt fine
```

- A line with no data is left out, never printed empty.
- Steps and exercise minutes appear from phase 3. Until then that line reads `Move 640 kcal` alone.
- Exercise names and the short names on the Effort line come from each exercise's `log` field in `exercises.json`.
- **Food** uses each chip's short name. Chips tapped within 30 minutes of the one before form one meal, joined with `+`. The free-text box follows, split at semicolons and line breaks. The line wraps at 80 characters, only between items, and continues with two spaces.
- **Deficit** is rounded to the nearest 10.
- **Missed** lines appear on the day the question was answered.

The weekly review gives the 7-day weight average and its change from the week before, the latest waist with WHtR, sessions completed against scheduled, average protein, days on target per rule, the longest gap between sessions, personal bests, and missed sessions.

### Backup and restore

Backups go to **iCloud Drive › Diet & Exercise**, visible in the Files app, so they survive a reinstall or a lost phone. If iCloud Drive is off, they go to **On My iPhone › Diet & Exercise** and the Backup screen says so.

- **Export backup** writes `diet-and-exercise-backup-YYYY-MM-DD.json`.
- **Export everything** writes a `diet-and-exercise-everything-YYYY-MM-DD` folder holding that JSON and a `photos` folder, which fills up in phase 2.
- **Automatic backups.** On each launch, if anything changed since the last one, the app writes `Automatic/diet-and-exercise-auto-<date>-<time>.json` and keeps the newest seven. A failure doesn't stop the app; the Backup screen shows it.
- **Reminder.** With no export for 14 days, the app asks once: **Export now** or **Remind me tomorrow**.
- **Import.**
  1. Choose a file in Files, or one of the listed backups.
  2. The file is checked completely first. A rejected file says exactly why: not JSON, not a backup, made by a newer app, a record missing against the manifest's counts, or a field with the wrong type, named by its path such as `dayLogs[3].weightKg`.
  3. A preview shows what it holds, for example *412 records, 2 Dec 2026 – 14 Mar 2027, schema v3 → will upgrade to v5.* Nothing has been written yet.
  4. **Merge** keeps both, and where the same record is in both, the one changed later wins. **Replace** deletes everything here first and asks before doing it.
  5. Before writing, the app saves a snapshot to `Before import/`. **Undo the last import** restores it.

#### The backup file

Pretty-printed JSON, readable as it is:

```json
{
  "manifest": {
    "format": "diet-and-exercise-backup",
    "appVersion": "1.0.0+1",
    "schemaVersion": 2,
    "exportedAt": "2026-12-04T15:00:00.000Z",
    "recordCounts": { "dayLogs": 2, "sessionLogs": 2, "exerciseLogs": 2, "foodItems": 13, "foodEntries": 2, "missedSessions": 1, "settings": 5 },
    "dateRange": { "from": "2026-12-01", "to": "2026-12-04" },
    "dataHash": "f0d7…"
  },
  "dayLogs": [ { "date": "2026-12-02", "weightKg": 80.5, "bedTime": "22:45", "wakeTime": "06:15", "health": { "steps": 9120, "moveKcal": 640, "readAt": "2026-12-02T16:00:00.000Z" }, "…": "…", "updatedAt": "2026-12-04T08:00:00.000Z" } ],
  "sessionLogs": [ { "id": "…", "date": "2026-12-02", "sessionId": "strength-a", "rounds": 2, "done": false, "exercises": [ { "exerciseId": "push-up", "reps": [7, 6], "effort": "failure" } ] } ],
  "foodItems": [ … ],
  "foodEntries": [ … ],
  "missedSessions": [ … ],
  "settings": [ { "key": "heightCm", "value": 175 } ]
}
```

- Dates are `YYYY-MM-DD`; times of day are `HH:MM`; timestamps are UTC ISO 8601.
- A session's exercises sit inside it.
- Fields with no value are left out.
- `dataHash` is a SHA-256 of the records. The app uses it to tell whether anything changed since the last automatic backup.
- `health` holds what was read from Apple Health, apart from what was typed. Schema v1 backups have none and still import.
- `test/fixtures/backups/backup_v2.json` is a full example, with made-up numbers.

### Schema changes and migrations

The data is irreplaceable and the app will change often, so every schema change follows these rules:

1. Bump `schemaVersion` in `lib/data/database.dart` and `currentSchemaVersion` in `lib/data/migrations.dart` together. A test checks they match.
2. Add the step to `migrationSteps`. The runner applies each step in order and records it in the `schema_migrations` ledger, which Settings lists.
3. **Never drop or rename a column or table.** Add the new one, copy the data across, and stop reading the old one. A test compares the schema dumps and fails if anything disappears.
4. Dump the schema: `fvm dart run drift_dev make-migrations`.
5. If backup files change shape, add an upgrader to `lib/backup/backup_upgraders.dart`, so older backups still import.
6. Add the fixture for the new version: `WRITE_FIXTURE=1 fvm flutter test test/data/migration_test.dart`. Keep every older fixture: a test imports each one into the current schema.

A backup from a newer app is refused with a message to update, never half-read.

### Targets

`app/assets/targets.json` holds every rule target in one place: protein, calories, the calorie ceiling, deficit, sleep, the Move factor, the waist-to-height bands, the reminder interval and how many automatic backups to keep. Change a number there and rebuild; no code changes.

### `exercises.json` fields the app reads

The website ignores these:

- **`log`** on each exercise:
  - `name` is the name in the export, for example `Reverse lunge`.
  - `short` is the name on the Effort line, for example `lunge`.
  - `target` is the number an empty cell offers the first time, before there is a last time. Push-ups have none, because they go near failure.
- **`rounds`** on each circuit is the planned number of rounds.

`app/assets/exercises.json` is a symbolic link to the file at the repository root, so there is only one copy.

### Why Drift

The app stores its data in SQLite through [Drift](https://drift.simonbinder.eu):

- **Migrations are first-class.** Drift has a migration API, `drift_dev` writes a schema dump for each version, and those dumps let tests prove a column was never dropped. The backup rules above depend on this.
- **Typed queries, checked when the code is generated.** A misspelt column fails the build, not the phone.
- **Real SQL underneath.** Merge-by-newest, the cascade from a session to its exercises, and the uniqueness of a day's session are plain SQL constraints and transactions.
- **Tests run against an in-memory database** with the same schema, so the repository tests exercise the real queries.

Isar and Hive were the alternatives. Isar's maintenance has stalled, and neither has schema dumps to test migrations against. sqflite alone would mean hand-written SQL and no generated types.

### Code layout

Cubits and repositories, no domain layer. Each cubit has sealed states.

| Folder | What |
|---|---|
| `lib/core/` | `Day` (a calendar date), the clock, number and date formats |
| `lib/content/` | Reads `exercises.json` (weeks, A/B rotation) and `targets.json` |
| `lib/data/` | The Drift database, migrations, and the repositories: logs, foods, settings, backups, photos, Apple Health |
| `lib/backup/` | The backup file format, its validation and upgraders, and where backups go |
| `lib/logic/` | Plain functions: rules, deficit, WHtR, sleep, streaks, gaps, personal bests, the exports |
| `lib/features/` | Screens and their cubits: check-in, workout, week, progress, photos, settings, food chips, backup, first launch |
| `lib/ui/` | The theme (the website's paper, ink and rust, Lora) and shared widgets: keypad, time wheel, rows |
| `ios/Runner/AppDelegate.swift` | Finds the iCloud Drive folder for backups, keeps photos out of device backups, plays the timer chime |
| `design/app-icon.svg` | The app icon. `tool/make_icon.sh` renders every iOS size from it |

### Run it

It needs Xcode, [fvm](https://fvm.app) and an Apple ID signed in to Xcode. The Flutter version is pinned in `app/.fvmrc`.

```bash
cd app && fvm install && fvm flutter pub get
```

In the simulator:

```bash
fvm flutter run -d "iPhone 17 Pro"
```

On the iPhone, connected by cable or on the same Wi-Fi, in release mode so it opens without the Mac:

```bash
fvm flutter run --release -d <iphone-name>
```

The first device build registers the app's ID, its iCloud container and HealthKit with your Apple team. If Xcode asks, open `ios/Runner.xcworkspace`, choose your team under **Signing & Capabilities**, and build once from there. A free Apple account's install expires after 7 days; a paid developer account's lasts a year.

### Test it

```bash
cd app && fvm flutter analyze && fvm flutter test
```

The tests cover:

- **Plan:** week numbering, the A/B rotation over months, schedule changes and overrides.
- **Exports:** the CHECK-IN block matched character for character against the example above, both from values and built from a real database; omitted lines; Food wrapping and meal grouping; the weekly review.
- **Rules and maths:** each rule, the deficit (71 kg, 168 cm, 30, male gives 1,615 kcal resting), WHtR bands, sleep across midnight.
- **History:** streaks, gaps, personal bests, missed days.
- **Backup:** the manifest, round trip, merge and replace, undo, every rejection message, automatic backups keeping seven, the reminder.
- **Migrations:** version numbers agree, every version has a dump and a fixture, no column is ever dropped, and every fixture still imports.
- **Cubits:** a check-in tap updating totals, rules and export; backup errors always shown.
- **Progress:** 7-day averages and gaps, sessions per week, bests, when photos are due and which set to compare.
- **Apple Health:** nothing read until connected, a typed value always wins, failed or empty reads change nothing, unchanged values aren't rewritten; sleep and weight picked from Health's samples.
- **Photos:** save, replace, delete, kept out of device backups, copied by Export everything and never in the JSON.
- **Screens:** the workout screen's hold timer, rest timer and rounds; the week's statuses; the progress view.
- **Timers:** counting against the clock, pause, reset, firing once.

### Privacy

Body data never goes in this repository, which is public. Height, age and every logged number stay on the phone and in your own iCloud backups. Progress photos stay on the phone only. The fixture and test data are made up.

## Files

| File | What it is |
|---|---|
| `index.html` | The page shell, plus the tags that make it installable |
| `styles.css` | The look: cream paper, dark ink, rust accents, Lora |
| `app.js` | Works out the week and today's session, and draws it. Saves progress, runs the timers and the demo clips, keeps the screen on, and shows the offline status. |
| `exercises.json` | **All the workout content.** Edit this one. |
| `sw.js` | The service worker that keeps the offline copy |
| `manifest.json` | The app's name, icon and colours for the Home Screen |
| `icons/` | The dumbbell icon: `icon.svg` is the source, and the PNGs are made from it |
| `videos/` | The nine demo clips: MP4, 720p, no sound, 5.3 MB in all |
| `app/` | The Flutter logbook app. See [The logbook app](#the-logbook-app). |
| `_config.yml` | Keeps `app/` out of the GitHub Pages site |

### Inside `app.js`

The file is one script in sections, top to bottom:

1. **Dates.** Uses the phone's local time.
2. **Weeks of the plan.** Works out a day's week number from `startDate`, then builds that week's plan by applying the `weeks` entries up to it in order.
3. **Which session falls on a day.** That week's schedule, plus the A/B rotation counted from `startDate`.
4. **Saved progress.** Stored in `localStorage` under `diet-and-exercise:progress:v1` as `{ date, sessions: { id: { done, rounds } }, restEndsAt }`. When the date no longer matches today, it starts fresh.
5. **Rendering.** Builds the session, its exercises (with that week's changes), the hold timers, the rounds panel and the week list.
6. **Interaction.**
   - The Done ticks and the move to the next exercise.
   - The round counter: **+** clears the ticks, resets the hold timers and starts the rest.
   - Marking **+** once every exercise is done.
7. **Demo clips.**
   - A clip downloads only when it scrolls near the screen.
   - It plays muted and inline, and pauses off screen.
   - If the phone blocks autoplay (Low Power Mode), it shows **Tap to play**.
8. **Hold timers.** Start, Stop and Reset for exercises with a `timer`. They measure against the clock, so they stay right if the phone is slow to redraw. They aren't saved, so a reload sets them back to full.
9. **Rest timer.**
   - It stores the time the rest ends, so a locked screen or a reload doesn't lose it.
   - The chime uses Web Audio, unlocked by your tap, because iPhone only allows sound after one.
10. **Floating countdown.** Shown only while resting and while the real timer is off screen.
11. **Keeping the screen on.** Uses the Screen Wake Lock API on strength days, and asks again when you come back to the app.
12. **Offline copy.** Registers `sw.js`, shows saving progress in the footer, and shows the "Add to Home Screen" hint in the browser only.

## Editing the workouts

Everything lives in `exercises.json`:

These edits change the plan from the start. To change it from a later week on, put the change in `weeks` instead (see [Weeks](#weeks)).

- **Change reps or time:** edit an exercise's `dose`, for example `"dose": "15 reps"`.
- **Give an exercise a hold timer:** add `"timer"` with its length in seconds, for example `"timer": 45`. Keep `dose` in step, since `dose` is the text shown and `timer` is what the timer counts.
- **Change form cues:** edit its `cues` list.
- **Add an exercise:** add an entry under `exercises` with a new id, then add that id to a session's `exercises` list:

  ```json
  "glute-bridge": {
    "name": "Glute bridge",
    "dose": "15 reps",
    "cues": ["…", "…", "…"],
    "musclewiki": "https://musclewiki.com/exercise/…",
    "video": { "src": "videos/glute-bridge.mp4", "credit": "MuscleWiki" }
  }
  ```

  Put the clip at that path in `videos/`. It is saved for offline use automatically. Leave `video` out and the exercise shows only its MuscleWiki link.
- **Mark a finisher:** add `"finisher": true` and the exercise gets a small *Finisher* tag.
- **Change the rest time:** `restSeconds`.
- **Change the weekly plan:** `schedule` maps each weekday to `strength`, `run`, `walk` or a session id such as `strength-a`.
- **Change the A/B order:** `strengthOrder` lists the sessions that `strength` days rotate through.
- **Change a run or walk:** edit the session's `blocks`, for example `{ "label": "Run", "duration": "30 min" }`.

## Demo videos

The clips are MuscleWiki's, kept in this repository's `videos/` folder.

- **The terms:** I checked [MuscleWiki's terms](https://musclewiki.com/terms) on 2 December 2026. Videos may be shared for non-profit use, with MuscleWiki branding and a link back. Their image files may not be reused.
- **How this site follows them:**
  - Each clip keeps MuscleWiki's watermark.
  - Every caption credits MuscleWiki and links to the exercise's page.
  - The footer credits them too.
  - The site is non-profit.
- **Why the clips are copied here:** MuscleWiki's video server refuses requests from other websites (`403 Forbidden`), so the clips can't be loaded from their site.

Two clips are close matches, not exact ones:

- **Reverse lunge:** the demonstrator holds a dumbbell in each hand. Hold your one dumbbell on the side of the leg that steps back.
- **Romanian deadlift:** the demonstrator holds a kettlebell in both hands. Hold your dumbbell vertically by its head in the same way.

To swap in a different clip, save it as an MP4 in `videos/` and point the exercise's `video.src` at it. To keep files small, convert it to 720p with no sound first:

```bash
ffmpeg -i input.mp4 -map 0:v:0 -vf scale=-2:720 -c:v libx264 -crf 26 -preset slow -an -dn -movflags +faststart videos/name.mp4
```

## The icon

`icons/icon.svg` is the source. To redraw the PNGs after changing it, run this in `icons/` (it needs `rsvg-convert`, from `brew install librsvg`):

```bash
rsvg-convert -w 512 -h 512 icon.svg -o icon-512.png
```

```bash
rsvg-convert -w 192 -h 192 icon.svg -o icon-192.png
```

```bash
rsvg-convert -w 180 -h 180 icon.svg -o apple-touch-icon.png
```

```bash
rsvg-convert -w 32 -h 32 icon.svg -o favicon-32.png
```

The dumbbell sits inside the middle 80 % of the square, so Android can crop the icon to a circle without cutting it.

## Run it locally

The page loads `exercises.json` with `fetch`, so open it through a local web server, not by double-clicking `index.html`:

```bash
python3 -m http.server 8000
```

Then open <http://localhost:8000>. Offline support works on `localhost`.

## Hosting

The site is only static files, so any web host works. Upload the whole folder and keep its structure. Every path in it is relative, so it works at a domain's root or in a subfolder. Offline support and installing need **HTTPS**.

### GitHub Pages (where it is now)

1. Push to a public GitHub repository.
2. On GitHub, open **Settings → Pages**.
3. Set **Source** to **Deploy from a branch**, choose `main` and `/ (root)`, then **Save**.

The site appears at `https://<username>.github.io/<repository>/`. Each push to `main` redeploys it.

### cPanel

1. In **File Manager**, or over FTP, upload all the files into the document root of a domain or subdomain, for example `public_html/workout/`.
2. Turn on HTTPS for that domain with cPanel's **SSL/TLS Status** (AutoSSL).

To update the site, upload the changed files. Phones pick up the changes the next time they open it online.

## Privacy

There are no accounts and no analytics. Progress stays in the phone's own storage. The only outside request is to Google Fonts for Lora, and the offline copy saves that too.

## Credits

- **Demonstration clips and form guides:** © [MuscleWiki](https://musclewiki.com), shared with credit for non-profit use.
- **Typeface:** [Lora](https://fonts.google.com/specimen/Lora) by Cyreal, under the SIL Open Font License.
