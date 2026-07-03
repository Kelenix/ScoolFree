import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_x.dart';
import '../../domain/quiz_models.dart';
import 'question_prompt.dart';

/// Format match_pairs : associer chaque terme (gauche) à sa valeur (droite) par
/// tapotements. Chaque paire reçoit une couleur pour visualiser la connexion.
class MatchPairsQuestionView extends StatefulWidget {
  const MatchPairsQuestionView({
    super.key,
    required this.question,
    required this.revealed,
    required this.onChanged,
  });

  final QuizQuestion question;
  final AnswerResult? revealed;
  final ValueChanged<Map<String, dynamic>?> onChanged;

  @override
  State<MatchPairsQuestionView> createState() => _MatchPairsQuestionViewState();
}

class _MatchPairsQuestionViewState extends State<MatchPairsQuestionView> {
  static const _palette = [
    AppColors.primary,
    AppColors.secondary,
    AppColors.streakFlame,
    AppColors.legendary,
    AppColors.xpGold,
  ];

  final Map<String, String> _matches = {}; // left -> right
  String? _selectedLeft;

  Color _colorForLeft(int leftIndex) => _palette[leftIndex % _palette.length];

  void _tapLeft(int index, String left) {
    if (widget.revealed != null) return;
    setState(() {
      if (_matches.containsKey(left)) {
        _matches.remove(left); // défaire l'association
        _selectedLeft = null;
      } else {
        _selectedLeft = _selectedLeft == left ? null : left;
      }
    });
    _report();
  }

  void _tapRight(String right) {
    if (widget.revealed != null || _selectedLeft == null) return;
    setState(() {
      _matches.removeWhere((k, v) => v == right); // right utilisé une seule fois
      _matches[_selectedLeft!] = right;
      _selectedLeft = null;
    });
    _report();
  }

  void _report() {
    if (_matches.length == widget.question.lefts.length) {
      widget.onChanged({
        'pairs': _matches.entries
            .map((e) => {'left': e.key, 'right': e.value})
            .toList(),
      });
    } else {
      widget.onChanged(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    return ListView(
      padding: AppSpacing.screenPadding,
      children: [
        QuestionPrompt(text: q.questionText),
        const SizedBox(height: AppSpacing.xl),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  for (int i = 0; i < q.lefts.length; i++) ...[
                    _PairTile(
                      label: q.lefts[i],
                      mono: true,
                      selected: _selectedLeft == q.lefts[i],
                      color: _matches.containsKey(q.lefts[i])
                          ? _colorForLeft(i)
                          : null,
                      onTap: () => _tapLeft(i, q.lefts[i]),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                children: [
                  for (final right in q.rights) ...[
                    _PairTile(
                      label: right,
                      mono: false,
                      selected: false,
                      color: _rightColor(right, q.lefts),
                      onTap: () => _tapRight(right),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Color? _rightColor(String right, List<String> lefts) {
    for (final entry in _matches.entries) {
      if (entry.value == right) {
        return _colorForLeft(lefts.indexOf(entry.key));
      }
    }
    return null;
  }
}

class _PairTile extends StatelessWidget {
  const _PairTile({
    required this.label,
    required this.selected,
    required this.color,
    required this.mono,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color? color;
  final bool mono;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color border = color ??
        (selected ? context.colors.primary : context.scool.border);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppRadius.card,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          constraints: const BoxConstraints(minHeight: AppTouch.minTarget),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: color?.withValues(alpha: 0.12) ??
                (selected
                    ? context.colors.primary.withValues(alpha: 0.10)
                    : context.theme.cardTheme.color),
            borderRadius: AppRadius.card,
            border: Border.all(color: border, width: 2),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: mono
                ? TextStyle(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w700,
                    color: context.text.titleMedium!.color)
                : context.text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
