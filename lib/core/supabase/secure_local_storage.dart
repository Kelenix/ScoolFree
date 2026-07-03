import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Stockage chiffré par le système (Keystore Android / Keychain iOS).
/// Android : chiffrement par défaut (ciphers). iOS : accessible après 1er déverrouillage.
const _storage = FlutterSecureStorage(
  iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
);

/// Persistance de la **session** Supabase (tokens) dans le stockage sécurisé du
/// système (Keychain/Keystore) au lieu de `SharedPreferences` en clair.
///
/// Répond à l'exigence de sécurité INTAKE §Sécurité : « Stockage des tokens de
/// session de façon sécurisée, jamais en SharedPreferences en clair ».
class SecureLocalStorage extends LocalStorage {
  static const _key = 'scoolfree.supabase.session';

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() => _storage.containsKey(key: _key);

  @override
  Future<String?> accessToken() => _storage.read(key: _key);

  @override
  Future<void> removePersistedSession() => _storage.delete(key: _key);

  @override
  Future<void> persistSession(String persistSessionString) =>
      _storage.write(key: _key, value: persistSessionString);
}

/// Stockage sécurisé du `code_verifier` du flux PKCE (auth OAuth/magic link).
class SecureGotrueAsyncStorage extends GotrueAsyncStorage {
  @override
  Future<String?> getItem({required String key}) => _storage.read(key: key);

  @override
  Future<void> removeItem({required String key}) => _storage.delete(key: key);

  @override
  Future<void> setItem({required String key, required String value}) =>
      _storage.write(key: key, value: value);
}
