// Colorful card for picking a quiz category on the Home screen.

import 'package:flutter/material.dart';

import '../data/questions.dart';
import 'common.dart';

/// INTERACTIVE: Affordance - big tappable cards that clearly look selectable.
/// INTERACTIVE: Feedback - the selected card grows a white border, glow and ✓.
class CategoryCard extends StatelessWidget {
  final QuizCategory category;
  final bool selected;
  final int? bestScore;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.selected,
    required this.bestScore,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = category.colors;
    final total = category.questions.length;

    return Semantics(
      button: true,
      selected: selected,
      label: '${category.name} category',
      child: PressableScale(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected ? Colors.white : Colors.transparent,
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.first.withAlpha(selected ? 140 : 55),
                blurRadius: selected ? 24 : 12,
                offset: Offset(0, selected ? 10 : 6),
              ),
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(60),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(category.icon, color: Colors.white),
                  ),
                  const Spacer(),
                  Text(
                    category.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    bestScore == null
                        ? '$total questions'
                        : 'Best: $bestScore/$total',
                    style: TextStyle(
                      color: Colors.white.withAlpha(225),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Positioned(
                top: 0,
                right: 0,
                child: AnimatedScale(
                  scale: selected ? 1 : 0,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutBack,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle_rounded,
                      color: colors.first,
                      size: 24,
                    ),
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
