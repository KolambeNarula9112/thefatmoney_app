import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:otp_autofill/otp_autofill.dart';
import 'package:pinput/pinput.dart';
import 'package:thefatmoney/app/utils/common_widgets/common_extension.dart';

import '../../../../di/di.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/constant/padding_side.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/login_controller.dart';

class AuthOtpView extends StatefulWidget {
  const AuthOtpView({super.key});

  @override
  State<AuthOtpView> createState() => _OTPVerificationViewState();
}

class _OTPVerificationViewState extends State<AuthOtpView> {
  bool isVerifyButtonEnabled = false;
  String errorMessage = '';
  final loginController = Get.find<LoginController>();

  @override
  void initState() {
    super.initState();
    loginController.startTimer();
    if (Platform.isAndroid) {
      loginController.otpCtrl = OTPTextEditController(
        codeLength: 4,
      )..startListenRetriever(
          (code) {
            final exp = RegExp(r'(\d{4})');
            return exp.stringMatch(code ?? '') ?? '';
          },
        );
    }
  }

  @override
  void dispose() {
    loginController.stopTimer();
    loginController.otpCtrl.clear();
    loginController.otpCtrl.stopListen();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          loginController.err.value = "";
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          child: Container(
            decoration: AppTheme.getBackgroundDecoration(),
            padding: EdgeInsets.only(
              left: Get.width * commonSize.paddingWidth,
              right: Get.width * commonSize.paddingWidth,
              top: Get.height * commonSize.paddingHeight,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                commonWidgets.basicAppBar(),
                25.height,
                Text(
                  "otpVerificationTitle".tr,
                  style: TextStyle(
                    fontSize: 28.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                10.height,
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    children: [
                      TextSpan(
                          text: "${"oTPVerifyLabel".tr} \n",
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w400, fontSize: 16.0.sp)),
                      TextSpan(
                        text:
                            "${loginController.countryCode.value.contains("+") ? loginController.countryCode.value : "+${loginController.countryCode.value}"} ${loginController.phoneNumberCtrl.text}",
                        style: GoogleFonts.poppins(
                            fontSize: 14.0.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.white),
                      ),
                      TextSpan(
                        text: "  (${"changeButton".tr})",
                        style: GoogleFonts.poppins(
                            fontSize: 14.0.sp,
                            fontWeight: FontWeight.w500,
                            color: Color(0xff20FFFD)),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            loginController.err.value = "";
                            locator<UserTracing>().trace(
                                ScreensTracing.backButton,
                                ScreensTracing.backButton,
                                ScreensTracing.backButton);
                            Get.back();
                          },
                      ),
                    ],
                  ),
                ),
                20.height,
                Pinput(
                  pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
                  autofocus: true,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  readOnly: false,
                  onTapOutside: (event) {
                    Get.focusScope!.unfocus();
                  },
                  showCursor: true,
                  controller: loginController.otpCtrl,
                  animationDuration: const Duration(milliseconds: 300),
                  animationCurve: Curves.easeInCirc,
                  length: 4,
                  cursor: Container(
                    width: 2,
                    height: 25,
                    color: const Color(0xFF595959),
                  ),
                  onCompleted: (value) async {
                    await loginController.verifyOtp(context);
                  },
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[0-9]')),
                  ],
                  defaultPinTheme: PinTheme(
                    height: 55.h,
                    width: Get.width * 0.7 / 4,
                    textStyle: TextStyle(
                      fontSize: 18.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: BoxDecoration(
                      color: colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: colors.white.withOpacity(0.5)),
                    ),
                  ),
                  disabledPinTheme: PinTheme(
                    height: 55.h,
                    width: Get.width * 0.7 / 4,
                    textStyle: TextStyle(
                      fontSize: 18.sp,
                      color: const Color(0xFF595959),
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: BoxDecoration(
                      color: colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: colors.white),
                    ),
                  ),
                  focusedPinTheme: PinTheme(
                    height: 55.h,
                    width: Get.width * 0.7 / 4,
                    decoration: BoxDecoration(
                      color: colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: colors.white),
                    ),
                  ),
                  selectionControls: EmptyTextSelectionControls(),
                ),
                8.height,
                Obx(() {
                  final error = loginController.err.value.trim();
                  if (error.isEmpty) return const SizedBox.shrink();
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(left: 25.w, top: 5.h),
                      child: Text(
                        error,
                        textAlign: TextAlign.left,
                        style: Theme.of(context).textTheme.titleSmall!.copyWith(
                              color: colors.redColor,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  );
                }),
                12.height,
                Obx(
                  () => RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text:
                              "${"autoVerifyingOtpRetry".tr}${loginController.timerSeconds.value.padLeft(2, '0')}) . ",
                          style: GoogleFonts.poppins(
                            fontSize: 12.0.sp,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        loginController.timerSeconds.value == "0"
                            ? TextSpan(
                                text: "resendButton".tr,
                                style: GoogleFonts.poppins(
                                    fontSize: 12.0.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF00BAEC)),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    loginController.startTimer();
                                    loginController.sendOtp(
                                        navigateToOtpPage: false);
                                  },
                              )
                            : TextSpan(),
                      ],
                    ),
                  ),
                ),
                20.height,
                Obx(() {
                  final isEnabled = loginController.isVerifyButtonEnabled.value;
                  return Opacity(
                    opacity: isEnabled ? 1.0 : 0.3,
                    child: commonWidgets.primaryButton(
                      true,
                      eventName: "verifyButton".tr,
                      onTap: isEnabled
                          ? () => loginController.verifyOtp(context)
                          : null,
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
