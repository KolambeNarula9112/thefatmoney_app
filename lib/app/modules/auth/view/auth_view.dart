import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/app/utils/common_widgets/common_extension.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/constant/padding_side.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../Settings/controllers/settings_controller.dart';
import '../controllers/login_controller.dart';

class AuthView extends StatefulWidget {
  final bool? isLogin;
  AuthView({Key? key, this.isLogin = false}) : super(key: key);

  @override
  State<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView> {
  bool biometricsAuth =
      Get.arguments != null ? Get.arguments["biometrics"] ?? false : false;
  bool termsAccepted = false; // Added checkbox state
  final settingsController = Get.find<SettingsController>();
  final FocusNode _phoneNumberFocusNode = FocusNode();
  bool _hasTappedPhoneField = false;
  String deeplink = "";
  String referralCode = "";

  // Method to dismiss keyboard and remove focus permanently
  void _dismissKeyboardAndRemoveFocus() {
    _phoneNumberFocusNode.unfocus();
    FocusScope.of(context).unfocus();
    // Ensure focus is completely removed
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  void initState() {
    super.initState();

    _phoneNumberFocusNode.addListener(() {
      if (_phoneNumberFocusNode.hasFocus && !_hasTappedPhoneField) {
        setState(() {
          _hasTappedPhoneField = true;
        });
      }
    });

    Future.delayed(Duration.zero, () {
      final loginController = Get.find<LoginController>();
      loginController.phoneNumberCtrl.clear();
      loginController.updateButtonState(false);
      loginController.err.value = "";
    });

    () async {
      deeplink = await box.read("deeplink") ?? "";
      referralCode = await box.read("referredBy") ?? "";
    }();
  }

  @override
  void dispose() {
    _phoneNumberFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LoginController>(
      assignId: true,
      init: LoginController(),
      builder: (loginController) {
        if (biometricsAuth) {
          loginController.authenticateWithBiometrics();
        }

        // Update button enabled state based on phone number length and checkbox
        loginController.updateButtonState(
            loginController.phoneNumberCtrl.text.length == 10);

        return Scaffold(
          body: Container(
            decoration: AppTheme.getBackgroundDecoration(),
            child: SafeArea(
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Get.width * commonSize.paddingWidth,
                  vertical: Get.height * commonSize.paddingHeight,
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (!widget.isLogin!) commonWidgets.basicAppBar(),
                          25.height,
                          Text(
                            "phoneTitle".tr,
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall!
                                .copyWith(color: colors.white),
                          ),
                          12.height,
                          Text(
                            textAlign: TextAlign.center,
                            "phoneDescription".tr,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(color: colors.white),
                          ),
                          50.height,
                          TextField(
                            controller: loginController.phoneNumberCtrl,
                            focusNode: _phoneNumberFocusNode,
                            cursorColor: colors.buttonGradient2,
                            keyboardType: TextInputType.phone,
                            maxLength: 10,
                            onChanged: (value) {
                              // Update button state when phone number changes
                              loginController
                                  .updateButtonState(value.length == 10);
                            },
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              FilteringTextInputFormatter.allow(
                                  RegExp('[0-9]')),
                            ],
                            style: TextStyle(color: Colors.white),
                            onTapOutside: (event) {
                              Get.focusScope?.unfocus();
                            },
                            decoration: InputDecoration(
                              labelText: "phoneNumberLabel".tr,
                              labelStyle: TextStyle(color: colors.white),
                              counterText: "",
                              prefixIcon: Container(
                                width: 60,
                                alignment: Alignment.center,
                                child: Text(
                                  "+91",
                                  style: TextStyle(color: colors.white),
                                ),
                              ),
                              filled: true,
                              fillColor: colors.transparent,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: _hasTappedPhoneField
                                      ? colors.white
                                      : colors.white.withOpacity(0.5),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: colors.white),
                              ),
                            ),
                          ),
                          20.height,
                          Padding(
                            padding: EdgeInsets.only(left: 15.w, right: 5.w),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Obx(() {
                                    final error =
                                        loginController.err.value.trim();
                                    if (error.isEmpty)
                                      return const SizedBox.shrink();
                                    return Text(
                                      error,
                                      maxLines: 2, // ✅ Allow 2 lines
                                      softWrap: true,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall!
                                          .copyWith(
                                            color: colors.redColor,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    );
                                  }),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              children: [
                                // GestureDetector(
                                //   onTap: () {
                                //     setState(() {
                                //       termsAccepted = !termsAccepted;
                                //       // Update button state when checkbox changes
                                //       loginController.updateButtonState(
                                //           loginController.phoneNumberCtrl.text
                                //               .length ==
                                //               10 &&
                                //               termsAccepted);
                                //     });
                                //   },
                                //   child: Container(
                                //     width: 18.w,
                                //     height: 18.h,
                                //     decoration: BoxDecoration(
                                //       shape: BoxShape.rectangle,
                                //       borderRadius: BorderRadius.circular(2.r),
                                //       border: Border.all(
                                //           color: termsAccepted
                                //               ? Color(0xFF0069CA)
                                //               : Colors.white.withOpacity(0.5),
                                //           width: 1.w),
                                //       color: Colors.transparent,
                                //     ),
                                //     child: termsAccepted
                                //         ? Icon(Icons.check,
                                //             size: 16, color: Colors.white)
                                //         : null,
                                //   ),
                                // ),
                                // 15.width,
                                Expanded(
                                  child: Text.rich(
                                    textAlign: TextAlign.center,
                                    TextSpan(
                                      text: "byContinuingAgree".tr,
                                      style: TextStyle(
                                        color: colors.white,
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: "termsAndConditions".tr,
                                          style: TextStyle(
                                            fontFamily: "regular",
                                            color: AppTheme.isLightTheme.value
                                                ? colors.blueColor
                                                : Color(0xFF00BAEC),
                                          ),
                                          recognizer: TapGestureRecognizer()
                                            ..onTap = () {
                                              // Dismiss keyboard and remove focus completely
                                              _dismissKeyboardAndRemoveFocus();
                                              // Wait for keyboard to fully close
                                              Future.delayed(
                                                  Duration(milliseconds: 200),
                                                  () {
                                                settingsController.getTerms(
                                                  isBottomSheet: true,
                                                  context: context,
                                                );
                                              });
                                            },
                                        ),
                                        TextSpan(text: " ${"and".tr} "),
                                        TextSpan(
                                          text: "privacyPolicy".tr,
                                          style: TextStyle(
                                            fontFamily: "regular",
                                            color: AppTheme.isLightTheme.value
                                                ? colors.blueColor
                                                : Color(0xFF00BAEC),
                                          ),
                                          recognizer: TapGestureRecognizer()
                                            ..onTap = () {
                                              // Dismiss keyboard and remove focus completely
                                              _dismissKeyboardAndRemoveFocus();
                                              // Wait for keyboard to fully close
                                              Future.delayed(
                                                  Duration(milliseconds: 200),
                                                  () {
                                                settingsController
                                                    .getPrivacyPolicies(
                                                  isBottomSheet: true,
                                                  context: context,
                                                );
                                              });
                                            },
                                        ),
                                        TextSpan(text: "agreeSuffix".tr),
                                      ],
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                          40.height,
                          Obx(() {
                            bool isEnabled =
                                loginController.isContinueButtonEnabled.value;
                            return Opacity(
                              opacity: isEnabled ? 1.0 : 0.3,
                              child: commonWidgets.primaryButton(
                                true,
                                eventName: "sendCodeButton".tr,
                                onTap: isEnabled
                                    ? () => loginController.sendOtp()
                                    : null,
                              ),
                            );
                          }),
                         
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
