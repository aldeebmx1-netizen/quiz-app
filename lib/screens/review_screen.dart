// SCREEN 4 - Review: every question with your answer and the right one,
// with a filter for All / Right / Wrong.

import 'package:flutter/material.dart';

import '../models/question.dart';
import '../theme.dart';
import '../widgets/common.dart';

enum ReviewFilter { all, right, wrong }

class ReviewScreen extends StatefulWidget {
  final List<AnswerRecord> records;

  const ReviewScreen({super.key, required this.records});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  ReviewFilter _filter = ReviewFilter.all;

  List<AnswerRecord> get _visible => switch (_filter) {
        ReviewFilter.all => widget.records,
        ReviewFilter.right => widget.records.where((r) => r.isCorrect).toList(),
        ReviewFilter.wrong =>
          widget.records.where((r) => !r.isCorrect).toList(),
      };

  @override
  Widget build(BuildContext context) {
    final records = widget.records;
    final right = records.where((r) => r.isCorrect).length;
    final wrong = records.length - right;
    final visible = _visible;

    return AppScaffold(
      appBar: AppBar(
        title: const Text(
          'Review Answers',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // INTERACTIVE: User control - filter what you want to see.
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 14),
            child: SegmentedButton<ReviewFilter>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: ReviewFilter.all,
                  label: Text('All (${records.length})'),
                ),
                ButtonSegment(
                  value: ReviewFilter.right,
                  label: Text('Right ($right)'),
                ),
                ButtonSegment(
                  value: ReviewFilter.wrong,
                  label: Text('Wrong ($wrong)'),
                ),
              ],
              selected: {_filter},
              onSelectionChanged: (s) => setState(() => _filter = s.first),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: visible.isEmpty
                  ? Center(
                      key: ValueKey('empty$_filter'),
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          _filter == ReviewFilter.wrong
                              ? 'No mistakes — perfect round! 🎉'
                              : 'No right answers yet — try again! 💪',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    )
                  : ListView.separated(
                      key: ValueKey(_filter),
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                      itemCount: visible.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final record = visible[i];
                        return _ReviewCard(
                          number: records.indexOf(record) + 1,
                          record: record,
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final int number;
  final AnswerRecord record;

  const _ReviewCard({required this.number, required this.record});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final q = record.question;
    final selected = record.selectedIndex;

    final (IconData statusIcon, Color statusColor) = selected == null
        ? (Icons.timer_off_rounded, AppColors.timeout)
        : record.isCorrect
            ? (Icons.check_circle_rounded, AppColors.correct)
            : (Icons.cancel_rounded, AppColors.wrong);

    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(35),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$number',
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  q.text,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 8),
              Icon(statusIcon, color: statusColor),
            ],
          ),
          const SizedBox(height: 12),
          for (var j = 0; j < q.options.length; j++)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Icon(
                    j == q.correctIndex
                        ? Icons.check_circle_rounded
                        : j == selected
                            ? Icons.cancel_rounded
                            : Icons.circle_outlined,
                    size: 20,
                    color: j == q.correctIndex
                        ? AppColors.correct
                        : j == selected
                            ? AppColors.wrong
                            : scheme.outlineVariant,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      q.options[j],
                      style: TextStyle(
                        fontWeight: j == q.correctIndex || j == selected
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: j == q.correctIndex || j == selected
                            ? scheme.onSurface
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (selected == null)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                '⏰ You ran out of time on this one',
                style: TextStyle(
                  color: AppColors.timeout,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
