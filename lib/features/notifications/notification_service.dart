import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Planifie les rappels quotidiens locaux (INTAKE 2.6). Les notifications
/// distantes (nouveau contenu, classement) viendront via FCM plus tard.
///
/// Toutes les opérations sont enveloppées : un échec (plateforme non supportée,
/// permission refusée) ne fait jamais planter l'app.
class NotificationService {
  static const _dailyId = 1001;
  static const _channelId = 'daily_reminder';

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _inited = false;

  Future<void> _ensureInit() async {
    if (_inited) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    _inited = true;
  }

  Future<void> _requestPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  /// Planifie (ou re-planifie) le rappel quotidien à l'heure donnée.
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    try {
      await _ensureInit();
      await _requestPermission();
      await _plugin.cancel(id: _dailyId);
      await _plugin.zonedSchedule(
        id: _dailyId,
        title: title,
        body: body,
        scheduledDate: _nextInstance(hour, minute),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            'Rappels quotidiens',
            channelDescription: 'Rappel d\'apprentissage quotidien',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time, // répète chaque jour
      );
    } catch (e) {
      debugPrint('ScoolFree: planification du rappel impossible ($e).');
    }
  }

  Future<void> cancelDailyReminder() async {
    try {
      await _ensureInit();
      await _plugin.cancel(id: _dailyId);
    } catch (_) {}
  }

  /// Prochaine occurrence de l'heure locale voulue, exprimée en UTC (évite de
  /// dépendre du nom de fuseau de l'appareil ; le répétiteur `time` la relance
  /// chaque jour à la même heure locale).
  tz.TZDateTime _nextInstance(int hour, int minute) {
    final now = DateTime.now();
    var scheduled = DateTime(now.year, now.month, now.day, hour, minute);
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return tz.TZDateTime.from(scheduled.toUtc(), tz.UTC);
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});
