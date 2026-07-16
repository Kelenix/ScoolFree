import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_x.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/scool_progress_bar.dart';
import '../../../shared/widgets/skeleton.dart';
import '../../glossary/presentation/glossary_text.dart';
import '../../progress/application/progress_controller.dart';
import '../application/content_providers.dart';
import '../domain/content_models.dart';

/// Micro-leçon d'un module : cartes à swiper (texte, analogies), peu de texte,
/// avant de démarrer le quiz. Si le module n'a pas de leçon, on propose
/// directement le quiz.
class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({super.key, required this.moduleId, this.moduleTitle});

  final String moduleId;
  final String? moduleTitle;

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  final _controller = PageController();
  int _page = 0;

  @override
  void initState() {
    super.initState();
    // Mémorise ce module comme « à reprendre » sur l'accueil.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(progressControllerProvider.notifier).setLastModule(
            id: widget.moduleId,
            title: widget.moduleTitle ?? '',
          );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startQuiz() {
    context.pushReplacementNamed('quiz',
        pathParameters: {'id': widget.moduleId});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lessonAsync = ref.watch(lessonProvider(widget.moduleId));

    return Scaffold(
      body: SafeArea(
        child: lessonAsync.when(
          loading: () => const SkeletonCards(count: 3, cardHeight: 150),
          error: (e, _) => _Message(
            icon: Icons.error_outline,
            color: context.scool.danger,
            text: l10n.commonError,
            action:
                PrimaryButton(label: l10n.commonRetry, onPressed: () {
              ref.invalidate(lessonProvider(widget.moduleId));
            }),
          ),
          data: (lesson) {
            if (lesson == null || lesson.isEmpty) {
              return _Message(
                icon: Icons.play_circle_outline,
                color: context.colors.primary,
                text: widget.moduleTitle ?? l10n.lessonIntro,
                action: PrimaryButton(
                    label: l10n.moduleStartQuiz, onPressed: _startQuiz),
              );
            }
            return _LessonPager(
              lesson: lesson,
              controller: _controller,
              page: _page,
              onPageChanged: (i) => setState(() => _page = i),
              onNext: () {
                if (_page >= lesson.cards.length - 1) {
                  _startQuiz();
                } else {
                  _controller.nextPage(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                  );
                }
              },
              onBack: () {
                if (_page == 0) {
                  context.pop();
                } else {
                  _controller.previousPage(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                  );
                }
              },
            );
          },
        ),
      ),
    );
  }
}

class _LessonPager extends StatelessWidget {
  const _LessonPager({
    required this.lesson,
    required this.controller,
    required this.page,
    required this.onPageChanged,
    required this.onNext,
    required this.onBack,
  });

  final LessonContent lesson;
  final PageController controller;
  final int page;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bool isLast = page >= lesson.cards.length - 1;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              IconButton(
                  onPressed: onBack, icon: const Icon(Icons.arrow_back)),
              Expanded(
                child: ScoolProgressBar(
                  value: (page + 1) / lesson.cards.length,
                  height: 12,
                ),
              ),
              const SizedBox(width: AppSpacing.xxl),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              Expanded(
                child: Text(lesson.title,
                    style: context.text.titleLarge, maxLines: 2),
              ),
              Text(l10n.lessonDurationMin(lesson.durationMinutes),
                  style: context.text.bodySmall
                      ?.copyWith(color: context.scool.textMuted)),
            ],
          ),
        ),
        Expanded(
          child: PageView.builder(
            controller: controller,
            onPageChanged: onPageChanged,
            itemCount: lesson.cards.length,
            itemBuilder: (context, i) => _CardView(card: lesson.cards[i]),
          ),
        ),
        Padding(
          padding: AppSpacing.screenPadding,
          child: PrimaryButton(
            label: isLast ? l10n.moduleStartQuiz : l10n.lessonNext,
            icon: isLast ? Icons.play_arrow_rounded : Icons.arrow_forward,
            onPressed: onNext,
          ),
        ),
      ],
    );
  }
}

class _CardView extends StatelessWidget {
  const _CardView({required this.card});
  final LessonCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bool analogy = card.type == 'analogy';
    final Color accent =
        analogy ? context.scool.xpGold : context.colors.primary;

    return SingleChildScrollView(
      padding: AppSpacing.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.xl),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.15),
              borderRadius: AppRadius.card,
            ),
            child: Icon(
              analogy ? Icons.lightbulb_rounded : Icons.article_rounded,
              color: accent,
              size: 32,
            ),
          ),
          if (analogy) ...[
            const SizedBox(height: AppSpacing.md),
            Text(l10n.lessonAnalogy.toUpperCase(),
                style: context.text.labelLarge?.copyWith(color: accent)),
          ],
          const SizedBox(height: AppSpacing.lg),
          GlossaryText(
            card.content,
            style: context.text.titleLarge
                ?.copyWith(fontWeight: FontWeight.w500, height: 1.5),
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.color,
    required this.text,
    required this.action,
  });

  final IconData icon;
  final Color color;
  final String text;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppSpacing.screenPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 72, color: color),
            const SizedBox(height: AppSpacing.lg),
            Text(text,
                textAlign: TextAlign.center,
                style: context.text.headlineMedium),
            const SizedBox(height: AppSpacing.xl),
            action,
          ],
        ),
      ),
    );
  }
}
