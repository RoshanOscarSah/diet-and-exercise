import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../app/services.dart';
import '../../content/plan.dart';
import '../../core/clock.dart';
import '../../logic/countdown.dart';
import '../../ui/theme.dart';
import '../../ui/timer_alert.dart';
import '../../ui/widgets/parts.dart';
import '../checkin/checkin_cubit.dart';
import '../checkin/session_section.dart';

/// The website's guide, in the app: one exercise per page with its demo clip,
/// cues and hold timer, the reps for each round, and the rest timer.
///
/// It logs through the day's [CheckInCubit], so everything entered here is the
/// same check-in. The screen stays on while it is open.
class WorkoutPage extends StatefulWidget {
  const WorkoutPage({
    super.key,
    required this.restSeconds,
    this.clock = const Clock(),
    this.demoVideos = true,
  });

  final int restSeconds;
  final Clock clock;

  /// Off in widget tests, which have no video player.
  final bool demoVideos;

  static Route<void> route(BuildContext context) {
    final cubit = context.read<CheckInCubit>();
    final s = context.read<Services>();
    return MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: WorkoutPage(restSeconds: s.plan.restSeconds, clock: s.clock),
      ),
    );
  }

  @override
  State<WorkoutPage> createState() => _WorkoutPageState();
}

class _WorkoutPageState extends State<WorkoutPage> {
  final _pages = PageController();
  int _page = 0;
  late final Countdown _rest = Countdown(Duration(seconds: widget.restSeconds));

  /// When the rest ran out; "Rest over" shows for a few seconds after.
  DateTime? _restOverAt;
  static const _restOverFor = Duration(seconds: 6);
  final Map<String, Countdown> _holds = {};
  Timer? _ticker;
  final Map<String, VideoPlayerController> _videos = {};
  bool _videosStarted = false;

  /// The round being done, from 0. Logging a rep also raises the day's round
  /// count, so the screen keeps its own place.
  int? _round;

  /// The round each day's workout was left on, so closing and reopening the
  /// screen carries on where it was, even after a partly logged round.
  static final Map<String, int> _leftOn = {};

  static String _key(CheckInView view) => '${view.day.key}/${view.session?.id}';

  /// Where to pick up: past every round already logged in full, or counted
  /// on the check-in's stepper without reps.
  static int resumeRound(CheckInView view) {
    final ids = [for (final e in view.exercises) e.id];
    bool has(String id, int r) {
      final reps = view.snapshot.exerciseLog(id)?.reps ?? const <int?>[];
      return r < reps.length && reps[r] != null;
    }

    var r = 0;
    while (r < view.snapshot.roundsDone &&
        (ids.every((id) => has(id, r)) || !ids.any((id) => has(id, r)))) {
      r++;
    }
    return r;
  }

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable().catchError((_) {});
  }

  @override
  void dispose() {
    _ticker?.cancel();
    for (final c in _videos.values) {
      c.dispose();
    }
    _pages.dispose();
    WakelockPlus.disable().catchError((_) {});
    super.dispose();
  }

  // ── Timers ───────────────────────────────────────────────

  void _ensureTicker() {
    _ticker ??= Timer.periodic(
      const Duration(milliseconds: 250),
      (_) => _tick(),
    );
  }

  void _tick() {
    if (!mounted) return;
    final now = widget.clock.now();
    if (_rest.tick(now)) {
      _restOverAt = now;
      TimerAlert.play();
    }
    for (final h in _holds.values) {
      if (h.tick(now)) TimerAlert.play();
    }
    final overAt = _restOverAt;
    if (overAt != null && now.difference(overAt) >= _restOverFor) {
      _restOverAt = null;
    }
    final busy =
        _rest.running ||
        _restOverAt != null ||
        _holds.values.any((h) => h.running);
    if (!busy) {
      _ticker?.cancel();
      _ticker = null;
    }
    setState(() {});
  }

  void _toggleRest() {
    final now = widget.clock.now();
    setState(() {
      if (_rest.running) {
        _rest.reset();
      } else {
        HapticFeedback.mediumImpact();
        _rest
          ..reset()
          ..start(now);
      }
      _restOverAt = null;
    });
    _ensureTicker();
  }

  Countdown _hold(ExerciseDef ex) =>
      _holds.putIfAbsent(ex.id, () => Countdown(Duration(seconds: ex.timer!)));

  void _toggleHold(ExerciseDef ex) {
    final now = widget.clock.now();
    final h = _hold(ex);
    setState(() {
      if (h.running) {
        h.stop(now);
      } else {
        HapticFeedback.mediumImpact();
        h.start(now);
      }
    });
    _ensureTicker();
  }

  void _resetHold(ExerciseDef ex) => setState(() => _hold(ex).reset());

  // ── Demo videos ──────────────────────────────────────────

  /// Keeps players for this page and its neighbours, so a swipe shows the
  /// next clip at once, and plays only this page's.
  void _syncVideos(List<ExerciseDef> exercises) {
    if (!widget.demoVideos) return;
    final keep = <String, ExerciseDef>{
      for (var i = _page - 1; i <= _page + 1; i++)
        if (i >= 0 && i < exercises.length && exercises[i].video != null)
          exercises[i].id: exercises[i],
    };
    for (final id in _videos.keys.toList()) {
      if (!keep.containsKey(id)) _videos.remove(id)!.dispose();
    }
    keep.forEach((id, ex) {
      if (_videos.containsKey(id)) return;
      final c = VideoPlayerController.asset(
        ex.video!,
        // Silent clips: never stop music playing in another app.
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );
      _videos[id] = c;
      c
          .initialize()
          .then((_) async {
            await c.setLooping(true);
            await c.setVolume(0);
            if (!mounted || _videos[id] != c) return;
            setState(() {});
            _playCurrent(exercises);
          })
          .catchError((_) {
            // A missing clip just leaves the cues.
          });
    });
    _playCurrent(exercises);
  }

  void _playCurrent(List<ExerciseDef> exercises) {
    final current = _page < exercises.length ? exercises[_page].id : null;
    _videos.forEach((id, c) {
      if (!c.value.isInitialized) return;
      if (id == current) {
        if (!c.value.isPlaying) c.play();
      } else {
        c.pause();
      }
    });
  }

  void _goTo(int page) => _pages.animateToPage(
    page,
    duration: const Duration(milliseconds: 280),
    curve: Curves.easeOut,
  );

  // ── Rounds ───────────────────────────────────────────────

  Future<void> _roundDone(CheckInView view) async {
    final cubit = context.read<CheckInCubit>();
    final planned = view.session!.rounds;
    final done = (_round ?? 0) + 1;
    unawaited(HapticFeedback.heavyImpact());
    // The round's untouched cells take the numbers they show.
    await cubit.completeRounds(done);
    if (!mounted) return;
    _round = done;
    _leftOn[_key(view)] = done;
    for (final h in _holds.values) {
      h.reset();
    }
    if (done < planned) {
      _startRest();
      _goTo(0);
    } else {
      setState(() {});
    }
  }

  void _startRest() {
    if (!_rest.running) _toggleRest();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<CheckInCubit, CheckInState>(
    builder: (context, state) {
      final view = switch (state) {
        CheckInReady(:final view) => view,
        _ => null,
      };
      final session = view?.session;
      if (view == null || session == null || !session.isCircuit) {
        return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
      }
      final exercises = view.exercises;
      _round ??= _leftOn[_key(view)] ?? resumeRound(view);
      if (!_videosStarted) {
        _videosStarted = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _syncVideos(exercises);
        });
      }
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Close',
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(session.title),
        ),
        body: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: exercises.length,
                onPageChanged: (i) {
                  setState(() => _page = i);
                  _syncVideos(exercises);
                },
                itemBuilder: (context, i) => _exercisePage(view, exercises, i),
              ),
            ),
            _bottomBar(view, exercises),
          ],
        ),
      );
    },
  );

  Widget _exercisePage(CheckInView view, List<ExerciseDef> exercises, int i) {
    final ex = exercises[i];
    final session = view.session!;
    final rounds = view.snapshot.roundsDone;
    final now = widget.clock.now();
    final video = _videos[ex.id];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        Text('EXERCISE ${i + 1} OF ${exercises.length}', style: kicker),
        const SizedBox(height: 4),
        Wrap(
          spacing: 10,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              ex.name,
              style: lora(26, weight: FontWeight.w600, height: 1.2),
            ),
            if (ex.finisher) const FinisherTag(),
          ],
        ),
        Text(ex.dose, style: lora(19, color: Palette.muted)),
        if (ex.video != null) ...[
          const SizedBox(height: 14),
          _Demo(controller: video, name: ex.name),
          if (ex.videoCredit != null || ex.formGuide != null)
            _ClipCredit(credit: ex.videoCredit, formGuide: ex.formGuide),
        ],
        if (ex.isTimed) ...[
          const SizedBox(height: 14),
          _HoldTimer(
            countdown: _hold(ex),
            now: now,
            onToggle: () => _toggleHold(ex),
            onReset: () => _resetHold(ex),
          ),
        ],
        ExerciseRow(
          exercise: ex,
          columns: rounds > session.rounds ? rounds : session.rounds,
          values: view.snapshot.exerciseLog(ex.id)?.reps ?? const [],
          lastValues: view.lastTime?.reps[ex.id],
          effort: view.snapshot.exerciseLog(ex.id)?.effort,
          best: view.bestBefore[ex.id],
          showHeader: false,
          currentRound: _round,
        ),
        if (ex.cues.isNotEmpty) ...[
          const SizedBox(height: 22),
          for (final c in ex.cues)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('·  ', style: lora(18, weight: FontWeight.w700)),
                  Expanded(child: Text(c, style: lora(17, height: 1.35))),
                ],
              ),
            ),
        ],
      ],
    );
  }

  Widget _bottomBar(CheckInView view, List<ExerciseDef> exercises) {
    final planned = view.session!.rounds;
    final done = _round ?? 0;
    final allDone = done >= planned;
    final last = _page == exercises.length - 1;
    final now = widget.clock.now();
    final roundText = allDone
        ? 'All $planned rounds done'
        : 'Round ${done + 1} of $planned';

    final Widget next;
    if (!last) {
      next = _BarButton(
        label: 'Next',
        icon: Icons.arrow_forward,
        onTap: () => _goTo(_page + 1),
      );
    } else if (!allDone) {
      next = _BarButton(
        label: 'Round done',
        icon: Icons.check,
        filled: true,
        onTap: () => _roundDone(view),
      );
    } else {
      next = _BarButton(
        label: 'Finish',
        icon: Icons.check,
        filled: true,
        onTap: () => Navigator.of(context).pop(),
      );
    }

    return Material(
      color: Palette.paperDeep,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      roundText,
                      style: lora(16, weight: FontWeight.w600),
                    ),
                  ),
                  for (var i = 0; i < exercises.length; i++)
                    Container(
                      width: 9,
                      height: 9,
                      margin: const EdgeInsets.only(left: 6),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == _page ? Palette.ink : null,
                        border: Border.all(color: Palette.ink, width: 1.2),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              // All three as tall as the tallest; the last button takes at
              // most half the bar, wrapping its words at the largest text
              // sizes.
              LayoutBuilder(
                builder: (context, box) => IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: tapSize,
                        height: 64,
                        child: IconButton(
                          tooltip: 'Previous exercise',
                          iconSize: 28,
                          onPressed: _page > 0 ? () => _goTo(_page - 1) : null,
                          icon: const Icon(Icons.arrow_back),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _RestButton(
                          seconds: widget.restSeconds,
                          running: _rest.running,
                          left: _rest.secondsLeft(now),
                          over: _restOverAt != null,
                          onTap: _toggleRest,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: box.maxWidth * 0.5,
                        ),
                        child: next,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The silent looping clip. Tap to pause or play.
class _Demo extends StatelessWidget {
  const _Demo({required this.controller, required this.name});

  final VideoPlayerController? controller;
  final String name;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final ready = c != null && c.value.isInitialized;
    return Semantics(
      label: '$name demonstration',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: AspectRatio(
          aspectRatio: ready ? c.value.aspectRatio : 16 / 9,
          child: Container(
            color: Palette.paperDeep,
            child: ready
                ? GestureDetector(
                    onTap: () => c.value.isPlaying ? c.pause() : c.play(),
                    child: VideoPlayer(c),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

/// Start, stop and reset for a held exercise such as the plank.
class _HoldTimer extends StatelessWidget {
  const _HoldTimer({
    required this.countdown,
    required this.now,
    required this.onToggle,
    required this.onReset,
  });

  final Countdown countdown;
  final DateTime now;
  final VoidCallback onToggle;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final c = countdown;
    final label = c.running
        ? 'HOLD'
        : c.over
        ? 'TIME\'S UP'
        : c.paused
        ? 'STOPPED'
        : 'TIMER';
    final dark = c.running;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      decoration: BoxDecoration(
        color: dark
            ? Palette.ink
            : c.over
            ? Palette.rust
            : Palette.paperDeep,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: lora(
                    13,
                    weight: FontWeight.w600,
                    letterSpacing: 2,
                    color: dark || c.over ? Palette.paperDeep : Palette.rust,
                  ),
                ),
                Text(
                  clockText(c.secondsLeft(now)),
                  semanticsLabel: '${c.secondsLeft(now)} seconds',
                  style: lora(
                    40,
                    weight: FontWeight.w600,
                    features: tabular,
                    color: dark || c.over ? Palette.paper : Palette.ink,
                  ),
                ),
              ],
            ),
          ),
          MinHeight(
            tapSize,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: dark ? Palette.paper : Palette.ink,
                foregroundColor: dark ? Palette.ink : Palette.paper,
              ),
              onPressed: onToggle,
              child: Text(c.running ? 'Stop' : 'Start'),
            ),
          ),
          const SizedBox(width: 6),
          MinHeight(
            tapSize,
            child: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: dark || c.over ? Palette.paper : Palette.ink,
              ),
              onPressed: c.idle ? null : onReset,
              child: const Text('Reset'),
            ),
          ),
        ],
      ),
    );
  }
}

class _RestButton extends StatelessWidget {
  const _RestButton({
    required this.seconds,
    required this.running,
    required this.left,
    required this.over,
    required this.onTap,
  });

  final int seconds;
  final bool running;
  final int left;
  final bool over;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = running
        ? (Palette.ink, Palette.paper)
        : over
        ? (Palette.rust, Palette.paper)
        : (Colors.transparent, Palette.ink);
    return Semantics(
      button: true,
      label: running
          ? 'Resting, $left seconds left. Tap to stop.'
          : over
          ? 'Rest over. Tap to rest again.'
          : 'Start a $seconds second rest',
      excludeSemantics: true,
      child: SizedBox(
        height: 64,
        child: Material(
          color: bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
            side: const BorderSide(color: Palette.ink, width: 1.5),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: onTap,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      running
                          ? clockText(left)
                          : over
                          ? 'Rest over'
                          : 'Rest $seconds s',
                      style: lora(
                        running ? 26 : 19,
                        weight: FontWeight.w600,
                        color: fg,
                        features: running ? tabular : null,
                      ),
                    ),
                    if (running || over)
                      Text(
                        running
                            ? 'Resting · tap to stop'
                            : 'Start the next round',
                        style: lora(12, color: fg),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BarButton extends StatelessWidget {
  const _BarButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: Text(label, textAlign: TextAlign.center)),
        const SizedBox(width: 6),
        Icon(icon, size: 20),
      ],
    );
    return MinHeight(
      64,
      child: filled
          ? FilledButton(onPressed: onTap, child: child)
          : OutlinedButton(onPressed: onTap, child: child),
    );
  }
}

/// "Clip: MuscleWiki" and a link to the exercise's MuscleWiki page, which
/// their terms ask for wherever the clips are shown.
class _ClipCredit extends StatelessWidget {
  const _ClipCredit({required this.credit, required this.formGuide});

  final String? credit;
  final String? formGuide;

  @override
  Widget build(BuildContext context) {
    final guide = formGuide;
    return Row(
      children: [
        if (credit != null)
          Expanded(
            child: Text('Clip: $credit', style: lora(13, color: Palette.muted)),
          )
        else
          const Spacer(),
        if (guide != null)
          TextButton.icon(
            onPressed: () => unawaited(
              launchUrl(Uri.parse(guide), mode: LaunchMode.externalApplication),
            ),
            icon: const Icon(Icons.open_in_new, size: 16),
            label: Text(
              'Form guide',
              style: lora(14, weight: FontWeight.w600, color: Palette.rust),
            ),
            style: TextButton.styleFrom(
              foregroundColor: Palette.rust,
              minimumSize: const Size(0, 44),
            ),
          ),
      ],
    );
  }
}
