// SCREEN 3 - Result: animated score ring, stats, and what to do next.

import 'package:flutter/material.dart';

import '../data/questions.dart';
import '../models/question.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/quiz_widgets.dart';
import 'quiz_screen.dart';
import 'review_screen.dart';

class ResultScreen extends StatelessWidget {
  final String playerName;
  final QuizCategory category;
  final int score;
  final bool isNewBest;
  final List<AnswerRecord> records;

  const ResultScreen({
    super.key,
    required this.playerName,
    required this.category,
    required this.score,
    required this.isNewBest,
    required this.records,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = records.length;
    final percent = total == 0 ? 0.0 : score / total;
    final timeouts = records.where((r) => r.selectedIndex == null).length;
    final wrong = total - score - timeouts;

    final (String emoji, String title) = percent >= 0.8
        ? ('🏆', 'Excellent!')
        : percent >= 0.5
            ? ('👏', 'Good job!')
            : ('💪', 'Keep practicing!');

    return AppScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          const Row(children: [Spacer(), ThemeToggleButton()]),

          // Emoji pops in with a bounce
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 900),
            curve: Curves.elasticOut,
            builder: (context, v, child) =>
                Transform.scale(scale: v, child: child),
            child: Text(
              emoji,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 80),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            '$playerName · ${category.name}',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          if (isNewBest && score > 0)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Center(
                child: InfoPill(
                  color: AppColors.timeout,
                  leading: Text('🏅'),
                  text: 'New best score!',
                ),
              ),
            ),
          const SizedBox(height: 24),

          GlassCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Score ring fills up and the number counts up.
                SizedBox(
                  width: 170,
                  height: 170,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: percent),
                    duration: const Duration(milliseconds: 1200),
                    curve: Curves.easeOutCubic,
                    builder: (context, v, _) => Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: CircularProgressIndicator(
                            value: v,
                            strokeWidth: 14,
                            strokeCap: StrokeCap.round,
                            backgroundColor: scheme.primary.withAlpha(30),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${(v * total).round()}/$total',
                              style: theme.textTheme.headlineLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              '${(v * 100).round()}%',
                              style: TextStyle(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        label: 'Correct',
                        value: score,
                        color: AppColors.correct,
                        icon: Icons.check_circle_rounded,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatTile(
                        label: 'Wrong',
                        value: wrong,
                        color: AppColors.wrong,
                        icon: Icons.cancel_rounded,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatTile(
                        label: 'Time out',
                        value: timeouts,
                        color: AppColors.timeout,
                        icon: Icons.timer_off_rounded,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // INTERACTIVE: Navigation - clear choices for what to do next.
          FilledButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ReviewScreen(records: records)),
            ),
            icon: const Icon(Icons.fact_check_rounded),
            label: const Text('Review Answers'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    QuizScreen(playerName: playerName, category: category),
              ),
            ),
            icon: const Icon(Icons.replay_rounded),
            label: const Text('Play Again'),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () =>
                Navigator.popUntil(context, (route) => route.isFirst),
            icon: const Icon(Icons.home_rounded),
            label: const Text('Back to Home'),
          ),
        ],
      ),
    );
  }
}
