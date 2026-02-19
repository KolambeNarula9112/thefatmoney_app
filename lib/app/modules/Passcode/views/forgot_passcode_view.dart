import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:pinput/pinput.dart';
import 'package:thefatmoney/app/routes/app_pages.dart';
import 'package:thefatmoney/generated/locales.g.dart';
import '../../../../di/di.dart';
import '../../../core/constants/asset_url.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/constant/padding_side.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/passcode_controller.dart';

class ForgotPasscodeView extends GetView<PasscodeController> {
  const ForgotPasscodeView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PasscodeController>(
      init: Get.put(PasscodeController()),
      assignId: true,
      builder: (logic) {
        return Container(
          decoration: AppTheme.getBackgroundDecoration(),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              centerTitle: true,
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              foregroundColor: Colors.transparent,
              elevation: 0,
              leading: Padding(
                padding: EdgeInsets.only(
                    left: Get.width * commonSize.paddingWidth * 0.5),
                child: InkWell(
                  onTap: () {
                     locator<UserTracing>().trace(
                                                  ScreensTracing.backButton,
                                                  ScreensTracing.backButton,
                                                  ScreensTracing.backButton);
                    Get.back();
                  },
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: AppTheme.isLightTheme.value
                        ? colors.lightBlueShade
                        : colors.white,
                    child: Icon(
                      Icons.arrow_back,
                      color: AppTheme.isLightTheme.value
                          ? colors.white
                          : colors.black,
                    ),
                  ),
                ),
              ),
            ),
            body: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 60.h),
                    Image.asset(
                      AssetUrl.whiteTextLogo,
                      scale: 2.5,
                    ),
                    32.height,
                    Padding(
                      padding: EdgeInsets.only(left: 23.w, right: 30.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          commonWidgets.regularText(
                            text: LocaleKeys.resetPasscode.tr,
                            fontSize: 16.sp,
                            weight: FontWeight.w700,
                            Color: colors.white,
                          ),
                        ],
                      ),
                    ),
                    15.height,
                    Padding(
                      padding: EdgeInsets.only(left: 24.w),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: commonWidgets.regularText(
                          textAlign: TextAlign.start,
                          text: LocaleKeys.otpTitle.tr,
                          fontSize: 14.sp,
                          weight: FontWeight.w400,
                          Color: colors.white,
                        ),
                      ),
                    ),

                    10.height,
                    Pinput(
                      length: 4,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      controller: controller.otpController,
                      onChanged: (value) {
                      
                        controller.isForgotPasscodeButtonEnabled(value.length ==
                                4 &&
                            controller.newPasscodeController.text.length == 4);
                      },
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      separatorBuilder: (index) => SizedBox(width: 18.w),
                      defaultPinTheme: PinTheme(
                        height: 55.h,
                        width: Get.width * 0.6 / 4,
                        textStyle: TextStyle(
                          fontSize: 18.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: BoxDecoration(
                          color: colors.transparent,
                          borderRadius: BorderRadius.circular(8.r),
                          border:
                              Border.all(color: colors.white.withOpacity(0.5)),
                        ),
                      ),
                      disabledPinTheme: PinTheme(
                        height: 55.h,
                        width: Get.width * 0.6 / 4,
                        textStyle: TextStyle(
                          fontSize: 18.sp,
                          color: const Color(0xFF595959),
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: BoxDecoration(
                          color: colors.transparent,
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(color: colors.white),
                        ),
                      ),
                      focusedPinTheme: PinTheme(
                        height: 55.h,
                        width: Get.width * 0.6 / 4,
                        decoration: BoxDecoration(
                          color: colors.transparent,
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(color: colors.white),
                        ),
                      ),
                      submittedPinTheme: PinTheme(
                        height: 55.h,
                        width: Get.width * 0.6 / 4,
                        decoration: BoxDecoration(
                          color: colors.transparent,
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(color: colors.white),
                        ),
                      ),
                    ),
                    10.height,
                    Divider(color: colors.white.withOpacity(0.5),indent: 20,endIndent: 25,),
                     10.height,
                    // New Passcode Input Section
                    Padding(
                      padding: EdgeInsets.only(left: 24.w),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: commonWidgets.regularText(
                          textAlign: TextAlign.start,
                          text: LocaleKeys.enterYourNewPasscode.tr,
                          fontSize: 14.sp,
                          weight: FontWeight.w400,
                          Color: colors.white,
                        ),
                      ),
                    ),
                    // commonWidgets.regularText(
                    //   text: "Enter New Passcode",
                    //   fontSize: 14.sp,
                    //   weight: FontWeight.w400,
                    //   Color: colors.white,
                    // ),
                    10.height,
                    Obx(() {
                      return Pinput(
                        length: 4,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        obscureText: controller.isSecure.value,
                        controller: controller.newPasscodeController,
                        onChanged: (value) {
                          controller.isForgotPasscodeButtonEnabled(
                              controller.otpController.text.length == 4 &&
                                  value.length == 4);
                        },
                        obscuringCharacter: "•",
                         keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(4),
    ],
                        separatorBuilder: (index) => SizedBox(width: 18.w),
                        defaultPinTheme: PinTheme(
                          height: 55.h,
                          width: Get.width * 0.6 / 4,
                          textStyle: TextStyle(
                            fontSize: 18.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: BoxDecoration(
                            color: colors.transparent,
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(
                                color: colors.white.withOpacity(0.5)),
                          ),
                        ),
                        disabledPinTheme: PinTheme(
                          height: 55.h,
                          width: Get.width * 0.6 / 4,
                          textStyle: TextStyle(
                            fontSize: 18.sp,
                            color: const Color(0xFF595959),
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: BoxDecoration(
                            color: colors.transparent,
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(color: colors.white),
                          ),
                        ),
                        focusedPinTheme: PinTheme(
                          height: 55.h,
                          width: Get.width * 0.6 / 4,
                          decoration: BoxDecoration(
                            color: colors.transparent,
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(color: colors.white),
                          ),
                        ),
                        submittedPinTheme: PinTheme(
                          height: 55.h,
                          width: Get.width * 0.6 / 4,
                          decoration: BoxDecoration(
                            color: colors.transparent,
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(color: colors.white),
                          ),
                        ),
                      );
                    }),
                    12.height,
                    commonWidgets.regularText(
                      text: LocaleKeys.forgotPasscodeDesc.tr,
                      textAlign: TextAlign.center,
                      fontSize: 12.sp,
                      weight: FontWeight.w400,
                      Color: colors.white,
                    ),
                    24.height,

                    Obx(() {
                      bool isEnabled = controller.isForgotPasscodeButtonEnabled
                          .value;
                      return controller.isResetPasscodeLoading.value
                          ? Container(
                              height: 50.h,
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: colors.white,
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : Opacity(
                              opacity: isEnabled ? 1.0 : 0.3,
                              child: commonWidgets.primaryButton(
                                fontSize: 16.sp,
                                true,
                                onTap: isEnabled
                                    ? () => controller.resetPasscode(context)
                                    : null,
                                eventName: LocaleKeys.resetPasscode.tr,
                              ),
                            );
                    }),
                    12.height,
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
