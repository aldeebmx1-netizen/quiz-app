// SCREEN 1 - Home: enter your name, pick a category, start the quiz.

import 'package:flutter/material.dart';

import '../data/questions.dart';
import '../data/score_store.dart';
import '../theme.dart';
import '../widgets/category_card.dart';
import '../widgets/common.dart';
import 'quiz_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _nameController = TextEditingController();
  QuizCategory? _category;

  bool get _hasName => _nameController.text.trim().isNotEmpty;

  // INTERACTIVE: Constraints - Start works only after a name and a category.
  bool get _canStart => _hasName && _category != null;

  String get _hint =>
      !_hasName ? 'Enter your name to continue' : 'Pick a category to start';

  Future<void> _startQuiz() async {
    FocusScope.of(context).unfocus(); // hide the keyboard
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizScreen(
          playerName: _nameController.text.trim(),
          category: _category!,
        ),
      ),
    );
    if (mounted) setState(() {}); // refresh the "Best" scores on the cards
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AppScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        children: [
          // Top bar: logo + name + dark mode
          Row(
            children: [
              const AppLogo(size: 44),
              const SizedBox(width: 12),
              Text(
                'Quiz Time',
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              const ThemeToggleButton(),
            ],
          ),
          const SizedBox(height: 32),

          Text(
            'Ready to challenge\nyour brain? 🧠',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$secondsPerQuestion seconds per question · 4 categories',
            style: theme.textTheme.bodyLarge
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 28),

          // Name input with a check mark once filled
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              hintText: 'Your name',
              prefixIcon: const Icon(Icons.person_rounded),
              suffixIcon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: _hasName
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.correct,
                        key: ValueKey('ok'),
                      )
                    : const SizedBox.shrink(key: ValueKey('empty')),
              ),
            ),
            // Rebuild so the Start button enables/disables while typing.
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 28),

          Text(
            'Pick a category',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.95,
            children: [
              for (final c in quizCategories)
                CategoryCard(
                  category: c,
                  selected: _category == c,
                  bestScore: ScoreStore.bestFor(c.name),
                  onTap: () => setState(() => _category = c),
                ),
            ],
          ),
          const SizedBox(height: 28),

          FilledButton.icon(
            onPressed: _canStart ? _startQuiz : null,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Start Quiz'),
          ),
          const SizedBox(height: 10),

          // INTERACTIVE: Visibility - explain why Start is disabled.
          AnimatedOpacity(
            opacity: _canStart ? 0 : 1,
            duration: const Duration(milliseconds: 250),
            child: Text(
              _hint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
