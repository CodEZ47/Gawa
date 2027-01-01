import 'dart:io';

import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/addTransactionPage.dart';
import 'package:budget/pages/upcomingOverdueTransactionsPage.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/struct/notificationsGlobal.dart';
import 'package:budget/struct/settings.dart';
import 'package:budget/struct/upcomingTransactionsFunctions.dart';
import 'package:budget/widgets/navigationFramework.dart';
import 'package:budget/widgets/notificationsSettings.dart';
import 'package:budget/widgets/openPopup.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

const String _smsDraftNotificationChannelId = 'smsDrafts';
const int _smsDraftNotificationIdBase = 52000;

/// Shared by [initializeNotifications] and SMS background isolate so `show` works everywhere.
Future<void> ensureFlutterLocalNotificationsInitialized() async {
  if (kIsWeb) return;
  if (Platform.isIOS) return;
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('notification_icon_android2');
  // (onDidReceiveLocalNotification was removed in flutter_local_notifications 18:
  // it only applied to iOS < 10.)
  const DarwinInitializationSettings initializationSettingsDarwin =
      DarwinInitializationSettings();

  final InitializationSettings initializationSettings =
      InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsDarwin,
  );
  await flutterLocalNotificationsPlugin.initialize(
    settings: initializationSettings,
    onDidReceiveBackgroundNotificationResponse: onSelectNotification,
    onDidReceiveNotificationResponse: onSelectNotification,
  );
}

/// Immediate notification when an SMS rule creates a draft transaction (Android).
Future<void> showSmsDraftNotification({
  required String senderName,
  required double amount,
  required String transactionPk,
}) async {
  if (kIsWeb || !Platform.isAndroid) return;
  await ensureFlutterLocalNotificationsInitialized();

  final androidPlugin = flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
  await androidPlugin?.createNotificationChannel(const AndroidNotificationChannel(
    _smsDraftNotificationChannelId,
    'SMS drafts',
    description: 'Review transactions created from SMS rules',
    importance: Importance.high,
  ));

  final String amountLabel = (amount % 1.0).abs() < 1e-9
      ? amount.round().toString()
      : amount.toStringAsFixed(2);
  final String body = '$senderName: $amountLabel RWF — tap to review';
  const androidDetails = AndroidNotificationDetails(
    _smsDraftNotificationChannelId,
    'SMS drafts',
    channelDescription: 'Review transactions created from SMS rules',
    importance: Importance.high,
    priority: Priority.high,
  );
  const iosDetails = DarwinNotificationDetails();
  final details =
      NotificationDetails(android: androidDetails, iOS: iosDetails);
  final payload = 'openTransaction?transactionPk=$transactionPk';
  final int id = _smsDraftNotificationIdBase +
      (transactionPk.hashCode.abs() % 8000) +
      (DateTime.now().millisecondsSinceEpoch % 1000);
  await flutterLocalNotificationsPlugin.show(
    id: id,
    title: senderName,
    body: body,
    notificationDetails: details,
    payload: payload,
  );
}

Future<String?> initializeNotifications() async {
  // Since iOS cannot send scheduled notifications when the app is open
  // There is no need to listen to incoming notification payloads
  if (getPlatform(ignoreEmulation: true) != PlatformOS.isIOS) {
    await ensureFlutterLocalNotificationsInitialized();
  }

  final NotificationAppLaunchDetails? notificationAppLaunchDetails =
      await flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();
  NotificationResponse? payload =
      notificationAppLaunchDetails?.notificationResponse;
  String? response = await payload?.payload;
  return response;
}

onSelectNotification(NotificationResponse notificationResponse) async {
  String? payloadData = notificationResponse.payload;
  notificationPayload = payloadData;
  runNotificationPayLoadsNoContext();
}

runNotificationPayLoadsNoContext() {
  if (navigatorKey.currentContext == null) return;
  // If the upcoming transaction notification tapped when app opened, auto pay overdue transaction
  if (notificationPayload == "upcomingTransaction") {
    Future.delayed(Duration.zero, () async {
      await markSubscriptionsAsPaid(navigatorKey.currentContext!);
      await markUpcomingAsPaid();
      await setUpcomingNotifications(navigatorKey.currentContext);
    });
  }
  runNotificationPayLoads(navigatorKey.currentContext);
}

Future<bool> runNotificationPayLoads(context) async {
  print("Notification payload: " + notificationPayload.toString());
  if (kIsWeb) return false;
  if (notificationPayload == null) return false;
  if (notificationPayload == "addTransaction") {
    // Add a delay so the keyboard can focus
    await Future.delayed(Duration(milliseconds: 50), () async {
      pushRoute(
        context,
        AddTransactionPage(
          routesToPopAfterDelete: RoutesToPopAfterDelete.None,
        ),
      );
    });
    return true;
  } else if (notificationPayload == "upcomingTransaction") {
    // When the notification comes in, the transaction is past due!
    pushRoute(
      context,
      UpcomingOverdueTransactions(overdueTransactions: null),
    );
    return true;
  } else if (notificationPayload?.split("?")[0] == "openTransaction") {
    Uri notificationPayloadUri = Uri.parse(notificationPayload ?? "");
    if (notificationPayloadUri.queryParameters["transactionPk"] == null)
      return false;
    String transactionPk =
        notificationPayloadUri.queryParameters["transactionPk"] ?? "";
    final Transaction transaction =
        await database.getTransactionFromPk(transactionPk);
    pushRoute(
      context,
      AddTransactionPage(
        transaction: transaction,
        routesToPopAfterDelete: RoutesToPopAfterDelete.One,
      ),
    );
    return true;
  }
  notificationPayload = "";
  return false;
}

Future<void> setDailyNotifications(context) async {
  if (kIsWeb) return;
  bool notificationsEnabled = appStateSettings["notifications"] == true;

  if (notificationsEnabled) {
    try {
      TimeOfDay timeOfDay = TimeOfDay(
          hour: appStateSettings["notificationHour"],
          minute: appStateSettings["notificationMinute"]);
      if (ReminderNotificationType
              .values[appStateSettings["notificationsReminderType"]] ==
          ReminderNotificationType.DayFromOpen) {
        timeOfDay = TimeOfDay(
            hour: appStateSettings["appOpenedHour"],
            minute: appStateSettings["appOpenedMinute"]);
      }
      await scheduleDailyNotification(context, timeOfDay);
    } catch (e) {
      print(e.toString() +
          " Error setting up notifications for upcoming transactions");
    }
  }
}

Future<void> setUpcomingNotifications(context) async {
  if (kIsWeb) return;
  bool upcomingTransactionsNotificationsEnabled =
      appStateSettings["notificationsUpcomingTransactions"] == true;
  if (upcomingTransactionsNotificationsEnabled) {
    try {
      await scheduleUpcomingTransactionsNotification(context);
    } catch (e) {
      print(e.toString() +
          " Error setting up notifications for upcoming transactions");
    }
  }
  return;
}
