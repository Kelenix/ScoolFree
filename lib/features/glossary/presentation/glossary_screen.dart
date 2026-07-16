import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_x.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/skeleton.dart';
import '../data/glossary_repository.dart';
import '../domain/glossary_models.dart';
import 'glossary_term_sheet.dart';

/// Glossaire organisé en **index alphabétique** : grille de cartes-lettres
/// (avec compte de termes) → tap = termes de la lettre. La recherche reste
/// globale sur tous les termes. Évite un scroll interminable sur 400+ termes.
class GlossaryScreen extends ConsumerStatefulWidget {
  const GlossaryScreen({super.key});

  @override
  ConsumerState<GlossaryScreen> createState() => _GlossaryScreenState();
}

class _GlossaryScreenState extends ConsumerState<GlossaryScreen> {
  String _query = '';
  String? _letter; // lettre sélectionnée (null = grille d'index)

  static const _palette = [
    AppColors.secondary,
    AppColors.primary,
    AppColors.streakFlame,
    AppColors.legendary,
    AppColors.xpGold,
  ];

  Color _colorFor(String letter) =>
      _palette[letter.codeUnitAt(0) % _palette.length];

  static String _letterOf(GlossaryTerm t) =>
      t.term.isEmpty ? '#' : t.term[0].toUpperCase();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final glossaryAsync = ref.watch(glossaryProvider);

    return Scaffold(
      body: Column(
        children: [
          _Header(
            count: glossaryAsync.asData?.value.length ?? 0,
            hint: l10n.glossarySearchHint,
            title: l10n.glossaryTitle,
            onChanged: (v) => setState(() {
              _query = v.trim().toLowerCase();
              if (_query.isNotEmpty) _letter = null; // recherche = globale
            }),
          ),
          Expanded(
            child: glossaryAsync.when(
              loading: () => const SkeletonCards(count: 6, cardHeight: 64),
              error: (e, _) => Center(child: Text(l10n.commonError)),
              data: (terms) {
                // 1) Recherche globale.
                if (_query.isNotEmpty) {
                  final filtered = terms
                      .where(
                        (t) =>
                            t.term.toLowerCase().contains(_query) ||
                            t.shortDefinition.toLowerCase().contains(_query),
                      )
                      .toList();
                  if (filtered.isEmpty) {
                    return _Empty(message: l10n.glossaryEmpty);
                  }
                  return _TermList(terms: filtered, colorFor: _colorFor);
                }

                // Regroupement par première lettre.
                final groups = <String, List<GlossaryTerm>>{};
                for (final t in terms) {
                  groups.putIfAbsent(_letterOf(t), () => []).add(t);
                }
                final letters = groups.keys.toList()..sort();

                // 2) Termes d'une lettre sélectionnée.
                final selected = _letter;
                if (selected != null && groups.containsKey(selected)) {
                  return Column(
                    children: [
                      _LetterBar(
                        letter: selected,
                        count: groups[selected]!.length,
                        color: _colorFor(selected),
                        countLabel: l10n.glossaryTermCount(
                          groups[selected]!.length,
                        ),
                        onClose: () => setState(() => _letter = null),
                      ),
                      Expanded(
                        child: _TermList(
                          terms: groups[selected]!,
                          colorFor: _colorFor,
                        ),
                      ),
                    ],
                  );
                }

                // 3) Grille d'index alphabétique.
                return _LetterGrid(
                  letters: letters,
                  countOf: (l) => groups[l]!.length,
                  colorFor: _colorFor,
                  pickLabel: l10n.glossaryPickLetter,
                  onTap: (l) => setState(() => _letter = l),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.count,
    required this.hint,
    required this.title,
    required this.onChanged,
  });

  final int count;
  final String hint;
  final String title;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          MediaQuery.of(context).padding.top + AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.secondary, Color(0xFF0E86C4)],
          ),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.menu_book_rounded,
                  color: Colors.white,
                  size: 28,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  title,
                  style: context.text.headlineMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                if (count > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      '$count',
                      style: context.text.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Material(
              color: Colors.white,
              borderRadius: AppRadius.button,
              child: TextField(
                onChanged: onChanged,
                decoration: InputDecoration(
                  hintText: hint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.button,
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: AppRadius.button,
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Grille de cartes-lettres : lettre en grand + nombre de termes.
class _LetterGrid extends StatelessWidget {
  const _LetterGrid({
    required this.letters,
    required this.countOf,
    required this.colorFor,
    required this.pickLabel,
    required this.onTap,
  });

  final List<String> letters;
  final int Function(String) countOf;
  final Color Function(String) colorFor;
  final String pickLabel;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          sliver: SliverToBoxAdapter(
            child: Text(
              pickLabel,
              style: context.text.bodyMedium?.copyWith(
                color: context.scool.textMuted,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.xxxl,
          ),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: 0.95,
            ),
            delegate: SliverChildBuilderDelegate(childCount: letters.length, (
              context,
              i,
            ) {
              final letter = letters[i];
              final color = colorFor(letter);
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: AppRadius.card,
                  onTap: () => onTap(letter),
                  child: Container(
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.10),
                      borderRadius: AppRadius.card,
                      border: Border.all(
                        color: color.withValues(alpha: 0.45),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          letter,
                          style: context.text.headlineMedium?.copyWith(
                            color: color,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${countOf(letter)}',
                          style: context.text.bodySmall?.copyWith(
                            color: context.scool.textMuted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

/// Bandeau de la lettre sélectionnée (retour vers la grille).
class _LetterBar extends StatelessWidget {
  const _LetterBar({
    required this.letter,
    required this.count,
    required this.color,
    required this.countLabel,
    required this.onClose,
  });

  final String letter;
  final int count;
  final Color color;
  final String countLabel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.arrow_back),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          ),
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: AppRadius.button,
            ),
            child: Text(
              letter,
              style: context.text.titleLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            countLabel,
            style: context.text.titleMedium?.copyWith(
              color: context.scool.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _TermList extends StatelessWidget {
  const _TermList({required this.terms, required this.colorFor});

  final List<GlossaryTerm> terms;
  final Color Function(String) colorFor;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xxxl,
      ),
      itemCount: terms.length,
      itemBuilder: (context, i) => _TermCard(
        term: terms[i],
        color: colorFor(
          terms[i].term.isEmpty ? '#' : terms[i].term[0].toUpperCase(),
        ),
      ),
    );
  }
}

class _TermCard extends StatelessWidget {
  const _TermCard({required this.term, required this.color});
  final GlossaryTerm term;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: AppRadius.card,
          onTap: () => showGlossaryTermSheet(context, term),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: context.theme.cardTheme.color,
              borderRadius: AppRadius.card,
              border: Border.all(color: context.scool.border, width: 2),
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: AppRadius.button,
                  ),
                  child: Text(
                    term.term.isEmpty ? '?' : term.term[0].toUpperCase(),
                    style: context.text.titleLarge?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        term.term,
                        style: context.text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        term.shortDefinition,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall?.copyWith(
                          color: context.scool.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: context.scool.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppSpacing.screenPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 64,
              color: context.scool.textMuted,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.text.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
