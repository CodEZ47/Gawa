import 'dart:async';

import 'package:budget/functions.dart';
import 'package:budget/pages/accountsPage.dart';
import 'package:budget/pages/autoTransactionsPageEmail.dart';
import 'package:budget/struct/currencyFunctions.dart';
import 'package:budget/struct/iconObjects.dart';
import 'package:budget/struct/keyboardIntents.dart';
import 'package:budget/struct/logging.dart';
import 'package:budget/widgets/fadeIn.dart';
import 'package:budget/struct/languageMap.dart';
import 'package:budget/struct/initializeBiometrics.dart';
import 'package:budget/widgets/util/appLinks.dart';
import 'package:budget/widgets/util/onAppResume.dart';
import 'package:budget/widgets/util/watchForDayChange.dart';
import 'package:budget/widgets/watchAllWallets.dart';
import 'package:budget/database/tables.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/struct/settings.dart';
import 'package:budget/struct/notificationsGlobal.dart';
import 'package:budget/widgets/navigationSidebar.dart';
import 'package:budget/widgets/globalLoadingProgress.dart';
import 'package:budget/struct/scrollBehaviorOverride.dart';
import 'package:budget/widgets/globalSnackbar.dart';
import 'package:budget/struct/initializeNotifications.dart';
import 'package:budget/firebase_options.dart';
import 'package:budget/services/firestore_sync_service.dart';
import 'package:budget/services/sms_service.dart';
import 'package:budget/services/supabase/auth_service.dart';
import 'package:budget/services/supabase/gawa_groups.dart';
import 'package:budget/widgets/navigationFramework.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:budget/widgets/restartApp.dart';
import 'package:budget/widgets/startupErrorScreen.dart';
import 'package:budget/struct/startupSteps.dart';
import 'package:budget/struct/app_file_logger.dart';
import 'package:budget/struct/customDelayedCurve.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:budget/colors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_preview/device_preview.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:easy_localization/easy_localization.dart';

// Requires hot restart when changed
bool enableDevicePreview = false && kDebugMode;
bool allowDebugFlags = true || kIsWeb;
bool allowDangerousDebugFlags = kDebugMode;

// Legacy Firebase group sync. The Firebase project was deleted and the
// google-services Gradle plugin was removed (P0), so Firebase isn't started:
// no requests go to the dead project, and the old group screens show their
// "not connected" state. Group sync moves to Supabase (docs/supabase-design.md);
// this flag and the Firebase code are removed in P4.
const bool kLegacyFirebaseSyncEnabled = false;

void main() async {
  captureLogs(() async {
    // Binding and runApp must run in the same zone as captureLogs (runZonedGuarded).
    WidgetsFlutterBinding.ensureInitialized();
    try {
      await _initializeApp();
    } catch (error, stackTrace) {
      // Without this, a failed step leaves the native splash screen up forever:
      // runZonedGuarded swallows the error and runApp is never reached.
      debugPrint('Startup failed: $error\n$stackTrace');
      try {
        if (AppFileLogger.instance.enabled) {
          AppFileLogger.instance
              .writeLine('Startup failed: $error\n$stackTrace');
        }
      } catch (_) {}
      runApp(StartupErrorApp(error: error, stackTrace: stackTrace));
      return;
    }
    runApp(
      DevicePreview(
        enabled: enableDevicePreview,
        builder: (context) => InitializeLocalizations(
          child: RestartApp(
            child: InitializeApp(key: appStateKey),
          ),
        ),
      ),
    );
  });
}

/// Everything that runs before the app is shown.
///
/// Required steps (translations, preferences, database, currencies, settings)
/// throw on failure and [main] shows [StartupErrorApp]. Optional ones run through
/// [runOptionalStartupStep]: a failure is logged and the app starts without that
/// feature.
Future<void> _initializeApp() async {
  await runOptionalStartupStep('file logger', _initializeFileLogger);

  // Required.
  await EasyLocalization.ensureInitialized();
  sharedPreferences = await SharedPreferences.getInstance();
  database = await constructDb('db');

  // Optional: without it there are no local notifications until the next start.
  notificationPayload = null;
  await runOptionalStartupStep('notifications', () async {
    notificationPayload = await initializeNotifications();
  });
  entireAppLoaded = false;

  // Required: amounts and settings depend on the currency list.
  await loadCurrencyJSON();
  // Optional: only the language picker's display names; it falls back to codes.
  await runOptionalStartupStep('language names', loadLanguageNamesJSON);
  // Required.
  await initializeSettings();

  await runOptionalStartupStep(
      'SMS service', SmsService.instance.initializeAfterSettingsReady);

  // Optional, but tz.local must be set (it's `late`): reminders are scheduled
  // with it. If the device timezone can't be read, they fall back to UTC.
  tz.setLocalLocation(tz.UTC);
  await runOptionalStartupStep('timezone', () async {
    tz.initializeTimeZones();
    final timezoneInfo = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));
  });

  // Optional and not awaited: Gawa accounts (Supabase) start in the background,
  // so a slow or missing network never delays startup. Personal use needs no
  // account. Catches its own errors.
  unawaited(GawaAuthService.instance.initialize());
  // Group sync follows the sign-in state (docs/supabase-design.md §8).
  GawaGroups.start(database);

  iconObjects.sort((a, b) => (a.mostLikelyCategoryName ?? a.icon)
      .compareTo((b.mostLikelyCategoryName ?? b.icon)));
  // Not awaited; catches its own errors.
  setHighRefreshRate();

  if (kLegacyFirebaseSyncEnabled &&
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      debugPrint('[GawaSync] Firebase.initializeApp completed (Android)');
    } catch (e, st) {
      debugPrint('[GawaSync] Firebase.initializeApp failed: $e\n$st');
    }
  }
  if (kLegacyFirebaseSyncEnabled) {
    // Not awaited: legacy sync must never delay or block app startup.
    unawaited(() async {
      try {
        await FirestoreSyncService.instance.initialize();
        await FirestoreSyncService.instance.ensureSubscriptionsForLocalGroups();
        debugPrint('FirestoreSyncService: ready');
      } catch (e, st) {
        debugPrint('[GawaSync] legacy sync startup failed: $e\n$st');
      }
    }());
  } else {
    debugPrint('[GawaSync] legacy Firebase sync disabled; groups are offline');
  }
}

Future<void> _initializeFileLogger() async {
  await AppFileLogger.instance.init();
  if (AppFileLogger.instance.enabled) {
    FlutterError.onError = (FlutterErrorDetails details) {
      AppFileLogger.instance.writeLine(
        'FlutterError: ${details.exceptionAsString()}',
      );
      if (details.stack != null) {
        AppFileLogger.instance.writeLine(details.stack.toString());
      }
      FlutterError.presentError(details);
    };
    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      AppFileLogger.instance.writeLine('PlatformDispatcher: $error\n$stack');
      return false;
    };
  }
}

GlobalKey<_InitializeAppState> appStateKey = GlobalKey();
GlobalKey<PageNavigationFrameworkState> pageNavigationFrameworkKey =
    GlobalKey();

class InitializeApp extends StatefulWidget {
  InitializeApp({Key? key}) : super(key: key);

  @override
  State<InitializeApp> createState() => _InitializeAppState();
}

class _InitializeAppState extends State<InitializeApp> {
  void refreshAppState() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return App(key: ValueKey("Main App"));
  }
}

class App extends StatelessWidget {
  const App({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    print("Rebuilt Material App");
    return MaterialApp(
      showPerformanceOverlay: kProfileMode,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale:
          enableDevicePreview ? DevicePreview.locale(context) : context.locale,
      shortcuts: shortcuts,
      actions: keyboardIntents,
      themeAnimationDuration: Duration(milliseconds: 400),
      themeAnimationCurve: CustomDelayedCurve(),
      key: ValueKey('GawaAppMain'),
      title: 'Gawa',
      theme: getLightTheme(),
      darkTheme: getDarkTheme(),
      scrollBehavior: ScrollBehaviorOverride(),
      themeMode: getSettingConstants(appStateSettings)["theme"],
      home: HandleWillPopScope(
        child: Stack(
          children: [
            Row(
              children: [
                NavigationSidebar(key: sidebarStateKey),
                Expanded(
                    child: Stack(
                  children: [
                    InitialPageRouteNavigator(),
                    GlobalSnackbar(key: snackbarKey),
                  ],
                )),
              ],
            ),
            EnableSignInWithGoogleFlyIn(),
            GlobalLoadingIndeterminate(key: loadingIndeterminateKey),
            GlobalLoadingProgress(key: loadingProgressKey),
          ],
        ),
      ),
      builder: (context, child) {
        if (kReleaseMode) {
          ErrorWidget.builder = (FlutterErrorDetails errorDetails) {
            return Container(color: Colors.transparent);
          };
        }

        Widget mainWidget = OnAppResume(
          updateGlobalAppLifecycleState: true,
          onAppResume: () async {
            await setHighRefreshRate();
          },
          child: InitializeBiometrics(
            child: InitializeNotificationService(
              child: InitializeAppLinks(
                child: WatchForDayChange(
                  child: WatchSelectedWalletPk(
                    child: WatchAllWallets(
                      child: child ?? SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        if (kIsWeb) {
          return FadeIn(
              duration: Duration(milliseconds: 1000), child: mainWidget);
        } else {
          return mainWidget;
        }
      },
      // ),
    );
  }
}
