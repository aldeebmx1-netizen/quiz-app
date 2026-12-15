// SCREEN 2 - Quiz: one question at a time, 15-second timer, animated
// colored feedback, streaks, keyboard shortcuts, and a confirm-before-leave.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/questions.dart';
import '../data/score_store.dart';
import '../models/question.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/quiz_widgets.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  final String playerName;
  final QuizCategory category;

  const QuizScreen({
    super.key,
    required this.playerName,
    required this.category,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen>
    with SingleTickerProviderStateMixin {
  late final List<Question> _questions = shuffledQuestions(widget.category);
  final List<AnswerRecord> _records = [];

  // Shakes the options when the answer is wrong.
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  int _index = 0;
  int _score = 0;
  int _streak = 0;
  int? _selected;
  bool _answered = false;
  int _secondsLeft = secondsPerQuestion;
  Timer? _timer;

  Question get _current => _questions[_index];
  bool get _isLast => _index == _questions.length - 1;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shake.dispose();
    super.dispose();
  }

  // ---------- Timer ----------
  void _startTimer([int seconds = secondsPerQuestion]) {
    _timer?.cancel();
    _secondsLeft = seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) {
        timer.cancel();
        _onTimeUp();
      }
    });
  }

  void _onTimeUp() {
    setState(() {
      _answered = true;
      _selected = null;
      _streak = 0;
      _records.add(AnswerRecord(_current, null));
    });
    HapticFeedback.mediumImpact();
  }

  // ---------- Answering ----------
  void _selectOption(int i) {
    // INTERACTIVE: Constraints - only one answer per question.
    if (_answered || i >= _current.options.length) return;
    _timer?.cancel();
    final isCorrect = i == _current.correctIndex;
    setState(() {
      _answered = true;
      _selected = i;
      if (isCorrect) {
        _score++;
        _streak++;
      } else {
        _streak = 0;
      }
      _records.add(AnswerRecord(_current, i));
    });
    // INTERACTIVE: Feedback - vibration + shake when wrong.
    if (isCorrect) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.heavyImpact();
      _shake.forward(from: 0);
    }
  }

  void _next() {
    if (!_answered) return;
    if (_isLast) {
      _timer?.cancel();
      final isNewBest = ScoreStore.submit(widget.category.name, _score);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            playerName: widget.playerName,
            category: widget.category,
            score: _score,
            isNewBest: isNewBest,
            records: List.unmodifiable(_records),
          ),
        ),
      );
      return;
    }
    setState(() {
      _index++;
      _answered = false;
      _selected = null;
    });
    _startTimer();
  }

  // ---------- Leaving ----------
  // INTERACTIVE: Error prevention - confirm before losing progress.
  Future<void> _confirmExit() async {
    final timerWasRunning = !_answered;
    _timer?.cancel(); // pause while the dialog is open

    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.logout_rounded),
        title: const Text('Leave the quiz?'),
        content: const Text('Your progress in this round will be lost.'),
        actions: [
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(88, 44)),
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Stay'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (leave == true) {
      Navigator.pop(context);
    } else if (timerWasRunning) {
      _startTimer(_secondsLeft); // resume where it stopped
    }
  }

  OptionState _stateFor(int i) {
    if (!_answered) return OptionState.idle;
    if (i == _current.correctIndex) return OptionState.correct;
    if (i == _selected) return OptionState.wrong;
    return OptionState.faded;
  }

  FeedbackKind get _feedbackKind {
    if (_selected == null) return FeedbackKind.timeout;
    return _selected == _current.correctIndex
        ? FeedbackKind.correct
        : FeedbackKind.wrong;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final q = _current;
    final category = widget.category;
    final isWide = MediaQuery.sizeOf(context).width > 600;

    return PopScope(
      canPop: false, // the Android back button opens the confirm dialog
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      // INTERACTIVE: Flexibility & efficiency - keyboard shortcuts
      // (1-4 or A-D to answer, Enter for next) for computer users.
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.digit1): () => _selectOption(0),
          const SingleActivator(LogicalKeyboardKey.digit2): () => _selectOption(1),
          const SingleActivator(LogicalKeyboardKey.digit3): () => _selectOption(2),
          const SingleActivator(LogicalKeyboardKey.digit4): () => _selectOption(3),
          const SingleActivator(LogicalKeyboardKey.keyA): () => _selectOption(0),
          const SingleActivator(LogicalKeyboardKey.keyB): () => _selectOption(1),
          const SingleActivator(LogicalKeyboardKey.keyC): () => _selectOption(2),
          const SingleActivator(LogicalKeyboardKey.keyD): () => _selectOption(3),
          const SingleActivator(LogicalKeyboardKey.enter): _next,
        },
        child: Focus(
          autofocus: true,
          child: AppScaffold(
            maxWidth: 640,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top bar: close, category, timer
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      IconButton.filledTonal(
                        tooltip: 'Leave quiz',
                        onPressed: _confirmExit,
                        icon: const Icon(Icons.close_rounded),
                      ),
                      Expanded(
                        child: Center(
                          child: InfoPill(
                            color: category.colors.first,
                            leading: Icon(category.icon,
                                size: 16, color: category.colors.first),
                            text: category.name,
                          ),
                        ),
                      ),
                      TimerRing(secondsLeft: _secondsLeft),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // INTERACTIVE: Visibility - progress through the quiz.
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: ProgressSegments(
                    total: _questions.length,
                    current: _index,
                    records: _records,
                  ),
                ),
                const SizedBox(height: 12),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    children: [
                      Text(
                        'Question ${_index + 1}/${_questions.length}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        transitionBuilder: (child, anim) =>
                            ScaleTransition(scale: anim, child: child),
                        child: _streak >= 2
                            ? InfoPill(
                                key: ValueKey('streak$_streak'),
                                color: AppColors.timeout,
                                leading: const Text('🔥'),
                                text: '$_streak in a row',
                              )
                            : const SizedBox.shrink(),
                      ),
                      const SizedBox(width: 8),
                      InfoPill(
                        color: scheme.primary,
                        leading: Icon(Icons.star_rounded,
                            size: 16, color: scheme.primary),
                        text: '$_score',
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                    children: [
                      // Animation: each new question slides in.
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.12, 0),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        ),
                        child: Column(
                          key: ValueKey(_index),
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            GlassCard(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                q.text,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  height: 1.35,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            AnimatedBuilder(
                              animation: _shake,
                              builder: (context, child) {
                                final t = _shake.value;
                                final dx =
                                    math.sin(t * math.pi * 6) * 12 * (1 - t);
                                return Transform.translate(
                                  offset: Offset(dx, 0),
                                  child: child,
                                );
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (var i = 0; i < q.options.length; i++)
                                    OptionTile(
                                      label: 'ABCD'[i],
                                      text: q.options[i],
                                      state: _stateFor(i),
                                      onTap: _answered
                                          ? null
                                          : () => _selectOption(i),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SizeTransition(sizeFactor: anim, child: child),
                        ),
                        child: _answered
                            ? FeedbackBanner(
                                key: ValueKey('feedback$_index'),
                                kind: _feedbackKind,
                                correctAnswer: q.options[q.correctIndex],
                              )
                            : const SizedBox.shrink(),
                      ),
                      if (isWide && !_answered)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Tip: press 1–4 (or A–D) to answer, Enter for next',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ),
                    ],
                  ),
                ),

                // INTERACTIVE: User control - the user decides when to move on.
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SizeTransition(sizeFactor: anim, child: child),
                  ),
                  child: _answered
                      ? Padding(
                          key: const ValueKey('next'),
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                          child: FilledButton.icon(
                            onPressed: _next,
                            icon: Icon(_isLast
                                ? Icons.emoji_events_rounded
                                : Icons.arrow_forward_rounded),
                            label: Text(_isLast ? 'See Result' : 'Next Question'),
                          ),
                        )
                      : const SizedBox.shrink(key: ValueKey('none')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
