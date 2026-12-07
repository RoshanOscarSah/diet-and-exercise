# Diet & Exercise

A personal iPhone app for workouts and daily logging, built with Flutter in `app/`. It shows today's session with a silent demo clip of each exercise, rest and hold timers, and logs training, food, sleep and weight for the coach.

The workout content lives at the top of the repository: `exercises.json` holds the plan and `videos/` the demo clips. The app bundles both through symlinks in `app/assets/`.

Until 3 December 2026 this repository also served a website version of the guide on GitHub Pages. It was retired once the guide moved into the app. Its code is in git history: check out commit `0b1426a` to see it.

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

## The app

`app/` is a Flutter iOS app, **Diet & Exercise**: a personal logbook for training and food, with the in-workout guide built in. The day gets logged, checked against the rules and copied out for the coach. It is for one person on one iPhone, with no account and no server.

### Phases

| Phase | What | State |
|---|---|---|
| 1 | Daily check-in, rule checks, coach exports, backup and restore | Built |
| 2 | Charts, streaks, personal bests, progress photos | Built |
| 3 | Apple Health, read only: steps, exercise minutes, Move, sleep, weight | Built |
| 4 | The website's in-workout guide moved into the app | Built |

### The daily check-in

One screen per day, today first. Arrows step back through earlier days. Every tap saves at once; there is no Save button.

- **Session.** The plan's session for the day, from `exercises.json`, with A/B and week numbers worked out as described in [Weeks](#weeks).
  - A circuit shows one cell per round for each exercise. An empty cell shows last time's number faintly (or the target): one tap takes it, and a tap on a filled cell opens a keypad.
  - A round counted done is logged whole. When the count goes up, by **+**, by **Round done**, or by typing into a later round, every empty cell in the counted rounds saves the number it shows. Change any of them with a tap. **−** takes the last round off and clears its cells, typed or not. Circuits logged before this rule (4 Dec 2026) are filled in the same way once, the first time the app opens after the update; what was typed stays.
  - **Last time: 7, 6, 5** in rust under each exercise is the number to beat.
  - Effort per exercise: Easy, About right or Hit failure.
  - Runs and walks have a single **Mark done**. **Change** logs a different session.
- **Start workout** (today's circuit only) opens the [workout screen](#the-workout-screen).
- **Body.** Morning weight (one decimal), waist (weekly), and the Watch's Move calories. With [Apple Health](#apple-health) connected, these fill in by themselves and say "from Health"; a typed value always wins. Waist ÷ height is shown against the three bands, with the centimetres to the next one. Height comes from the first-launch screen, never from the repository.
- **Steps and exercise minutes** from Apple Health, when connected. Pull down to read Health again.
- **Sleep.** Bed and wake times, or Health's night; hours are worked out. **Same as the night before** fills both.
- **Food.** Quick-add chips with protein and calories. Tapping adds; the eaten list removes. Protein and calories stay large at the top against 120 g and 1,800 kcal. **Edit chips** adds, changes, hides and reorders them, and sets each one green or red.
  - The chips cover what is usually eaten here: khaja sets, khana, momo, curries, chiya, milk, dahi, fruit, and the outside food too. Each serving's numbers are an estimate; change any of them in Edit chips. New chips added in an update reach an existing install at its next launch, after the chips it has; hidden or changed chips are left as they are.
  - Each chip is **green** (fits the plan) or **red** (fried, sweet, sugary drinks, packet snacks, alcohol). Only green chips are listed. Red food shows only when searched for, so it is never one tap away, but it is still logged honestly, with a red dot and border in the eaten list.
  - The search box filters the chips as you type, by any word in the name ("coke", "kurkure", "kfc"). Every word has to match. A chip found by search clears the search when tapped.
  - Anything else is typed (dictation works) and added with **Add**, which asks for its protein, then its calories, on the keypad. A best guess is fine.
  - Left empty, a number stays unknown. The item shows **no numbers** in rust, the totals show **+?** with what is missing, and protein, calories and deficit read *incomplete*. Unknown food is never counted as zero. Tap the item to add its numbers later.
- **Diet.** Three yes/no answers: half rice, anything deep-fried, ate out or drank.
- **Note.**
- **Missed sessions.** On the first launch after a scheduled session with no entry, the app asks once: skipped, did it and forgot to log, or did something else.
  - Skipped and forgotten ask why: travel, work, tired, unwell, no reason.
  - Something else asks what was done instead, such as *5-hour hike*. That day then counts as trained, not missed.
  - A past day with nothing logged shows the answer under its session, with **Change**, or **Say what happened** if there is none yet.
- **Rules.** Plain ✓ or ✗ per rule, never a score: protein (with the gap), calories, deficit, scheduled session, sleep, and half rice · no fried · no eating out.
  - A rule with nothing logged shows –. Today's session shows – until it's done.
  - A food rule also shows – while some food has no numbers, unless what is known already decides it: *at least 130 g*, or *at least 150 kcal over*.
  - A session replaced by something else shows ↺ and what was done.

- **New best.** Under each exercise, **Best: 15** in grey, or **New best: 16 (was 15)** in rust once a round beats it.
- The header has **Week** (the schedule), **Progress** and **Settings**.

### The workout screen

One exercise per page, swipe or **Next**:

- The silent demo clip loops (tap to pause). It never stops music playing in another app.
- Held exercises (plank, side plank) have a timer: **Start**, **Stop**, **Reset**. At zero it chimes and buzzes, or only buzzes on silent.
- The round's cells, the same as the check-in: what's logged here is the check-in. The cell for the round you're on is outlined.
- The cues.
- At the bottom: the round you're on, **Rest 60 s**, and on the last exercise **Round done**, which counts the round, starts the rest and goes back to the first exercise. After the last round it says **Finish**.
- Rest and hold timers run against the clock, so they stay right if the phone locks. The screen stays on while the workout screen is open.

### The week

The Monday-to-Sunday schedule: each day's session with ✓ done, ½ part done, ✗ missed, ↺ something else done instead, or nothing for rest and days to come. A different session logged instead is noted, and so is what was done in its place (*Instead: 5-hour hike*). Tap a day to open its check-in.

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

### Reminders

Notifications the phone schedules itself, so they need no server and arrive offline. Each one is switched on or off, and timed, in Settings › Reminders; iOS asks for permission once, on the first launch that has one switched on. If notifications are off in iOS Settings, the section says so and links there.

| Reminder | When | Default |
|---|---|---|
| Workout days | Every day with a session, unless it's already logged: "Strength B today: 3 rounds: reverse lunge, …" | 07:30 |
| Evening check-in | Only while food or the day's session is unlogged, naming what is missing | 21:00 |
| Progress photos | The morning photos fall due (`photoEveryDays` after the last set, or after **Remind me tomorrow**) | 08:00 |
| Weekly waist | Seven days after the last waist | 07:00 |

The app re-plans every reminder each time it opens or goes to the background, for the next seven days, so what was just logged decides what tonight's reminder says. The settings are this phone's and aren't in backups.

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
- **Food** uses each chip's short name. Chips tapped within 30 minutes of the one before form one meal, joined with `+`. Typed food is an item of its own, in the order eaten. The line wraps at 80 characters, only between items, and continues with two spaces.
- When any food has no numbers, the Protein line becomes `Protein and calories incomplete: dal bhat has no numbers` and there is no Deficit line. A partial total is never reported as the day's.
- **Deficit** is rounded to the nearest 10.
- **Missed** and **Replaced** lines appear on the day the question was answered, for example `Replaced: Sun run — 5-hour hike`.

The weekly review gives:

- the 7-day weight average and its change from the week before;
- the latest waist with WHtR;
- sessions completed against scheduled, with how many were replaced by something else;
- average protein over the days whose food all has numbers, saying how many incomplete days were left out;
- days on target per rule, noting days not logged, incomplete or replaced;
- the longest gap between sessions, where something done instead counts as training;
- personal bests;
- missed and replaced sessions.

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
    "schemaVersion": 4,
    "exportedAt": "2026-12-04T15:00:00.000Z",
    "recordCounts": { "dayLogs": 2, "sessionLogs": 2, "exerciseLogs": 2, "foodItems": 65, "foodEntries": 2, "missedSessions": 1, "settings": 5 },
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
- A food entry's `proteinG` and `kcal` are left out when they aren't known. Typed food has no `foodItemId`.
- A missed session's `note` says what was done instead, when `kind` is `replaced`.
- A food chip's `rating` is `green` or `red`. Backups from before schema v4 have none, and their chips come in green.
- Schema v1 and v2 backups had a free-text `foodNote` on each day. They come in with it moved into a food entry with no numbers, as the database migration does.
- `test/fixtures/backups/backup_v4.json` is a full example, with made-up numbers.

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

These fields are for the app's log and export:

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
| `lib/data/` | The Drift database, migrations, and the repositories: logs, foods, settings, backups, photos, Apple Health, reminders |
| `lib/backup/` | The backup file format, its validation and upgraders, and where backups go |
| `lib/logic/` | Plain functions: rules, deficit, WHtR, sleep, streaks, gaps, personal bests, the exports, the reminder plan |
| `lib/features/` | Screens and their cubits: check-in, workout, week, progress, photos, settings, food chips, backup, first launch |
| `lib/ui/` | The theme (paper, ink and rust, Lora) and shared widgets: keypad, time wheel, rows |
| `ios/Runner/AppDelegate.swift` | Finds the iCloud Drive folder for backups, keeps photos out of device backups, plays the timer chime, shows reminders while the app is open |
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
- **Migrations:** version numbers agree, every version has a dump and a fixture, no column is ever dropped, and every fixture still imports. Each real migration keeps every row: v2 → v3 moves free-text food into entries with no numbers, and a v2 backup's free-text food upgrades the same way; v3 → v4 labels every existing chip green, as a v3 backup's chips come in.
- **Food chips:** a new install gets every chip in order; an older install gets only the new ones, after its own, with hidden, changed and its own chips left alone, and a second run adds nothing; a chip saved red in Edit chips; search showing only green chips when empty, finding red ones by any word and needing every word to match.
- **Food without numbers:** typed food without numbers makes totals, rules, the CHECK-IN block and the weekly review incomplete rather than zero, until its numbers are added; known amounts still decide a rule when they can.
- **Replaced sessions:** changing an answer from skipped, the session rule, the Replaced line, the week's ↺, the weekly counts and the longest gap.
- **Repairs:** rounds counted before "count = done" are filled once, keeping what was entered and leaving later sessions alone.
- **Cubits:** a check-in tap updating totals, rules and export; backup errors always shown.
- **Progress:** 7-day averages and gaps, sessions per week, bests, when photos are due and which set to compare.
- **Apple Health:** nothing read until connected, a typed value always wins, failed or empty reads change nothing, unchanged values aren't rewritten; sleep and weight picked from Health's samples.
- **Photos:** save, replace, delete, kept out of device backups, copied by Export everything and never in the JSON.
- **Screens:** the workout screen's hold timer, rest timer and rounds; the week's statuses; the progress view; typed food on the keypads; red chips hidden until searched for, then logged marked red with the search cleared; "Did something else" on a past day.
- **Timers:** counting against the clock, pause, reset, firing once.
- **Reminders:** each day's session and text, the evening reminder naming only what is missing, photo and waist due dates and snoozes, nothing before the first tracked day, each switch and time, settings kept and read back, the permission asked once, and the Settings section.

### Privacy

Body data never goes in this repository, which is public. Height, age and every logged number stay on the phone and in your own iCloud backups. Progress photos stay on the phone only. The fixture and test data are made up.

## Files

| Path | What it is |
|---|---|
| `exercises.json` | **All the workout content.** Edit this one. |
| `videos/` | The nine demo clips: MP4, 720p, no sound, 5.3 MB in all |
| `app/` | The Flutter app. See [The app](#the-app). |

## Editing the workouts

Everything lives in `exercises.json`. Rebuild the app after editing it.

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

  Put the clip at that path in `videos/`; the next build bundles it. Leave `video` out and the exercise shows no clip, only its MuscleWiki link.
- **Mark a finisher:** add `"finisher": true` and the exercise gets a small *Finisher* tag.
- **Change the rest time:** `restSeconds`.
- **Change the weekly plan:** `schedule` maps each weekday to `strength`, `run`, `walk` or a session id such as `strength-a`.
- **Change the A/B order:** `strengthOrder` lists the sessions that `strength` days rotate through.
- **Change a run or walk:** edit the session's `blocks`, for example `{ "label": "Run", "duration": "30 min" }`.

## Demo videos

The clips are MuscleWiki's, kept in this repository's `videos/` folder and bundled into the app.

- **The terms:** I checked [MuscleWiki's terms](https://musclewiki.com/terms) on 2 December 2026. Videos may be shared for non-profit use, with MuscleWiki branding and a link back. Their image files may not be reused.
- **How the app follows them:**
  - Each clip keeps MuscleWiki's watermark.
  - Under every clip the app credits MuscleWiki and has a **Form guide** link to the exercise's page.
  - The app is for personal use, not for sale.
- **Why the clips are copied here:** MuscleWiki's video server refuses requests from other sites (`403 Forbidden`), and the app plays them offline, so they ship with it.

Two clips are close matches, not exact ones:

- **Reverse lunge:** the demonstrator holds a dumbbell in each hand. Hold your one dumbbell on the side of the leg that steps back.
- **Romanian deadlift:** the demonstrator holds a kettlebell in both hands. Hold your dumbbell vertically by its head in the same way.

To swap in a different clip, save it as an MP4 in `videos/` and point the exercise's `video.src` at it. To keep files small, convert it to 720p with no sound first:

```bash
ffmpeg -i input.mp4 -map 0:v:0 -vf scale=-2:720 -c:v libx264 -crf 26 -preset slow -an -dn -movflags +faststart videos/name.mp4
```

## Credits

- **Demonstration clips and form guides:** © [MuscleWiki](https://musclewiki.com), shared with credit for non-profit use.
- **Typeface:** [Lora](https://fonts.google.com/specimen/Lora) by Cyreal, under the SIL Open Font License.
