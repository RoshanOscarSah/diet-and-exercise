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
    "video": { "youtube": "VIDEO_ID", "credit": "Channel name" }
  }
  ```

  `VIDEO_ID` is the part after `v=` in a YouTube link.
- **Change the rest time:** `restSeconds`.
- **Change the plan:** `schedule` maps each weekday to `strength`, `run`, `walk` or a session id like `strength-a`.

## Demo videos: why YouTube, not MuscleWiki

I checked [MuscleWiki's terms](https://musclewiki.com/terms) on 2 December 2026.

- **What the terms allow:** videos may be shared with MuscleWiki branding and a link back, for non-profit use only. Their image files may not be reused.
- **What happens in practice:** their video server refuses requests from other websites. A test from another site got `403 Forbidden`. Only a few clips that happened to be cached got through.

Embedding their videos therefore doesn't work. As the brief asked, each exercise links to its MuscleWiki page, and the looping demo is a YouTube embed instead.

Every video ID was checked on 2 December 2026: it exists, its owner allows embedding, and its frames show the right movement. The clips come from OPEX Fitness's exercise library, plus one from Runna (side plank) and one from Jack Gibbs (one-dumbbell Romanian deadlift).

Each demo shows a still until you tap it. It then plays muted and loops, which keeps mobile data down. Videos use `youtube-nocookie.com`.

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

The site is only static files, so you can also upload `index.html`, `styles.css`, `app.js` and `exercises.json` to any folder on your own host. For a subdomain on GitHub Pages:

1. Enter it under **Settings → Pages → Custom domain**, for example `workout.roshansah.com.np`.
2. Add a `CNAME` DNS record pointing it at `<your-username>.github.io`.

## On the iPhone

In Safari, tap **Share → Add to Home Screen** for a one-tap shortcut. Progress is stored per browser, so Safari and the home-screen shortcut keep separate ticks.
