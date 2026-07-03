import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_x.dart';
import '../application/glossary_index.dart';
import 'glossary_term_sheet.dart';

/// Rend un texte en rendant **cliquables** les termes du glossaire qu'il
/// contient (définition affichée en feuille du bas). Repli sur du texte simple
/// tant que l'index n'est pas chargé.
class GlossaryText extends ConsumerStatefulWidget {
  const GlossaryText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  ConsumerState<GlossaryText> createState() => _GlossaryTextState();
}

class _GlossaryTextState extends ConsumerState<GlossaryText> {
  final List<TapGestureRecognizer> _recognizers = [];

  void _clearRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  @override
  void dispose() {
    _clearRecognizers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(glossaryIndexProvider).value;
    final pattern = index?.pattern;
    if (index == null || pattern == null) {
      return Text(widget.text, style: widget.style);
    }

    _clearRecognizers();
    final termStyle = TextStyle(
      color: context.colors.secondary,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
      decorationStyle: TextDecorationStyle.dotted,
      decorationColor: context.colors.secondary,
    );

    final spans = <InlineSpan>[];
    var last = 0;
    for (final m in pattern.allMatches(widget.text)) {
      if (m.start > last) {
        spans.add(TextSpan(text: widget.text.substring(last, m.start)));
      }
      final matched = m.group(0)!;
      final term = index.lookup(matched);
      if (term == null) {
        spans.add(TextSpan(text: matched));
      } else {
        final rec = TapGestureRecognizer()
          ..onTap = () => showGlossaryTermSheet(context, term);
        _recognizers.add(rec);
        spans.add(TextSpan(text: matched, style: termStyle, recognizer: rec));
      }
      last = m.end;
    }
    if (last < widget.text.length) {
      spans.add(TextSpan(text: widget.text.substring(last)));
    }

    return Text.rich(TextSpan(children: spans), style: widget.style);
  }
}
