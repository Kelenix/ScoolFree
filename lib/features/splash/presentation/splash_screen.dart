import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/startup.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/floating_code_symbols.dart';

/// Écran d'ouverture animé (style Duolingo) : plein écran vert de marque,
/// le robot surgit, puis le nom « ScoolFree » apparaît, puis on entre dans
/// l'app (le garde du routeur choisit la destination : atterrissage,
/// connexion ou accueil).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  late final Animation<double> _logoScale = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, .45, curve: Curves.easeOutBack),
  );
  late final Animation<double> _logoFade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, .30, curve: Curves.easeOut),
  );
  late final Animation<double> _nameFade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(.45, .85, curve: Curves.easeOut),
  );
  late final Animation<Offset> _nameSlide =
      Tween<Offset>(begin: const Offset(0, .6), end: Offset.zero).animate(
    CurvedAnimation(
      parent: _controller,
      curve: const Interval(.45, .90, curve: Curves.easeOutCubic),
    ),
  );

  bool _animationDone = false;
  bool _validationDone = false;

  @override
  void initState() {
    super.initState();

    // Vérifications réseau de session pendant l'animation (au lieu de bloquer
    // le démarrage). L'entrée dans l'app attend la fin des DEUX.
    validateStartupSession().whenComplete(() {
      _validationDone = true;
      _maybeEnter();
    });

    // Brève pause après la fin de l'animation pour laisser voir le nom complet.
    _controller.forward().whenComplete(() async {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      _animationDone = true;
      _maybeEnter();
    });
  }

  /// Entre dans l'app quand l'animation est finie ET la session validée. Le
  /// garde du routeur choisit ensuite la vraie destination.
  void _maybeEnter() {
    if (_animationDone && _validationDone && mounted) {
      context.go('/home');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          // Symboles de code en dérive, révélés en même temps que le logo.
          Positioned.fill(
            child: FadeTransition(
              opacity: _logoFade,
              child: const FloatingCodeSymbols(opacity: 0.16),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FadeTransition(
                  opacity: _logoFade,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: Image.asset(
                      'assets/logo.png',
                      width: 170,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                SlideTransition(
                  position: _nameSlide,
                  child: FadeTransition(
                    opacity: _nameFade,
                    child: Text(
                      AppLocalizations.of(context).appName,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
