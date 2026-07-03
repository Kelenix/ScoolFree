import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_x.dart';
import '../../domain/quiz_models.dart';
import 'code_block.dart';
import 'question_prompt.dart';

/// Vue des formats à choix unique : QCM, Vrai/Faux, Fill the Blank, Spot the
/// Output, Bug Hunting. Après validation, met en évidence la bonne réponse
/// (vert) et l'erreur choisie (rouge).
class ChoiceQuestionView extends StatefulWidget {
  const ChoiceQuestionView({
    super.key,
    required this.question,
    required this.revealed,
    required this.onChanged,
  });

  final QuizQuestion question;
  final AnswerResult? revealed;
  final ValueChanged<Map<String, dynamic>?> onChanged;

  @override
  State<ChoiceQuestionView> createState() => _ChoiceQuestionViewState();
}

class _ChoiceQuestionViewState extends State<ChoiceQuestionView> {
  String? _selected;

  void _select(String key) {
    if (widget.revealed != null) return;
    setState(() => _selected = key);
    widget.onChanged({'key': key});
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    return ListView(
      padding: AppSpacing.screenPadding,
      children: [
        QuestionPrompt(text: q.questionText),
        if (q.codeSnippet != null && q.codeSnippet!.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          CodeBlock(q.codeSnippet!),
        ],
        const SizedBox(height: AppSpacing.xl),
        for (final opt in q.options) ...[
          _OptionTile(
            content: opt.content,
            state: _stateFor(opt.key),
            onTap: () => _select(opt.key),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }

  _OptionState _stateFor(String key) {
    final revealed = widget.revealed;
    if (revealed == null) {
      return _selected == key ? _OptionState.selected : _OptionState.idle;
    }
    if (revealed.correctChoiceKeys.contains(key)) return _OptionState.correct;
    if (_selected == key) return _OptionState.wrong;
    return _OptionState.idle;
  }
}

enum _OptionState { idle, selected, correct, wrong }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.content,
    required this.state,
    required this.onTap,
  });

  final String content;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scool = context.scool;
    late final Color border;
    late final Color fill;
    Color textColor = context.text.titleMedium!.color!;
    IconData? trailing;
    Color? trailingColor;

    switch (state) {
      case _OptionState.idle:
        border = scool.border;
        fill = context.theme.cardTheme.color!;
      case _OptionState.selected:
        border = context.colors.primary;
        fill = context.colors.primary.withValues(alpha: 0.10);
      case _OptionState.correct:
        border = scool.success;
        fill = scool.successContainer;
        textColor = scool.success;
        trailing = Icons.check_circle_rounded;
        trailingColor = scool.success;
      case _OptionState.wrong:
        border = scool.danger;
        fill = scool.dangerContainer;
        textColor = scool.danger;
        trailing = Icons.cancel_rounded;
        trailingColor = scool.danger;
    }

    return Semantics(
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: AppRadius.card,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            constraints: const BoxConstraints(minHeight: AppTouch.minTarget),
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: AppRadius.card,
              border: Border.all(color: border, width: 2),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    content,
                    style: context.text.titleMedium?.copyWith(
                        color: textColor, fontWeight: FontWeight.w600),
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Icon(trailing, color: trailingColor),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
