import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_x.dart';
import '../../domain/quiz_models.dart';
import 'question_prompt.dart';

/// Format drag_drop : réordonner des lignes de code. Toute permutation est
/// soumissible ; la validation se fait côté serveur.
class DragDropQuestionView extends StatefulWidget {
  const DragDropQuestionView({
    super.key,
    required this.question,
    required this.revealed,
    required this.onChanged,
  });

  final QuizQuestion question;
  final AnswerResult? revealed;
  final ValueChanged<Map<String, dynamic>?> onChanged;

  @override
  State<DragDropQuestionView> createState() => _DragDropQuestionViewState();
}

class _DragDropQuestionViewState extends State<DragDropQuestionView> {
  late List<QuizOption> _order;

  @override
  void initState() {
    super.initState();
    _order = [...widget.question.options];
    // Toute disposition initiale est déjà une réponse valide à soumettre.
    WidgetsBinding.instance.addPostFrameCallback((_) => _report());
  }

  void _report() =>
      widget.onChanged({'order': _order.map((o) => o.key).toList()});

  void _onReorder(int oldIndex, int newIndex) {
    if (widget.revealed != null) return;
    setState(() {
      if (newIndex > oldIndex) newIndex -= 1;
      final item = _order.removeAt(oldIndex);
      _order.insert(newIndex, item);
    });
    _report();
  }

  @override
  Widget build(BuildContext context) {
    final locked = widget.revealed != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
          child: QuestionPrompt(text: widget.question.questionText),
        ),
        const SizedBox(height: AppSpacing.lg),
        Expanded(
          child: ReorderableListView(
            padding: AppSpacing.screenPadding,
            buildDefaultDragHandles: !locked,
            onReorder: _onReorder,
            children: [
              for (int i = 0; i < _order.length; i++)
                _LineTile(
                  key: ValueKey(_order[i].key),
                  index: i,
                  content: _order[i].content,
                  locked: locked,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LineTile extends StatelessWidget {
  const _LineTile({
    super.key,
    required this.index,
    required this.content,
    required this.locked,
  });

  final int index;
  final String content;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2B34),
        borderRadius: AppRadius.card,
        border: Border.all(color: const Color(0xFF2C3E48), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.colors.primary.withValues(alpha: 0.9),
              shape: BoxShape.circle,
            ),
            child: Text('${index + 1}',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12)),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              content,
              style: GoogleFonts.robotoMono(
                  fontSize: 13, color: const Color(0xFFE6EDF3)),
            ),
          ),
          if (!locked)
            Icon(Icons.drag_handle_rounded, color: context.scool.textMuted),
        ],
      ),
    );
  }
}
