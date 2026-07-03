import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../../offline/data/offline_pack_service.dart';
import '../domain/quiz_models.dart';

/// Accès au quiz via les RPC serveur (les solutions restent côté serveur).
abstract class QuizRepository {
  Future<List<QuizQuestion>> getModuleQuiz(String moduleId, {String lang});
  Future<List<QuizQuestion>> getQuestionsByIds(List<String> ids, {String lang});
  Future<List<QuizQuestion>> getChallengeQuestions(
    String professionSlug, {
    required int seed,
    int count,
    String lang,
  });
  Future<AnswerResult> checkAnswer(
    String questionId,
    Map<String, dynamic> answer, {
    String lang,
  });
}

class SupabaseQuizRepository implements QuizRepository {
  SupabaseQuizRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<List<QuizQuestion>> getModuleQuiz(String moduleId,
      {String lang = 'fr'}) async {
    final res = await _client.rpc('get_module_quiz', params: {
      'p_module_id': moduleId,
      'p_lang': lang,
    });
    return (res as List)
        .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<QuizQuestion>> getQuestionsByIds(List<String> ids,
      {String lang = 'fr'}) async {
    if (ids.isEmpty) return [];
    final res = await _client.rpc('get_questions', params: {
      'p_ids': ids,
      'p_lang': lang,
    });
    return (res as List)
        .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<QuizQuestion>> getChallengeQuestions(
    String professionSlug, {
    required int seed,
    int count = 20,
    String lang = 'fr',
  }) async {
    final res = await _client.rpc('get_challenge_questions', params: {
      'p_profession_slug': professionSlug,
      'p_seed': seed,
      'p_count': count,
      'p_lang': lang,
    });
    return (res as List)
        .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<AnswerResult> checkAnswer(
    String questionId,
    Map<String, dynamic> answer, {
    String lang = 'fr',
  }) async {
    final res = await _client.rpc('check_answer', params: {
      'p_question_id': questionId,
      'p_answer': answer,
      'p_lang': lang,
    });
    return AnswerResult.fromJson(res as Map<String, dynamic>);
  }
}

/// Décorateur hors-ligne : sert depuis les packs téléchargés quand possible
/// (questions + correction locale), sinon délègue au réseau (Phase 6).
class OfflineAwareQuizRepository implements QuizRepository {
  OfflineAwareQuizRepository(this._network, this._packs);

  final QuizRepository _network;
  final OfflinePackService _packs;

  @override
  Future<List<QuizQuestion>> getModuleQuiz(String moduleId,
      {String lang = 'fr'}) async {
    final local = _packs.questionsForModule(moduleId);
    if (local != null) {
      return [for (final q in local) q.toQuizQuestion()];
    }
    return _network.getModuleQuiz(moduleId, lang: lang);
  }

  @override
  Future<List<QuizQuestion>> getQuestionsByIds(List<String> ids,
      {String lang = 'fr'}) async {
    // Local uniquement si TOUTES les questions sont couvertes par un pack.
    final local = [for (final id in ids) _packs.findQuestion(id)];
    if (ids.isNotEmpty && !local.contains(null)) {
      return [for (final q in local) q!.toQuizQuestion()];
    }
    return _network.getQuestionsByIds(ids, lang: lang);
  }

  @override
  Future<List<QuizQuestion>> getChallengeQuestions(
    String professionSlug, {
    required int seed,
    int count = 20,
    String lang = 'fr',
  }) =>
      _network.getChallengeQuestions(professionSlug,
          seed: seed, count: count, lang: lang);

  @override
  Future<AnswerResult> checkAnswer(
    String questionId,
    Map<String, dynamic> answer, {
    String lang = 'fr',
  }) async {
    final local = _packs.findQuestion(questionId);
    if (local != null) return local.check(answer);
    return _network.checkAnswer(questionId, answer, lang: lang);
  }
}

final quizRepositoryProvider = Provider<QuizRepository>((ref) {
  return OfflineAwareQuizRepository(
    SupabaseQuizRepository(ref.watch(supabaseClientProvider)),
    ref.watch(offlinePackServiceProvider),
  );
});
