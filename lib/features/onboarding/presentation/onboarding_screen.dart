import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_x.dart';
import '../../../features/content/domain/professions_catalog.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_illustration.dart';
import '../../../shared/widgets/app_message_dialog.dart';
import '../../../shared/widgets/mascot.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/scool_progress_bar.dart';
import '../application/onboarding_controller.dart';
import '../domain/onboarding_answers.dart';
import '../domain/orientation_quiz.dart';
import 'widgets/select_tile.dart';

/// Flux d'onboarding : accueil → 6 questions d'orientation → objectif → niveau
/// → recommandation de parcours. Persiste les choix à la fin (Inc-2).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;
  bool _finishing = false;

  // Ordre des étapes : 0 = accueil, 1..N = questions, puis objectif, niveau, reco.
  int get _questionCount => kOrientationQuestions.length;
  int get _goalStep => 1 + _questionCount;
  int get _levelStep => _goalStep + 1;
  int get _recommendStep => _levelStep + 1;
  int get _totalSteps => _recommendStep + 1;

  bool _canContinue(_) {
    final answers = ref.read(onboardingControllerProvider);
    if (_page == 0 || _page == _goalStep || _page == _recommendStep) return true;
    if (_page >= 1 && _page <= _questionCount) {
      return answers.hasAnswered(kOrientationQuestions[_page - 1].id);
    }
    if (_page == _levelStep) return answers.startingLevelCode != null;
    return true;
  }

  Future<void> _next() async {
    if (_page == _recommendStep) {
      // En prod (sans bypass dev), la garde redirige vers la connexion :
      // l'accès complet à l'app exige un compte.
      await _finishAndGo('/home');
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  /// « J'ai déjà un compte » (dernière page) : enregistre l'onboarding puis
  /// va directement à la connexion.
  Future<void> _finishToSignIn() => _finishAndGo('/sign-in');

  /// Finalise l'onboarding puis navigue. Quoi qu'il arrive, le bouton ne reste
  /// jamais bloqué en chargement : en cas d'échec on réactive et on informe.
  Future<void> _finishAndGo(String location) async {
    setState(() => _finishing = true);
    try {
      await ref.read(onboardingControllerProvider.notifier).finish();
    } catch (e) {
      if (!mounted) return;
      setState(() => _finishing = false);
      showAppMessageDialog(
        context,
        message: 'Impossible d\'enregistrer. Vérifie ta connexion et réessaie.',
      );
      return;
    }
    if (mounted) context.go(location);
  }

  void _back() {
    if (_page == 0) {
      // Première étape : retour vers l'écran d'atterrissage.
      if (context.canPop()) context.pop();
      return;
    }
    _controller.previousPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final answers = ref.watch(onboardingControllerProvider);

    final continueLabel =
        _page == _recommendStep ? l10n.onboardingFinish : l10n.onboardingNext;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // En-tête : bouton retour + barre de progression.
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _back,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Expanded(
                    child: ScoolProgressBar(
                      value: (_page + 1) / _totalSteps,
                      height: 12,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xxl),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  _WelcomePage(l10n: l10n),
                  for (final q in kOrientationQuestions)
                    _QuestionPage(question: q, answers: answers, ref: ref),
                  _GoalPage(l10n: l10n, selected: answers.dailyGoalMinutes, ref: ref),
                  _LevelPage(l10n: l10n, selected: answers.startingLevelCode, ref: ref),
                  _RecommendPage(l10n: l10n, slug: ref.read(onboardingControllerProvider.notifier).recommendedProfessionSlug),
                ],
              ),
            ),
            Padding(
              padding: AppSpacing.screenPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PrimaryButton(
                    label: continueLabel,
                    isLoading: _finishing,
                    onPressed:
                        _canContinue(answers) && !_finishing ? _next : null,
                  ),
                  // Dernière page : accès direct à la connexion pour les
                  // utilisateurs qui ont déjà un compte.
                  if (_page == _recommendStep)
                    TextButton(
                      onPressed: _finishing ? null : _finishToSignIn,
                      child: Text(l10n.landingHaveAccount),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPageScaffold extends StatelessWidget {
  const _OnboardingPageScaffold({required this.title, this.subtitle, required this.children});

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: AppSpacing.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: context.text.headlineMedium),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(subtitle!, style: context.text.bodyMedium?.copyWith(color: context.scool.textMuted)),
          ],
          const SizedBox(height: AppSpacing.xl),
          ...children,
        ],
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({required this.l10n});
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return _OnboardingPageScaffold(
      title: l10n.onboardingWelcomeTitle,
      children: [
        Text(l10n.onboardingWelcomeBody, style: context.text.bodyLarge),
        const SizedBox(height: AppSpacing.xl),
        const AppIllustration('onboarding_welcome', height: 180),
        const SizedBox(height: AppSpacing.lg),
        const Center(child: Mascot(MascotPose.base, height: 96)),
      ],
    );
  }
}

class _QuestionPage extends StatelessWidget {
  const _QuestionPage({required this.question, required this.answers, required this.ref});

  final OrientationQuestion question;
  final OnboardingAnswers answers;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final selected = answers.selectionsByQuestion[question.id] ?? const <String>{};
    return _OnboardingPageScaffold(
      title: question.prompt,
      children: [
        for (final option in question.options) ...[
          SelectTile(
            label: option.label,
            selected: selected.contains(option.id),
            onTap: () => ref
                .read(onboardingControllerProvider.notifier)
                .toggleOption(question.id, option.id, multiSelect: question.multiSelect),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}

class _GoalPage extends StatelessWidget {
  const _GoalPage({required this.l10n, required this.selected, required this.ref});

  final AppLocalizations l10n;
  final int selected;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return _OnboardingPageScaffold(
      title: l10n.onboardingGoalTitle,
      subtitle: l10n.onboardingGoalSubtitle,
      children: [
        for (final minutes in const [5, 10, 15]) ...[
          SelectTile(
            label: l10n.onboardingGoalOption(minutes),
            icon: Icons.timer_outlined,
            selected: selected == minutes,
            onTap: () =>
                ref.read(onboardingControllerProvider.notifier).setDailyGoal(minutes),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}

class _LevelPage extends StatelessWidget {
  const _LevelPage({required this.l10n, required this.selected, required this.ref});

  final AppLocalizations l10n;
  final String? selected;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return _OnboardingPageScaffold(
      title: l10n.onboardingLevelTitle,
      children: [
        SelectTile(
          label: l10n.onboardingLevelTrue,
          description: l10n.onboardingLevelTrueDesc,
          icon: Icons.spa_outlined,
          selected: selected == 'debutant',
          onTap: () => ref
              .read(onboardingControllerProvider.notifier)
              .setStartingLevel('debutant'),
        ),
        const SizedBox(height: AppSpacing.md),
        SelectTile(
          label: l10n.onboardingLevelFalse,
          description: l10n.onboardingLevelFalseDesc,
          icon: Icons.trending_up,
          selected: selected == 'intermediaire',
          onTap: () => ref
              .read(onboardingControllerProvider.notifier)
              .setStartingLevel('intermediaire'),
        ),
      ],
    );
  }
}

class _RecommendPage extends StatelessWidget {
  const _RecommendPage({required this.l10n, required this.slug});

  final AppLocalizations l10n;
  final String slug;

  @override
  Widget build(BuildContext context) {
    return _OnboardingPageScaffold(
      title: l10n.onboardingRecommendTitle,
      children: [
        Text(l10n.onboardingRecommendBody, style: context.text.bodyLarge),
        const SizedBox(height: AppSpacing.lg),
        const AppIllustration('onboarding_reco', height: 150),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            color: context.colors.primary.withValues(alpha: 0.10),
            borderRadius: AppRadius.card,
            border: Border.all(color: context.colors.primary, width: 2),
          ),
          child: Row(
            children: [
              const Mascot(MascotPose.celebrate, height: 56),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  professionDisplayName(slug),
                  style: context.text.titleLarge,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
