import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_x.dart';
import '../../../features/hearts/application/hearts_controller.dart';
import '../../../features/hearts/domain/hearts_state.dart';
import '../../../features/hearts/presentation/hearts_indicator.dart';
import '../../../features/hearts/presentation/out_of_hearts_view.dart';
import '../../../features/ads/ad_service.dart';
import '../../../features/badges/application/badge_controller.dart';
import '../../../features/badges/domain/badge.dart';
import '../../../features/challenge/application/challenge_controller.dart';
import '../../../features/premium/application/premium_controller.dart';
import '../../../features/progress/application/progress_controller.dart';
import '../../../features/review/application/spaced_repetition_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_message_dialog.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/scool_progress_bar.dart';
import '../../../shared/widgets/skeleton.dart';
import '../data/quiz_repository.dart';
import '../domain/quiz_models.dart';
import 'widgets/choice_question_view.dart';
import 'widgets/drag_drop_question_view.dart';
import 'widgets/feedback_panel.dart';
import 'widgets/match_pairs_question_view.dart';
import 'widgets/quiz_result_view.dart';

/// Écran de quiz d'un module : enchaîne les questions (7 formats), valide chaque
/// réponse CÔTÉ SERVEUR, affiche la correction, puis un écran de résultat.
class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({
    super.key,
    this.moduleId,
    this.moduleTitle,
    this.reviewQuestionIds,
    this.preloadedQuestions,
    this.challengeWeekKey,
  }) : assert(
            moduleId != null ||
                reviewQuestionIds != null ||
                preloadedQuestions != null,
            'Fournir moduleId, reviewQuestionIds ou preloadedQuestions.');

  final String? moduleId;
  final String? moduleTitle;

  /// Si fourni, l'écran est une **session de révision** (répétition espacée).
  final List<String>? reviewQuestionIds;

  /// Questions déjà chargées (défi hebdomadaire) — évite un second appel réseau.
  final List<QuizQuestion>? preloadedQuestions;

  /// Si fourni, l'écran est le **défi de la semaine** (XP bonus, marqué comme fait).
  final String? challengeWeekKey;

  bool get isReview => reviewQuestionIds != null;
  bool get isChallenge => challengeWeekKey != null;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  /// Taille maximale d'un quiz de module : sessions courtes et motivantes.
  /// Les questions non tirées restent disponibles (rejoue, révisions).
  static const int _maxQuestions = 6;

  List<QuizQuestion>? _questions;
  Object? _error;
  bool _loading = true;

  int _index = 0;
  Map<String, dynamic>? _draft;
  AnswerResult? _result;
  bool _checking = false;
  int _correct = 0;
  int _wrongStreak = 0;
  bool _finished = false;
  late final DateTime _startedAt;
  List<ScoolBadge> _newBadges = const [];

  /// XP par bonne réponse : bonus en défi, réduit en révision (INTAKE 2.2).
  int get _xpPerCorrect => widget.isChallenge
      ? 15
      : widget.isReview
          ? 5
          : 10;

  @override
  void initState() {
    super.initState();
    _startedAt = DateTime.now();
    // Précharge l'interstitiel (montré à la fin du quiz pour les non-Premium).
    ref.read(adServiceProvider).initialize();
    _load();
  }

  /// Fin de quiz : interstitiel entre les quiz (gratuit uniquement) puis retour.
  Future<void> _finishAndPop() async {
    if (!ref.read(premiumProvider)) {
      await ref.read(adServiceProvider).showInterstitial();
    }
    if (mounted) context.pop();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(quizRepositoryProvider);
      final q = widget.preloadedQuestions ??
          (widget.isReview
              ? await repo.getQuestionsByIds(widget.reviewQuestionIds!)
              : _sample(await repo.getModuleQuiz(widget.moduleId!)));
      setState(() {
        _questions = q;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  /// Tire au plus [_maxQuestions] questions du module, **au hasard** mais en
  /// conservant l'ordre pédagogique d'origine : chaque session est courte et
  /// deux passages sur le même module ne montrent pas les mêmes questions.
  List<QuizQuestion> _sample(List<QuizQuestion> all) {
    if (all.length <= _maxQuestions) return all;
    final indices = List<int>.generate(all.length, (i) => i)..shuffle();
    final kept = indices.take(_maxQuestions).toList()..sort();
    return [for (final i in kept) all[i]];
  }

  Future<void> _check() async {
    final question = _questions![_index];
    setState(() => _checking = true);
    try {
      final res = await ref
          .read(quizRepositoryProvider)
          .checkAnswer(question.id, _draft!);
      // Haptique différenciée : léger si correct, marqué si erreur.
      unawaited(
          res.correct ? HapticFeedback.lightImpact() : HapticFeedback.heavyImpact());
      // Répétition espacée : planifie la prochaine révision de cette question.
      ref
          .read(spacedRepetitionControllerProvider.notifier)
          .record(question.id, res.correct);
      if (res.correct) {
        _correct++;
        _wrongStreak = 0;
      } else {
        _wrongStreak++;
        ref.read(heartsControllerProvider.notifier).loseHeart();
      }
      setState(() {
        _result = res;
        _checking = false;
      });
    } catch (e) {
      setState(() => _checking = false);
      if (mounted) {
        showAppMessageDialog(context,
            message: AppLocalizations.of(context).commonError);
      }
    }
  }

  void _next() {
    if (_index >= _questions!.length - 1) {
      // Enregistre la progression : XP gagnés + temps passé sur le quiz.
      final seconds = DateTime.now().difference(_startedAt).inSeconds;
      final before = ref.read(badgeControllerProvider);
      ref.read(progressControllerProvider.notifier).recordQuiz(
            xp: _correct * _xpPerCorrect,
            correct: _correct,
            total: _questions!.length,
            seconds: seconds,
            moduleId: widget.moduleId,
            moduleTitle: widget.moduleTitle,
            isReview: widget.isReview,
          );
      // Badges nouvellement débloqués par ce quiz (affichés sur le résultat).
      final nowMet = evaluateBadges(ref.read(progressControllerProvider));
      final newIds = nowMet.difference(before);
      _newBadges =
          kBadges.where((b) => newIds.contains(b.id)).toList(growable: false);
      // Défi de la semaine relevé.
      if (widget.challengeWeekKey != null) {
        ref
            .read(challengeControllerProvider.notifier)
            .markCompleted(widget.challengeWeekKey!);
      }
      // Vibration de célébration à l'arrivée sur l'écran de résultat.
      unawaited(HapticFeedback.heavyImpact());
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _draft = null;
      _result = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hearts = ref.watch(heartsControllerProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: _buildBody(l10n, hearts),
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n, HeartsState hearts) {
    if (_loading) {
      // Squelette « question + réponses » le temps du chargement.
      return Shimmer(
        child: ListView(
          padding: AppSpacing.screenPadding,
          physics: const NeverScrollableScrollPhysics(),
          children: const [
            SkeletonBox(height: 22, width: 250),
            SizedBox(height: AppSpacing.sm),
            SkeletonBox(height: 22, width: 170),
            SizedBox(height: AppSpacing.xl),
            SkeletonBox(height: 60),
            SizedBox(height: AppSpacing.md),
            SkeletonBox(height: 60),
            SizedBox(height: AppSpacing.md),
            SkeletonBox(height: 60),
            SizedBox(height: AppSpacing.md),
            SkeletonBox(height: 60),
          ],
        ),
      );
    }
    if (_error != null) {
      return _CenteredMessage(
        icon: Icons.error_outline,
        color: context.scool.danger,
        message: l10n.commonError,
        action: PrimaryButton(label: l10n.commonRetry, onPressed: _load),
      );
    }
    final questions = _questions ?? const [];
    if (questions.isEmpty) {
      return _CenteredMessage(
        icon: Icons.inbox_outlined,
        color: context.scool.textMuted,
        message: l10n.quizEmpty,
        action: PrimaryButton(
            label: l10n.commonContinue, onPressed: () => context.pop()),
      );
    }
    if (_finished) {
      return QuizResultView(
        correct: _correct,
        total: questions.length,
        xp: _correct * _xpPerCorrect,
        newBadges: _newBadges,
        onFinish: _finishAndPop,
      );
    }

    // Plus de vies : on bloque avant de répondre (sauf pendant la correction).
    if (hearts.isEmpty && _result == null) {
      return OutOfHeartsView(onBack: () => context.pop());
    }

    final question = questions[_index];
    return Column(
      children: [
        _TopBar(
          progress: _index / questions.length,
          onClose: () => context.pop(),
        ),
        Expanded(child: _questionView(question)),
        if (_result == null)
          Padding(
            padding: AppSpacing.screenPadding,
            child: PrimaryButton(
              label: l10n.quizVerify,
              isLoading: _checking,
              onPressed: (_draft != null && !_checking) ? _check : null,
            ),
          )
        else
          FeedbackPanel(
            result: _result!,
            isPremium: ref.watch(premiumProvider),
            // Mascotte d'encouragement après 2 erreurs consécutives.
            encourage: _wrongStreak >= 2,
            onUpgrade: () => context.pushNamed('premium'),
            onContinue: _next,
          ),
      ],
    );
  }

  Widget _questionView(QuizQuestion q) {
    if (q.isDrag) {
      return DragDropQuestionView(
        key: ValueKey('drag-${q.id}'),
        question: q,
        revealed: _result,
        onChanged: _onDraft,
      );
    }
    if (q.isPairs) {
      return MatchPairsQuestionView(
        key: ValueKey('pairs-${q.id}'),
        question: q,
        revealed: _result,
        onChanged: _onDraft,
      );
    }
    return ChoiceQuestionView(
      key: ValueKey('choice-${q.id}'),
      question: q,
      revealed: _result,
      onChanged: _onDraft,
    );
  }

  void _onDraft(Map<String, dynamic>? payload) {
    setState(() => _draft = payload);
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.progress, required this.onClose});

  final double progress;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          IconButton(
              onPressed: onClose, icon: const Icon(Icons.close_rounded)),
          Expanded(child: ScoolProgressBar(value: progress, height: 14)),
          const SizedBox(width: AppSpacing.md),
          const HeartsIndicator(),
        ],
      ),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({
    required this.icon,
    required this.color,
    required this.message,
    required this.action,
  });

  final IconData icon;
  final Color color;
  final String message;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppSpacing.screenPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: color),
            const SizedBox(height: AppSpacing.md),
            Text(message,
                textAlign: TextAlign.center, style: context.text.bodyLarge),
            const SizedBox(height: AppSpacing.lg),
            action,
          ],
        ),
      ),
    );
  }
}
