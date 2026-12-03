# Diet & Exercise: a home workout guide

A small website I use on my iPhone during workouts. It shows today's session, plays a short silent demo of each exercise, counts rounds, times the rest, and works with no internet once it's on the phone.

It is plain HTML, CSS and JavaScript: no framework, no build step and no server code. All the workout content lives in one file, `exercises.json`.

**Live:** <https://roshanoscarsah.github.io/diet-and-exercise/>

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
