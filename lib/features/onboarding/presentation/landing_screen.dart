import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/mascot.dart';

/// Toute première impression de l'app (avant l'onboarding) : plein écran de
/// marque, mascotte animée, symboles de code flottants, punchline et gros CTA.
/// Objectif : donner envie d'aller plus loin (référence : landing Duolingo).
class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.primary, Color(0xFF3E8F02)],
            ),
          ),
          child: Stack(
            children: [
              // Symboles de code flottants en arrière-plan (dérive lente).
              ..._buildFloatingSymbols(),
              SafeArea(
                child: Padding(
                  padding: AppSpacing.screenPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Spacer(flex: 2),
                      const Center(
                          child: Mascot(MascotPose.celebrate, height: 220)),
                      const SizedBox(height: AppSpacing.xl),
                      Center(
                        child: Text(
                          'ScoolFree',
                          style: GoogleFonts.nunito(
                            fontSize: 44,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        l10n.landingTagline,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.nunito(
                          fontSize: 20,
                          height: 1.35,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        l10n.landingSubline,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.nunito(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      const Spacer(flex: 3),
                      // CTA principal : blanc sur vert, effet 3D.
                      _WhiteCta(
                        label: l10n.landingCta,
                        // push : garde l'atterrissage dans l'historique (retour possible).
                        onTap: () => context.push('/onboarding'),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Nuage de langages et symboles de code qui dérivent doucement en fond.
  List<Widget> _buildFloatingSymbols() {
    const symbols = [
      '</>', '<html>', 'CSS', 'JS', '{ }', 'SQL',
      'Python', '=>', 'Git', '#', 'if()', 'API',
      '&&', 'PHP', '★', 'Linux', ';', '<div>',
    ];
    final widgets = <Widget>[];
    for (var i = 0; i < symbols.length; i++) {
      // Position pseudo-aléatoire stable par index (alternance gauche/droite).
      final ax = math.sin(i * 2.3 + 0.7) * 0.95;
      final ay = -0.98 + (i / symbols.length) * 1.9;
      final phase = i * 0.8;
      widgets.add(
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final t = _controller.value * 2 * math.pi + phase;
            return Align(
              alignment: Alignment(
                ax + math.sin(t) * 0.04,
                ay + math.cos(t * 0.7) * 0.03,
              ),
              child: Transform.rotate(
                angle: math.sin(t * 0.5) * 0.15,
                child: child,
              ),
            );
          },
          child: Text(
            symbols[i],
            style: GoogleFonts.robotoMono(
              fontSize: 16 + (i % 4) * 6,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.20),
            ),
          ),
        ),
      );
    }
    return widgets;
  }
}

/// Bouton blanc « 3D » (ombre pleine, s'enfonce à l'appui) sur fond de marque.
class _WhiteCta extends StatefulWidget {
  const _WhiteCta({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_WhiteCta> createState() => _WhiteCtaState();
}

class _WhiteCtaState extends State<_WhiteCta> {
  bool _pressed = false;
  static const double _depth = 4;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 60),
        height: AppTouch.buttonHeight,
        transform: Matrix4.translationValues(0, _pressed ? _depth : 0, 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: AppRadius.button,
          boxShadow: _pressed
              ? null
              : const [
                  BoxShadow(
                    color: Color(0x66103300),
                    offset: Offset(0, _depth),
                    blurRadius: 0,
                  ),
                ],
        ),
        alignment: Alignment.center,
        child: Text(
          widget.label,
          style: GoogleFonts.nunito(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: AppColors.primaryDark,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
