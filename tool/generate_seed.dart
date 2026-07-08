// =============================================================================
// ScoolFree — Générateur de seed SQL du contenu pédagogique
//
// Lit les dossiers JSON fournis (un fichier = un module) et produit un fichier
// SQL idempotent (`supabase/seed/seed_content_generated.sql`) qui peuple le
// schéma défini par les migrations 0001–0004.
//
// Choix de conception :
//   * UUID **déterministes** (v5) dérivés de clés naturelles stables → le seed
//     est rejouable (`on conflict (id) do update`) sans jamais dupliquer.
//   * Le **code ne se traduit pas** : lignes de code (drag_drop) et code_snippet
//     restent dans les colonnes « maître » ; seuls les textes vont en `*_translations`.
//   * Aucun secret requis : on génère du SQL, pas d'accès réseau. Le fichier
//     s'applique ensuite sur Supabase (SQL editor / `supabase db push`).
//
// Lancement :
//   dart run tool/generate_seed.dart
// =============================================================================

import 'dart:convert';
import 'dart:io';

import 'package:uuid/uuid.dart';

/// Espace de noms fixe pour les UUID v5 (ne pas modifier : garantit la stabilité).
const String _ns = 'a6b7c8d9-1e2f-4a3b-8c4d-5e6f7a8b9c0e';
const Uuid _uuid = Uuid();

/// Langue maîtresse du contenu source.
const String _lang = 'fr';

/// Dossiers de contenu → (slug de profession).
/// Le nom lisible de la profession est lu dans le champ "profession" du JSON.
/// ⚠️ Le slug DOIT correspondre à celui utilisé côté app (catalogue
/// `professions_catalog.dart` + poids de recommandation `orientation_quiz.dart`).
/// L'ordre d'insertion fixe aussi le `sort_order` (affichage du catalogue).
const Map<String, String> _professionFolders = {
  'developpeur-web-front-end': 'developpeur-web-front-end',
  'developpeur-back-end': 'developpeur-backend',
  'developpeur-mobile': 'developpeur-mobile',
  'developpeur-devops-cloud': 'devops-cloud',
};

/// Ordre des niveaux.
const Map<String, int> _levelOrder = {
  'debutant': 0,
  'intermediaire': 1,
  'avance': 2,
};

String _id(String key) => _uuid.v5(_ns, key);

/// Échappe et quote une valeur texte pour SQL (ou NULL).
String _s(Object? v) {
  if (v == null) return 'null';
  final text = v.toString().replaceAll("'", "''");
  return "'$text'";
}

String _b(bool v) => v ? 'true' : 'false';

int _leadingNumber(String name) {
  final m = RegExp(r'^(\d+)').firstMatch(name);
  return m == null ? 0 : int.parse(m.group(1)!);
}

void main() {
  final root = Directory.current;
  // Chaque élément de `out` est UNE instruction SQL complète (ou un commentaire
  // sur une ligne). Une instruction peut contenir des retours à la ligne internes
  // (ex. code_snippet multi-lignes) : c'est pourquoi on ne découpe JAMAIS par
  // ligne physique, mais par élément entier lors du chunking.
  final out = <String>[];
  final counts = <String, int>{};
  void bump(String k) => counts[k] = (counts[k] ?? 0) + 1;

  var professionOrder = 0;
  for (final entry in _professionFolders.entries) {
    final folderName = entry.key;
    final professionSlug = entry.value;
    final professionSort = professionOrder++;
    final dir = Directory('${root.path}/$folderName');
    if (!dir.existsSync()) {
      stderr.writeln('Dossier absent, ignoré : $folderName');
      continue;
    }

    final files = dir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));

    if (files.isEmpty) continue;

    final professionId = _id('profession:$professionSlug');
    String? professionName;

    // On collecte d'abord les niveaux rencontrés pour cette profession.
    final seenLevels = <String>{};

    out.add('-- ####### PROFESSION : $professionSlug #######');

    // Première passe : nom de profession + niveaux.
    for (final file in files) {
      final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      professionName ??= data['profession'] as String?;
      final level = (data['level'] as String).trim();
      seenLevels.add(level);
    }

    out.add(
      "insert into public.professions (id, slug, sort_order, is_active) "
      "values (${_s(professionId)}, ${_s(professionSlug)}, $professionSort, true) "
      "on conflict (id) do update set slug = excluded.slug, sort_order = excluded.sort_order;",
    );
    out.add(
      "insert into public.profession_translations (id, profession_id, lang, name) "
      "values (${_s(_id('proftr:$professionSlug:$_lang'))}, ${_s(professionId)}, "
      "${_s(_lang)}, ${_s(professionName ?? professionSlug)}) "
      "on conflict (id) do update set name = excluded.name;",
    );
    bump('professions');

    for (final level in seenLevels) {
      final levelId = _id('level:$professionSlug:$level');
      out.add(
        "insert into public.levels (id, profession_id, code, sort_order) "
        "values (${_s(levelId)}, ${_s(professionId)}, ${_s(level)}, "
        "${_levelOrder[level] ?? 0}) on conflict (id) do nothing;",
      );
      bump('levels');
    }
    out.add('');

    // Deuxième passe : modules, leçons, questions, glossaire.
    for (final file in files) {
      final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final level = (data['level'] as String).trim();
      final levelId = _id('level:$professionSlug:$level');
      final fileName = file.uri.pathSegments.last.replaceAll('.json', '');
      final moduleSlug = fileName;
      final moduleKey = '$professionSlug/$level/$moduleSlug';
      final moduleId = _id('module:$moduleKey');
      final moduleTitle = data['module'] as String? ?? moduleSlug;
      final order = _leadingNumber(fileName);

      out.add('-- --- module: $moduleKey ---');
      out.add(
        "insert into public.modules (id, level_id, slug, sort_order, source_file) "
        "values (${_s(moduleId)}, ${_s(levelId)}, ${_s(moduleSlug)}, $order, "
        "${_s('$folderName/$level/$fileName.json')}) "
        "on conflict (id) do update set slug = excluded.slug, sort_order = excluded.sort_order;",
      );
      out.add(
        "insert into public.module_translations (id, module_id, lang, title) "
        "values (${_s(_id('modtr:$moduleKey:$_lang'))}, ${_s(moduleId)}, "
        "${_s(_lang)}, ${_s(moduleTitle)}) "
        "on conflict (id) do update set title = excluded.title;",
      );
      bump('modules');

      // ----- Leçon + cartes -----
      final lesson = data['lesson'] as Map<String, dynamic>?;
      if (lesson != null) {
        final lessonId = _id('lesson:$moduleKey');
        final duration = (lesson['duration_estimate_minutes'] as num?)?.toInt() ?? 3;
        out.add(
          "insert into public.lessons (id, module_id, duration_estimate_minutes, sort_order) "
          "values (${_s(lessonId)}, ${_s(moduleId)}, $duration, 0) "
          "on conflict (id) do update set duration_estimate_minutes = excluded.duration_estimate_minutes;",
        );
        out.add(
          "insert into public.lesson_translations (id, lesson_id, lang, title) "
          "values (${_s(_id('lestr:$moduleKey:$_lang'))}, ${_s(lessonId)}, "
          "${_s(_lang)}, ${_s(lesson['title'] ?? moduleTitle)}) "
          "on conflict (id) do update set title = excluded.title;",
        );
        bump('lessons');

        final cards = (lesson['cards'] as List?) ?? const [];
        for (final c in cards) {
          final card = c as Map<String, dynamic>;
          final cardOrder = (card['card_order'] as num).toInt();
          final cardId = _id('card:$moduleKey:$cardOrder');
          out.add(
            "insert into public.lesson_cards (id, lesson_id, card_order, type) "
            "values (${_s(cardId)}, ${_s(lessonId)}, $cardOrder, ${_s(card['type'])}) "
            "on conflict (id) do update set type = excluded.type;",
          );
          out.add(
            "insert into public.lesson_card_translations (id, card_id, lang, content) "
            "values (${_s(_id('cardtr:$moduleKey:$cardOrder:$_lang'))}, ${_s(cardId)}, "
            "${_s(_lang)}, ${_s(card['content'])}) "
            "on conflict (id) do update set content = excluded.content;",
          );
          bump('cards');
        }
      }

      // ----- Questions -----
      final questions = (data['questions'] as List?) ?? const [];
      var qIndex = 0;
      for (final q in questions) {
        final question = q as Map<String, dynamic>;
        final ref = question['id_temp'] as String? ?? '$moduleKey#$qIndex';
        final questionId = _id('question:$ref');
        final format = question['format'] as String;
        final difficulty = question['difficulty'] as String? ?? 'facile';
        final codeSnippet = question['code_snippet'];
        out.add(
          "insert into public.questions (id, module_id, external_ref, format, difficulty, code_snippet, concept_tested, sort_order) "
          "values (${_s(questionId)}, ${_s(moduleId)}, ${_s(ref)}, ${_s(format)}, "
          "${_s(difficulty)}, ${_s(codeSnippet)}, ${_s(question['concept_tested'])}, $qIndex) "
          "on conflict (id) do update set format = excluded.format, difficulty = excluded.difficulty, "
          "code_snippet = excluded.code_snippet;",
        );
        out.add(
          "insert into public.question_translations (id, question_id, lang, question_text, correct_answer_explanation, memory_tip) "
          "values (${_s(_id('qtr:$ref:$_lang'))}, ${_s(questionId)}, ${_s(_lang)}, "
          "${_s(question['question_text'])}, ${_s(question['correct_answer_explanation'])}, "
          "${_s(question['memory_tip'])}) "
          "on conflict (id) do update set question_text = excluded.question_text, "
          "correct_answer_explanation = excluded.correct_answer_explanation, memory_tip = excluded.memory_tip;",
        );
        bump('questions');

        final wrongExpl =
            (question['wrong_answer_explanations'] as Map?)?.cast<String, dynamic>() ??
                const {};

        if (format == 'match_pairs') {
          final pairs = (question['pairs'] as List?) ?? const [];
          var pIndex = 0;
          for (final p in pairs) {
            final pair = p as Map<String, dynamic>;
            final pairId = _id('pair:$ref:$pIndex');
            out.add(
              "insert into public.question_pairs (id, question_id, pair_order, left_code) "
              "values (${_s(pairId)}, ${_s(questionId)}, $pIndex, ${_s(pair['left'])}) "
              "on conflict (id) do update set left_code = excluded.left_code;",
            );
            out.add(
              "insert into public.question_pair_translations (id, pair_id, lang, right_text) "
              "values (${_s(_id('pairtr:$ref:$pIndex:$_lang'))}, ${_s(pairId)}, "
              "${_s(_lang)}, ${_s(pair['right'])}) "
              "on conflict (id) do update set right_text = excluded.right_text;",
            );
            pIndex++;
          }
        } else if (format == 'drag_drop') {
          // Lignes de code à réordonner : contenu = CODE (non traduit).
          final choices = (question['choices'] as List?) ?? const [];
          final correctOrder =
              ((question['correct_order'] as List?) ?? const []).cast<Object?>();
          var cIndex = 0;
          for (final c in choices) {
            final choice = c as Map<String, dynamic>;
            final key = choice['id'] as String;
            final choiceId = _id('choice:$ref:$key');
            final correctPos = correctOrder.indexOf(key); // position correcte (ou -1)
            out.add(
              "insert into public.question_choices (id, question_id, choice_key, content_code, is_correct, correct_order, sort_order) "
              "values (${_s(choiceId)}, ${_s(questionId)}, ${_s(key)}, ${_s(choice['text'])}, "
              "false, ${correctPos < 0 ? 'null' : correctPos}, $cIndex) "
              "on conflict (id) do update set content_code = excluded.content_code, "
              "correct_order = excluded.correct_order;",
            );
            cIndex++;
          }
        } else {
          // qcm, vrai_faux, fill_blank, spot_output, bug_hunting : choix textuels.
          final choices = (question['choices'] as List?) ?? const [];
          var cIndex = 0;
          for (final c in choices) {
            final choice = c as Map<String, dynamic>;
            final key = choice['id'] as String;
            final choiceId = _id('choice:$ref:$key');
            final isCorrect = choice['is_correct'] == true;
            out.add(
              "insert into public.question_choices (id, question_id, choice_key, is_correct, sort_order) "
              "values (${_s(choiceId)}, ${_s(questionId)}, ${_s(key)}, ${_b(isCorrect)}, $cIndex) "
              "on conflict (id) do update set is_correct = excluded.is_correct;",
            );
            out.add(
              "insert into public.question_choice_translations (id, choice_id, lang, content, explanation) "
              "values (${_s(_id('choicetr:$ref:$key:$_lang'))}, ${_s(choiceId)}, ${_s(_lang)}, "
              "${_s(choice['text'])}, ${_s(wrongExpl[key])}) "
              "on conflict (id) do update set content = excluded.content, explanation = excluded.explanation;",
            );
            cIndex++;
          }
        }
        qIndex++;
      }

      // ----- Glossaire -----
      final glossary = (data['glossary_terms'] as List?) ?? const [];
      for (final g in glossary) {
        final term = g as Map<String, dynamic>;
        final rawTerm = (term['term'] as String).trim();
        final termKey = rawTerm.toLowerCase();
        final glossaryId = _id('glossary:$termKey');
        out.add(
          "insert into public.glossary (id, term_key) "
          "values (${_s(glossaryId)}, ${_s(termKey)}) on conflict (id) do nothing;",
        );
        out.add(
          "insert into public.glossary_translations (id, glossary_id, lang, term, short_definition, concrete_example) "
          "values (${_s(_id('glossarytr:$termKey:$_lang'))}, ${_s(glossaryId)}, ${_s(_lang)}, "
          "${_s(rawTerm)}, ${_s(term['short_definition'])}, ${_s(term['concrete_example'])}) "
          "on conflict (id) do update set short_definition = excluded.short_definition, "
          "concrete_example = excluded.concrete_example;",
        );
        bump('glossary');
      }

      out.add('');
    }
  }

  const header =
      '-- =============================================================\n'
      '-- ScoolFree — SEED contenu (généré par tool/generate_seed.dart)\n'
      '-- NE PAS ÉDITER À LA MAIN. Régénérer via: dart run tool/generate_seed.dart\n'
      '-- À appliquer APRÈS les migrations 0001–0004.\n'
      '-- =============================================================';

  final outDir = Directory('${root.path}/supabase/seed');
  outDir.createSync(recursive: true);

  // 1) Fichier unique (pour psql / `supabase db push` / connexion directe).
  final single = StringBuffer()
    ..writeln(header)
    ..writeln('begin;')
    ..writeAll(out, '\n')
    ..writeln()
    ..writeln('commit;');
  final outFile = File('${outDir.path}/seed_content_generated.sql');
  outFile.writeAsStringSync(single.toString());

  // 2) Fichiers découpés (pour le SQL Editor Supabase, limité en taille).
  //    On découpe par ÉLÉMENT entier (une instruction complète, même multi-ligne),
  //    par budget d'octets, en conservant l'ordre → les FK inter-fichiers se
  //    résolvent tant qu'on exécute les parties dans l'ordre.
  const int maxBytesPerPart = 700 * 1024; // ~0,7 Mo, marge sous la limite éditeur

  final partsDir = Directory('${outDir.path}/parts');
  if (partsDir.existsSync()) partsDir.deleteSync(recursive: true);
  partsDir.createSync(recursive: true);

  final parts = <List<String>>[];
  var current = <String>[];
  var currentBytes = 0;
  for (final element in out) {
    final bytes = element.length + 1;
    if (current.isNotEmpty && currentBytes + bytes > maxBytesPerPart) {
      parts.add(current);
      current = <String>[];
      currentBytes = 0;
    }
    current.add(element);
    currentBytes += bytes;
  }
  if (current.isNotEmpty) parts.add(current);

  for (var i = 0; i < parts.length; i++) {
    final n = (i + 1).toString().padLeft(2, '0');
    final total = parts.length.toString().padLeft(2, '0');
    final pf = StringBuffer()
      ..writeln('-- ScoolFree seed — partie $n/$total (généré). '
          'Executer les parties dans le bon ordre (01 -> $total) dans le SQL Editor.')
      ..writeln('begin;')
      ..writeAll(parts[i], '\n')
      ..writeln()
      ..writeln('commit;');
    File('${partsDir.path}/seed_part_$n.sql').writeAsStringSync(pf.toString());
  }

  stdout.writeln('Seed généré : ${outFile.path}');
  stdout.writeln('Parties (SQL Editor) : ${parts.length} fichiers dans ${partsDir.path}');
  stdout.writeln('Récapitulatif :');
  counts.forEach((k, v) => stdout.writeln('  - $k : $v'));
}
