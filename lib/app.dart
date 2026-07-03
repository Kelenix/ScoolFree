import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'features/premium/application/premium_controller.dart';
import 'features/premium/data/purchase_service.dart';
import 'features/settings/application/settings_controller.dart';
import 'l10n/app_localizations.dart';
import 'routing/app_router.dart';

/// Widget racine de ScoolFree.
///
/// Configure le thème (clair/sombre suivant le système), la localisation
/// (français par défaut, anglais préparé) et le routeur. Initialise RevenueCat
/// (si configuré) pour synchroniser l'état Premium avec l'abonnement réel.
class ScoolFreeApp extends ConsumerStatefulWidget {
  const ScoolFreeApp({super.key});

  @override
  ConsumerState<ScoolFreeApp> createState() => _ScoolFreeAppState();
}

class _ScoolFreeAppState extends ConsumerState<ScoolFreeApp> {
  @override
  void initState() {
    super.initState();
    // Abonnement réel (RevenueCat) → pilote le flag Premium. Inerte si non configuré.
    ref.read(purchaseServiceProvider).init(
          onPremiumChanged: (active) =>
              ref.read(premiumProvider.notifier).setActive(active),
        );
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final locale = ref.watch(appLocaleProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      locale: locale,
      routerConfig: router,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
