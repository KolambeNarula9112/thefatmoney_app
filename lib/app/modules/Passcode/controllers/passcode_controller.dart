import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/app/routes/app_pages.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';
import 'package:thefatmoney/app/utils/common_widgets.dart';

import '../../../../di/di.dart';
import '../../../data/models/users/user_model.dart';
import '../../../data/network/api_repo/auth_api/auth_api.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../../utils/utils.dart';
import '../../bottomBar/views/bottom_bar_view.dart';

class PasscodeController extends GetxController {
  RxBool isSecure = true.obs;
  TextEditingController passcode = TextEditingController();
  TextEditingController email = TextEditingController();
  RxBool isResetButtonEnabled = false.obs;
  RxBool isContinueButtonEnabled = false.obs;
  RxBool isLoading = false.obs;
  RxBool isForgotPasscodeLoading =
      false.obs; // Add loading state for forgot passcode
  TextEditingController otpController = TextEditingController();
  TextEditingController newPasscodeController = TextEditingController();
  RxBool isResetPasscodeLoading = false.obs;
  RxBool isForgotPasscodeButtonEnabled = false.obs;
  @override
  void onInit() {
    super.onInit();
    email.addListener(updateButtonState);
    passcode.addListener(updateContinueButtonState);
    otpController.addListener(updateResetPasscodeButtonState);
    newPasscodeController.addListener(updateResetPasscodeButtonState);
  }

  void updateButtonState() {
    isResetButtonEnabled.value = email.value.text.isNotEmpty;
  }

  void updateContinueButtonState() {
    // only enable when 4 digits and not loading
    isContinueButtonEnabled.value =
        passcode.value.text.length == 4 && !isLoading.value;
  }

  void updateResetPasscodeButtonState() {
    isForgotPasscodeButtonEnabled.value = otpController.text.length == 4 &&
        newPasscodeController.text.length == 4 &&
        !isResetPasscodeLoading.value;
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    otpController.dispose();
    newPasscodeController.dispose();
    super.onClose();
  }

  Future<void> verifyPin(BuildContext context) async {
    if (isLoading.value) return; // prevent double taps

    isLoading.value = true;
    isContinueButtonEnabled.value = false;

    try {
      String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
      dynamic currentUserJson = jsonDecode(currentUserStr);
      UserModel currentUser = UserModel.fromJson(currentUserJson);

      final data = {"passcode": passcode.text};
      final isSuccess = await authServiceCall.verifyPasscode(data: data);

      if (isSuccess) {
        if (currentUser.userType != "TESTER") {
          Utils.loadAccountingHomeScreenData(force: true);
          Utils.loadTradingDashboardData(force: true);
          locator<UserTracing>()
              .trace("", ScreensTracing.chatBotScreen.name, "Verify Passcode");
          Get.offAllNamed(Routes.NEW_BOTTOM_BAR);
        } else {
          Utils.loadAccountingHomeScreenData(force: true);
          Utils.loadLoanDashboardData(force: true);
          Utils.loadTradingDashboardData(force: true);
          Utils.loadUtilityData(force: true);
          locator<UserTracing>()
              .trace("", ScreensTracing.chatBotScreen.name, "Verify Passcode");

          /// Navigate & clear history
          Get.offAllNamed(Routes.NEW_BOTTOM_BAR);
          return;
        }
      } else {
        passcode.text = "";
        isLoading.value = false;
        updateContinueButtonState();
        commonWidgets.showCustomToast(
          context,
          message: "incorrectPasscode".tr,
          icon: Icon(Icons.close, color: colors.white),
          iconBackgroundColor: colors.redColor,
          backgroundColor: colors.errorMessageColor,
          duration: const Duration(seconds: 4),
        );
        return;
      }
    } catch (e) {
      isLoading.value = false;
      updateContinueButtonState();
      commonWidgets.showCustomToast(
        context,
        message: "Please try again later",
        icon: Icon(Icons.error, color: colors.white),
        iconBackgroundColor: colors.redColor,
        backgroundColor: colors.errorMessageColor,
        duration: Duration(seconds: 4),
      );
      return;
    }
  }

  Future<void> sendForgotPasscodeOtp(BuildContext context) async {
    if (isForgotPasscodeLoading.value) return;

    isForgotPasscodeLoading.value = true;

    try {
      final Map<String, dynamic>? response =
          await authServiceCall.sendForgotPasscodeOtp();

      if (response != null && response["status"] == 200) {
        commonWidgets.showCustomToast(
          context,
          message: response["message"] ?? "otpSentSuccessfully".tr,
          icon: Icon(Icons.check, color: colors.white),
          iconBackgroundColor: colors.greenFont,
          backgroundColor: colors.white,
          duration: Duration(seconds: 3),
        );
        locator<UserTracing>().trace("", ScreensTracing.forgotPasscodeScreen,
            "Forgot Passcode Button Tapped");

        // Navigate to OTP verification screen
        Get.toNamed(Routes.FORGOT_PASSCODE);
      } else {
        String errorMessage = response?["message"] ?? "failedToSendOtp".tr;

        commonWidgets.showCustomToast(
          context,
          message: errorMessage,
          icon: const Icon(Icons.error, color: Colors.white),
          iconBackgroundColor: Colors.red,
          backgroundColor: const Color(0xFFECFFEA),
          duration: const Duration(seconds: 4),
        );
      }
    } catch (e) {
      String errorMessage = e.toString();
      if (errorMessage.contains('Exception:')) {
        errorMessage = errorMessage.replaceFirst('Exception:', '').trim();
      }

      commonWidgets.showCustomToast(
        context,
        message: errorMessage.isEmpty ? "somethingWentWrong".tr : errorMessage,
        icon: const Icon(Icons.error, color: Colors.white),
        iconBackgroundColor: Colors.red,
        backgroundColor: const Color(0xFFECFFEA),
        duration: const Duration(seconds: 4),
      );
    } finally {
      isForgotPasscodeLoading.value = false;
    }
  }

  Future<void> resetPasscode(BuildContext context) async {
    if (isResetPasscodeLoading.value) return;

    isResetPasscodeLoading.value = true;
    isForgotPasscodeButtonEnabled.value = false;

    try {
      String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
      dynamic currentUserJson = jsonDecode(currentUserStr);
      UserModel currentUser = UserModel.fromJson(currentUserJson);

      final Map<String, dynamic>? response =
          await authServiceCall.verifyOtpAndSetPasscode(
        otp: otpController.text,
        newPasscode: newPasscodeController.text,
      );

      if (response != null && response["status"] == 200) {
        // Show success toast
        commonWidgets.showCustomToast(
          context,
          message: response["message"] ?? "Passcode reset successfully",
          icon: Icon(Icons.check, color: colors.white),
          iconBackgroundColor: colors.greenFont,
          backgroundColor: colors.lightBlueColor,
          duration: Duration(seconds: 3),
        );
        otpController.clear();
        newPasscodeController.clear();
        passcode.clear();
        if (currentUser.userType != "TESTER") {
          Utils.loadAccountingHomeScreenData(force: true);
          Utils.loadTradingDashboardData(force: true);
          locator<UserTracing>()
              .trace("", ScreensTracing.chatBotScreen.name, "Verify Passcode");
          Get.offAllNamed(Routes.NEW_BOTTOM_BAR);
        } else {
          Utils.loadAccountingHomeScreenData(force: true);
          Utils.loadLoanDashboardData(force: true);
          Utils.loadTradingDashboardData(force: true);
          Utils.loadUtilityData(force: true);
          locator<UserTracing>()
              .trace("", ScreensTracing.chatBotScreen.name, "Verify Passcode");

          Get.offAllNamed(Routes.NEW_BOTTOM_BAR);
        }
      } else {
        String errorMessage =
            response?["message"] ?? "Failed to reset passcode";
        otpController.clear();
        newPasscodeController.clear();

        commonWidgets.showCustomToast(
          context,
          message: errorMessage,
          icon: Icon(Icons.error, color: colors.white),
          iconBackgroundColor: colors.redColor,
          backgroundColor: colors.errorMessageColor,
          duration: Duration(seconds: 4),
        );
      }
    } catch (e) {
      String errorMessage = e.toString();
      if (errorMessage.contains('Exception:')) {
        errorMessage = errorMessage.replaceFirst('Exception:', '').trim();
      }
      otpController.clear();
      newPasscodeController.clear();

      commonWidgets.showCustomToast(
        context,
        message: errorMessage.isEmpty
            ? "Something went wrong! please try again later"
            : errorMessage,
        icon: Icon(Icons.error, color: colors.white),
        iconBackgroundColor: colors.redColor,
        backgroundColor: colors.errorMessageColor,
        duration: Duration(seconds: 4),
      );
    } finally {
      isResetPasscodeLoading.value = false;
      updateResetPasscodeButtonState();
    }
  }
}
