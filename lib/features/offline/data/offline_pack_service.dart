import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/local/onboarding_store.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../content/domain/content_models.dart';
import '../domain/offline_pack.dart';

/// Télécharge, stocke (fichier JSON) et sert les packs hors-ligne par métier.
/// Cache mémoire pour un accès synchrone après chargement.
class OfflinePackService {
  OfflinePackService(this._client);

  final SupabaseClient _client;
  final Map<String, OfflinePack> _memory = {};

  Future<File> _fileFor(String slug) async {
    final dir = await getApplicationDocumentsDirectory();
    final packs = Directory('${dir.path}/packs');
    if (!packs.existsSync()) packs.createSync(recursive: true);
    return File('${packs.path}/$slug.json');
  }

  /// Télécharge le pack complet d'un métier et le persiste. Retourne sa taille.
  Future<int> download(String slug, {String lang = 'fr'}) async {
    final res = await _client.rpc('get_offline_pack', params: {
      'p_profession_slug': slug,
      'p_lang': lang,
    });
    final jsonText = jsonEncode(res);
    final file = await _fileFor(slug);
    await file.writeAsString(jsonText);
    _memory[slug] = OfflinePack.fromJson(res as Map<String, dynamic>);
    return jsonText.length;
  }

  /// Pack en mémoire (chargé du disque au besoin). Null si non téléchargé.
  Future<OfflinePack?> load(String slug) async {
    final cached = _memory[slug];
    if (cached != null) return cached;
    try {
      final file = await _fileFor(slug);
      if (!file.existsSync()) return null;
      final pack = OfflinePack.fromJson(
          jsonDecode(await file.readAsString()) as Map<String, dynamic>);
      _memory[slug] = pack;
      return pack;
    } catch (e) {
      debugPrint('OfflinePack: lecture impossible ($e).');
      return null;
    }
  }

  /// Accès synchrone au pack si déjà en mémoire (après `load`/`download`).
  OfflinePack? inMemory(String slug) => _memory[slug];

  /// Slugs des packs actuellement chargés en mémoire.
  Iterable<String> get memorySlugs => _memory.keys;

  /// Cherche une question dans TOUS les packs chargés (correction locale).
  PackQuestion? findQuestion(String questionId) {
    for (final pack in _memory.values) {
      final q = pack.questionById[questionId];
      if (q != null) return q;
    }
    return null;
  }

  /// Questions d'un module depuis les packs chargés (null si non couvert).
  List<PackQuestion>? questionsForModule(String moduleId) {
    for (final pack in _memory.values) {
      final qs = pack.questionsByModule[moduleId];
      if (qs != null && qs.isNotEmpty) return qs;
    }
    return null;
  }

  /// Leçon d'un module depuis les packs chargés (null si non couverte).
  LessonContent? lessonForModule(String moduleId) {
    for (final pack in _memory.values) {
      final lesson = pack.lessonsByModule[moduleId];
      if (lesson != null) return lesson;
    }
    return null;
  }

  Future<void> delete(String slug) async {
    _memory.remove(slug);
    try {
      final file = await _fileFor(slug);
      if (file.existsSync()) await file.delete();
    } catch (_) {}
  }

  Future<int?> sizeOf(String slug) async {
    try {
      final file = await _fileFor(slug);
      return file.existsSync() ? file.lengthSync() : null;
    } catch (_) {
      return null;
    }
  }
}

final offlinePackServiceProvider = Provider<OfflinePackService>((ref) {
  return OfflinePackService(ref.watch(supabaseClientProvider));
});

/// Slugs des packs téléchargés (persisté ; précharge les packs en mémoire).
class DownloadedPacksController extends Notifier<Set<String>> {
  static const _key = 'offline.packs';

  @override
  Set<String> build() {
    final raw = ref.watch(sharedPreferencesProvider).getString(_key);
    final slugs = raw == null || raw.isEmpty
        ? <String>{}
        : (jsonDecode(raw) as List).map((e) => e as String).toSet();
    // Précharge en mémoire (best-effort, asynchrone).
    final service = ref.read(offlinePackServiceProvider);
    for (final slug in slugs) {
      service.load(slug);
    }
    return slugs;
  }

  void _persist(Set<String> slugs) {
    ref
        .read(sharedPreferencesProvider)
        .setString(_key, jsonEncode(slugs.toList()));
  }

  Future<void> download(String slug) async {
    await ref.read(offlinePackServiceProvider).download(slug);
    final next = {...state, slug};
    _persist(next);
    state = next;
  }

  Future<void> remove(String slug) async {
    await ref.read(offlinePackServiceProvider).delete(slug);
    final next = {...state}..remove(slug);
    _persist(next);
    state = next;
  }
}

final downloadedPacksProvider =
    NotifierProvider<DownloadedPacksController, Set<String>>(
        DownloadedPacksController.new);
