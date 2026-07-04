import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/features/hearts/data/hearts_service.dart';
import 'package:scoolfree/features/hearts/domain/hearts_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persistance + logique de vies au niveau du service (au-delà de `computeRegen`
/// déjà couvert par hearts_regen_test). On ré-instancie le service avec les mêmes
/// prefs pour simuler « application fermée puis rouverte » (INTAKE 1.5).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final t0 = DateTime(2026, 7, 2, 12, 0, 0);

  Future<SharedPreferences> prefs([Map<String, Object> initial = const {}]) async {
    SharedPreferences.setMockInitialValues(initial);
    return SharedPreferences.getInstance();
  }

  test('démarrage sans données : 5 cœurs, pleins', () async {
    final svc = HeartsService(await prefs());
    final s = svc.load(premium: false, now: t0);
    expect(s.hearts, kMaxHearts);
    expect(s.isFull, isTrue);
    expect(s.nextRefillAt, isNull);
  });

  test('Premium : vies illimitées, spend sans effet', () async {
    final svc = HeartsService(await prefs());
    expect(svc.load(premium: true, now: t0).unlimited, isTrue);
    final s = svc.spend(premium: true, now: t0);
    expect(s.unlimited, isTrue);
    expect(s.hearts, kMaxHearts);
  });

  test('spend décrémente et démarre le compte à rebours', () async {
    final svc = HeartsService(await prefs());
    final s = svc.spend(premium: false, now: t0);
    expect(s.hearts, kMaxHearts - 1);
    expect(s.nextRefillAt, t0.add(kHeartRegen));
  });

  test('spend jusqu\'à 0 puis reste à 0', () async {
    final svc = HeartsService(await prefs());
    for (var i = 0; i < 6; i++) {
      svc.spend(premium: false, now: t0);
    }
    expect(svc.load(premium: false, now: t0).hearts, 0);
    expect(svc.load(premium: false, now: t0).isEmpty, isTrue);
  });

  test('persistance + régénération après app fermée', () async {
    final p = await prefs();
    // Session 1 : on descend à 3 cœurs.
    final svc1 = HeartsService(p);
    svc1.spend(premium: false, now: t0);
    svc1.spend(premium: false, now: t0);
    expect(svc1.load(premium: false, now: t0).hearts, 3);

    // Session 2 (app rouverte 2 h 5 plus tard) : +1 cœur régénéré.
    final svc2 = HeartsService(p);
    final s = svc2.load(
        premium: false, now: t0.add(const Duration(hours: 2, minutes: 5)));
    expect(s.hearts, 4);
  });

  test('refill (pub récompensée) : retour au max', () async {
    final svc = HeartsService(await prefs());
    svc.spend(premium: false, now: t0);
    svc.spend(premium: false, now: t0);
    final s = svc.refill();
    expect(s.hearts, kMaxHearts);
    expect(s.isFull, isTrue);
  });
}
