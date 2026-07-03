import '../../../l10n/app_localizations.dart';

/// Validateurs de formulaire d'authentification (messages localisés).
///
/// La validation côté client est un confort UX ; la validation **de référence**
/// reste côté serveur (Supabase Auth / contraintes DB), jamais confiance aveugle.
class AuthValidators {
  const AuthValidators(this.l10n);

  final AppLocalizations l10n;

  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return l10n.authErrorFieldRequired;
    if (!_emailRegex.hasMatch(v)) return l10n.authErrorEmailInvalid;
    return null;
  }

  String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return l10n.authErrorFieldRequired;
    if (v.length < 6) return l10n.authErrorPasswordShort;
    return null;
  }

  String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return l10n.authErrorFieldRequired;
    if (v.length < 2) return l10n.authErrorNameShort;
    return null;
  }
}
