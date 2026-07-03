import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// Boîte de dialogue centrée pour les messages importants (erreurs, succès).
/// Remplace les SnackBar en bas d'écran, faciles à manquer sur mobile.
Future<void> showAppMessageDialog(
  BuildContext context, {
  required String message,
  bool isError = true,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      icon: Icon(
        isError ? Icons.error_rounded : Icons.check_circle_rounded,
        color: isError ? AppColors.error : AppColors.success,
        size: 56,
      ),
      content: Text(message, textAlign: TextAlign.center),
      actionsAlignment: MainAxisAlignment.center,
      actionsPadding: const EdgeInsets.only(
        bottom: AppSpacing.lg,
        left: AppSpacing.lg,
        right: AppSpacing.lg,
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ),
      ],
    ),
  );
}
