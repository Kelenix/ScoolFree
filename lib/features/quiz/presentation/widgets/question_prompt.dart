import 'package:flutter/material.dart';

import '../../../../core/theme/theme_x.dart';

/// Énoncé de la question, mis en avant de façon lisible et aérée.
class QuestionPrompt extends StatelessWidget {
  const QuestionPrompt({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: context.text.titleLarge?.copyWith(height: 1.35),
    );
  }
}
