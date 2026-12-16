import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/note_model.dart';
import '../models/task_model.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static void Function(String noteId)? onNotificationTap;

  static Future<void> init({void Function(String noteId)? onTap}) async {
    onNotificationTap = onTap;
    tz.initializeTimeZones();
    _setLocalTimeZone();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null && response.payload!.isNotEmpty) {
          onNotificationTap?.call(response.payload!);
        }
      },
    );

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();
    await androidImpl?.requestExactAlarmsPermission();
  }

  /// منبه دقيق لو المستخدم سمح بالمنبهات الدقيقة، وإلا منبه عادي.
  static Future<AndroidScheduleMode> _scheduleMode() async {
    try {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final ok = await androidImpl?.canScheduleExactNotifications() ?? true;
      return ok
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;
    } catch (_) {
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }
  }

  /// نخلي التوقيت المحلي زي توقيت الموبايل عشان المنبّه اليومي يرن في ميعاده.
  static void _setLocalTimeZone() {
    try {
      final offset = DateTime.now().timeZoneOffset;
      final nowUtc = DateTime.now().toUtc();
      const preferred = [
        'Asia/Riyadh', 'Africa/Cairo', 'Asia/Dubai', 'Asia/Kuwait',
        'Asia/Qatar', 'Asia/Bahrain', 'Asia/Amman', 'Asia/Baghdad',
      ];
      for (final name in preferred) {
        final loc = tz.getLocation(name);
        if (tz.TZDateTime.from(nowUtc, loc).timeZoneOffset == offset) {
          tz.setLocalLocation(loc);
          return;
        }
      }
      for (final loc in tz.timeZoneDatabase.locations.values) {
        if (tz.TZDateTime.from(nowUtc, loc).timeZoneOffset == offset) {
          tz.setLocalLocation(loc);
          return;
        }
      }
    } catch (_) {}
  }

  static int _idFromTask(String taskId) =>
      taskId.hashCode.abs() % 100000 + 400000;

  /// منبّه المهمة: مرة واحدة في ميعادها، أو كل يوم في نفس الساعة.
  static Future<void> scheduleTaskAlarm(TaskModel task) async {
    await cancelTaskAlarm(task.id);
    final r = task.reminderTime;
    if (r == null) return;

    tz.TZDateTime when;
    if (task.repeatDaily) {
      final now = tz.TZDateTime.now(tz.local);
      when = tz.TZDateTime(tz.local, now.year, now.month, now.day, r.hour, r.minute);
      if (!when.isAfter(now)) when = when.add(const Duration(days: 1));
    } else {
      if (r.isBefore(DateTime.now())) return;
      when = tz.TZDateTime.from(r, tz.local);
    }

    const androidDetails = AndroidNotificationDetails(
      'awraq_task_alarm_channel',
      'منبه المهام',
      channelDescription: 'تنبيهات قايمة المهام',
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      enableVibration: true,
      category: AndroidNotificationCategory.alarm,
      audioAttributesUsage: AudioAttributesUsage.alarm,
    );

    await _plugin.zonedSchedule(
      _idFromTask(task.id),
      '✅ مهمة: ${task.title}',
      task.repeatDaily ? 'مهمة يومية - اضغط لفتح مهامك' : 'اضغط لفتح مهامك',
      when,
      const NotificationDetails(android: androidDetails),
      androidScheduleMode: await _scheduleMode(),
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents:
          task.repeatDaily ? DateTimeComponents.time : null,
      payload: 'task:${task.id}',
    );
  }

  static Future<void> cancelTaskAlarm(String taskId) async {
    await _plugin.cancel(_idFromTask(taskId));
  }

  static Future<String?> getLaunchNoteId() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details != null && details.didNotificationLaunchApp) {
      return details.notificationResponse?.payload;
    }
    return null;
  }

  static int _idFromNote(String noteId, {bool isPin = false}) {
    final base = noteId.hashCode.abs() % 100000;
    return isPin ? base + 200000 : base;
  }

  /// جدولة منبه للملاحظة يرن في الوقت المحدد ويفتح الملاحظة عند الضغط
  static Future<void> scheduleNoteAlarm(NoteModel note) async {
    if (note.reminderTime == null) return;
    final scheduled = note.reminderTime!;
    if (scheduled.isBefore(DateTime.now())) return;

    final tzTime = tz.TZDateTime.from(scheduled, tz.local);

    const androidDetails = AndroidNotificationDetails(
      'awraq_alarm_channel',
      'منبه الملاحظات',
      channelDescription: 'تنبيهات ومواعيد ملاحظاتك اليومية',
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      enableVibration: true,
      category: AndroidNotificationCategory.alarm,
      audioAttributesUsage: AudioAttributesUsage.alarm,
    );

    await _plugin.zonedSchedule(
      _idFromNote(note.id),
      '⏰ تذكير: ${note.title.isEmpty ? "ملاحظة هامة" : note.title}',
      note.content.isEmpty ? 'اضغط لفتح الملاحظة' : note.content,
      tzTime,
      const NotificationDetails(android: androidDetails),
      androidScheduleMode: await _scheduleMode(),
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: note.id,
    );
  }

  static Future<void> cancelNoteAlarm(String noteId) async {
    await _plugin.cancel(_idFromNote(noteId));
  }

  /// تثبيت الملاحظة في أعلى شاشة الموبايل (شريط الإشعارات وشاشة القفل)
  static Future<void> pinNoteToTopBar(NoteModel note) async {
    const androidDetails = AndroidNotificationDetails(
      'awraq_pinned_channel',
      'الملاحظات المثبتة',
      channelDescription: 'ملاحظات مثبتة في أعلى شاشة الموبايل لتذكيرك بمهام اليوم',
      importance: Importance.low,
      priority: Priority.low,
      ongoing: true,
      autoCancel: false,
      styleInformation: BigTextStyleInformation(''),
    );

    await _plugin.show(
      _idFromNote(note.id, isPin: true),
      '📌 ${note.title.isEmpty ? "ملاحظة مثبتة" : note.title}',
      note.content.isEmpty ? 'اضغط للفتح' : note.content,
      const NotificationDetails(android: androidDetails),
      payload: note.id,
    );
  }

  static Future<void> unpinNoteFromTopBar(String noteId) async {
    await _plugin.cancel(_idFromNote(noteId, isPin: true));
  }
}
