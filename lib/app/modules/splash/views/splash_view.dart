import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:store_redirect/store_redirect.dart';
import 'package:thefatmoney/app/modules/Settings/controllers/profile_controller.dart';
import 'package:thefatmoney/app/modules/onBoarding/controllers/onboarding_controller.dart';
import 'package:thefatmoney/app/routes/app_pages.dart';
import 'package:thefatmoney/app/theme/app_theme.dart';
import 'package:video_player/video_player.dart';

import '../../../../di/di.dart';
import '../../../../fcmService.dart';
import '../../../core/constants/asset_url.dart';
import '../../../data/models/users/user_model.dart';
import '../../../data/models/utilities/app_version_model.dart';
import '../../../data/network/api_repo/auth_api/auth_api.dart';
import '../../../data/network/api_repo/setting_api/settings_api.dart';
import '../../../data/services/sms_service/sms_service.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../../utils/utils.dart';
import '../../Getstarted/views/getStarted.dart';
import '../../Getstarted/views/language_selection_screen.dart';
import '../../Passcode/views/passcode_view.dart';
import '../../accounting/controllers/accounting_controller.dart';
import '../../accounting/controllers/accounting_dash_board_controller.dart';
import '../../auth/controllers/login_controller.dart';
import '../../loan/controllers/loan_controller.dart';
import '../../loan/widgets/tnc_widget.dart';
import '../../onBoarding/views/onboarding_profile_completion_screen.dart';
import '../../subscription/controllers/subscription_controller.dart';
import '../../trading/controllers/trading_controller.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  FCMService fcmService = FCMService();
  fcmService.handleRemoteMessage(message);
}

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> with WidgetsBindingObserver {
  final accountingController = Get.find<AccountingController>();
  AccountingDashboardController accountingDashboardController =
      Get.find<AccountingDashboardController>();
  LoanController loanController = Get.find<LoanController>();
  TradingController tradingController = Get.find<TradingController>();
  final loginController = Get.find<LoginController>();
  VersionConfig? versionsConfig;
  late bool isLanguageEnabled;
  VideoPlayerController? _controller;
  VoidCallback? _listener;
  final SubscriptionController subscriptionController =
      Get.find<SubscriptionController>();

  @override
  void initState() {
    super.initState();
    // Set transparent status bar so video shows behind it
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

    _controller = VideoPlayerController.asset(
      AssetUrl.logoVideo,
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    )..initialize().then((_) {
        if (Get.previousRoute == "" || Get.parameters["playVideo"] == "true") {
          _controller?.setVolume(0.8);
          _controller?.play();
        }

        _listener = () {
          if (mounted &&
              _controller!.value.position >= _controller!.value.duration) {
            if (_listener != null) {
              _controller!.removeListener(_listener!);
              getNavigate();
            }
          }
        };

        _controller!.addListener(_listener!);

        if (mounted) setState(() {}); // prevent calling setState after dispose
      });

    WidgetsBinding.instance.addObserver(this);
    _initializeApp();
  }

  @override
  void dispose() {
    // Restoring the status bar color
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: colors.ScaffoldGradient1,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );
    if (_listener != null) {
      _controller!.removeListener(_listener!); // clean up listener
    }

    _controller!.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      // Called when app comes back to foreground
      final status = await Permission.sms.status;
      if (status.isGranted) {
        SMSFetchingServices
            .startSMSListener(); // or call a safe method from service
      }
    }
  }

  fetchVersionConfig() async {
    // packageInfo = await PackageInfo.fromPlatform();
    // UserTracing.packageInfo = packageInfo;
    try {
      final FirebaseRemoteConfig remoteConfig = FirebaseRemoteConfig.instance;
      // Using zero duration to force fetching from remote server.
      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: Duration.zero,
        ),
      );
      await remoteConfig.fetchAndActivate();
      final jsonResponse = remoteConfig.getString('versions');
      VersionModel versions = await Isolate.run(() {
        return VersionModel.fromJson(jsonDecode(jsonResponse));
      });

      // https://www.appsloveworld.com/flutter/100/12/flutter-how-to-check-is-the-app-has-a-new-version
      versionsConfig = Platform.isAndroid ? versions.android : versions.ios;
    } catch (e) {
      print(e);
    }
  }

  fetchIsLanguageEnabled() async {
    // packageInfo = await PackageInfo.fromPlatform();
    // UserTracing.packageInfo = packageInfo;
    try {
      final FirebaseRemoteConfig remoteConfig = FirebaseRemoteConfig.instance;
      // Using zero duration to force fetching from remote server.
      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: Duration.zero,
        ),
      );
      await remoteConfig.fetchAndActivate();
      isLanguageEnabled = remoteConfig.getBool('isLanguageEnabled');
      await box.write("isLanguageEnabled", isLanguageEnabled);
    } catch (e) {
      print(e);
    }
  }

  Future<void> _initializeApp() async {
    try {
      await Permission.notification.isDenied.then((value) {
        if (value) {
          Permission.notification.request();
        }
      });

      FirebaseMessaging.instance.requestPermission();

      // FCM
      FCMService fcmService = FCMService();
      fcmService.fcmInit();

      // Ask for notification permissions manually
      fcmService.initNotifications();

      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );
      await fetchVersionConfig();
      await fetchIsLanguageEnabled();
      if (Get.previousRoute != "") {
        getNavigate();
      }
    } catch (e) {
      getNavigate();
      print(e);
    }
  }

  startSmsStrem() async {
    if (Platform.isAndroid) {
      SMSFetchingServices.init(context);
    }
  }

  checkforUpdate(bool force, {String token = ""}) async {
    if (Platform.isAndroid && mounted) {
      await commonWidgets.showAlert(
        context,
        title: 'Update App',
        body: 'Please update the app to continue',
        okButtonText: 'Update',
        cancelButtonText: 'Cancel',
        onOKPressed: () {
          StoreRedirect.redirect(androidAppId: "com.thefatmoney");
        },
        onCancelPressed: () {
          if (force) {
            SystemNavigator.pop();
          } else {
            () {
              if (mounted) {
                if (token != "") {
                  authenticate(token: token);
                } else {
                  locator<UserTracing>().trace(ScreensTracing.splashScreen,
                      ScreensTracing.getStartedScreen, "App Launched");
                  Get.offAll(() => GetStarted());
                }
              }
            }();
          }
        },
      );
    }

    if (Platform.isIOS && mounted) {
      await commonWidgets.showAlert(
        context,
        title: 'Update App',
        body: 'Please update the app to continue',
        okButtonText: 'Update',
        cancelButtonText: 'Cancel',
        onOKPressed: () {
          StoreRedirect.redirect(iOSAppId: "6741164147");
        },
        onCancelPressed: () {
          if (force) {
            exit(0);
          } else {
            if (mounted) {
              if (token != "") {
                authenticate(token: token);
              } else {
                locator<UserTracing>().trace(ScreensTracing.splashScreen,
                    ScreensTracing.getStartedScreen, "App Launched");
                Get.offAll(() => GetStarted());
              }
            }
          }
        },
      );
    }
  }

  int cmpVersions(String a, String b) {
    var regExStrip0 = RegExp(r'(\.0+)+$');
    var segmentsA = a.replaceAll(regExStrip0, '').split('.');
    var segmentsB = b.replaceAll(regExStrip0, '').split('.');
    var l = min(segmentsA.length, segmentsB.length);

    for (var i = 0; i < l; i++) {
      var diff = int.parse(segmentsA[i]) - int.parse(segmentsB[i]);
      if (diff != 0) {
        return diff;
      }
    }
    return segmentsA.length - segmentsB.length;
  }

  getNavigate() async {
    try {
      var token = await box.read(PrefsKey.userToken);
      String? savedLanguage = box.read(PrefsKey.selectedLanguage);

      //print("DEBUG getNavigate: token = ${token.toString()}, savedLanguage = $savedLanguage");
      PackageInfo? packageInfo;
      packageInfo = await PackageInfo.fromPlatform();
      int majorversionCompaisionResult = cmpVersions(
        versionsConfig?.version ?? "0.0.0",
        packageInfo.version,
      );
      String updatedUserStr = box.read(PrefsKey.currentUser);
      if (updatedUserStr.isNotEmpty) {
        dynamic updatedUserJson = jsonDecode(updatedUserStr);
        UserModel updatedUser = UserModel.fromJson(updatedUserJson);
        String id = updatedUser.id ?? '';
        await FirebaseAnalytics.instance.setUserId(id: id);
      }
      // print("Settings in splash: $tempSetting");
      if (majorversionCompaisionResult > 0) {
        // config has higher major version
        // do force update
        checkforUpdate(true, token: token);
      } else if (majorversionCompaisionResult == 0) {
        // major versions are same
        if (num.parse(packageInfo.buildNumber) <
            (versionsConfig?.buildNumber ?? 0)) {
          // do force update optional
          checkforUpdate(false, token: token);
        } else {
          () {
            if (mounted) {
              if (token.toString() != "null") {
                authenticate(token: token);
              } else {
                // Check if language is selected
                if ((savedLanguage == null || savedLanguage.isEmpty) &&
                    isLanguageEnabled) {
                  Get.offAll(() => const LanguageSelectionScreen());
                } else {
                  // Apply saved language before navigating
                  if (savedLanguage != null && savedLanguage.isNotEmpty) {
                    final parts = savedLanguage.split('_');
                    Get.updateLocale(Locale(parts[0], parts[1]));
                  }
                  //print("DEBUG getNavigate: Applied locale ${parts[0]}_${parts[1]} before navigating to GetStarted");
                  Get.offAll(() => GetStarted());
                }
              }
              if (token.toString() != "null") {
                authenticate(token: token);
              } else {
                locator<UserTracing>().trace(ScreensTracing.splashScreen,
                    ScreensTracing.getStartedScreen, "App Launched");
                Get.offAll(() => GetStarted());
              }
            }
          }();
        }
      } else {
        () {
          if (mounted) {
            if (token.toString() != "null") {
              authenticate(token: token);
            } else {
              // Check if language is selected
              if ((savedLanguage == null || savedLanguage.isEmpty) &&
                  isLanguageEnabled) {
                locator<UserTracing>().trace(ScreensTracing.splashScreen,
                    ScreensTracing.languageSelection, "App Launched");
                Get.offAll(() => const LanguageSelectionScreen());
              } else {
                // Apply saved language before navigating
                if (savedLanguage != null && savedLanguage.isNotEmpty) {
                  final parts = savedLanguage.split('_');
                  Get.updateLocale(Locale(parts[0], parts[1]));
                }
                //print("DEBUG getNavigate: Applied locale ${parts[0]}_${parts[1]} before navigating to GetStarted");
                locator<UserTracing>().trace(ScreensTracing.splashScreen,
                    ScreensTracing.getStartedScreen, "App Launched");
                Get.offAll(() => GetStarted());
              }
            }
          }
        }();
      }
    } catch (e) {
      print("Error: $e");
      String? savedLanguage = box.read(PrefsKey.selectedLanguage);
      if ((savedLanguage == null || savedLanguage.isEmpty) &&
          isLanguageEnabled) {
        Get.offAll(() => const LanguageSelectionScreen());
      } else {
        // Apply saved language before navigating
        if (savedLanguage != null && savedLanguage.isNotEmpty) {
          final parts = savedLanguage.split('_');
          Get.updateLocale(Locale(parts[0], parts[1]));
        }
        //print("DEBUG getNavigate catch: Applied locale ${parts[0]}_${parts[1]} before navigating to GetStarted");
        Get.offAll(() => GetStarted());
      }
    }
  }

  authenticate({required String token}) async {
    final biometricsEnabled = await box.read(PrefsKey.biometrics) ?? false;
    final autosyncEnabled = await box.read(PrefsKey.isAutoSync) ?? false;
    bool bypass = Get.parameters["bypass"] == "true";
    final tempSetting = box.read(PrefsKey.settings);
    UserModel? currentUser = await authServiceCall.getUserDetails();

    // Load the saved language preference
    String? savedLanguage = box.read(PrefsKey.selectedLanguage);
    //print("DEBUG authenticate: Saved language from storage: $savedLanguage");

    if (savedLanguage != null && savedLanguage.isNotEmpty) {
      final parts = savedLanguage.split('_');
      //print("DEBUG authenticate: Updating locale to: ${parts[0]}_${parts[1]}");
      Get.updateLocale(Locale(parts[0], parts[1]));
    } else if (currentUser?.userType != "TESTER" &&
        tempSetting != null &&
        tempSetting.containsKey("language")) {
      // Fallback to old language settings for backward compatibility (non-TESTER users only)
      //print("DEBUG authenticate: Using old tempSetting language");
      final languageStatus =
          tempSetting["language"]['languageSetting'].toString().toLowerCase();

      if (languageStatus == "en") {
        Get.updateLocale(const Locale('en', 'US'));
      } else if (languageStatus == "hi") {
        Get.updateLocale(const Locale('hi', 'IN'));
      } else if (languageStatus == "bn") {
        Get.updateLocale(const Locale('bn', 'IN'));
      } else if (languageStatus == "gj") {
        Get.updateLocale(const Locale('gu', 'IN'));
      } else if (languageStatus == "te") {
        Get.updateLocale(const Locale('te', 'IN'));
      } else if (languageStatus == "mr") {
        Get.updateLocale(const Locale('mr', 'IN'));
      } else {
        Get.updateLocale(const Locale('en', 'US'));
      }
    } else {
      // Default to English if no settings found
      Get.updateLocale(const Locale('en', 'US'));
    }
    //print("DEBUG authenticate: Final locale after all checks: ${Get.locale}");
    final results = await Future.wait([
      PackageInfo.fromPlatform(),
      FirebaseMessaging.instance.getToken(),
      Utils().getDeviceDetails(),
    ]);
    final PackageInfo packageInfo = results[0] as PackageInfo;
    final String? fcmToken = results[1] as String?;
    final String deviceId = results[2] as String;
    Channels channel = Channels(
      platform: Platform.isAndroid ? "android" : "ios",
      version: "${packageInfo.version}-${packageInfo.buildNumber}",
      deviceToken: fcmToken,
      deviceId: deviceId,
    );

    unawaited(Future.microtask(() => startSmsStrem()));

    unawaited(
      Future.microtask(() => SMSFetchingServices.fetchSms(isSplash: true)),
    );

    bool isUpdated = await authServiceCall.updateUser(
      data: {
        "data": {
          "deviceToken": fcmToken,
          "channels": [
            {
              "platform": channel.platform,
              "version": channel.version,
              "deviceToken": channel.deviceToken,
              "deviceId": channel.deviceId,
            },
          ],
        },
      },
    );

    print('DEVICE TOKEN UPDATED - ' + isUpdated.toString());
    print('DEVICE TOKEN - ' + fcmToken.toString());

    accountingInit();
    if (currentUser?.userType != "TESTER") {
      if (currentUser?.isTermsAndConditionsAccepted == true) {
        bool isPasscodeEnabled = false;
        if (tempSetting != null &&
            tempSetting.containsKey("passcodeSettings")) {
          final passcodeStatus = tempSetting["passcodeSettings"]['passcode']
              .toString()
              .toLowerCase();
          isPasscodeEnabled = passcodeStatus == "on";
        }

        // print("Passcode enabled: $isPasscodeEnabled");
        // print("Biometrics enabled: $biometricsEnabled");
        // print("Bypass: $bypass");

        if (biometricsEnabled && !bypass) {
          loginController.authenticateWithBiometrics();
        } else if (isPasscodeEnabled && !bypass) {
          locator<UserTracing>().trace(ScreensTracing.splashScreen,
              ScreensTracing.passcodeScreen, "App Launched");
          Get.offAll(() => const PasscodeView());
        } else {
          accountingController.subAccountsCategories.firstWhereOrNull(
            (c) => c.parentCategory!.name.toString().toLowerCase() == "bank",
          );

          // Initialize isProfileCompleted preference based on user's actual profile completion status
          if (box.read(PrefsKey.isProfileCompleted) == null) {
            // Debug: Print user profile data
            // debugPrint("🔍 SPLASH DEBUG: User profile data:");
            // debugPrint("🔍 SPLASH DEBUG: firstName = '${currentUser?.firstName}'");
            // debugPrint("🔍 SPLASH DEBUG: lastName = '${currentUser?.lastName}'");
            // debugPrint("🔍 SPLASH DEBUG: nickName = '${currentUser?.nickName}'");
            bool hasCompletedProfile = currentUser != null &&
                currentUser.firstName != null &&
                currentUser.firstName!.isNotEmpty &&
                currentUser.lastName != null &&
                currentUser.lastName!.isNotEmpty &&
                currentUser.nickName != null &&
                currentUser.nickName!.isNotEmpty;

            //  debugPrint("🔍 SPLASH DEBUG: hasCompletedProfile = $hasCompletedProfile");

            if (hasCompletedProfile) {
              //  debugPrint("🔍 SPLASH DEBUG: Returning user detected, setting isProfileCompleted = true");
              box.write(PrefsKey.isProfileCompleted, true);
            } else {
              // debugPrint("🔍 SPLASH DEBUG: New user detected, setting isProfileCompleted = false");
              box.write(PrefsKey.isProfileCompleted, false);
            }
          }

          // Check if user has completed profile setup using preference
          final isProfileCompleted =
              box.read(PrefsKey.isProfileCompleted) ?? false;

          // debugPrint("🔍 SPLASH DEBUG: isProfileCompleted = $isProfileCompleted");
          // debugPrint("🔍 SPLASH DEBUG: userType = ${currentUser?.userType}");

          await subscriptionController.getSubscriptionPlans();
          unawaited(
            Future.wait([
              Utils.loadAccountingHomeScreenData(force: true),
              // Utils.loadLoanDashboardData(force: true),
              Utils.loadTradingDashboardData(force: true),
              // Utils.loadUtilityData(force: true),
            ]).catchError((_) {
              debugPrint("Error in splash: $_");
              return <void>[];
            }),
          );

          // if profile is completed, go to accdashboard; otherwise go to onboarding
          if (isProfileCompleted) {
            // Returning user - go directly to dashboard
            // debugPrint("🔍 SPLASH DEBUG: Going to AccBottomBarView for returning user");
            locator<UserTracing>().trace(ScreensTracing.splashScreen,
                ScreensTracing.chatBotScreen.name, "App Launched");
            Get.offAllNamed(Routes.NEW_BOTTOM_BAR);
          } else {
            // New user - go through profile setup flow
            // debugPrint("🔍 SPLASH DEBUG: Going to OnboardingFlow for new user");
            // Inject required controllers before navigating to onboarding
            if (!Get.isRegistered<ProfileController>()) {
              Get.put(ProfileController(), permanent: false);
            }
            if (!Get.isRegistered<OnboardingController>()) {
              Get.put(OnboardingController(), permanent: false);
            }
            locator<UserTracing>().trace(ScreensTracing.splashScreen,
                ScreensTracing.onboardingScreen, "App Launched");

            Get.offAll(() => const OnboardingFlow());
          }
        }
      } else {
        final data = await SettingsAPI.getTermsAndCondition();

        bool? consent = await showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: colors.whitebgColor,
          barrierColor: Colors.black.withOpacity(0.25),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(10.r),
              topLeft: Radius.circular(10.r),
            ),
          ),
          builder: (context) => Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(10.r),
                topLeft: Radius.circular(10.r),
              ),
            ),
            child: TncWidget(data: data['sections'][0]["content"]),
          ),
        );

        if (consent == true) {
          bool isUpdated = await authServiceCall.updateUser(
            data: {
              "data": {"isTermsAndConditionsAccepted": true},
            },
          );
          if (isUpdated) {
            getNavigate();
          }
        }
      }
    } else {
      if (currentUser?.isTermsAndConditionsAccepted == true) {
        bool isPasscodeEnabled = false;
        if (tempSetting != null &&
            tempSetting.containsKey("passcodeSettings")) {
          final passcodeStatus = tempSetting["passcodeSettings"]['passcode']
              .toString()
              .toLowerCase();
          isPasscodeEnabled = passcodeStatus == "on";
        }

        // print("Passcode enabled: $isPasscodeEnabled");
        // print("Biometrics enabled: $biometricsEnabled");
        // print("Bypass: $bypass");

        if (biometricsEnabled && !bypass) {
          loginController.authenticateWithBiometrics();
        } else if (isPasscodeEnabled && !bypass) {
          locator<UserTracing>().trace(ScreensTracing.splashScreen,
              ScreensTracing.passcodeScreen, "App Launched");
          Get.offAll(() => const PasscodeView());
        } else {
          accountingController.subAccountsCategories.firstWhereOrNull(
            (c) => c.parentCategory!.name.toString().toLowerCase() == "bank",
          );

          // Initialize isProfileCompleted preference based on user's actual profile completion status
          if (box.read(PrefsKey.isProfileCompleted) == null) {
            // Debug: Print user profile data
            // debugPrint("🔍 SPLASH DEBUG 2: User profile data:");
            // debugPrint("🔍 SPLASH DEBUG 2: firstName = '${currentUser?.firstName}'");
            // debugPrint("🔍 SPLASH DEBUG 2: lastName = '${currentUser?.lastName}'");
            // debugPrint("🔍 SPLASH DEBUG 2: nickName = '${currentUser?.nickName}'");

            // Check if user has completed their profile by examining their profile data
            bool hasCompletedProfile = currentUser != null &&
                currentUser.firstName != null &&
                currentUser.firstName!.isNotEmpty &&
                currentUser.lastName != null &&
                currentUser.lastName!.isNotEmpty &&
                currentUser.nickName != null &&
                currentUser.nickName!.isNotEmpty;

            // debugPrint("🔍 SPLASH DEBUG 2: hasCompletedProfile = $hasCompletedProfile");

            if (hasCompletedProfile) {
              //  debugPrint("🔍 SPLASH DEBUG 2: Returning user detected, setting isProfileCompleted = true");
              box.write(PrefsKey.isProfileCompleted, true);
            } else {
              //  debugPrint("🔍 SPLASH DEBUG 2: New user detected, setting isProfileCompleted = false");
              box.write(PrefsKey.isProfileCompleted, false);
            }
          }

          // Check if user has completed profile setup using preference
          final isProfileCompleted =
              box.read(PrefsKey.isProfileCompleted) ?? false;

          // debugPrint("🔍 SPLASH DEBUG 2: isProfileCompleted = $isProfileCompleted");
          // debugPrint("🔍 SPLASH DEBUG 2: userType = ${currentUser?.userType}");

          await subscriptionController.getSubscriptionPlans();
          unawaited(
            Future.wait([
              Utils.loadAccountingHomeScreenData(force: true),
              Utils.loadLoanDashboardData(force: true),
              Utils.loadTradingDashboardData(force: true),
              Utils.loadUtilityData(force: true),
            ]).catchError((_) {
              debugPrint("Error in splash: $_");
              return <void>[];
            }),
          );

          // Simple logic: if profile is completed, go to dashboard; otherwise go to onboarding
          if (isProfileCompleted) {
            // Returning user - go directly to dashboard
            //  debugPrint("🔍 SPLASH DEBUG 2: Going to AccBottomBarView for returning user");
            locator<UserTracing>().trace(ScreensTracing.splashScreen,
                ScreensTracing.chatBotScreen.name, "App Launched");
            Get.offAllNamed(Routes.NEW_BOTTOM_BAR);
          } else {
            // New user - go through profile setup flow
            // debugPrint("🔍 SPLASH DEBUG 2: Going to OnboardingFlow for new user");
            // Inject required controllers before navigating to onboarding
            if (!Get.isRegistered<ProfileController>()) {
              Get.put(ProfileController(), permanent: false);
            }
            if (!Get.isRegistered<OnboardingController>()) {
              Get.put(OnboardingController(), permanent: false);
            }
            locator<UserTracing>().trace(ScreensTracing.splashScreen,
                ScreensTracing.onboardingScreen, "App Launched");

            Get.offAll(() => const OnboardingFlow());
          }
        }
      } else {
        final data = await SettingsAPI.getTermsAndCondition();

        bool? consent = await showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: colors.whitebgColor,
          barrierColor: Colors.black.withOpacity(0.25),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(10.r),
              topLeft: Radius.circular(10.r),
            ),
          ),
          builder: (context) => Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(10.r),
                topLeft: Radius.circular(10.r),
              ),
            ),
            child: TncWidget(data: data['sections'][0]["content"]),
          ),
        );

        if (consent == true) {
          bool isUpdated = await authServiceCall.updateUser(
            data: {
              "data": {"isTermsAndConditionsAccepted": true},
            },
          );
          if (isUpdated) {
            getNavigate();
          }
        }
      }
    }
  }

  Future<void> accountingInit() async {
    accountingController.getAsyncInit();
    await accountingController.getCategories(quiet: true);
    // await accountingController.getBudget();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: SizedBox.expand(
        child: _controller != null && _controller!.value.isInitialized
            ? Stack(
                fit: StackFit.expand,
                children: [
                  FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: _controller!.value.size.width,
                      height: _controller!.value.size.height,
                      child: VideoPlayer(_controller!),
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: FutureBuilder<PackageInfo>(
                        future: PackageInfo.fromPlatform(),
                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            final packageInfo = snapshot.data!;
                            return commonWidgets.mediumText(
                              text:
                                  "Version ${packageInfo.version}-${packageInfo.buildNumber}",
                              Color: colors.white.withValues(alpha: 0.25),
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            );
                          } else {
                            return const SizedBox.shrink();
                          }
                        },
                      ),
                    ),
                  ),
                ],
              )
            : Container(
                decoration: AppTheme.getBackgroundDecoration(),
              ),
      ),
    );
  }
}
