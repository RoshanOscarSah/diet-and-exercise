/* Diet & Exercise — home workout guide.
   Plain JS, no build step. All workout content comes from exercises.json. */
(function () {
  "use strict";

  const DATA_URL = "exercises.json";
  const STORE_KEY = "diet-and-exercise:progress:v1";
  const DAY_KEYS = ["sun", "mon", "tue", "wed", "thu", "fri", "sat"];
  const WEEK_ORDER = ["mon", "tue", "wed", "thu", "fri", "sat", "sun"];
  const DAY_SHORT = { mon: "Mon", tue: "Tue", wed: "Wed", thu: "Thu", fri: "Fri", sat: "Sat", sun: "Sun" };
  const ROMAN = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII"];

  const app = document.getElementById("app");
  const dateEl = document.getElementById("today-date");

  let data = null;
  let state = null;
  let timerTick = null;
  let overTimeout = null;
  let audioCtx = null;

  /* ── Dates (the phone's local time) ─────────────────── */

  function dateKey(d) {
    const p = (n) => String(n).padStart(2, "0");
    return d.getFullYear() + "-" + p(d.getMonth() + 1) + "-" + p(d.getDate());
  }

  function parseDateKey(s) {
    const [y, m, d] = s.split("-").map(Number);
    return new Date(y, m - 1, d);
  }

  function addDays(d, n) {
    return new Date(d.getFullYear(), d.getMonth(), d.getDate() + n);
  }

  function startOfDay(d) {
    return new Date(d.getFullYear(), d.getMonth(), d.getDate());
  }

  function mondayOf(d) {
    return addDays(startOfDay(d), -((d.getDay() + 6) % 7));
  }

  /* ── Weeks of the plan ──────────────────────────────── */
  // Week 1 is the Monday-to-Sunday week that contains startDate in
  // exercises.json, and the count goes on from there. An entry in "weeks" can
  // give a week a name, and can change the schedule or any exercise's numbers
  // (dose, timer, cues…). Changes carry forward until a later week changes them
  // again; a name belongs to its own week only.

  const planCache = new Map();

  function weekNumberFor(day) {
    const days = Math.round((mondayOf(day) - mondayOf(parseDateKey(data.startDate))) / 864e5);
    return Math.floor(days / 7) + 1;
  }

  function planForWeek(n) {
    if (planCache.has(n)) return planCache.get(n);
    let schedule = data.schedule;
    const exercises = {};
    let name = n >= 1 ? "Week " + n : "Before week 1";
    (data.weeks || [])
      .filter((w) => w.week <= n)
      .sort((a, b) => a.week - b.week)
      .forEach((w) => {
        if (w.schedule) schedule = w.schedule;
        Object.keys(w.exercises || {}).forEach((id) => {
          exercises[id] = Object.assign({}, exercises[id], w.exercises[id]);
        });
        if (w.week === n && w.name) name = w.name;
      });
    const plan = { number: n, name, schedule, exercises };
    planCache.set(n, plan);
    return plan;
  }

  function planFor(day) {
    return planForWeek(weekNumberFor(day));
  }

  // An exercise as it stands in a given week: its base entry plus that week's changes.
  function exerciseFor(id, plan) {
    const base = data.exercises[id];
    return base ? Object.assign({}, base, plan.exercises[id]) : null;
  }

  /* ── Which session falls on a given day ─────────────── */

  // "strength" days alternate through strengthOrder, counted from startDate
  // (which gets the first entry in the order).
  function isStrengthDay(d) {
    return planFor(d).schedule[DAY_KEYS[d.getDay()]] === "strength";
  }

  function strengthSessionFor(day) {
    const order = data.strengthOrder;
    const start = parseDateKey(data.startDate);
    const target = startOfDay(day);
    let count = 0;
    if (target >= start) {
      for (let d = start; d < target; d = addDays(d, 1)) if (isStrengthDay(d)) count++;
    } else {
      for (let d = target; d < start; d = addDays(d, 1)) if (isStrengthDay(d)) count--;
    }
    const n = order.length;
    return order[((count % n) + n) % n];
  }

  function sessionIdFor(day) {
    const planned = planFor(day).schedule[DAY_KEYS[day.getDay()]];
    return planned === "strength" ? strengthSessionFor(day) : planned;
  }

  /* ── Saved progress: ticks, rounds, rest timer ──────── */
  // Everything is keyed to today's date and thrown away on a new day.

  function freshState() {
    return { date: dateKey(new Date()), sessions: {}, restEndsAt: 0 };
  }

  function loadState() {
    try {
      const saved = JSON.parse(localStorage.getItem(STORE_KEY));
      if (saved && saved.date === dateKey(new Date()) && saved.sessions) return saved;
    } catch (e) { /* unreadable or private mode: start fresh */ }
    return freshState();
  }

  function saveState() {
    try { localStorage.setItem(STORE_KEY, JSON.stringify(state)); } catch (e) { /* storage full or blocked */ }
  }

  function sessionState(id) {
    if (!state.sessions[id]) state.sessions[id] = { done: {}, rounds: 0 };
    return state.sessions[id];
  }

  function rollOverIfNewDay() {
    if (state && state.date !== dateKey(new Date())) {
      state = freshState();
      saveState();
      stopTimer();
      render();
    }
  }

  /* ── Rendering ──────────────────────────────────────── */

  const esc = (s) => String(s).replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));

  function currentRoute() {
    const id = decodeURIComponent(location.hash.replace(/^#\/?/, ""));
    return id && data.sessions[id] ? id : null;
  }

  function render() {
    const now = new Date();
    dateEl.textContent = now.toLocaleDateString("en-GB", { weekday: "long", day: "numeric", month: "long" });

    const todayId = sessionIdFor(now);
    const routed = currentRoute();
    const id = routed || todayId;
    const isToday = id === todayId;
    const session = data.sessions[id];
    const plan = planFor(now);
    const weekLabel = plan.number >= 1 ? "Week " + plan.number : plan.name;

    let html = '<section class="session" id="session" aria-labelledby="session-title">';
    html += '<p class="kicker">' + esc(weekLabel) + " · " + (isToday ? "Today’s session" : "Session") + "</p>";
    html += '<h1 class="session-title" id="session-title">' + esc(session.title) + "</h1>";
    if (session.summary) html += '<p class="summary">' + esc(session.summary) + "</p>";
    if (session.kind === "circuit") {
      html += '<p class="meta">With ' + esc(data.equipment) + " · " + data.restSeconds + " s rest between rounds</p>";
    }
    if (!isToday) html += '<a class="back-link" href="#">← Back to today’s session</a>';

    html += session.kind === "circuit" ? renderCircuit(id, session, plan) : renderBlocks(session);
    html += "</section>";
    html += '<p class="ornament" aria-hidden="true">⁂</p>';
    html += renderWeek(now, id);

    teardownDemos();
    teardownExerciseTimers();
    app.innerHTML = html;
    bindSession(id);
    paintTimer();
  }

  function renderCircuit(id, session, plan) {
    const s = sessionState(id);
    let html = '<ol class="plates">';
    session.exercises.forEach((exId, i) => {
      const ex = exerciseFor(exId, plan);
      if (!ex) return;
      const done = !!s.done[exId];
      html += '<li class="plate' + (done ? " is-done" : "") + '" id="ex-' + esc(exId) + '">';
      html += '<div class="plate-head"><span class="plate-no">Pl. ' + (ROMAN[i] || i + 1) + "</span>";
      html += '<h2 class="plate-name">' + esc(ex.name) + "</h2>";
      if (ex.finisher) html += '<span class="tag">Finisher</span>';
      html += "</div>";
      html += renderDemo(ex, i);
      html += '<p class="dose">' + esc(ex.dose) + "</p>";
      html += '<ol class="cues">' + ex.cues.map((c) => "<li>" + esc(c) + "</li>").join("") + "</ol>";
      if (ex.timer > 0) html += renderExerciseTimer(exId, ex);
      html += '<label class="done"><input type="checkbox" data-ex="' + esc(exId) + '"' + (done ? " checked" : "") + ">";
      html += '<span class="done-label">' + (done ? "Done" : "Mark done") + "</span></label>";
      html += "</li>";
    });
    html += "</ol>";

    html += '<div class="round-panel" aria-labelledby="rounds-heading">';
    html += '<h2 id="rounds-heading">Rounds done</h2>';
    html += '<div class="rounds">';
    html += '<button type="button" class="round-btn" data-round="-1" aria-label="One round fewer"' + (s.rounds <= 0 ? " disabled" : "") + ">−</button>";
    html += '<output class="round-count" aria-live="polite">' + s.rounds + "</output>";
    html += '<button type="button" class="round-btn" data-round="1" aria-label="Finish this round">+</button>';
    html += "</div>";
    html += '<p class="round-note" id="round-note"></p>';
    html += '<button type="button" class="rest-btn" id="rest-btn" aria-live="polite"></button>';
    html += '<button type="button" class="to-top" id="to-top">↑ Back to the first exercise</button>';
    html += "</div>";
    return html;
  }

  function renderDemo(ex, i) {
    const v = ex.video || {};
    const caption = "Fig. " + (i + 1) + ". " + esc(ex.name) + (v.credit ? ", demonstrated by " + esc(v.credit) : "") + ".";
    const link = ex.musclewiki ? ' <a href="' + esc(ex.musclewiki) + '" target="_blank" rel="noopener">Form guide on MuscleWiki →</a>' : "";
    if (!v.src) return '<figure class="demo"><figcaption>' + caption + link + "</figcaption></figure>";
    return (
      '<figure class="demo"><div class="demo-frame"><div class="demo-screen">' +
      '<video class="demo-video" data-src="' + esc(v.src) + '" muted loop playsinline preload="none"' +
      ' disablepictureinpicture disableremoteplayback aria-label="' + esc(ex.name) + ' demonstration"></video>' +
      '<span class="tap-badge" aria-hidden="true">Tap to play</span></div></div>' +
      "<figcaption>" + caption + link + "</figcaption></figure>"
    );
  }

  function renderBlocks(session) {
    let html = '<table class="blocks"><tbody>';
    session.blocks.forEach((b) => {
      html += '<tr><td class="block-time">' + esc(b.duration) + '</td><td class="block-label">' + esc(b.label) + "</td></tr>";
    });
    return html + "</tbody></table>";
  }

  // A countdown for exercises held for time (plank, side plank): Start, Stop, Reset.
  function renderExerciseTimer(exId, ex) {
    return (
      '<div class="ex-timer" data-ex="' + esc(exId) + '" data-seconds="' + Number(ex.timer) + '">' +
      '<div class="ex-timer-read"><span class="ex-timer-label">Timer</span>' +
      '<span class="ex-timer-time" role="timer">' + clockText(ex.timer) + "</span></div>" +
      '<div class="ex-timer-btns">' +
      '<button type="button" class="ex-timer-go">Start</button>' +
      '<button type="button" class="ex-timer-reset">Reset</button>' +
      "</div></div>"
    );
  }

  function clockText(seconds) {
    return Math.floor(seconds / 60) + ":" + String(seconds % 60).padStart(2, "0");
  }

  function renderWeek(now, shownId) {
    const monday = mondayOf(now);
    const plan = planFor(now);
    const span = monday.toLocaleDateString("en-GB", { day: "numeric", month: "short" }) + " – " +
      addDays(monday, 6).toLocaleDateString("en-GB", { day: "numeric", month: "short" });
    let html = '<section class="week" aria-labelledby="week-title"><h2 id="week-title">' + esc(plan.name) + "</h2>";
    const numbered = plan.number >= 1 && plan.name !== "Week " + plan.number;
    html += '<p class="week-note">' + (numbered ? "Week " + plan.number + " · " : "") + span +
      '. Strength days alternate A and B. Tap a day to see its session.</p><ol class="week-list">';
    WEEK_ORDER.forEach((key, i) => {
      const day = addDays(monday, i);
      const id = sessionIdFor(day);
      const sess = data.sessions[id];
      const today = dateKey(day) === dateKey(now);
      const detail = sess.kind === "blocks" ? sess.blocks.map((b) => b.duration + " " + b.label.toLowerCase()).join(", ") : sess.exercises.length + " exercises, circuit";
      html += '<li class="' + (today ? "is-today" : "") + '"><a href="' + (today ? "#" : "#" + encodeURIComponent(id)) + '"' + (id === shownId && today ? ' aria-current="page"' : "") + ">";
      html += '<span class="week-day">' + DAY_SHORT[key] + "</span>";
      html += '<span class="week-what">' + esc(sess.title) + (today ? ' <span class="week-today">· today</span>' : "") + "<small>" + esc(detail) + "</small></span>";
      html += "</a></li>";
    });
    return html + "</ol></section>";
  }

  /* ── Interaction ────────────────────────────────────── */

  function bindSession(id) {
    app.querySelectorAll(".done input").forEach((box) => {
      box.addEventListener("change", () => {
        const s = sessionState(id);
        if (box.checked) s.done[box.dataset.ex] = true;
        else delete s.done[box.dataset.ex];
        saveState();
        const plate = box.closest(".plate");
        plate.classList.toggle("is-done", box.checked);
        plate.querySelector(".done-label").textContent = box.checked ? "Done" : "Mark done";
        paintRoundReady();
        if (box.checked) moveOnFrom(plate);
      });
    });

    // Rounds update in place, so the demo videos keep playing.
    app.querySelectorAll(".round-btn").forEach((btn) => {
      btn.addEventListener("click", () => {
        const s = sessionState(id);
        const step = Number(btn.dataset.round);
        s.rounds = Math.max(0, s.rounds + step);
        if (step > 0) {
          exTimers.forEach(resetExerciseTimer); // and full timers
          s.done = {}; // a new round starts with clean ticks
          app.querySelectorAll(".done input").forEach((box) => {
            box.checked = false;
            const plate = box.closest(".plate");
            plate.classList.remove("is-done");
            plate.querySelector(".done-label").textContent = "Mark done";
          });
        }
        saveState();
        app.querySelector(".round-count").textContent = s.rounds;
        app.querySelector('.round-btn[data-round="-1"]').disabled = s.rounds <= 0;
        paintRoundReady();
        if (step > 0 && !(state.restEndsAt > Date.now())) startRest(); // a finished round means rest
      });
    });
    paintRoundReady();

    setupDemos();
    setupExerciseTimers();

    const rest = document.getElementById("rest-btn");
    if (rest) rest.addEventListener("click", toggleTimer);

    const toTop = document.getElementById("to-top");
    if (toTop) {
      toTop.addEventListener("click", () => {
        const first = app.querySelector(".plate");
        if (first) first.scrollIntoView({ behavior: scrollBehaviour(), block: "start" });
      });
    }

    watchRestButton();
    keepScreenOn(data.sessions[id].kind === "circuit");
  }

  function scrollBehaviour() {
    return window.matchMedia("(prefers-reduced-motion: reduce)").matches ? "auto" : "smooth";
  }

  // After a tick, glide to the next exercise not yet done, or to the rounds
  // panel once the last one is ticked. The short pause lets the tick show first.
  function moveOnFrom(plate) {
    let next = plate.nextElementSibling;
    while (next && next.classList.contains("is-done")) next = next.nextElementSibling;
    const target = next || app.querySelector(".round-panel");
    if (!target) return;
    setTimeout(() => {
      target.scrollIntoView({ behavior: scrollBehaviour(), block: next ? "start" : "center" });
    }, 450);
  }

  // The rounds panel says how many exercises are left, and lights up + when all are done.
  function paintRoundReady() {
    const note = document.getElementById("round-note");
    const plus = app.querySelector('.round-btn[data-round="1"]');
    if (!note || !plus) return;
    const boxes = [...app.querySelectorAll(".done input")];
    const left = boxes.filter((b) => !b.checked).length;
    const ready = boxes.length > 0 && left === 0;
    plus.classList.toggle("is-ready", ready);
    if (ready) {
      note.textContent = "All done. Tap + to finish the round and start your " + data.restSeconds + " s rest.";
    } else {
      note.textContent =
        (left === boxes.length ? "" : left + " of " + boxes.length + " exercises left. ") +
        "Tap + when a round is finished: it clears the ticks and starts your rest.";
    }
  }

  /* ── Demo videos: silent, looping previews ──────────── */
  // Each demo is a short MuscleWiki clip played like a GIF: muted, looping, inline,
  // with no controls. A clip only downloads when it scrolls near the screen, and it
  // pauses when it leaves. If the phone blocks autoplay (Low Power Mode), a tap plays it.

  let demos = [];
  let demoObserver = null;

  function setupDemos() {
    demos = [...app.querySelectorAll(".demo-video")].map((video) => ({ video, visible: false }));
    if (!demos.length) return;
    demos.forEach((d) => {
      d.video.muted = true; // iOS needs the property, not just the attribute
      d.video.closest(".demo-screen").addEventListener("click", () => {
        if (d.video.paused) startDemo(d, true);
      });
    });
    demoObserver = new IntersectionObserver((entries) => {
      entries.forEach((entry) => {
        const demo = demos.find((d) => d.video === entry.target);
        if (!demo) return;
        demo.visible = entry.isIntersecting;
        if (demo.visible) startDemo(demo);
        else demo.video.pause();
      });
    }, { rootMargin: "200px 0px" });
    demos.forEach((d) => demoObserver.observe(d.video));
  }

  function teardownDemos() {
    if (demoObserver) demoObserver.disconnect();
    demoObserver = null;
    demos.forEach((d) => d.video.pause());
    demos = [];
  }

  function startDemo(demo, fromTap) {
    if (!fromTap && document.visibilityState !== "visible") return;
    const video = demo.video;
    if (!video.getAttribute("src")) {
      video.preload = "auto";
      video.src = video.dataset.src;
    }
    const screen = video.closest(".demo-screen");
    const played = video.play();
    if (played && played.then) {
      played
        .then(() => screen.classList.remove("needs-tap"))
        .catch(() => screen.classList.add("needs-tap"));
    }
  }

  function pauseAllDemos() { demos.forEach((d) => d.video.pause()); }
  function resumeVisibleDemos() { demos.forEach((d) => { if (d.visible) startDemo(d); }); }

  /* ── Exercise timers (held exercises like the plank) ── */
  // Start counts down from the exercise's "timer" seconds. Stop pauses it, and
  // Start again carries on from where it stopped. Reset puts it back to full.
  // At zero it chimes and vibrates. Time is measured against the clock, so it
  // stays right if the phone is slow to redraw. Each new round resets them.

  const exTimers = new Map(); // exercise id -> { el, total, left, endsAt, over }
  let exTick = null;

  function setupExerciseTimers() {
    app.querySelectorAll(".ex-timer").forEach((el) => {
      const total = Number(el.dataset.seconds) * 1000;
      const t = { el, total, left: total, endsAt: 0, over: false };
      exTimers.set(el.dataset.ex, t);
      el.querySelector(".ex-timer-go").addEventListener("click", () => toggleExerciseTimer(t));
      el.querySelector(".ex-timer-reset").addEventListener("click", () => resetExerciseTimer(t));
      paintExerciseTimer(t);
    });
  }

  function teardownExerciseTimers() {
    clearInterval(exTick);
    exTick = null;
    exTimers.clear();
  }

  function toggleExerciseTimer(t) {
    primeAudio(); // a tap, so iPhone allows the chime later
    if (t.endsAt) {
      t.left = Math.max(0, t.endsAt - Date.now()); // Stop: pause where it is
      t.endsAt = 0;
    } else {
      if (t.left <= 0) t.left = t.total; // finished: Start runs it again from full
      t.over = false;
      t.endsAt = Date.now() + t.left;
      if (!exTick) exTick = setInterval(tickExerciseTimers, 200);
    }
    paintExerciseTimer(t);
  }

  function resetExerciseTimer(t) {
    t.endsAt = 0;
    t.left = t.total;
    t.over = false;
    paintExerciseTimer(t);
  }

  function tickExerciseTimers() {
    let running = false;
    exTimers.forEach((t) => {
      if (!t.endsAt) return;
      if (Date.now() >= t.endsAt) {
        t.endsAt = 0;
        t.left = 0;
        t.over = true;
        chime();
        buzz();
      } else {
        running = true;
      }
      paintExerciseTimer(t);
    });
    if (!running) {
      clearInterval(exTick);
      exTick = null;
    }
  }

  function paintExerciseTimer(t) {
    const running = !!t.endsAt;
    const left = running ? Math.max(0, t.endsAt - Date.now()) : t.left;
    const paused = !running && !t.over && left < t.total;
    const time = clockText(Math.ceil(left / 1000));
    const timeEl = t.el.querySelector(".ex-timer-time");
    if (timeEl.textContent !== time) timeEl.textContent = time;
    t.el.querySelector(".ex-timer-label").textContent =
      running ? "Hold" : t.over ? "Time’s up" : paused ? "Stopped" : "Timer";
    t.el.classList.toggle("is-running", running);
    t.el.classList.toggle("is-over", t.over);
    const go = t.el.querySelector(".ex-timer-go");
    go.textContent = running ? "Stop" : "Start";
    go.setAttribute("aria-label", running ? "Stop the timer" : "Start the " + t.total / 1000 + " second timer");
    t.el.querySelector(".ex-timer-reset").disabled = !running && !t.over && left === t.total;
  }

  /* ── Rest timer ─────────────────────────────────────── */
  // The end time is stored, so the countdown survives a locked screen or reload.

  function toggleTimer() {
    if (state.restEndsAt > Date.now()) {
      stopTimer();
      paintTimer();
    } else {
      startRest();
    }
  }

  function startRest() {
    primeAudio(); // always called from a tap, which is when iPhone allows sound
    state.restEndsAt = Date.now() + data.restSeconds * 1000;
    saveState();
    clearTimeout(overTimeout);
    overTimeout = null;
    startTick();
    paintTimer();
  }

  function startTick() {
    clearInterval(timerTick);
    timerTick = setInterval(() => {
      if (state.restEndsAt && Date.now() >= state.restEndsAt) {
        state.restEndsAt = 0;
        saveState();
        clearInterval(timerTick);
        timerTick = null;
        restOver();
      }
      paintTimer();
    }, 250);
  }

  function stopTimer() {
    clearInterval(timerTick);
    timerTick = null;
    clearTimeout(overTimeout);
    overTimeout = null;
    if (state) { state.restEndsAt = 0; saveState(); }
  }

  function restOver() {
    chime();
    buzz();
    overTimeout = setTimeout(() => { overTimeout = null; paintTimer(); }, 6000);
  }

  function paintTimer() {
    const btn = document.getElementById("rest-btn");
    if (!btn) { paintRestFloat(""); return; }
    const left = Math.max(0, Math.ceil((state.restEndsAt - Date.now()) / 1000));
    btn.classList.remove("is-running", "is-over");
    if (state.restEndsAt && left > 0) {
      const clock = Math.floor(left / 60) + ":" + String(left % 60).padStart(2, "0");
      btn.classList.add("is-running");
      btn.innerHTML = '<span class="rest-time">' + clock + '</span><span class="rest-hint">Resting · tap to stop</span>';
      btn.setAttribute("aria-label", "Resting, " + left + " seconds left. Tap to stop.");
      paintRestFloat("running", "Rest <b>" + clock + "</b>");
    } else if (overTimeout) {
      btn.classList.add("is-over");
      btn.innerHTML = '<span>Rest over</span><span class="rest-hint">Start the next round</span>';
      btn.setAttribute("aria-label", "Rest over. Tap to rest again.");
      paintRestFloat("over", "Rest over · <b>go</b>");
    } else {
      btn.innerHTML = "<span>Rest " + data.restSeconds + " s</span>";
      btn.setAttribute("aria-label", "Start a " + data.restSeconds + " second rest");
      paintRestFloat("");
    }
  }

  /* ── Floating rest countdown ────────────────────────── */
  // While resting, you usually scroll back up to the first exercise. This small
  // pill keeps the countdown in sight whenever the timer itself is off screen.
  // Tapping it scrolls back to the timer.

  const restFloat = document.getElementById("rest-float");
  let restBtnInView = true;
  let restBtnObserver = null;

  function watchRestButton() {
    if (restBtnObserver) restBtnObserver.disconnect();
    restBtnObserver = null;
    restBtnInView = true;
    const btn = document.getElementById("rest-btn");
    if (!btn || !("IntersectionObserver" in window)) return;
    restBtnObserver = new IntersectionObserver((entries) => {
      restBtnInView = entries[entries.length - 1].isIntersecting;
      paintTimer();
    });
    restBtnObserver.observe(btn);
  }

  function paintRestFloat(mode, html) {
    if (!restFloat) return;
    const show = !!mode && !restBtnInView;
    restFloat.hidden = !show;
    if (!show) return;
    restFloat.className = "rest-float is-" + mode;
    if (restFloat.innerHTML !== html) restFloat.innerHTML = html;
  }

  if (restFloat) {
    restFloat.setAttribute("aria-label", "Show the rest timer");
    restFloat.addEventListener("click", () => {
      const btn = document.getElementById("rest-btn");
      if (btn) btn.scrollIntoView({ behavior: scrollBehaviour(), block: "center" });
    });
  }

  /* ── Keep the screen on during a strength session ───── */
  // So the phone doesn't lock in the middle of a plank. Released on run and walk
  // days and whenever the page is hidden; the browser re-asks when it's visible.

  let wakeLock = null;
  let wantAwake = false;

  function keepScreenOn(on) {
    wantAwake = on;
    if (!("wakeLock" in navigator)) return;
    if (!on) {
      if (wakeLock) wakeLock.release().catch(() => {});
      wakeLock = null;
      return;
    }
    if (wakeLock || document.visibilityState !== "visible") return;
    navigator.wakeLock.request("screen").then((lock) => {
      wakeLock = lock;
      lock.addEventListener("release", () => { if (wakeLock === lock) wakeLock = null; });
      if (!wantAwake) keepScreenOn(false);
    }).catch(() => { wakeLock = null; });
  }

  // iPhone only lets a page make sound after a tap, so the audio is unlocked on the timer tap.
  function primeAudio() {
    try {
      if (!audioCtx) audioCtx = new (window.AudioContext || window.webkitAudioContext)();
      if (audioCtx.state === "suspended") audioCtx.resume();
    } catch (e) { audioCtx = null; }
  }

  // Vibrates where the phone allows it (Android; iPhone ignores it).
  function buzz() {
    const tapped = !navigator.userActivation || navigator.userActivation.hasBeenActive;
    if (navigator.vibrate && tapped) navigator.vibrate([200, 100, 200]);
  }

  function chime() {
    if (!audioCtx) return;
    const t = audioCtx.currentTime;
    [[0, 660], [0.28, 660], [0.56, 880]].forEach(([dt, freq]) => {
      const osc = audioCtx.createOscillator();
      const gain = audioCtx.createGain();
      osc.type = "sine";
      osc.frequency.value = freq;
      gain.gain.setValueAtTime(0.0001, t + dt);
      gain.gain.exponentialRampToValueAtTime(0.35, t + dt + 0.02);
      gain.gain.exponentialRampToValueAtTime(0.0001, t + dt + 0.22);
      osc.connect(gain).connect(audioCtx.destination);
      osc.start(t + dt);
      osc.stop(t + dt + 0.25);
    });
  }

  /* ── Start ──────────────────────────────────────────── */

  function init() {
    state = loadState();
    render();
    if (state.restEndsAt > Date.now()) startTick();
    else if (state.restEndsAt) { state.restEndsAt = 0; saveState(); paintTimer(); }

    window.addEventListener("hashchange", () => {
      render();
      window.scrollTo(0, 0);
    });
    document.addEventListener("visibilitychange", () => {
      if (document.visibilityState === "visible") {
        rollOverIfNewDay();
        paintTimer();
        resumeVisibleDemos();
        if (wantAwake) keepScreenOn(true);
      } else {
        pauseAllDemos();
      }
    });
    setInterval(rollOverIfNewDay, 60 * 1000);
  }

  /* ── Offline copy ───────────────────────────────────── */
  // sw.js saves the whole site, clips included, on the phone. Each visit asks it
  // to fetch anything still missing; the footer shows how that's going.

  const offlineEl = document.getElementById("offline-status");
  let offlineResult = null; // the last "offline-done" report from sw.js

  function setupOffline() {
    if (!("serviceWorker" in navigator) || !window.isSecureContext) {
      showOfflineStatus("This browser can’t keep an offline copy, so it needs the internet.");
      return;
    }
    navigator.serviceWorker.addEventListener("message", (event) => {
      const msg = event.data || {};
      if (msg.type === "offline-progress") {
        showOfflineStatus("Saving for offline use… " + msg.done + " of " + msg.total + " files.", "is-saving");
      } else if (msg.type === "offline-done") {
        offlineResult = msg;
        paintOfflineDone();
      }
    });
    const askToSave = () =>
      navigator.serviceWorker.ready.then((reg) => {
        if (reg.active) reg.active.postMessage({ type: "save-offline" });
      });
    navigator.serviceWorker.register("sw.js").then(askToSave).catch(() => {
      showOfflineStatus("Couldn’t set up the offline copy. It will try again next time.");
    });
    navigator.serviceWorker.addEventListener("controllerchange", askToSave); // a new version took over
    window.addEventListener("online", () => { paintOfflineDone(); askToSave(); });
    window.addEventListener("offline", paintOfflineDone);
    // Ask the browser not to clear the saved copy when the phone runs low on space.
    if (navigator.storage && navigator.storage.persist) navigator.storage.persist().catch(() => {});
  }

  function paintOfflineDone() {
    if (!offlineResult) return;
    if (offlineResult.failed > 0) {
      showOfflineStatus(
        offlineResult.failed + (offlineResult.failed === 1 ? " file" : " files") +
        " couldn’t be saved for offline use yet. It will try again next time you’re online.", "is-warning");
    } else if (!navigator.onLine) {
      showOfflineStatus("You’re offline. Everything is running from the copy saved on this phone.", "is-saved");
    } else {
      showOfflineStatus("Saved on this phone: works offline, videos included.", "is-saved");
    }
  }

  function showOfflineStatus(text, kind) {
    if (!offlineEl) return;
    offlineEl.hidden = false;
    offlineEl.className = "offline-status" + (kind ? " " + kind : "");
    offlineEl.textContent = text;
  }

  // A one-line hint, only in the browser (not once it's opened from the home screen).
  function showInstallHint() {
    const hint = document.getElementById("install-hint");
    const installed = window.matchMedia("(display-mode: standalone)").matches || navigator.standalone === true;
    if (!hint || installed) return;
    const iOS = /iPhone|iPad|iPod/.test(navigator.userAgent) || (navigator.platform === "MacIntel" && navigator.maxTouchPoints > 1);
    hint.textContent = iOS
      ? "To open it like an app, even offline: in Safari tap Share, then Add to Home Screen."
      : "To open it like an app, even offline: choose Install app or Add to Home screen in your browser’s menu.";
    hint.hidden = false;
  }

  setupOffline();
  showInstallHint();

  fetch(DATA_URL, { cache: "no-cache" })
    .then((r) => {
      if (!r.ok) throw new Error("HTTP " + r.status);
      return r.json();
    })
    .then((json) => { data = json; init(); })
    .catch((err) => {
      app.innerHTML =
        '<p class="error">Couldn’t load <code>exercises.json</code> (' + esc(err.message) + "). " +
        "If you opened <code>index.html</code> straight from your files, serve the folder instead — see the README.</p>";
    });
})();
