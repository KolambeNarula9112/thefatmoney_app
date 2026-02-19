import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/accounting_controller.dart';

import '../../../../../di/di.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/constant/padding_side.dart';
import '../../../../utils/constant/settings_enums.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../../accounting/controllers/new_transaction_controller.dart';
import '../../controllers/settings_controller.dart';

class OtherSettings extends StatefulWidget {
  const OtherSettings({super.key});

  @override
  State<OtherSettings> createState() => _OtherSettings();
}

class _OtherSettings extends State<OtherSettings> {
  final SettingsController controller = Get.find<SettingsController>();
  final NewTransactionController transactionController =
      Get.find<NewTransactionController>();
  final AccountingController accountingController =
      Get.find<AccountingController>();
  bool toggleValue = false;

  @override
  void initState() {
    super.initState();
    controller.settingsData.containsKey("otherSettings")
        ? controller.timeInputIndex.value =
            controller.settingsData["otherSettings"]["timeInput"] == "Asc"
                ? 1
                : 0
        : controller.timeInputIndex.value = 0;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isExpanded = controller.selectedSettingsIndex.value == 3;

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
              /// Header (Other Settings)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  locator<UserTracing>().trace(
                      "",
                      ScreensTracing.otherSettingsScreen.name,
                      ScreensTracing
                          .otherSettingsScreen.action.otherSettingScreenButton);
                  controller.selectedSettingsIndex.value = isExpanded ? 7 : 3;
                },
                child: Container(
                  height: 50.h,
                  padding: EdgeInsets.symmetric(
                    horizontal: Get.width * commonSize.paddingWidth,
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        AssetUrl.otherSetting,
                        color: AppTheme.isLightTheme.value
                            ? colors.darkGreyIcon
                            : colors.white,
                        scale: 3.5,
                      ),
                      10.width,
                      commonWidgets.mediumText(
                        text: "otherSetting".tr,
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

              /// Other Settings - Expanded Content
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: isExpanded ? null : 0,
                child: isExpanded
                    ? Container(
                        padding: EdgeInsets.all(6),
                        child: Column(
                          children: [
                            for (int i = 0;
                                i < controller.otherSettingsList.length;
                                i++)
                              InkWell(
                                splashColor: colors.transparent,
                                focusColor: colors.transparent,
                                highlightColor: colors.transparent,
                                hoverColor: colors.transparent,
                                onTap: () {
                                  if (i == 0) {
                                    locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.otherSettingsScreen.name,
                                        ScreensTracing.otherSettingsScreen
                                            .action.timeInputButton);
                                    controller.timeInputIndex.value =
                                        controller.timeInputIndex.value == 0
                                            ? 1
                                            : 0;

                                    controller.testJsomMethod(
                                        flag: SettingsEnums.otherSettings,
                                        index: i,
                                        newTransactionController:
                                            transactionController,
                                        accountingController:
                                            accountingController);
                                  } else if (i == 1) {
                                    locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.otherSettingsScreen.name,
                                        ScreensTracing.otherSettingsScreen
                                            .action.autoCompleteButton);
                                    controller.isAutoCompleteOn.value =
                                        !controller.isAutoCompleteOn.value;

                                    controller.testJsomMethod(
                                        flag: SettingsEnums.otherSettings,
                                        index: i,
                                        newTransactionController:
                                            transactionController,
                                        accountingController:
                                            accountingController);
                                  }
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    border:
                                        (controller.otherSettingsList.length -
                                                    1) !=
                                                i
                                            ? Border(
                                                bottom: BorderSide(
                                                    color: Colors.white
                                                        .withOpacity(0.2),
                                                    width: 0.5),
                                              )
                                            : Border(),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(left: 20.w),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            // Title text
                                            commonWidgets.mediumText(
                                              text: controller
                                                  .otherSettingsList[i].tr,
                                              Color: AppTheme.isLightTheme.value
                                                  ? colors.darkGreyIcon
                                                  : colors.white,
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w500,
                                            ),

                                            SizedBox(width: 8.w),

                                            Expanded(
                                              child: Obx(() {
                                                String displayText = "";
                                                bool toggleValue = false;

                                                // Time Input
                                                if (controller
                                                        .otherSettingsList[i] ==
                                                    "timeInput") {
                                                  toggleValue = controller
                                                          .timeInputIndex
                                                          .value ==
                                                      1;

                                                  displayText = toggleValue
                                                      ? "asc".tr
                                                      : "desc".tr;
                                                }

                                                // Autocomplete
                                                else if (controller
                                                        .otherSettingsList[i] ==
                                                    "autoComplete") {
                                                  toggleValue = controller
                                                      .isAutoCompleteOn.value;
                                                  displayText = toggleValue
                                                      ? "on".tr
                                                      : "off".tr;
                                                }

                                                return Row(
                                                  children: [
                                                    commonWidgets.mediumText(
                                                      text: displayText,
                                                      Color: colors
                                                          .buttonGradient2,
                                                      fontSize: 12.sp,
                                                    ),
                                                    const Spacer(),
                                                    Transform.scale(
                                                      scale: 0.8,
                                                      child: Switch(
                                                        value: toggleValue,
                                                        onChanged: (value) {
                                                          if (i == 0) {
                                                            controller
                                                                    .timeInputIndex
                                                                    .value =
                                                                value ? 1 : 0;
                                                          } else if (i == 1) {
                                                            controller
                                                                .isAutoCompleteOn
                                                                .value = value;
                                                          }
                                                          controller.testJsomMethod(
                                                              flag: SettingsEnums
                                                                  .otherSettings,
                                                              index: i,
                                                              newTransactionController:
                                                                  transactionController,
                                                              accountingController:
                                                                  accountingController);
                                                        },
                                                        activeColor:
                                                            colors.white,
                                                        inactiveThumbColor:
                                                            colors.white,
                                                        inactiveTrackColor:
                                                            colors.white
                                                                .withOpacity(
                                                                    0.15),
                                                        activeTrackColor: colors
                                                            .buttonGradient2,
                                                        trackOutlineColor:
                                                            WidgetStateProperty
                                                                .all(Colors
                                                                    .transparent),
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              }),
                                            )
                                          ],
                                        ),
                                      )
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
