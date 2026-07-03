import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/features/auth/application/auth_controller.dart';
import 'package:scoolfree/features/auth/data/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Implémentation factice pour tester le contrôleur sans backend.
class _FakeAuthRepository implements AuthRepository {
  bool shouldThrow = false;
  int signInCalls = 0;
  int googleSignInCalls = 0;
  int signOutCalls = 0;

  @override
  Session? get currentSession => null;
  @override
  User? get currentUser => null;

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    if (shouldThrow) {
      throw const AuthException('Invalid login credentials');
    }
  }

  @override
  Future<void> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    if (shouldThrow) throw const AuthException('user_already_exists');
  }

  @override
  Future<void> signInWithGoogle() async {
    googleSignInCalls++;
    if (shouldThrow) throw const AuthException('google failure');
  }

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }
}

void main() {
  late _FakeAuthRepository fake;
  late ProviderContainer container;

  setUp(() {
    fake = _FakeAuthRepository();
    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);
  });

  test('signIn réussi → état AsyncData, repo appelé', () async {
    await container
        .read(authControllerProvider.notifier)
        .signIn(email: 'a@b.co', password: '123456');

    expect(fake.signInCalls, 1);
    expect(container.read(authControllerProvider), isA<AsyncData<void>>());
  });

  test('signIn en échec → état AsyncError', () async {
    fake.shouldThrow = true;

    await container
        .read(authControllerProvider.notifier)
        .signIn(email: 'a@b.co', password: 'bad');

    expect(container.read(authControllerProvider), isA<AsyncError<void>>());
  });

  test('signInWithGoogle réussi → état AsyncData, repo appelé', () async {
    await container.read(authControllerProvider.notifier).signInWithGoogle();

    expect(fake.googleSignInCalls, 1);
    expect(container.read(authControllerProvider), isA<AsyncData<void>>());
  });

  test('signInWithGoogle en échec → état AsyncError', () async {
    fake.shouldThrow = true;

    await container.read(authControllerProvider.notifier).signInWithGoogle();

    expect(container.read(authControllerProvider), isA<AsyncError<void>>());
  });

  test('signOut délègue au repository', () async {
    await container.read(authControllerProvider.notifier).signOut();
    expect(fake.signOutCalls, 1);
  });
}
