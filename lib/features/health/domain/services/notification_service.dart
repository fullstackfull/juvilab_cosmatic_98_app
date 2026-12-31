import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:syriapharmacy/localization/language_constrants.dart';
import 'package:syriapharmacy/main.dart';
import 'package:timezone/timezone.dart' as tz;

/// The reminders of the health pages, on the one package the app shows its notices with.
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  /// In the language of the app. The buttons of iOS are named once, when the notices are set up, which may be before a page stands.
  static String _said(String key, String otherwise) {
    final BuildContext? context = Get.context;
    return context == null ? otherwise : getTranslated(key, context) ?? otherwise;
  }

  static String get _taken =>
      _said('health_medicine_taken', 'Medicine taken');
  static String get _open => _said('health_open_the_app', 'Open the app');
  static const String _medicineOnIos = 'medication_reminder';

  /// The buttons of a reminder on iOS, which have to be known when the notices are set up.
  static DarwinNotificationCategory get medicineButtonsOnIos =>
      DarwinNotificationCategory(_medicineOnIos,
          actions: <DarwinNotificationAction>[
        DarwinNotificationAction.plain('DISMISS', _taken),
        DarwinNotificationAction.plain('OPEN', _open,
            options: <DarwinNotificationActionOption>{
              DarwinNotificationActionOption.foreground
            }),
      ]);

  static NotificationDetails get _medicine => NotificationDetails(
    android: AndroidNotificationDetails(
      'medication_channel',
      'Medication Alarms',
      channelDescription: 'Critical alarms for medication',
      importance: Importance.max,
      priority: Priority.max,
      category: AndroidNotificationCategory.alarm,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      color: const Color(0xFFBA000D),
      ongoing: true,
      autoCancel: false,
      actions: <AndroidNotificationAction>[
        AndroidNotificationAction('DISMISS', _taken),
        AndroidNotificationAction('OPEN', _open, showsUserInterface: true),
      ],
    ),
    iOS: const DarwinNotificationDetails(
        categoryIdentifier: _medicineOnIos),
  );

  static const NotificationDetails _tip = NotificationDetails(
    android: AndroidNotificationDetails(
      'health_reminders',
      'Health Reminders',
      channelDescription:
          'Notification channel for health and medication reminders',
      importance: Importance.high,
      priority: Priority.high,
      onlyAlertOnce: true,
      color: Color(0xFF662D91),
      styleInformation: BigTextStyleInformation(''),
    ),
    iOS: DarwinNotificationDetails(),
  );

  static AndroidFlutterLocalNotificationsPlugin? get _android =>
      flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  Future<void> requestPermissions() async {
    if (kIsWeb) return;

    await _android?.requestNotificationsPermission();
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  /// To the minute where the phone allows this app an exact alarm, else as near to it as the phone wakes.
  Future<void> scheduleMedicationReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    if (kIsWeb) return;

    final bool isExact =
        await _android?.canScheduleExactNotifications() ?? false;
    await flutterLocalNotificationsPlugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      // A moment, so the zone it is written in is of no matter.
      scheduledDate: tz.TZDateTime.from(scheduledDate, tz.UTC),
      notificationDetails: _medicine,
      androidScheduleMode: isExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> showHealthTip({
    required int id,
    required String title,
    required String body,
  }) =>
      flutterLocalNotificationsPlugin.show(
          id: id, title: title, body: body, notificationDetails: _tip);
}
