import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:thefatmoney/app/modules/trading/views/search_stock_screen.dart';
import 'package:thefatmoney/app/utils/common_widgets/common_extension.dart';

import '../../../../../di/di.dart';
import '../../../../core/constants/asset_url.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/common_widgets/loader.dart';
import '../../../../utils/constant/padding_side.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../controllers/settings_controller.dart';
import '../change_passcode_view.dart';
import '../set_passcode_view.dart';
import '../turn_off_passcode_view.dart';

class PasscodeSettings extends StatefulWidget {
  const PasscodeSettings({super.key});

  @override
  State<PasscodeSettings> createState() => _PasscodeSettings();
}

class _PasscodeSettings extends State<PasscodeSettings> {
  final SettingsController controller = Get.find<SettingsController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isExpanded = controller.selectedSettingsIndex.value == 4;

      return Container(
        margin: EdgeInsets.only(bottom: 10.h),
        decoration: BoxDecoration(
          // border: GradientBoxBorder(
          //   gradient: LinearGradient(
          //     begin: Alignment.centerLeft,
          //     end: Alignment.centerRight,
          //     colors: [
          //      // isExpanded ? colors.unSelected : colors.settingsGradientColor1,
          //       colors.settingsGradientColor1,
          //       colors.settingsGradientColor2,
          //       colors.settingsGradientColor3,
          //       colors.settingsGradientColor4,
          //       colors.settingsGradientColor5,
          //       colors.settingsGradientColor6,
          //     ],
          //   ),
          //   width: 1.2.w,
          // ),
          borderRadius: BorderRadius.circular(8.r),
          color: isExpanded ? null : colors.blueColor.withOpacity(0.2),
          gradient: isExpanded
              ? LinearGradient(
                  colors: [colors.ScaffoldGradient1, colors.ScaffoldGradient2],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                )
              : null,
        ),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: colors.settingsGradientColor1,
                width: 2.w,
              ),
            ),
            borderRadius: BorderRadius.circular(6.r),
          ),
          child: Column(
            children: [
              /// Header (Passcode Settings)
              InkWell(
                focusColor: colors.transparent,
                hoverColor: colors.transparent,
                highlightColor: colors.transparent,
                splashColor: colors.transparent,
                onTap: () {
                  controller.selectedSettingsIndex.value = isExpanded ? 7 : 4;
                },
                child: Container(
                  height: 50.h,
                  padding: EdgeInsets.symmetric(
                    horizontal: Get.width * commonSize.paddingWidth,
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        AssetUrl.passcode,
                        color: AppTheme.isLightTheme.value
                            ? colors.darkGreyIcon
                            : colors.white,
                        scale: 3.5,
                      ),
                      10.width,
                      commonWidgets.mediumText(
                        text: "passcode".tr,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                        Color: AppTheme.isLightTheme.value
                            ? colors.darkGreyIcon
                            : colors.white,
                      ),
                      const Spacer(),
                      AnimatedRotation(
                        duration: const Duration(milliseconds: 200),
                        turns: isExpanded ? 0.5 : 0,
                        child: Icon(
                          Icons.keyboard_arrow_down_outlined,
                          size: 24.r,
                          color: AppTheme.isLightTheme.value
                              ? colors.lightGreyColor
                              : colors.white.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              /// Divider
              if (isExpanded)
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 16.w),
                  height: 1,
                  color: Colors.white.withOpacity(0.2),
                ),

              /// Passcode Settings - Expanded Content
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: isExpanded ? null : 0,
                child: isExpanded
                    ? Container(
                        padding: EdgeInsets.all(6.r),
                        child: Column(
                          children: [
                            // Toggle Row
                            Container(
                              height: 50.h,
                              padding: EdgeInsets.symmetric(
                                horizontal: Get.width * 0.02,
                              ),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: Colors.white.withOpacity(0.2),
                                    width: 0.5,
                                  ),
                                ),
                              ),
                              child: Obx(() {
                                return Padding(
                                  padding: EdgeInsets.only(left: 15.w),
                                  child: Row(
                                    children: [
                                      commonWidgets.mediumText(
                                        text: controller
                                            .passcodeSettingsList[0].tr,
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w500,
                                        Color: AppTheme.isLightTheme.value
                                            ? colors.darkGreyIcon
                                            : colors.white,
                                      ),
                                      SizedBox(width: 10.w),
                                      //const Spacer(),
                                      Text(
                                        controller.isPasscodeOn.value
                                            ? "on".tr
                                            : "off".tr,
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w500,
                                          color: AppTheme.isLightTheme.value
                                              ? colors.darkGreyIcon
                                              : colors.buttonGradient2,
                                        ),
                                      ),

                                      Spacer(),
                                      Transform.scale(
                                        scale: 0.8,
                                        child: Switch(
                                            value:
                                                controller.isPasscodeOn.value,
                                            activeColor: colors.white,
                                            inactiveThumbColor: colors.white,
                                            inactiveTrackColor:
                                                colors.white.withOpacity(0.15),
                                            activeTrackColor:
                                                colors.buttonGradient2,
                                            trackOutlineColor:
                                                WidgetStateProperty.all(
                                                    Colors.transparent),
                                            onChanged: (value) async {
                                              // print(
                                              //     "Passcode toggle triggered: $value");

                                              try {
                                                if (value) {
                                                  locator<UserTracing>().trace(
                                                      "",
                                                      ScreensTracing.setPasscodeScreen,
                                                      "Set Passcode Button Tapped");
                                                  final result = await Get.to(() =>
                                                      const SetPasscodeView());
                                                  if (result == true) {
                                                    controller.isPasscodeOn
                                                        .value = true;
                                                    bool updateSuccess =
                                                        await controller
                                                            .updatePasscodeSettings();
                                                    if (!updateSuccess) {
                                                      controller.isPasscodeOn
                                                          .value = false;
                                                      customLoader.showError(
                                                          error:
                                                              "Failed to save passcode settings");
                                                    } else {
                                                      print(
                                                          "Passcode enabled successfully");
                                                    }
                                                  } else {
                                                    // User cancelled or failed to set passcode
                                                    controller.isPasscodeOn
                                                        .value = false;
                                                    print(
                                                        "Passcode setup cancelled");
                                                  }
                                                } else {
                                                  locator<UserTracing>().trace(
                                                      "",
                                                     ScreensTracing.turnOffPasscodeScreen,
                                                      "Turn Off Passcode Button Tapped");
                                                  // User wants to turn OFF passcode
                                                  final result = await Get.to(() =>
                                                      const TurnOffPasscodeView());
                                                  if (result == true) {
                                                    // Passcode was successfully turned off
                                                    controller.isPasscodeOn
                                                        .value = false;
                                                    bool updateSuccess =
                                                        await controller
                                                            .updatePasscodeSettings();
                                                    if (!updateSuccess) {
                                                      controller.isPasscodeOn
                                                          .value = true;
                                                      // customLoader.showError(
                                                      //     error:
                                                      //         "Failed to save passcode settings");
                                                    } else {
                                                      // print(
                                                      //     "Passcode disabled successfully");
                                                    }
                                                  } else {
                                                    controller.isPasscodeOn
                                                        .value = true;
                                                    // print(
                                                    //     "Passcode disable cancelled");
                                                  }
                                                }
                                              } catch (e) {
                                                controller.isPasscodeOn.value =
                                                    !value;
                                                debugPrint(
                                                    'Something went wrong: $e');
                                              }
                                            }),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ),

                            // Change Passcode Row
                            Container(
                              height: 50.h,
                              padding: EdgeInsets.symmetric(
                                horizontal: Get.width * commonSize.paddingWidth,
                              ),
                              child: InkWell(
                                onTap: () {
                                  if (controller.isPasscodeOn.value) {
                                    controller.passcode.text = "";
                                    controller.newPasscode.text = "";
                                    controller.confirmPasscode.text = "";
                                    locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.changePasscodeScreen,
                                        "Change Passcode Button Tapped");
                                    Get.to(() => ChangePasscodeView());
                                  } else {
                                    controller.debouncer(() async {
                                      commonWidgets.showCustomToast(
                                        context,
                                        message: "pleaseTurnOnPasscode".tr,
                                        icon: Icon(Icons.close,
                                            color: colors.white),
                                        iconBackgroundColor: colors.redColor,
                                        backgroundColor:
                                            colors.errorMessageColor,
                                        duration: Duration(seconds: 4),
                                      );
                                    });
                                  }
                                  ;
                                },
                                child: Row(
                                  children: [
                                    commonWidgets.mediumText(
                                      text:
                                          controller.passcodeSettingsList[1].tr,
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w500,
                                      Color: controller.isPasscodeOn.value
                                          ? (AppTheme.isLightTheme.value
                                              ? colors.darkGreyIcon
                                              : colors.white)
                                          : Colors.white,
                                    ),
                                    const Spacer(),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      size: 12.sp,
                                      color: AppTheme.isLightTheme.value
                                          ? colors.lightGreyColor
                                          : colors.mediumBlue,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    });
  }
}
