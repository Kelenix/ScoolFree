import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/core/local/onboarding_store.dart';
import 'package:scoolfree/features/onboarding/application/onboarding_controller.dart';
import 'package:scoolfree/features/onboarding/data/profile_repository.dart';
import 'package:scoolfree/features/social/domain/public_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeProfileRepository implements ProfileRepository {
  int calls = 0;
  String? lastLevel;

  @override
  Future<void> saveOnboarding({
    required int dailyGoalMinutes,
    required String startingLevelCode,
    required String recommendedProfessionSlug,
  }) async {
    calls++;
    lastLevel = startingLevelCode;
  }

  @override
  Future<void> setPremium(bool isPremium) async {}

  @override
  Future<void> updateVisibility({
    required bool isPublic,
    required bool showParcours,
    required bool showBadges,
    required bool showRank,
    required bool showStats,
  }) async {}

  @override
  Future<PublicProfile?> fetchPublicProfile(String code) async => null;

  @override
  Future<RemoteProfile?> fetchProfile() async => null;

  @override
  Future<void> updateDisplayName(String name) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late _FakeProfileRepository fakeProfile;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    fakeProfile = _FakeProfileRepository();
    container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      profileRepositoryProvider.overrideWithValue(fakeProfile),
    ]);
    addTearDown(container.dispose);
  });

  test('mono-choix : une nouvelle sélection remplace la précédente', () {
    final ctrl = container.read(onboardingControllerProvider.notifier);
    ctrl.toggleOption('q1', 'a', multiSelect: false);
    ctrl.toggleOption('q1', 'b', multiSelect: false);

    final answers = container.read(onboardingControllerProvider);
    expect(answers.selectionsByQuestion['q1'], {'b'});
  });

  test('finish : persiste localement et synchronise le profil', () async {
    final ctrl = container.read(onboardingControllerProvider.notifier);
    ctrl.setDailyGoal(15);
    ctrl.setStartingLevel('intermediaire');
    ctrl.toggleOption('q_motivation', 'creer_interfaces', multiSelect: false);

    await ctrl.finish();

    final store = container.read(onboardingStoreProvider);
    expect(store.isCompleted, isTrue);
    expect(store.dailyGoalMinutes, 15);
    expect(store.startingLevelCode, 'intermediaire');
    expect(store.recommendedProfessionSlug, 'developpeur-web-front-end');
    expect(fakeProfile.calls, 1);
    expect(fakeProfile.lastLevel, 'intermediaire');
  });
}
