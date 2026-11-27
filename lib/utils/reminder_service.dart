import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:tax_hrm/api/holidayapi.dart';
import 'package:tax_hrm/api/leaveapi.dart';
import 'package:tax_hrm/models/Holidays/getholiday.dart';
import 'package:tax_hrm/models/company/getallcompany.dart';
import 'package:tax_hrm/models/leavetype/getuserList.dart';
import 'package:tax_hrm/models/fixeddat.dart';
import 'package:tax_hrm/services/fcm_token_service.dart';
import 'package:tax_hrm/services/local_cache_service.dart';
import 'package:tax_hrm/services/notifications/notification_logger_service.dart';
import 'package:tax_hrm/services/notifications/notification_storage_service.dart';


class ReminderNotificationService {
  static final FlutterLocalNotificationsPlugin notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static final List<int> _lastScheduledReminderIds = [];

  static Future<void> initialize() async {
    NotificationLoggerService.permission('Initializing ReminderNotificationService & Timezones...');
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await notificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        try {
          FcmTokenService.instance.handleNotificationPayload(response.payload);
        } catch (e) {
          // ignore
        }
      },
    );
    WidgetsBinding.instance.addObserver(_LifecycleObserver());
  }

  static Future<void> cancelAll() async {
    try {
      await notificationsPlugin.cancelAll();
      await NotificationStorageService.invalidateSchedule();
      NotificationLoggerService.scheduling('Cancelled all notifications and invalidated schedule.');
    } catch (e) {
      NotificationLoggerService.error('Error in cancelAll: $e');
    }
  }

  /// Updates punch status in local storage, immediately cancels corresponding reminders
  /// for today, and reschedules the remaining 7-day shift notifications.
  static Future<void> updatePunchStatus({
    required String punchStatus,
    DateTime? date,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final targetDate = date ?? DateTime.now();
      final dateKey = _formatDateKey(targetDate);
      final isPunchIn = punchStatus.toUpperCase() == 'IN';
      final isPunchOut = punchStatus.toUpperCase() == 'OUT';

      if (isPunchIn) {
        await prefs.setBool('punched_in_$dateKey', true);
        await prefs.setBool('punched_out_$dateKey', false);
        await prefs.remove('punched_in_\$dateKey');
        // Immediately cancel today's scheduled punch-in reminder from NotificationManager/AlarmManager
        await notificationsPlugin.cancel(id: 1000);
      } else if (isPunchOut) {
        await prefs.setBool('punched_out_$dateKey', true);
        await prefs.remove('punched_out_\$dateKey');
        // Immediately cancel today's scheduled punch-out reminder
        await notificationsPlugin.cancel(id: 1);
      }

      await scheduleReminders();
    } catch (e) {
      NotificationLoggerService.error('Error updating punch status in ReminderNotificationService: $e');
    }
  }

  /// Fetches latest holidays and user leaves from API and caches them in local storage.
  static Future<void> updateHolidaysAndLeaves({List<GetHolidayViews>? existingHolidays}) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (curentUser == null) {
        final userStr = prefs.getString('data') ?? '';
        if (userStr.isNotEmpty) {
          try {
            curentUser = jsonDecode(userStr);
          } catch (_) {}
        }
      }

      if (selectedcurentcompany == null) {
        final compStr = prefs.getString('companysave') ?? '';
        if (compStr.isNotEmpty) {
          try {
            selectedcurentcompany = GetCompanyData.fromJson(jsonDecode(compStr));
          } catch (_) {}
        }
      }

      final userId = curentUser?['Id'];
      if (userId == null) return;

      // 1. Fetch & persist holidays
      try {
        List<GetHolidayViews> holidaysList = existingHolidays ?? [];
        if (holidaysList.isEmpty && selectedcurentcompany != null) {
          NotificationLoggerService.apiFetch('Calling GetHolidayList API for reminders...');
          final res = await HolidayAPIS().getHolidays();
          if (res is List<GetHolidayViews>) {
            holidaysList = res;
          } else if (res is List) {
            holidaysList = res
                .map((h) => h is GetHolidayViews ? h : GetHolidayViews.fromJson(Map<String, dynamic>.from(h)))
                .toList();
          }
        }

        if (holidaysList.isNotEmpty) {
          final jsonStr = jsonEncode(holidaysList.map((h) => h.toJson()).toList());
          await prefs.setString('local_holidays_json_$userId', jsonStr);
          NotificationLoggerService.apiFetch('Stored ${holidaysList.length} holidays for user $userId.');
        }
      } catch (e) {
        NotificationLoggerService.error('Error in updateHolidaysAndLeaves fetching holidays: $e');
      }

      // 2. Fetch & persist leaves
      try {
        if (selectedcurentcompany != null) {
          NotificationLoggerService.apiFetch('Calling userLeaveList API for reminders...');
          final res = await LeaveApiService().userLeaveList();
          List<LeaveListData> leavesList = [];
          if (res is List<LeaveListData>) {
            leavesList = res;
          } else if (res is List) {
            leavesList = res
                .map((l) => l is LeaveListData ? l : LeaveListData.fromJson(Map<String, dynamic>.from(l)))
                .toList();
          }

          final jsonStr = jsonEncode(leavesList.map((l) => l.toJson()).toList());
          await prefs.setString('local_leaves_json_$userId', jsonStr);
          NotificationLoggerService.apiFetch('Stored ${leavesList.length} leaves for user $userId.');
        }
      } catch (e) {
        NotificationLoggerService.error('Error in updateHolidaysAndLeaves fetching leaves: $e');
      }
    } catch (e) {
      NotificationLoggerService.error('Error in updateHolidaysAndLeaves: $e');
    }
  }

  /// Overarching intelligent 7-day notification scheduler.
  /// Checks local cache; if expired, user changed, or company changed, fetches fresh API data and reschedules.
  static Future<void> scheduleAllNotifications({bool forceRefresh = false}) async {
    NotificationLoggerService.scheduling('--- SCHEDULE ALL NOTIFICATIONS START (forceRefresh: $forceRefresh) ---');
    
    final prefs = await SharedPreferences.getInstance();

    if (curentUser == null) {
      final userStr = prefs.getString('data') ?? '';
      if (userStr.isNotEmpty) {
        try {
          curentUser = jsonDecode(userStr);
        } catch (_) {}
      }
    }

    if (selectedcurentcompany == null) {
      final compStr = prefs.getString('companysave') ?? '';
      if (compStr.isNotEmpty) {
        try {
          selectedcurentcompany = GetCompanyData.fromJson(jsonDecode(compStr));
        } catch (_) {}
      }
    }

    final userId = curentUser?['Id'];
    final companyId = selectedcurentcompany?.companyId;

    if (userId == null || companyId == null) {
      NotificationLoggerService.scheduling('Skipping scheduleAllNotifications: No logged-in user ($userId) or company selected ($companyId).');
      return;
    }

    final role = curentUser?['Role']?.toString();
    if (role == 'Admin' || role == 'Owner' || role == 'Sub-Admin') {
      NotificationLoggerService.scheduling('User role is $role. Skipping reminder scheduling for admin/owner.');
      return;
    }

    final bool isValid = await NotificationStorageService.isScheduleValid(companyId, userId);
    if (!forceRefresh && isValid) {
      NotificationLoggerService.duplicatePrevention('Valid 7-day schedule exists for C$companyId/U$userId. Skipping API calls & duplicate notifications.');
      // Still refresh local shift reminders as punch status/begin times may have changed locally
      await scheduleReminders();
      NotificationLoggerService.scheduling('--- SCHEDULE ALL NOTIFICATIONS COMPLETE (Cached) ---');
      return;
    }

    NotificationLoggerService.apiFetch('Schedule invalid, expired, or forceRefresh requested. Fetching fresh data from APIs...');

    // 1. Cancel previously scheduled event notifications from last cycle
    final oldIds = await NotificationStorageService.getScheduledNotificationIds();
    for (final id in oldIds) {
      try {
        await notificationsPlugin.cancel(id: id);
      } catch (e) { /* ignored */ }
    }

    // 2. Fetch and persist fresh holidays and leaves
    await updateHolidaysAndLeaves();

    // 3. Run shift reminders
    await scheduleReminders();

    // 4. Save metadata so repeated resumptions within today do not hammer APIs
    await NotificationStorageService.saveScheduleMetadata(
      companyId: companyId,
      userId: userId,
      scheduledIds: _lastScheduledReminderIds,
    );

    NotificationLoggerService.scheduling('--- SCHEDULE ALL NOTIFICATIONS COMPLETE ---');
  }

  static Future<String> scheduleReminders() async {
    // Safely cancel previous shift reminder IDs (1..13 and 1000..1006)
    for (int i = 0; i < 7; i++) {
      try {
        await notificationsPlugin.cancel(id: 1000 + i);
        await notificationsPlugin.cancel(id: i * 2 + 1);
      } catch (e) { /* ignored */ }
    }

    _lastScheduledReminderIds.clear();

    StringBuffer logStr = StringBuffer();
    void addLog(String msg) {
      NotificationLoggerService.scheduling('PUNCH_REMINDER: $msg');
    }

    final now = DateTime.now();
    final prefs = await SharedPreferences.getInstance();

    if (curentUser == null) {
      final userStr = prefs.getString('data') ?? '';
      if (userStr.isNotEmpty) {
        try {
          curentUser = jsonDecode(userStr);
        } catch (_) {}
      }
    }

    if (selectedcurentcompany == null) {
      final compStr = prefs.getString('companysave') ?? '';
      if (compStr.isNotEmpty) {
        try {
          selectedcurentcompany = GetCompanyData.fromJson(jsonDecode(compStr));
        } catch (_) {}
      }
    }

    final userId = curentUser?['Id'];
    if (userId == null) {
      addLog('No logged in user. Skipping reminder scheduling.');
      return logStr.toString();
    }

    final role = curentUser?['Role']?.toString();
    if (role == 'Admin' || role == 'Owner' || role == 'Sub-Admin') {
      addLog('User role is $role. Skipping reminder scheduling for admin/owner.');
      return logStr.toString();
    }

    String? positionName = prefs.getString('user_position_name_$userId');
    if (positionName == null || positionName.isEmpty) {
      addLog('No position name found for reminder scheduling.');
      return logStr.toString();
    }

    String? beginTimeStr = prefs.getString('user_begin_time_${userId}_$positionName');
    String? endTimeStr = prefs.getString('user_end_time_${userId}_$positionName');

    addLog('--- REMINDER SCHEDULING START ---');
    addLog('User ID: $userId | Position: $positionName');
    addLog('Raw Shift Times -> Begin: $beginTimeStr | End: $endTimeStr');

    if (beginTimeStr == null || beginTimeStr.isEmpty || endTimeStr == null || endTimeStr.isEmpty) {
      addLog('BeginTime or EndTime not found in local storage.');
      return logStr.toString();
    }

    final TimeOfDay? beginTime = _parseTimeString(beginTimeStr);
    final TimeOfDay? endTime = _parseTimeString(endTimeStr);

    if (beginTime == null || endTime == null) {
      addLog('Failed to parse BeginTime ($beginTimeStr) or EndTime ($endTimeStr).');
      return logStr.toString();
    }

    addLog('Parsed Times -> BeginTime: ${beginTime.hour}:${beginTime.minute} | EndTime: ${endTime.hour}:${endTime.minute}');

    // ── Load Holidays (Level 1: Prefs, Level 2: LocalCacheService, Level 3: API) ──
    List<GetHolidayViews> holidays = [];
    final holidaysJson = prefs.getString('local_holidays_json_$userId');
    if (holidaysJson != null && holidaysJson.isNotEmpty) {
      try {
        holidays = getHolidayViewsFromJson(holidaysJson);
        addLog('Loaded ${holidays.length} holidays from local storage.');
      } catch (e) {
        addLog('Error parsing stored holidays: $e');
      }
    }

    if (holidays.isEmpty) {
      try {
        final cachedData = await LocalCacheService.instance.getCache('${LocalCacheService.keyMasterData}_holidays');
        if (cachedData != null) {
          final List<dynamic> jsonList = (cachedData is String) ? jsonDecode(cachedData) : cachedData;
          holidays = jsonList.map((e) => GetHolidayViews.fromJson(Map<String, dynamic>.from(e))).toList();
          if (holidays.isNotEmpty) {
            await prefs.setString('local_holidays_json_$userId', jsonEncode(holidays.map((h) => h.toJson()).toList()));
            addLog('Loaded ${holidays.length} holidays from LocalCacheService fallback.');
          }
        }
      } catch (_) {}
    }

    if (holidays.isEmpty && selectedcurentcompany != null && curentUser != null) {
      try {
        final res = await HolidayAPIS().getHolidays();
        if (res is List && res.isNotEmpty) {
          holidays = res.map((h) => h is GetHolidayViews ? h : GetHolidayViews.fromJson(Map<String, dynamic>.from(h))).toList();
          await prefs.setString('local_holidays_json_$userId', jsonEncode(holidays.map((h) => h.toJson()).toList()));
          addLog('Fetched and cached ${holidays.length} holidays directly from API.');
        }
      } catch (_) {}
    }

    // ── Load Leaves (Level 1: Prefs, Level 2: leave_list_cache, Level 3: API) ──
    List<LeaveListData> leaves = [];
    final leavesJson = prefs.getString('local_leaves_json_$userId');
    if (leavesJson != null && leavesJson.isNotEmpty) {
      try {
        leaves = leaveListDataFromJson(leavesJson);
        addLog('Loaded ${leaves.length} leaves from local storage.');
      } catch (e) {
        addLog('Error parsing stored leaves: $e');
      }
    }

    if (leaves.isEmpty) {
      try {
        final cachedJson = prefs.getString('leave_list_cache');
        if (cachedJson != null && cachedJson.isNotEmpty) {
          final List decoded = jsonDecode(cachedJson);
          leaves = decoded.map((e) => LeaveListData.fromJson(Map<String, dynamic>.from(e))).toList();
          if (leaves.isNotEmpty) {
            await prefs.setString('local_leaves_json_$userId', jsonEncode(leaves.map((l) => l.toJson()).toList()));
            addLog('Loaded ${leaves.length} leaves from leave_list_cache fallback.');
          }
        }
      } catch (_) {}
    }

    if (leaves.isEmpty && selectedcurentcompany != null && curentUser != null) {
      try {
        final res = await LeaveApiService().userLeaveList();
        if (res is List && res.isNotEmpty) {
          leaves = res.map((l) => l is LeaveListData ? l : LeaveListData.fromJson(Map<String, dynamic>.from(l))).toList();
          await prefs.setString('local_leaves_json_$userId', jsonEncode(leaves.map((l) => l.toJson()).toList()));
          addLog('Fetched and cached ${leaves.length} leaves directly from API.');
        }
      } catch (_) {}
    }

    for (int i = 0; i < 7; i++) {
      final targetDate = now.add(Duration(days: i));
      final dateKey = _formatDateKey(targetDate);
      addLog('>> Processing Date: $dateKey');

      // 1. Sunday check
      if (targetDate.weekday == DateTime.sunday) {
        addLog('Skipping reminders for $dateKey: Sunday');
        await notificationsPlugin.cancel(id: 1000 + i);
        await notificationsPlugin.cancel(id: i * 2 + 1);
        continue;
      }

      // 2. Holiday check
      GetHolidayViews? matchedHoliday;
      for (final holiday in holidays) {
        if (_isHolidayOnDate(holiday, targetDate)) {
          matchedHoliday = holiday;
          break;
        }
      }

      if (matchedHoliday != null) {
        final hName = matchedHoliday.holidayName ?? 'Holiday';
        addLog('Skipping reminders for $dateKey: Holiday ($hName)');
        await notificationsPlugin.cancel(id: 1000 + i);
        await notificationsPlugin.cancel(id: i * 2 + 1);
        continue;
      }

      // 3. Leave check
      LeaveListData? matchedLeave;
      for (final leave in leaves) {
        if (_isUserLeaveOnDate(leave, userId, targetDate)) {
          matchedLeave = leave;
          break;
        }
      }

      bool skipPunchInForLeave = false;
      bool skipPunchOutForLeave = false;

      if (matchedLeave != null) {
        final bool isHalfDay = _isHalfDayLeave(matchedLeave);
        final bool isFirstHalf = _isFirstHalfLeave(matchedLeave);
        final bool isSecondHalf = _isSecondHalfLeave(matchedLeave);

        if (!isHalfDay || (!isFirstHalf && !isSecondHalf)) {
          // Full-Day leave (or unspecified half-day treated as full day leave)
          addLog('Skipping reminders for $dateKey: Full-Day Leave (${matchedLeave.leaveTypeFName ?? 'Leave'})');
          await notificationsPlugin.cancel(id: 1000 + i);
          await notificationsPlugin.cancel(id: i * 2 + 1);
          continue;
        }

        if (isFirstHalf) {
          addLog('First-half leave for $dateKey: Punch-IN reminder skipped');
          skipPunchInForLeave = true;
          await notificationsPlugin.cancel(id: 1000 + i);
        } else if (isSecondHalf) {
          addLog('Second-half leave for $dateKey: Punch-OUT reminder skipped');
          skipPunchOutForLeave = true;
          await notificationsPlugin.cancel(id: i * 2 + 1);
        }
      }

      String formatTime(TimeOfDay time) {
        final int h = time.hour == 0 ? 12 : (time.hour > 12 ? time.hour - 12 : time.hour);
        final String m = time.minute.toString().padLeft(2, '0');
        final String p = time.hour >= 12 ? 'PM' : 'AM';
        return '$h:$m $p';
      }

      final String prettyBeginTime = formatTime(beginTime);
      final String prettyEndTime = formatTime(endTime);

      // 4. Punch IN reminder
      if (skipPunchInForLeave) {
        addLog('   ❌ Skipped Punch-IN: User has 1st Half leave on $dateKey.');
      } else {
        final bool hasPunchedIn = (prefs.getBool('punched_in_$dateKey') ?? false) ||
            (prefs.getBool('punched_in_\$dateKey') ?? false);

        final punchInReminderTime = DateTime(
          targetDate.year,
          targetDate.month,
          targetDate.day,
          beginTime.hour,
          beginTime.minute,
        ).add(const Duration(minutes: 1));

        if (punchInReminderTime.isAfter(now)) {
          if (hasPunchedIn) {
            addLog('   ❌ Skipped Punch-IN: User has already punched IN today.');
            await notificationsPlugin.cancel(id: 1000 + i);
          } else {
            addLog('   ✅ Scheduled Punch-IN for: $punchInReminderTime');
            String body = 'Your shift has already started at $prettyBeginTime! Please punch in if you haven\'t already.';
            await _scheduleNotification(
              id: 1000 + i,
              title: 'Shift Punch-In Reminder',
              body: body,
              scheduledTime: punchInReminderTime,
            );
            _lastScheduledReminderIds.add(1000 + i);
          }
        } else {
          addLog('   ❌ Skipped Punch-IN: The time $punchInReminderTime has already passed today.');
          await notificationsPlugin.cancel(id: 1000 + i);
        }
      }

      // 5. Punch OUT reminder
      if (skipPunchOutForLeave) {
        addLog('   ❌ Skipped Punch-OUT: User has 2nd Half leave on $dateKey.');
      } else {
        final bool hasPunchedOut = (prefs.getBool('punched_out_$dateKey') ?? false) ||
            (prefs.getBool('punched_out_\$dateKey') ?? false);

        final punchOutReminderTime = DateTime(
          targetDate.year,
          targetDate.month,
          targetDate.day,
          endTime.hour,
          endTime.minute,
        ).add(const Duration(minutes: 1));

        if (punchOutReminderTime.isAfter(now)) {
          if (hasPunchedOut) {
            addLog('   ❌ Skipped Punch-OUT: User has already punched OUT today.');
            await notificationsPlugin.cancel(id: i * 2 + 1);
          } else {
            addLog('   ✅ Scheduled Punch-OUT for: $punchOutReminderTime');
            String body = 'Your shift has already ended at $prettyEndTime! Please punch out if you haven\'t already.';
            await _scheduleNotification(
              id: i * 2 + 1,
              title: 'Upcoming Punch-Out',
              body: body,
              scheduledTime: punchOutReminderTime,
            );
            _lastScheduledReminderIds.add(i * 2 + 1);
          }
        } else {
          addLog('   ❌ Skipped Punch-OUT: The time $punchOutReminderTime has already passed today.');
          await notificationsPlugin.cancel(id: i * 2 + 1);
        }
      }
    }

    addLog('--- REMINDER SCHEDULING COMPLETE ---');
    return logStr.toString();
  }

  static Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    try {
      try {
        final tzTime = tz.TZDateTime.from(scheduledTime, tz.local);
        await notificationsPlugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: tzTime,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'punch_reminders_channel',
              'Shift Reminders',
              channelDescription: 'Notifications for shift punch-in and punch-out reminders',
              importance: Importance.max,
              priority: Priority.high,
              sound: RawResourceAndroidNotificationSound('soft_notify_sound'),
            ),
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
              sound: 'soft_notify_sound.mp3',
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        );
      } catch (e) {
        try {
          final tzTime = tz.TZDateTime.from(scheduledTime, tz.local);
          await notificationsPlugin.zonedSchedule(
            id: id,
            title: title,
            body: body,
            scheduledDate: tzTime,
            notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails(
                'punch_reminders_channel',
                'Shift Reminders',
                channelDescription: 'Notifications for shift punch-in and punch-out reminders',
                importance: Importance.max,
                priority: Priority.high,
                sound: RawResourceAndroidNotificationSound('soft_notify_sound'),
              ),
              iOS: DarwinNotificationDetails(
                presentAlert: true,
                presentBadge: true,
                presentSound: true,
                sound: 'soft_notify_sound.mp3',
              ),
            ),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        } catch (e2) { /* ignored */ }
      }
    } catch (e3) { /* ignored */ }
  }

  static TimeOfDay? _parseTimeString(String timeStr) {
    try {
      // First try to parse it as a full DateTime (e.g., 2026-01-28T10:00:00)
      final parsedDate = DateTime.tryParse(timeStr);
      if (parsedDate != null) {
        int hour = parsedDate.hour;
        // PATCH: If the backend incorrectly sends 00:xx (Midnight) instead of 12:xx (Noon)
        if (hour == 0) {
          hour = 12;
        }
        return TimeOfDay(hour: hour, minute: parsedDate.minute);
      }

      // Fallback: parse standard "HH:mm" or "hh:mm am/pm"
      final parts = timeStr.trim().split(':');
      if (parts.length >= 2) {
        int hour = int.parse(parts[0]);
        String minuteStr = parts[1];
        
        bool isPm = false;
        bool isAm = false;
        if (minuteStr.toLowerCase().contains('pm')) {
          isPm = true;
          minuteStr = minuteStr.toLowerCase().replaceAll('pm', '').trim();
        } else if (minuteStr.toLowerCase().contains('am')) {
          isAm = true;
          minuteStr = minuteStr.toLowerCase().replaceAll('am', '').trim();
        }
        
        // Remove seconds if they were attached (e.g. "00 00" -> "00")
        int minute = int.parse(minuteStr.split(' ')[0]);
        if (isPm && hour < 12) {
          hour += 12;
        } else if (isAm && hour == 12) {
          hour = 0;
        } else if (!isPm && !isAm && hour >= 1 && hour <= 7) {
          // SMART FALLBACK: If backend sends "06:12" without AM/PM, it's very likely they meant 6:12 PM (18:12) 
          // because shifts rarely start or end between 1 AM and 7 AM.
          hour += 12;
        }
        return TimeOfDay(hour: hour, minute: minute);
      }
    } catch (e) { /* ignored */ }
    return null;
  }

  /// Robust date parser supporting ISO, dd-MM-yyyy, dd/MM/yyyy, yyyy-MM-dd, MM-dd-yyyy, MM/dd/yyyy.
  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) {
      return DateTime(value.year, value.month, value.day);
    }
    final raw = value.toString().trim();
    if (raw.isEmpty || raw.toLowerCase() == 'null') return null;

    final iso = DateTime.tryParse(raw);
    if (iso != null) {
      return DateTime(iso.year, iso.month, iso.day);
    }

    final datePart = raw.split(' ').first.trim();

    if (datePart.contains('-')) {
      final parts = datePart.split('-');
      if (parts.length == 3) {
        final p0 = int.tryParse(parts[0]);
        final p1 = int.tryParse(parts[1]);
        final p2 = int.tryParse(parts[2]);
        if (p0 != null && p1 != null && p2 != null) {
          if (parts[0].length == 4) {
            // yyyy-MM-dd
            return DateTime(p0, p1, p2);
          } else if (parts[2].length == 4) {
            int day = p0;
            int month = p1;
            int year = p2;
            if (p0 <= 12 && p1 > 12) {
              day = p1;
              month = p0;
            }
            return DateTime(year, month, day);
          }
        }
      }
    } else if (datePart.contains('/')) {
      final parts = datePart.split('/');
      if (parts.length == 3) {
        final p0 = int.tryParse(parts[0]);
        final p1 = int.tryParse(parts[1]);
        final p2 = int.tryParse(parts[2]);
        if (p0 != null && p1 != null && p2 != null) {
          if (parts[0].length == 4) {
            // yyyy/MM/dd
            return DateTime(p0, p1, p2);
          } else if (parts[2].length == 4) {
            int day = p0;
            int month = p1;
            int year = p2;
            if (p0 <= 12 && p1 > 12) {
              day = p1;
              month = p0;
            }
            return DateTime(year, month, day);
          }
        }
      }
    }
    return null;
  }

  /// Checks if a holiday covers [targetDate], including multi-day holidays (enddate).
  static bool _isHolidayOnDate(GetHolidayViews holiday, DateTime targetDate) {
    final startDate = _parseDate(holiday.holidayDate);
    if (startDate == null) return false;

    DateTime endDate = _parseDate(holiday.enddate) ?? startDate;
    if (endDate.isBefore(startDate)) {
      endDate = startDate;
    }

    return _isDateWithinRange(targetDate, startDate, endDate);
  }

  /// Checks if a leave covers [targetDate] for the current user and has an active status.
  static bool _isUserLeaveOnDate(LeaveListData leave, dynamic userId, DateTime targetDate) {
    // 1. Employee matching
    final leaveEmpId = leave.empId?.toString().trim();
    final currentId = userId?.toString().trim();
    if (leaveEmpId != null && leaveEmpId.isNotEmpty && currentId != null && currentId.isNotEmpty) {
      if (leaveEmpId != currentId && leaveEmpId != '0') {
        return false;
      }
    }

    // 2. Active leave status (Approved or Pending)
    if (!_isLeaveActiveStatus(leave.approveStatus)) {
      return false;
    }

    // 3. Date range matching
    final startDate = _parseDate(leave.fromDate);
    if (startDate == null) return false;

    DateTime endDate = _parseDate(leave.toDate) ?? startDate;
    if (endDate.isBefore(startDate)) {
      endDate = startDate;
    }

    return _isDateWithinRange(targetDate, startDate, endDate);
  }

  static bool _isLeaveActiveStatus(dynamic status) {
    if (status == null) return false;
    final s = status.toString().trim().toUpperCase();
    if (s == 'A' || s == 'APPROVED' || s == 'TRUE' || s == '1') return true;
    if (s == 'P' || s == 'PENDING') return true;
    return false;
  }

  static bool _isHalfDayLeave(LeaveListData leave) {
    final duration = leave.leaveDuration?.toString().trim().toLowerCase() ?? '';
    final dayType = leave.dayType?.toString().trim().toLowerCase() ?? '';
    final leaveDays = leave.leaveDays;

    return duration == '0.5' ||
        duration.contains('half') ||
        dayType.contains('half') ||
        leaveDays == 0.5;
  }

  static bool _isFirstHalfLeave(LeaveListData leave) {
    if (!_isHalfDayLeave(leave)) return false;
    final duration = leave.leaveDuration?.toString().trim().toLowerCase() ?? '';
    final dayType = leave.dayType?.toString().trim().toLowerCase() ?? '';
    return dayType.contains('1st') ||
        dayType.contains('first') ||
        duration.contains('1st') ||
        duration.contains('first');
  }

  static bool _isSecondHalfLeave(LeaveListData leave) {
    if (!_isHalfDayLeave(leave)) return false;
    final duration = leave.leaveDuration?.toString().trim().toLowerCase() ?? '';
    final dayType = leave.dayType?.toString().trim().toLowerCase() ?? '';
    return dayType.contains('2nd') ||
        dayType.contains('second') ||
        duration.contains('2nd') ||
        duration.contains('second');
  }

  static String _formatDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  static bool _isDateWithinRange(DateTime target, DateTime start, DateTime end) {
    final t = DateTime(target.year, target.month, target.day);
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    final actualEnd = e.isBefore(s) ? s : e;
    return !t.isBefore(s) && !t.isAfter(actualEnd);
  }
}

class _LifecycleObserver extends WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      NotificationLoggerService.scheduling('App resumed to foreground. Checking 7-day schedule...');
      ReminderNotificationService.scheduleAllNotifications();
    }
  }
}


