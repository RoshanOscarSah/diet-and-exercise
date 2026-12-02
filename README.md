# Diet & Exercise — home workout guide

A small static website I open on my iPhone during workouts. It is plain HTML, CSS and JavaScript, with no framework and no build step.

- **Today first.** The home page picks today's session from the weekday.
- **Two strength circuits** (A and B) for one 7 kg dumbbell, with 60 s rest between rounds.
- **For each exercise:** a demo video, the reps or time, three form cues, a link to the MuscleWiki form guide and a big **Done** tick.
- **Rounds and rest.** A round counter and a 60-second rest timer.
- **Daily reset.** Ticks, rounds and the timer are saved in the browser's `localStorage` and clear on a new day.

## The week

| Day | Session |
|---|---|
| Mon, Wed, Fri | Strength, alternating A and B |
| Tue, Thu, Sat | Run block: 15 min walk, 30 min run, 15 min walk |
| Sun | Easy walk, 45–60 min |

Strength days alternate through the whole calendar, not just within a week. So one week is A, B, A and the next is B, A, B. The count starts at `strengthRotation.startDate` in `exercises.json`, and that day is Strength A. To swap which workout comes up today, move that date to the previous or next strength day.

## Files

| File | What it is |
|---|---|
| `index.html` | The page shell |
| `styles.css` | The look: cream paper, dark ink, rust accents, Lora |
| `app.js` | Picks today's session, renders it, saves progress, runs the rest timer |
| `exercises.json` | **All the workout content.** Edit this one. |
| `videos/` | The nine demo clips, MP4, 720p, no sound (5.3 MB in all) |

## Editing the workouts

Everything lives in `exercises.json`:

- **Change reps or time:** edit an exercise's `dose`, for example `"dose": "15 reps"`.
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

  Put the clip at that path in `videos/`. Leave `video` out and the exercise shows only its MuscleWiki link.
- **Change the rest time:** `restSeconds`.
- **Change the plan:** `schedule` maps each weekday to `strength`, `run`, `walk` or a session id like `strength-a`.

## Demo videos

The clips are MuscleWiki's, kept in this repository's `videos/` folder.

- **The terms:** I checked [MuscleWiki's terms](https://musclewiki.com/terms) on 2 December 2026. Videos may be shared for non-profit use, with MuscleWiki branding and a link back. Their image files may not be reused.
- **How this site follows them:** each clip keeps MuscleWiki's watermark, every caption credits MuscleWiki and links to the exercise's page, and the footer credits them too. The site is non-profit.
- **Why the clips are copied here:** MuscleWiki's video server refuses requests from other websites (`403 Forbidden`), so the clips can't be loaded from their site.

Each clip plays muted and loops on its own, with no controls, once it scrolls into view. It pauses when it scrolls away, and clips further down the page aren't downloaded until you reach them. If iPhone Low Power Mode blocks autoplay, the clip shows **Tap to play**.

Two clips are close matches, not exact ones:

- **Reverse lunge:** the demonstrator holds a dumbbell in each hand. Hold your one dumbbell on the side of the leg that steps back.
- **Romanian deadlift:** the demonstrator holds a kettlebell in both hands. Hold your dumbbell vertically by its head in the same way.

To swap in a different clip, save it as an MP4 in `videos/` and point the exercise's `video.src` at it. To keep files small, convert it to 720p with no sound first:

```bash
ffmpeg -i input.mp4 -map 0:v:0 -vf scale=-2:720 -c:v libx264 -crf 26 -preset slow -an -dn -movflags +faststart videos/name.mp4
```

## Run it locally

The page loads `exercises.json` with `fetch`, so open it through a local web server, not by double-clicking `index.html`:

```bash
python3 -m http.server 8000
```

Then open <http://localhost:8000>. To try it on your iPhone, use your Mac's local IP address instead of `localhost`, on the same Wi-Fi.

## Deploy to GitHub Pages

1. Push this folder to a GitHub repository. On a free GitHub account, the repository must be **public** for Pages.
2. On GitHub, open the repository's **Settings → Pages**.
3. Under **Build and deployment**, set **Source** to **Deploy from a branch**.
4. Choose the `main` branch and the `/ (root)` folder, then **Save**.
5. After a minute or two the site is live at `https://<your-username>.github.io/<repository-name>/`. The address appears at the top of the Pages settings.

Each later push to `main` redeploys automatically.

Or use the GitHub CLI, from inside the repository:

```bash
gh api -X POST "repos/{owner}/{repo}/pages" -f "source[branch]=main" -f "source[path]=/"
```

### On roshansah.com.np instead

The site is only static files, so you can also upload `index.html`, `styles.css`, `app.js`, `exercises.json` and the `videos/` folder to any folder on your own host. For a subdomain on GitHub Pages:

1. Enter it under **Settings → Pages → Custom domain**, for example `workout.roshansah.com.np`.
2. Add a `CNAME` DNS record pointing it at `<your-username>.github.io`.

## On the iPhone

In Safari, tap **Share → Add to Home Screen** for a one-tap shortcut. Progress is stored per browser, so Safari and the home-screen shortcut keep separate ticks.
