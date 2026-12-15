// Widgets used on the Quiz screen: answer option, timer ring,
// progress segments, and the feedback banner.

import 'package:flutter/material.dart';

import '../data/questions.dart';
import '../models/question.dart';
import '../theme.dart';
import 'common.dart';
// (common.dart provides PressableScale used by OptionTile)

enum OptionState { idle, correct, wrong, faded }

enum FeedbackKind { correct, wrong, timeout }

/// One answer button. Animates its color, size and opacity after answering.
/// INTERACTIVE: Affordance - looks like a button, with a letter badge.
/// INTERACTIVE: Consistency - every option has the same shape and layout.
/// INTERACTIVE: Feedback - green ✓ for the right answer, red ✗ for yours if wrong.
class OptionTile extends StatelessWidget {
  final String label;
  final String text;
  final OptionState state;
  final VoidCallback? onTap;

  const OptionTile({
    super.key,
    required this.label,
    required this.text,
    required this.state,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final idleBg = isDark ? AppColors.darkCard : Colors.white;

    final (
      Color bg,
      Color fg,
      Color badgeBg,
      Color badgeFg,
      Color border,
      IconData? icon,
    ) = switch (state) {
      OptionState.idle => (
          idleBg,
          scheme.onSurface,
          scheme.primary.withAlpha(30),
          scheme.primary,
          scheme.outlineVariant.withAlpha(120),
          null,
        ),
      OptionState.correct => (
          AppColors.correct,
          Colors.white,
          Colors.white.withAlpha(60),
          Colors.white,
          AppColors.correct,
          Icons.check_circle_rounded,
        ),
      OptionState.wrong => (
          AppColors.wrong,
          Colors.white,
          Colors.white.withAlpha(60),
          Colors.white,
          AppColors.wrong,
          Icons.cancel_rounded,
        ),
      OptionState.faded => (
          idleBg,
          scheme.onSurface,
          scheme.onSurface.withAlpha(20),
          scheme.onSurface.withAlpha(150),
          Colors.transparent,
          null,
        ),
    };

    final glow = switch (state) {
      OptionState.correct => AppColors.correct.withAlpha(90),
      OptionState.wrong => AppColors.wrong.withAlpha(90),
      _ => Colors.black.withAlpha(isDark ? 40 : 12),
    };

    return Semantics(
      button: true,
      enabled: onTap != null,
      label: 'Option $label: $text',
      child: AnimatedOpacity(
        opacity: state == OptionState.faded ? 0.45 : 1,
        duration: const Duration(milliseconds: 300),
        child: AnimatedScale(
          scale: state == OptionState.correct ? 1.02 : 1,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: PressableScale(
              onTap: onTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: border, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: glow,
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          color: badgeFg,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        text,
                        style: TextStyle(
                          color: fg,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (icon != null) Icon(icon, color: fg),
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

/// Smooth circular countdown. Turns red and grows in the last 5 seconds.
/// INTERACTIVE: Visibility of system status - time left is always visible.
class TimerRing extends StatelessWidget {
  final int secondsLeft;

  const TimerRing({super.key, required this.secondsLeft});

  @override
  Widget build(BuildContext context) {
    final urgent = secondsLeft <= 5;
    final color = urgent ? AppColors.wrong : Theme.of(context).colorScheme.primary;

    return Semantics(
      label: '$secondsLeft seconds left',
      child: SizedBox(
        width: 56,
        height: 56,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: secondsLeft / secondsPerQuestion),
          duration: const Duration(milliseconds: 900),
          builder: (context, value, _) => Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CircularProgressIndicator(
                  value: value.clamp(0.0, 1.0),
                  strokeWidth: 5,
                  strokeCap: StrokeCap.round,
                  color: color,
                  backgroundColor: color.withAlpha(35),
                ),
              ),
              AnimatedScale(
                scale: urgent ? 1.15 : 1,
                duration: const Duration(milliseconds: 200),
                child: Text(
                  '$secondsLeft',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: color,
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

/// One small bar per question: green = right, red = wrong,
/// orange = time out, purple = current, grey = not reached yet.
/// INTERACTIVE: Visibility - the user sees their whole journey at a glance.
class ProgressSegments extends StatelessWidget {
  final int total;
  final int current;
  final List<AnswerRecord> records;

  const ProgressSegments({
    super.key,
    required this.total,
    required this.current,
    required this.records,
  });

  Color _colorFor(int i, ColorScheme scheme) {
    if (i < records.length) {
      final r = records[i];
      if (r.selectedIndex == null) return AppColors.timeout;
      return r.isCorrect ? AppColors.correct : AppColors.wrong;
    }
    if (i == current) return scheme.primary;
    return scheme.onSurface.withAlpha(30);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (var i = 0; i < total; i++)
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: _colorFor(i, scheme),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
      ],
    );
  }
}

/// Message shown right after answering.
/// INTERACTIVE: Feedback - immediate, clear, and tells the right answer.
class FeedbackBanner extends StatelessWidget {
  final FeedbackKind kind;
  final String correctAnswer;

  const FeedbackBanner({
    super.key,
    required this.kind,
    required this.correctAnswer,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final (Color color, IconData icon, String title, String? subtitle) =
        switch (kind) {
      FeedbackKind.correct => (
          AppColors.correct,
          Icons.celebration_rounded,
          'Correct! Great job 🎉',
          null,
        ),
      FeedbackKind.wrong => (
          AppColors.wrong,
          Icons.sentiment_dissatisfied_rounded,
          'Not quite!',
          'Correct answer: $correctAnswer',
        ),
      FeedbackKind.timeout => (
          AppColors.timeout,
          Icons.timer_off_rounded,
          "Time's up! ⏰",
          'Correct answer: $correctAnswer',
        ),
    };

    // Darker text in light mode, lighter in dark mode, for readability.
    final textColor = isDark
        ? Color.lerp(color, Colors.white, 0.25)!
        : Color.lerp(color, Colors.black, 0.35)!;

    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withAlpha(isDark ? 45 : 30),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withAlpha(130)),
        ),
        child: Row(
          children: [
            Icon(icon, color: textColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small colored box with a number, used on the Result screen.
class StatTile extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final IconData icon;

  const StatTile({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 4),
          Text(
            '$value',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          Text(
            label,
            maxLines: 1,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
