import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../calendar/age_calculator.dart';
import '../calendar/ymd.dart';
import '../l10n/strings.dart';
import '../state/app_store.dart';

/// Local birthday reminders: the day before and on the day, 09:00 local time.
/// Everything is rescheduled from the saved list whenever it changes and on
/// each app start, so only the next birthday of each person is queued.
class ReminderService {
  ReminderService._();
  static final ReminderService instance = ReminderService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> init() async {
    if (_ready || kIsWeb) return;
    try {
      tzdata.initializeTimeZones();
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      _ready = true;
    } catch (e) {
      debugPrint('Reminders unavailable: $e');
    }
  }

  /// Asks the system for notification permission. Returns whether granted.
  Future<bool> requestPermission() async {
    await init();
    if (!_ready) return false;
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android != null) {
        return await android.requestNotificationsPermission() ?? false;
      }
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      return await ios?.requestPermissions(alert: true, sound: true) ?? false;
    } catch (e) {
      debugPrint('Permission request failed: $e');
      return false;
    }
  }

  static Strings stringsFor(String localeCode) {
    final code = localeCode == 'system'
        ? WidgetsBinding.instance.platformDispatcher.locale.languageCode
        : localeCode;
    return Strings(Strings.supportedCodes.contains(code) ? code : 'en');
  }

  Future<void> sync(AppState app) async {
    await init();
    if (!_ready) return;
    try {
      await _plugin.cancelAll();
      if (!app.reminders) return;
      final s = stringsFor(app.localeCode);
      final today = todayDate();
      final now = tz.TZDateTime.now(tz.local);
      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          'birthdays',
          s.tr('notifChannelName'),
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      );
      var slot = 0;
      for (final p in app.people) {
        final r = AgeReport.compute(
          p.birth,
          today,
          hijriAdjust: app.hijriAdjust,
        );
        if (r == null) continue;
        final d = r.nextGregorian.date;
        for (final before in [1, 0]) {
          final at = tz.TZDateTime(
            tz.local,
            d.year,
            d.month,
            d.day - before,
            9,
          );
          if (!at.isAfter(now)) continue;
          await _plugin.zonedSchedule(
            id: slot++,
            title: s.t('reminderTitle'),
            body: s.t(before == 0 ? 'reminderToday' : 'reminderTomorrow', {
              'name': p.name,
            }),
            scheduledDate: at,
            notificationDetails: details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }
    } catch (e) {
      debugPrint('Reminder sync failed: $e');
    }
  }
}
