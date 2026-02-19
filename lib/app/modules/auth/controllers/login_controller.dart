import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:local_auth/local_auth.dart';
import 'package:otp_autofill/otp_autofill.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pagepilot/pagepilot.dart';

import '../../../../di/di.dart';
import '../../../core/network/api_service.dart';
import '../../../core/network/app_url.dart';
import '../../../data/models/users/user_model.dart';
import '../../../data/network/api_repo/auth_api/auth_api.dart';
import '../../../data/network/api_repo/setting_api/settings_api.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/services/sms_service/sms_service.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/common_widgets/loader.dart';
import '../../../utils/constant/toasts.dart';
import '../../../utils/constant/validations.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../../utils/utils.dart';
import '../../Passcode/views/passcode_view.dart';
import '../../Settings/controllers/settings_controller.dart';
import '../../accounting/controllers/accounting_controller.dart';
import '../../bottomBar/views/bottom_bar_view.dart';
import '../../loan/widgets/tnc_widget.dart';
import '../../onBoarding/views/onboarding_profile_completion_screen.dart';
import '../view/auth_otp_view.dart';

class LoginController extends GetxController {
  final count = 0.obs;
  FocusNode mobileFocusNode = FocusNode();
  Rx<FocusNode> emailFocusNode = FocusNode().obs;
  Rx<FocusNode> passwordFocusNode = FocusNode().obs;
  TextEditingController phoneNumberCtrl = TextEditingController();
  OTPTextEditController otpCtrl = OTPTextEditController(codeLength: 4);

  // Helper method to convert locale code to language name
  String _getLanguageNameFromLocale(String localeCode) {
    const localeToLanguage = {
      'hi_IN': 'hi',
      'mr_IN': 'mr',
      'te_IN': 'te',
      'gu_IN': 'gj',
      'bn_IN': 'bn',
      'en_US': 'en',
    };
    return localeToLanguage[localeCode] ?? 'en';
  }

  // TextEditingController emailCtrl = TextEditingController();
  // TextEditingController passwordCtrl = TextEditingController();
  RxString countryCode = "+91".obs;
  RxString timerSeconds = "60".obs;
  Timer? timer;
  RxBool isLogin = false.obs;
  RxBool isContinueButtonEnabled = false.obs;
  RxBool isVerifyButtonEnabled = false.obs;
  RxString err = "".obs;
  final LocalAuthentication auth = LocalAuthentication();
  final accountingController = Get.find<AccountingController>();
  RxBool biometricsEnabled = false.obs;
  RxBool termsAccepted = false.obs;
  RxBool autoSync = false.obs;

  void updateBiometricsEnabled(bool enabled) async {
    biometricsEnabled.value = enabled;
    await box.write(PrefsKey.biometrics, enabled);
  }

  void updateAccSyncSetting(bool enabled) async {
    autoSync.value = enabled;
    await box.write(PrefsKey.isAutoSync, enabled);
  }

  @override
  void onInit() {
    isLogin.value =
        Get.arguments != null ? Get.arguments['isLogin'] ?? false : false;
    super.onInit();
    // phoneNumberCtrl.addListener(updateButtonState);
    otpCtrl.addListener(updateVerifyButtonState);
    // passwordCtrl.addListener(updateButtonState);
  }

  void updateButtonState(bool value) {
    isContinueButtonEnabled.value = value;
  }

  void updateVerifyButtonState() {
    isVerifyButtonEnabled.value = otpCtrl.value.text.length == 4;
  }

  // void toggleTermsAccepted() {
  //    termsAccepted.value = !termsAccepted.value;
  //    updateButtonState(true);
  //  }
  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    if (timer != null) {
      timer!.cancel();
      timer = null;
    }
    otpCtrl.stopListen();
    super.onClose();
  }

  getArgument() {
    if (Get.arguments != null) {
      isLogin.value = Get.arguments['isLogin'] ?? false;
    }
  }

  void navigateToOTPVerification() async {
    print("function calling");
    bool isValid =
        await customValidation.phoneValidate(phone: phoneNumberCtrl.text);
    if (isValid) {
      err.value = "";
      locator<UserTracing>()
          .trace("", ScreensTracing.otpScreen, "Send Code Button Tapped");
      Get.to(() => const AuthOtpView());
    }
  }

  // void onVerifyOTP() async {
  //   bool isValid = await customValidation.otpValidate(otp: otpCtrl.text);
  //   if (isValid) {
  //     Get.to(() => const EmailView());
  //   }
  // }

  // void onVerifyEmail(BuildContext context) async {
  //   bool data =
  //       await customValidation.emailValidate(email: emailCtrl.value.text);
  //   if (data) {
  //     // login();
  //     bool data = await customValidation.passwordValidate(
  //         password: passwordCtrl.value.text);
  //     if (data) {
  //       if (isLogin.value) {
  //         login(context);
  //       } else {
  //         signup(context);
  //       }
  //     }
  //   }
  // }

  void doAuthenticate(BuildContext context) async {
    if (isLogin.value) {
      login(context);
    } else {
      signup(context);
    }
  }

  startTimer() {
    if (timer != null) {
      timer!.cancel();
      timer = null;
    }

    timerSeconds.value = "60";

    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      int currentSecond = int.parse(timerSeconds.value);

      if (currentSecond <= 0) {
        timer.cancel();
        this.timer = null;
        print("Timer is Over");
        return;
      }
      if (currentSecond > 0) {
        timerSeconds.value = (currentSecond - 1).toString();
        //  print("Timer: ${timerSeconds.value}");
      }
    });
  }

  void stopTimer() {
    if (timer != null) {
      timer!.cancel();
      timer = null;
      print("Timer stopped manually");
    }
  }

  Future<void> accountingInit() async {
    accountingController.getAsyncInit();
    await accountingController.getCategories(quiet: true);
    // await accountingController.getBudget();
  }

  Future<bool> onRegisterWithGoogleTap(BuildContext context) async {
    try {
      customLoader.showLoader();
      return await AuthService.signupWithGoogle();
      // await authServiceCall.getUserDetails();
      // showBiometricsDialog(context);
    } catch (error) {
      print(error);
      Toasty.showGeneralToast(message: error.toString());
      customLoader.stopLoader();
      return false;
    }
  }

  void sendOtp({bool navigateToOtpPage = true}) async {
    try {
      await UserTracing.facebookAppEvents.setAdvertiserTracking(enabled: false);
      await UserTracing.logEvent(
          name: "SendOtp",
          parameters: {"phoneNumber": phoneNumberCtrl.text.trim()});
      await AuthService.sendOtp(mobile: phoneNumberCtrl.text.trim());
      if (navigateToOtpPage) {
        navigateToOTPVerification();
      }
    } catch (e) {
      print(e);
      err.value = "Something went wrong. Please Try Again Later!";
    }
  }

  Future<void> verifyOtp(BuildContext context) async {
    try {
      customLoader.showLoader();
      err.value = "";
      String? fcmToken = await FirebaseMessaging.instance.getToken();
      await UserTracing.facebookAppEvents.setAdvertiserTracking(enabled: false);
      await UserTracing.logEvent(
          name: "VerifyOtp",
          parameters: {"phoneNumber": phoneNumberCtrl.text.trim()});
      var result = await ApiService.post(
        isLoading: false,
        AppUrl.verifyOtp,
        isAuthRequest: true,
        header: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'x-auth-key':
              '6dcb7b9d2c3f45e9833e1c7e517b2e2adf22e01a3dc759f4c10f2baf2cb3e1b4',
        },
        data: {
          "mobile": phoneNumberCtrl.value.text.trim(),
          "otp": otpCtrl.value.text.trim(),
          if (box.read("referredBy") != null && box.read("referredBy") != "")
            "referredBy": box.read("referredBy"),
        },
      );

      dynamic data = result.data;

      if (data is Map && data["status"] == 200) {
        await box.write(PrefsKey.userToken, data["token"]);

        UserModel? currentUser = await AuthService.getUserDetails();

        if (currentUser != null) {
          SMSFetchingServices.init(context);
          SMSFetchingServices.fetchSms();
          PackageInfo? packageInfo;
          packageInfo = await PackageInfo.fromPlatform();
          String deviceId = await Utils().getDeviceDetails();
          Channels channel = Channels(
            platform: Platform.isAndroid ? "android" : "ios",
            version: "${packageInfo.version}-${packageInfo.buildNumber}",
            deviceToken: fcmToken,
            deviceId: deviceId,
          );
          bool isUpdated = await AuthService.updateUser(data: {
            "data": {
              "deviceToken": fcmToken,
              "channels": [
                {
                  "platform": channel.platform,
                  "version": channel.version,
                  "deviceToken": channel.deviceToken,
                  "deviceId": channel.deviceId
                }
              ],
            }
          });
          print('DEVICE TOKEN UPDATED - ' + isUpdated.toString());
          print('DEVICE TOKEN - ' + fcmToken.toString());
          // box.remove("referredBy");
          final _pagepilotPlugin = Pagepilot();
          Utils.initPagePilot(_pagepilotPlugin);
        }

        // Always re-evaluate isProfileCompleted based on the current user's actual profile data
        // This ensures correct routing when switching between different user accounts during login
        if (currentUser != null) {
          // Check if user has completed their profile by examining their profile data
          bool hasCompletedProfile = currentUser.firstName != null &&
              currentUser.firstName!.isNotEmpty &&
              currentUser.lastName != null &&
              currentUser.lastName!.isNotEmpty;

          if (hasCompletedProfile) {
            //  debugPrint("🔍 DEBUG: Returning user detected, setting isProfileCompleted = true");
            box.write(PrefsKey.isProfileCompleted, true);
          } else {
            // debugPrint("🔍 DEBUG: New user detected, setting isProfileCompleted = false");
            box.write(PrefsKey.isProfileCompleted, false);
          }
        }

        await accountingInit();

        // Load and apply saved language preference BEFORE showing any dialogs
        String? savedLanguage = box.read(PrefsKey.selectedLanguage);
        if (savedLanguage != null && savedLanguage.isNotEmpty) {
          final parts = savedLanguage.split('_');
          Get.updateLocale(Locale(parts[0], parts[1]));
        }

        customLoader.stopLoader();
        if (currentUser?.isTermsAndConditionsAccepted == false) {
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
                child: TncWidget(data: data['sections'][0]["content"])),
          );

          await UserTracing.facebookAppEvents
              .setAdvertiserTracking(enabled: false);
          await UserTracing.logEvent(
              name: "AcceptTermsAndConditions",
              parameters: {
                "phoneNumber": phoneNumberCtrl.text.trim(),
                "isTermsAndConditionsAccepted": consent ?? false,
              });
          if (consent == true) {
            bool isUpdated = await AuthService.updateUser(data: {
              "data": {"isTermsAndConditionsAccepted": true}
            });
            if (isUpdated) {
              showBiometricsDialog(context);
            }
          }
        } else {
          showBiometricsDialog(context);
        }
      } else {
        customLoader.stopLoader();
        err.value = data["message"];
      }
    } catch (e) {
      customLoader.stopLoader();
      print(e);
      err.value = "Something went wrong. Please Try Again Later!";
    }
  }

  void login(BuildContext context) async {
    err.value = "";
    var data = {
      // "email": emailCtrl.value.text,
      // "password": passwordCtrl.value.text
      "email": phoneNumberCtrl.value.text,
      "password": otpCtrl.value.text
    };
    try {
      bool isSuccess = await AuthService.login(data: data);
      await AuthService.getUserDetails();
      await accountingInit();
      if (isSuccess) {
        showBiometricsDialog(context);
      }
    } catch (e) {
      print(e);
      err.value = "Something went wrong. Please Try Again Later!";
    }
  }

  void signup(BuildContext context) async {
    err.value = "";
    var data = {
      // "email": emailCtrl.value.text,
      // "password": passwordCtrl.value.text
      "email": phoneNumberCtrl.value.text,
      "password": otpCtrl.value.text
    };
    try {
      bool isSuccess = await AuthService.signup(data: data);
      await AuthService.getUserDetails();
      await accountingInit();
      if (isSuccess) {
        showBiometricsDialog(context);
      }
    } catch (e) {
      print(e);
      err.value = "Something went wrong. Please Try Again Later!";
    }
  }

  Future<void> showBiometricsDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: Get.width * 0.12),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [colors.ScaffoldGradient1, colors.ScaffoldGradient2],
              ),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 26.h, horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    "setupBiometrics".tr,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    "biometricsDescription".tr,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: 15.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () async {
                            String updatedUserStr =
                                box.read(PrefsKey.currentUser);
                            if (updatedUserStr.isNotEmpty) {
                              dynamic updatedUserJson =
                                  jsonDecode(updatedUserStr);
                              UserModel updatedUser =
                                  UserModel.fromJson(updatedUserJson);
                              String id = updatedUser.id ?? '';
                              await FirebaseAnalytics.instance
                                  .setUserId(id: id);
                            }
                            updateBiometricsEnabled(false);
                            handleProfileUpdate();
                          },
                          style: TextButton.styleFrom(
                            backgroundColor: colors.transparent,
                            foregroundColor: colors.white,
                            side: BorderSide(color: colors.white),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),
                          // style: TextButton.styleFrom(
                          //   backgroundColor: colors.blueColor,
                          //   foregroundColor: colors.white,
                          //   //side: BorderSide(color: colors.white),
                          //   shape: RoundedRectangleBorder(
                          //     borderRadius: BorderRadius.circular(10.r),
                          //   ),
                          //   padding: EdgeInsets.symmetric(vertical: 12.h),
                          // ),
                          child: Text(
                            "no".tr,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w400),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: TextButton(
                          style: TextButton.styleFrom(
                            backgroundColor: colors.blueColor,
                            foregroundColor: colors.white,
                            //side: BorderSide(color: colors.white),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),
                          // style: TextButton.styleFrom(
                          //   backgroundColor: colors.transparent,
                          //   foregroundColor: colors.white,
                          //   side: BorderSide(color: colors.white),
                          //   shape: RoundedRectangleBorder(
                          //     borderRadius: BorderRadius.circular(10.r),
                          //   ),
                          //   padding: EdgeInsets.symmetric(vertical: 12.h),
                          // ),
                          onPressed: () {
                            try {
                              auth.isDeviceSupported().then((bool isSupported) {
                                authenticateWithBiometrics();
                              });
                              Get.back();
                            } catch (e) {
                              Get.back();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.toString())),
                              );
                            }
                          },
                          child: Text(
                            "yes".tr,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w400),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> showAccSyncDialog(
      BuildContext context, SettingsController controller) async {
    String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
    String smsDateText = "";

    if (currentUserStr.isNotEmpty) {
      try {
        dynamic currentUserJson = jsonDecode(currentUserStr);
        UserModel currentUser = UserModel.fromJson(currentUserJson);

        if (currentUser.smsLastSyncup != null &&
            currentUser.smsLastSyncup!.isNotEmpty) {
          DateTime syncDate = DateTime.parse(currentUser.smsLastSyncup!);
          String transactionType =
              Platform.isIOS ? "emailWord".tr : "smsWord".tr;
          smsDateText = "smsDateText"
              .tr
              .replaceAll('{transactionType}', transactionType)
              .replaceAll('{day}', syncDate.day.toString())
              .replaceAll('{month}', Utils.getMonthName(syncDate.month))
              .replaceAll('{year}', syncDate.year.toString());
        }
      } catch (e) {
        print("Error parsing SMS sync date: $e");
      }
    }

    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: Get.width * 0.12),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [colors.ScaffoldGradient1, colors.ScaffoldGradient2],
              ),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 26.h, horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    "syncAccountTitle".tr,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    "syncAccountDescription".tr,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  if (smsDateText.isNotEmpty) ...[
                    SizedBox(height: 8.h),
                    Text(
                      smsDateText.trim(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                  SizedBox(height: 15.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () async {
                            updateAccSyncSetting(false);
                            Get.back();
                            await updateAccSyncApiCall(controller, context,
                                autoSync: false);
                          },
                          style: TextButton.styleFrom(
                            backgroundColor: colors.transparent,
                            foregroundColor: colors.white,
                            side: BorderSide(color: colors.white),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),
                          child: Text(
                            "manually".tr,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w400),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: TextButton(
                          style: TextButton.styleFrom(
                            backgroundColor: colors.blueColor,
                            foregroundColor: colors.white,
                            //side: BorderSide(color: colors.white),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),
                          onPressed: () async {
                            updateAccSyncSetting(true);
                            updateAccSyncApiCall(controller, context);
                            // if (Platform.isAndroid) {
                            //   SMSFetchingServices.init(context);
                            //   SMSFetchingServices.fetchSms();
                            // } else {
                            //   controller.giveEmailConsent(context);
                            // }
                          },
                          child: Text(
                            "automatically".tr,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  updateAccSyncApiCall(SettingsController controller, BuildContext context,
      {bool autoSync = true}) async {
    customLoader.showLoader();
    final currentUserStr = box.read(PrefsKey.currentUser)?.toString();
    if (currentUserStr == null || currentUserStr.isEmpty) {
      customLoader.stopLoader();
      return;
    }

    Map<String, dynamic> jsonMapData = {};

    if (controller.settingsData.isNotEmpty) {
      jsonMapData = {...controller.settingsData};
    } else {
      // Fallback: read directly from storage
      final tempSetting = box.read(PrefsKey.settings);
      if (tempSetting != null) {
        jsonMapData = {...tempSetting};
      }
    }

    // Preserve the selected language from PrefsKey
    String? savedLanguage = box.read(PrefsKey.selectedLanguage);
    // print(
    //     "DEBUG updateAccSyncApiCall: Saved language from storage: $savedLanguage");

    String languageName = savedLanguage != null && savedLanguage.isNotEmpty
        ? _getLanguageNameFromLocale(savedLanguage)
        : 'english';

    // print(
    //     "DEBUG updateAccSyncApiCall: Preserving language setting: $languageName");

    jsonMapData = {
      ...jsonMapData,
      "autoSyncAccount": autoSync,
      "language": {"languageSetting": languageName}
    };

    final payLoad = {
      "data": {"settings": jsonMapData}
    };

    print("payload===>${payLoad}");

    var result = await ApiService.put(
      AppUrl.updateUser,
      isAuthRequest: true,
      data: payLoad,
      quiet: true,
    );
    print('DEBUG: result: ${result}');
    print(
        'DEBUG: result.data: ${result.data} (type: ${result.data.runtimeType})');
    if (result.data == true) {
      await AuthServiceCall().getUserDetails();
      if (Platform.isAndroid) {
        SMSFetchingServices.init(context);
        SMSFetchingServices.fetchSms();
      } else {
        controller.giveEmailConsent(context);
      }
    }

    customLoader.stopLoader();
    await box.write(PrefsKey.isProfileCompleted, true);

    if (autoSync) {
      locator<UserTracing>()
          .trace("", ScreensTracing.chatBotScreen.name, "Auto Sync Process");
      Get.offAllNamed(Routes.NEW_BOTTOM_BAR);
    } else {
      Utils.loadAccountingHomeScreenData(force: true);
      Utils.loadLoanDashboardData(force: true);
      Utils.loadTradingDashboardData(force: true);
      Utils.loadUtilityData(force: true);
      locator<UserTracing>()
          .trace("", ScreensTracing.chatBotScreen.name, "Manual Sync Process");
      Get.offAllNamed(Routes.NEW_BOTTOM_BAR);
    }
  }

  Future<void> authenticateWithBiometrics() async {
    bool authenticated = false;
    try {
      authenticated = await auth.authenticate(
        localizedReason:
            'Scan your fingerprint (or face or whatever) to authenticate',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );
    } on PlatformException catch (e) {
      print(e);
      return;
    }
    // if (!mounted) {
    //   return;
    // }

    if (authenticated) {
      updateBiometricsEnabled(true);
      handleProfileUpdate();
      SMSFetchingServices.fetchSms();
    } else {
      authenticateWithBiometrics();
    }
  }

  handleProfileUpdate() async {
    print("Loadedd   - - handleProfileUpdate");
    String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
    final tempSetting = box.read(PrefsKey.settings);
    dynamic currentUserJson = jsonDecode(currentUserStr);
    UserModel currentUser = UserModel.fromJson(currentUserJson);

    // Load the saved language preference first
    String? savedLanguage = box.read(PrefsKey.selectedLanguage);
    // print(
    //     "DEBUG handleProfileUpdate: Saved language from storage: $savedLanguage");

    if (savedLanguage != null && savedLanguage.isNotEmpty) {
      // Use the saved language preference (new language selection system)
      final parts = savedLanguage.split('_');
      // print(
      //     "DEBUG handleProfileUpdate: Applying saved locale: ${parts[0]}_${parts[1]}");
      Get.updateLocale(Locale(parts[0], parts[1]));
    } else if (currentUser.userType != "TESTER" &&
        tempSetting != null &&
        tempSetting.containsKey("language")) {
      // Fallback to old language settings for non-TESTER users (backward compatibility)
      // print(
      //     "DEBUG handleProfileUpdate: Using old tempSetting language for non-TESTER");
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
    }
    // print("DEBUG handleProfileUpdate: Final locale: ${Get.locale}");

    if (tempSetting["passcodeSettings"] != null) {
      if (tempSetting["passcodeSettings"]['passcode']
              .toString()
              .toLowerCase() ==
          "off") {
        // Check if user has completed profile setup using preference
        final isProfileCompleted =
            box.read(PrefsKey.isProfileCompleted) ?? false;

        // debugPrint("🔍 DEBUG: isProfileCompleted = $isProfileCompleted");
        // debugPrint("🔍 DEBUG: userType = ${currentUser.userType}");

        // if profile is completed, go to accdashboard; otherwise go to onboarding
        if (isProfileCompleted) {
          // Returning user - go directly to dashboard
          // debugPrint("🔍 DEBUG: Profile completed - navigating to dashboard");
          if (currentUser.userType == "TESTER") {
            //   debugPrint("🔍 DEBUG: TESTER user - loading all data");
            Utils.loadAccountingHomeScreenData(force: true);
            Utils.loadLoanDashboardData(force: true);
            Utils.loadTradingDashboardData(force: true);
            Utils.loadUtilityData(force: true);
            locator<UserTracing>().trace(
                "", ScreensTracing.chatBotScreen.name, "Initail Routing");
            Get.offAllNamed(Routes.NEW_BOTTOM_BAR);
          } else {
            //  debugPrint("🔍 DEBUG: Regular user (userType=${currentUser.userType}) - loading accounting data");
            Utils.loadAccountingHomeScreenData(force: true);
            Utils.loadTradingDashboardData(force: true);
            locator<UserTracing>().trace(
                "", ScreensTracing.chatBotScreen.name, "Initail Routing");
            Get.offAllNamed(Routes.NEW_BOTTOM_BAR);
          }
        } else {
          // New user - go through profile setup flow
          debugPrint("🔍 DEBUG: Going to OnboardingFlow for new user");
          locator<UserTracing>().trace(
              "Splash Screen", ScreensTracing.onboardingScreen, "App Launched");
          Get.offAll(() => const OnboardingFlow()); //
        }
      } else {
        locator<UserTracing>().trace(
            "Splash Screen", ScreensTracing.passcodeScreen, "App Launched");
        Get.offAll(() => const PasscodeView());
      }
    }
  }
}
