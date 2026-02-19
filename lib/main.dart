import 'dart:async';
import 'dart:isolate';
import 'dart:ui';

import 'package:play_install_referrer/play_install_referrer.dart';

import 'package:app_links/app_links.dart';
import 'package:fab_analytics/fab_analytics.dart' as fab;
import 'package:fab_analytics/models/config_model.dart' as fab;
import 'package:fab_analytics/widgets/analytics_material_app.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pagepilot/pagepilot.dart';
import 'package:thefatmoney/app/core/network/api_service.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';
import 'package:thefatmoney/firebase_options.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

import 'app/bindings/initial_bindings.dart';
import 'app/routes/app_pages.dart';
import 'app/theme/app_theme.dart';
import 'app/theme/text_theme.dart';
import 'app/utils/deep_link/deep_link.dart';
import 'app/utils/storage/prefs_key.dart';
import 'app/utils/utils.dart';
import 'di/di.dart';
import 'generated/locales.g.dart';
import 'life_cycle_observer.dart';
// import 'firebase_options.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
const applicationId = "com.thefatmoney";
const tenantId = "656da5fce2d64e67b2b77e75";
GlobalKey keyDialog = GlobalKey();
GlobalKey keyTooltip = GlobalKey();
GlobalKey keyBeacon = GlobalKey();
// GlobalKey keyDashboardProfileIcon = GlobalKey();
GlobalKey keyDashboardAccounting = GlobalKey();
GlobalKey keyDashboardLoan = GlobalKey();
GlobalKey keyDashboardTrading = GlobalKey();
GlobalKey keyDashboardInsurance = GlobalKey();
GlobalKey keyDashboardBanner = GlobalKey();
GlobalKey addTransactionKey = GlobalKey();
GlobalKey addBudgetKey = GlobalKey();
GlobalKey addAccountKey = GlobalKey();
GlobalKey addCreditCard = GlobalKey();
GlobalKey addBankAccount = GlobalKey();
GlobalKey addStatsKey = GlobalKey();
GlobalKey addPortfolioKey = GlobalKey();
GlobalKey addWatchlistKey = GlobalKey();
GlobalKey addOrdersKey = GlobalKey();
final GlobalKey appKey = GlobalKey();

// @pragma('vm:entry-point')
// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   FCMService fcmService = FCMService();
//   fcmService.handleRemoteMessage(message);
// }

Future<void> main() async {
  //https://mail.google.com/mail/u/0/#inbox
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  await initialize();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  ApiService.initAlice();
  setupDi();
  WidgetsBinding.instance.addObserver(AppLifecycleObserver());
  runApp(
    MyApp(),
  );
  FlutterNativeSplash.remove();
}

// class RestartWidget extends StatefulWidget {
//   final Widget child;
//
//   const RestartWidget({Key? key, required this.child}) : super(key: key);
//
//   static void restartApp(BuildContext context) {
//     final _RestartWidgetState? state =
//         context.findAncestorStateOfType<_RestartWidgetState>();
//     Get.offAll(() => SplashView());
//     state?.restartApp();
//   }
//
//   @override
//   _RestartWidgetState createState() => _RestartWidgetState();
// }
//
// class _RestartWidgetState extends State<RestartWidget> {
//   Key key = UniqueKey();
//
//   void restartApp() {
//     setState(() {
//       key = UniqueKey(); // Change the key to rebuild the widget tree.
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return KeyedSubtree(
//       key: key,
//       child: widget.child,
//     );
//   }
// }

Future<void> initialize() async {
  await GetStorage.init();

  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  if (kDebugMode) {
    // Force disable Crashlytics collection while doing every day development.
    // Temporarily toggle this to true if you want to test crash reporting in your app.
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(false);
  } else {
    // Handle Crashlytics enabled status when not in Debug,
    // e.g. allow your users to opt-in to crash reporting.
  }
  // Pass all uncaught "fatal" errors from the framework to Crashlytics
  FlutterError.onError = (errorDetails) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  };
  // Pass all uncaught asynchronous errors that aren't handled by the Flutter framework to Crashlytics
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };
  //To catch errors that happen outside of the Flutter context, install an error listener on the current Isolate:
  Isolate.current.addErrorListener(RawReceivePort((pair) async {
    final List<dynamic> errorAndStacktrace = pair;
    await FirebaseCrashlytics.instance.recordError(
      errorAndStacktrace.first,
      errorAndStacktrace.last,
      fatal: true,
    );
  }).sendPort);
  FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
  // await FlutterContacts.requestPermission(readonly: true);
  // if (Platform.isAndroid) {
  //   await Firebase.initializeApp();
  // } else {
  //   await Firebase.initializeApp(
  //     options: FirebaseOptions(
  //       apiKey: 'AIzaSyDpjJWnkT1AC6-yq_RQjUczoTcAXrKiO4w',
  //       appId: '1:529375250234:ios:8ad7fca2395e18fbfcb203',
  //       messagingSenderId: '529375250234',
  //       projectId: 'fat-money-application',
  //     ),
  //   );
  // }

  // //FCM
  // FCMService fcmService = FCMService();
  // await fcmService.fcmInit();
  // //listening for backgroung messages: works for android and apple
  // //FCM by default handles this if "notification" payload sent
  // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  // await fcmService.initNotifications();

  // getInitData();
}

/*Future<void> initializeBackgroundServices() async {
  final service = FlutterBackgroundService();
  await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: (service) {
          print("Sdsdhgd $service");
        },

        // auto start service
        autoStart: true,
        isForegroundMode: true,
      ),
      iosConfiguration: IosConfiguration());
}*/

class MyApp extends StatefulWidget {
  MyApp({super.key}) {
    AppTheme.getThemeStatus();
  }

  static FirebaseAnalytics analytics = FirebaseAnalytics.instance;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late AppLinks _appLinks;
  final _pagepilotPlugin = Pagepilot();
  final _fabAnalyticsPlugin = fab.FabAnalytics();
  StreamSubscription<String>? _linkSubscription;

  @override
  void initState() {
    super.initState();
    initReferrerDetails();
    initPlatformState();
    Utils.initPagePilot(_pagepilotPlugin);
    initFabAnalytics();
  }

  fab.Config config = fab.Config(
    credentials: {"applicationId": "68fa149dfb4bf54025545360"},
    packageInfo: null,
    isDebugMode: true,
    appKey: appKey,
  );

  Future<void> initFabAnalytics() async {
    var packageInfo = await PackageInfo.fromPlatform();
    config.packageInfo = packageInfo;
    try {
      await _fabAnalyticsPlugin.init(config); // initialize the library
    } catch (e) {
      print(e.toString());
    }
  }

  Future<void> initPlatformState() async {
    // Platform messages may fail, so we use a try/catch PlatformException.
    // We also handle the message potentially returning null.

    try {
      await _pagepilotPlugin.getPlatformVersion() ?? 'Unknown platform version';
    } catch (e) {
      debugPrint(e.toString());
    }
    // If the widget was removed from the tree while the asynchronous platform
    // message was in flight, we want to discard the reply rather than calling
    // setState to update our non-existent appearance.
    if (!mounted) return;
  }

  Future<void> initReferrerDetails() async {
    String referrerDetailsString;
    // Platform messages may fail, so we use a try/catch PlatformException.
    try {
      ReferrerDetails referredBy = await PlayInstallReferrer.installReferrer;
      box.write("deeplink", referredBy.installReferrer.toString());

      referrerDetailsString = referredBy.installReferrer.toString();
    } catch (e) {
      referrerDetailsString = 'utm_source=$e';
    }

    // If the widget was removed from the tree while the asynchronous platform
    // message was in flight, we want to discard the reply rather than calling
    // setState to update our non-existent appearance.
    if (!mounted) return;

    if (!referrerDetailsString.startsWith("utm_source")) {
      box.write("referredBy", referrerDetailsString);
    }
  }

  void initUniLinks() async {
    // Ensure that the app is ready to handle deep links
    try {
      _appLinks = AppLinks();
      Uri? initialLink = await _appLinks.getInitialLink();
      debugPrint("initialLink$initialLink");
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (initialLink != null && initialLink != "") {
          await box.write(PrefsKey.deepLinkUri, initialLink.toString());
        } else {
          // Get.offAllNamed(Routes.SPLASH);
        }
      });
    } on PlatformException {
      debugPrint('platfrom exception unilink');
    }

    // Set up a stream subscription to handle deep links when the app is running
    _linkSubscription = _appLinks.stringLinkStream.listen((String? uri) async {
      debugPrint("url$uri");
      if (uri != null) {
        var token = box.read(PrefsKey.userToken);

        await box.write(PrefsKey.deepLinkUri, uri);
        if ((token != null && token != "") || uri.contains("referrer")) {
          DeepLink.handleDeepLinkRouting(fromScreen: "deep_link");
        } else {
          // Get.offAllNamed(Routes.SPLASH);
        }
      }
    }, onError: (err) {
      // Handle stream subscription errors
    });
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Load saved language
    String? savedLanguage = box.read(PrefsKey.selectedLanguage);
    Locale appLocale = Get.deviceLocale ?? Locale('en', 'US');

    if (savedLanguage != null && savedLanguage.isNotEmpty) {
      final parts = savedLanguage.split('_');
      appLocale = Locale(parts[0], parts[1]);
    }

    return ScreenUtilInit(
      designSize: const Size(360, 800),
      minTextAdapt: true,
      child: AnalyticsMaterialApp(
        appKey: appKey,
        isDebugMode: kDebugMode,
        config: config,
        navigatorKey: navigatorKey,
        materialApp: GetMaterialApp(
          navigatorKey: navigatorKey,
          locale: appLocale,
          title: "The Fat Money",
          initialRoute: AppPages.INITIAL,
          initialBinding: FatMoneyBinding(),
          debugShowCheckedModeBanner: false,
          fallbackLocale: Locale('en', 'US'),
          getPages: AppPages.routes,
          translationsKeys: AppTranslation.translations,
          builder: (context, child) {
            final mediaQuery = MediaQuery.of(context);
            return MediaQuery(
              data: mediaQuery.copyWith(textScaler: TextScaler.linear(1.0)),
              child: EasyLoading.init()(context, child),
            );
          },
          darkTheme: ThemeData.dark().copyWith(
              textTheme: AppTextTheme.textTheme,
              textSelectionTheme: TextSelectionThemeData(
                  cursorColor: colors.mediumBlue,
                  selectionColor: colors.mediumBlue,
                  selectionHandleColor: colors.mediumBlue)
              // primaryColor: Colors.blue[900],
              // hintColor: Colors.blueAccent,
              // backgroundColor: Colors.grey[900],
              // scaffoldBackgroundColor: Colors.white,
              ),
          theme: ThemeData.light().copyWith(
              textTheme: AppTextTheme.textTheme,
              textSelectionTheme: TextSelectionThemeData(
                  cursorColor: colors.mediumBlue,
                  selectionColor: colors.mediumBlue,
                  selectionHandleColor: colors.mediumBlue)),
          onReady: () => initUniLinks(),
          themeMode: ThemeMode.dark,
          navigatorObservers: [
            routeObserver,
            FirebaseAnalyticsObserver(analytics: MyApp.analytics),
          ],
        ),
      ),
    );
  }
}

final RouteObserver<ModalRoute> routeObserver = RouteObserver<ModalRoute>();
