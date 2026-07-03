import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/local/onboarding_store.dart';

/// Réglages locaux : langue de l'interface et rappel quotidien.
class SettingsState {
  const SettingsState({
    required this.languageCode,
    required this.remindersEnabled,
    required this.reminderHour,
    required this.reminderMinute,
  });

  /// Code langue forcé ('fr','en'…) ou null = langue du système.
  final String? languageCode;
  final bool remindersEnabled;
  final int reminderHour;
  final int reminderMinute;

  Locale? get locale => languageCode == null ? null : Locale(languageCode!);
  TimeOfDay get reminderTime =>
      TimeOfDay(hour: reminderHour, minute: reminderMinute);

  SettingsState copyWith({
    Object? languageCode = _sentinel,
    bool? remindersEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) =>
      SettingsState(
        languageCode: languageCode == _sentinel
            ? this.languageCode
            : languageCode as String?,
        remindersEnabled: remindersEnabled ?? this.remindersEnabled,
        reminderHour: reminderHour ?? this.reminderHour,
        reminderMinute: reminderMinute ?? this.reminderMinute,
      );

  static const _sentinel = Object();
}

class SettingsController extends Notifier<SettingsState> {
  static const _kLang = 'settings.languageCode';
  static const _kReminders = 'settings.remindersEnabled';
  static const _kHour = 'settings.reminderHour';
  static const _kMinute = 'settings.reminderMinute';

  @override
  SettingsState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return SettingsState(
      languageCode: prefs.getString(_kLang),
      remindersEnabled: prefs.getBool(_kReminders) ?? false,
      reminderHour: prefs.getInt(_kHour) ?? 19,
      reminderMinute: prefs.getInt(_kMinute) ?? 0,
    );
  }

  void setLanguage(String? code) {
    final prefs = ref.read(sharedPreferencesProvider);
    if (code == null) {
      prefs.remove(_kLang);
    } else {
      prefs.setString(_kLang, code);
    }
    state = state.copyWith(languageCode: code);
  }

  void setRemindersEnabled(bool enabled) {
    ref.read(sharedPreferencesProvider).setBool(_kReminders, enabled);
    state = state.copyWith(remindersEnabled: enabled);
    // NB : la planification réelle des notifications push arrive en Phase 2.
  }

  void setReminderTime(TimeOfDay time) {
    ref.read(sharedPreferencesProvider)
      ..setInt(_kHour, time.hour)
      ..setInt(_kMinute, time.minute);
    state = state.copyWith(reminderHour: time.hour, reminderMinute: time.minute);
  }
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, SettingsState>(SettingsController.new);

/// Locale à appliquer par MaterialApp (null = système).
final appLocaleProvider = Provider<Locale?>((ref) {
  return ref.watch(settingsControllerProvider).locale;
});
