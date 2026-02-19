import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:pinput/pinput.dart';
import '../../../core/constants/asset_url.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../controllers/passcode_controller.dart';

class PasscodeView extends StatefulWidget {
  const PasscodeView({super.key});

  @override
  State<PasscodeView> createState() => _PasscodeViewState();
}

class _PasscodeViewState extends State<PasscodeView> {
  final controller = Get.put(PasscodeController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: AppTheme.getBackgroundDecoration(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                AssetUrl.whiteTextLogo,
                scale: 2.5,
              ),
              32.height,
              Padding(
                padding: EdgeInsets.only(left: 23.w, right: 30.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    commonWidgets.regularText(
                      text: "enterYourPasscode".tr,
                      fontSize: 16.sp,
                      weight: FontWeight.w500,
                      Color: colors.white,
                    ),
                    Spacer(),
                    Obx(() {
                      final isHidden = controller.isSecure.value;
                      return GestureDetector(
                        onTap: () {
                          controller.isSecure.value = !isHidden;
                        },
                        child: Icon(
                          isHidden
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: isHidden
                              ? colors.white.withOpacity(0.5)
                              : colors.white,
                          size: 20.r,
                        ),
                      );
                    }),
                  ],
                ),
              ),
              15.height,
            Obx(() {
  return Pinput(
    length: 4,
    crossAxisAlignment: CrossAxisAlignment.center,
    obscureText: controller.isSecure.value,
    controller: controller.passcode,
    obscuringCharacter: "•",
    separatorBuilder: (index) => SizedBox(width: 18.w),
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly, 
      LengthLimitingTextInputFormatter(4),
    ],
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
        border: Border.all(color: colors.white.withOpacity(0.5)),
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
                text: "passcodeDesc".tr,
                textAlign: TextAlign.center,
                fontSize: 12.sp,
                weight: FontWeight.w400,
                Color: colors.white,
              ),
              24.height,
              Obx(() {
                final isButtonEnabled =
                    controller.isContinueButtonEnabled.value &&
                        !controller.isLoading.value;

                return Opacity(
                  opacity: isButtonEnabled ? 1.0 : 0.1,
                  child: IgnorePointer(
                    ignoring: !isButtonEnabled,
                    child: commonWidgets.primaryButton(
                      fontSize: 16.sp,
                      true,
                      onTap: () => controller.verifyPin(context),
                      eventName: "continueButton".tr,
                    ),
                  ),
                );
              }),
              12.height,
              Obx(() {
                return GestureDetector(
                  onTap: controller.isForgotPasscodeLoading.value
                      ? null
                      : () => controller.sendForgotPasscodeOtp(context),
                  child: Center(
                    child: controller.isForgotPasscodeLoading.value
                        ? SizedBox(
                            height: 20.h,
                            width: 20.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  colors.registerButtonColor),
                            ),
                          )
                        : commonWidgets.regularText(
                            fontSize: 16.sp,
                            weight: FontWeight.w500,
                            text: "forgotPasscode".tr,
                            Color: colors.registerButtonColor,
                          ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
