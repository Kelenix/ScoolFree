import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_x.dart';
import '../application/hearts_controller.dart';

/// Indicateur de vies : cœur + nombre, ou cœur + symbole illimité en Premium.
class HeartsIndicator extends ConsumerWidget {
  const HeartsIndicator({super.key, this.onSurface = false});

  /// Vrai si posé sur une surface colorée (texte blanc).
  final bool onSurface;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(heartsControllerProvider);
    final Color heart = context.scool.heart;
    final Color textColor =
        onSurface ? Colors.white : context.text.titleMedium!.color!;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.favorite, color: heart, size: 22),
        const SizedBox(width: 4),
        state.unlimited
            ? Icon(Icons.all_inclusive, color: textColor, size: 20)
            : Text('${state.hearts}',
                style: context.text.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800, color: textColor)),
      ],
    );
  }
}
