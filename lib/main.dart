// ignore_for_file: avoid_print, deprecated_member_use, empty_catches, strict_top_level_inference, unused_local_variable

import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tax_hrm/page/splash/splashPage.dart';
import 'package:tax_hrm/provider/internetcheck.dart';
import 'package:tax_hrm/services/offline_punch_sync_service.dart';
import 'package:tax_hrm/utils/app_providers.dart';
import 'package:tax_hrm/services/remote_config_services.dart';
import 'package:tax_hrm/services/widget_link_service.dart';
import 'package:tax_hrm/page/setting/punch_widget_instructions_screen.dart';
import 'package:tax_hrm/provider/splashprovider.dart';
import 'package:tax_hrm/utils/titlesfile.dart';
import 'package:tax_hrm/utils/reminder_service.dart';
import 'package:tax_hrm/provider/theme_provider.dart';
import 'package:tax_hrm/provider/language_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:tax_hrm/firebase_options.dart';
import 'package:tax_hrm/services/analytics_service.dart';
import 'package:tax_hrm/services/fcm_token_service.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:tax_hrm/models/fixeddat.dart';
import 'package:tax_hrm/models/company/getallcompany.dart';
import 'package:tax_hrm/repositories/ai_chat_repository.dart';
import 'package:tax_hrm/utils/background_logger.dart';

// --- DUMMY FIREBASE HANDLER TO PREVENT CRASH FROM OLD CACHE ---
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Already initialized or failed
  }
  /* log("[FCM] Background message received: ${message.messageId}"); */
}

const taskName = "LocationTimeLines";

late SharedPreferences globalPrefs;

/// Set to true on iOS when the app is cold-started by tapping the punch widget.
/// Read from UserDefaults (via SharedPreferences) before runApp; cleared immediately.
bool iosWidgetPunchLaunch = false;

/// Set to true on Android when the app is warm/cold-started by tapping the punch widget
/// and [MaterialApp.home] directly placed [WidgetPunchWrapper] as the root widget.
/// Prevents [WidgetLinkService] from pushing a second [WidgetPunchWrapper] on top.
bool androidWidgetLaunch = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AiChatRepository.clearAllSessionCache(); // Ensure AI chat starts with fresh single session on every app launch
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    try {
      await const MethodChannel('native_liquid_glass_bar/cleanup').invokeMethod('cleanup');
    } catch (e) {
      /* log('Platform views cleanup error: $e'); */
    }
  }
  globalPrefs = await SharedPreferences.getInstance();
  // iOS widget cold-start: check flag written by AppDelegate to UserDefaults.
  // SharedPreferences uses UserDefaults with "flutter." prefix on iOS, so
  // AppDelegate's "flutter.widgetPunchPending" is readable here as 'widgetPunchPending'.
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    debugPrint("🟠 [WidgetDebug] main() reading globalPrefs for 'widgetPunchPending'");
    iosWidgetPunchLaunch = globalPrefs.getBool('widgetPunchPending') ?? false;
    debugPrint("🟠 [WidgetDebug] main() iosWidgetPunchLaunch = $iosWidgetPunchLaunch");
    if (iosWidgetPunchLaunch) {
      debugPrint("🟠 [WidgetDebug] main() clearing 'widgetPunchPending' from globalPrefs");
      await globalPrefs.remove('widgetPunchPending'); // clear so it doesn't fire again
    }
  }
  // Pre-load curentUser and company for fast startup (eliminates async wait later)
  try {
    final userStr = globalPrefs.getString('data') ?? '';
    if (userStr.isNotEmpty) curentUser = jsonDecode(userStr);
    
    final companyStr = globalPrefs.getString('companysave') ?? '';
    if (companyStr.isNotEmpty) {
      selectedcurentcompany = GetCompanyData.fromJson(jsonDecode(companyStr));
    }
  } catch (_) {}
  await initializeDateFormatting();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    await FcmTokenService.instance.initialize();
  } catch (e) {
    /* log('Firebase initialization error: $e'); */
  }
  // Fetch Remote Config first (falls back to local cache when offline)
  await RemoteConfigServices.instance.init();
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(
      error,
      stack,
      fatal: true,
    );
    return true;
  };
  await ReminderNotificationService.initialize();
  
  // Initialize AnalyticsService
  Get.put(AnalyticsService());
  
  // Note: clearSavedSettings removed — it was preventing the dialog from triggering
  // await Upgrader.clearSavedSettings();
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: SystemUiOverlay.values,
  );
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]).then((_) {
    // Dump persistent background logs to the IDE console on startup
    BackgroundLogger.dumpLogsToConsole();
    runApp(MyApp());
  });
}

// ─── App ─────────────────────────────────────────────────────────────────────

// ─── App ─────────────────────────────────────────────────────────────────────
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetLinkService.instance.initialize();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Verify mandatory topics are still intact every time the app comes to
  /// the foreground. This self-heals any subscriptions that were lost while
  /// the app was in the background (e.g. uninstall/reinstall, token rotation).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Fire-and-forget: never block the UI thread
      FcmTokenService.instance.verifyMandatoryTopics();

      // ── Offline punch sync on resume ─────────────────────────────────
      // Process any pending offline punches that accumulated while the app
      // was backgrounded or while the device had no internet.
      _syncOfflinePunchesIfNeeded();
    }
  }

  /// Attempt to sync offline punches when the app resumes.
  /// Only runs if (a) there are pending records and (b) internet is available.
  void _syncOfflinePunchesIfNeeded() {
    Future<void> syncRun() async {
      final int pending = await OfflinePunchSyncService.instance.pendingCount();
      if (pending == 0) return;

      // Check connectivity via provider if mounted.
      if (!mounted) return;
      final bool isOnline =
          Provider.of<InternetConnectionProvider>(context, listen: false)
              .connectionType != 0;

      if (!isOnline) return;

      final prefs = await SharedPreferences.getInstance();
      final String userStr = prefs.getString('data') ?? '';
      if (userStr.isEmpty) return;

      Map<String, dynamic>? userData;
      Map<String, dynamic>? companyData;
      try {
        userData = jsonDecode(userStr) as Map<String, dynamic>;
      } catch (_) {
        return;
      }
      final String companyStr = prefs.getString('companysave') ?? '';
      if (companyStr.isNotEmpty) {
        try {
          companyData = jsonDecode(companyStr) as Map<String, dynamic>;
        } catch (_) {}
      }

      await OfflinePunchSyncService.instance.syncAllPending(
        userData: userData,
        companyData: companyData,
      );
    }

    syncRun().catchError((_) {});
  }
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: AppProviders.providers,
      child: Consumer2<ThemeProvider, LanguageProvider>(
        builder: (context, themeProvider, languageProvider, child) {
          return MaterialApp(
            navigatorKey: FcmTokenService.navigatorKey,
            navigatorObservers: [
              AnalyticsRouteObserver(),
            ],
            title: appNameString,
            themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            theme: ThemeData(
              brightness: Brightness.light,
              scaffoldBackgroundColor: const Color(0xFFF6F6F6),
              primaryColor: const Color(0xff1864EC),
            ),
            darkTheme: ThemeData(
              brightness: Brightness.dark,
              scaffoldBackgroundColor: const Color(0xff121212),
              primaryColor: const Color(0xff1864EC),
            ),
            supportedLocales: const [
              Locale('en',''), // English
              Locale('hi',''), // Hindi
              Locale('gu',''), // Gujarati
              Locale('mr',''), // Marathi
              Locale('bn',''), // Bengali
              Locale('ta',''), // Tamil
              Locale('te',''), // Telugu
              Locale('kn',''), // Kannada
              Locale('ml',''), // Malayalam
              Locale('pa',''), // Punjabi
              Locale('or',''), // Odia
              Locale('as',''), // Assamese
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            debugShowCheckedModeBanner: false,
            builder: (context, child) {
              final mChild = MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
                child: SafeArea(
                  top: false,
                  left: false,
                  right: false,
                  bottom: true,
                  child: child!,
                ),
              );
              return mChild;
            },
            home: Builder(builder: (context) {
              final defaultRoute = ui.PlatformDispatcher.instance.defaultRouteName;
              debugPrint("🟠 [WidgetDebug] MaterialApp home evaluation: defaultRouteName='$defaultRoute', iosWidgetPunchLaunch=$iosWidgetPunchLaunch");

              if (defaultRoute == '/punch_widget_settings') {
                return const PunchWidgetInstructionsScreen();
              }
              
              if (defaultRoute == '/punch_widget' || defaultRoute.contains('punch') || iosWidgetPunchLaunch) {
                if (curentUser != null) {
                  // Mark that we have ALREADY placed WidgetPunchWrapper as the root.
                  // This stops WidgetLinkService.handlePunchWidgetOpen from pushing a
                  // second copy on top (which was causing the camera session ID mismatch).
                  androidWidgetLaunch = true;
                  return const WidgetPunchWrapper();
                } else {
                  // Fallback if somehow they are logged out or data is missing
                  // We still need to configure splash to redirect
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    final splashProvider = Provider.of<SplashProvider>(context, listen: false);
                    splashProvider.pendingNavigationPage = const WidgetPunchWrapper();
                  });
                }
              }
              return const ShowSpleshPage();
            }),
          );
        },
      ),
    );
  }
}

// Firebase configuration file lib\firebase_options.dart generated successfully with the following Firebase apps:

// Platform  Firebase App Id
// android   1:571558384174:android:dd8ce5d1220b3f2d3585bf
// ios       1:571558384174:ios:1fa2de4e8aa766183585bf
