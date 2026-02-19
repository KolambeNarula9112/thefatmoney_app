import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';

import '../../../../../di/di.dart';
import '../../../../core/constants/asset_url.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/constant/padding_side.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../controllers/settings_controller.dart';

class LanguageSettings extends StatefulWidget {
  const LanguageSettings({super.key});

  @override
  State<LanguageSettings> createState() => _LanguageSettingsState();
}

class _LanguageSettingsState extends State<LanguageSettings> {
  final SettingsController controller = Get.find<SettingsController>();
  bool englishSelected = false;
  bool hindiSelected = false;

  @override
  void initState() {
    super.initState();
    controller.initializeUserLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isExpanded = controller.selectedSettingsIndex.value == 9;

      return Container(
        margin: EdgeInsets.only(bottom: 10.h),
        decoration: BoxDecoration(
          // border: Border(
          //   left: isExpanded
          //       ? BorderSide(
          //           color: colors.settingLeftborder,
          //           width: 3.w,
          //         )
          //       : BorderSide(
          //           color: colors.mediumBlue,
          //           width: 3.w,
          //         ),
          // ),
          // border: GradientBoxBorder(
          //   gradient: LinearGradient(
          //     begin: Alignment.centerLeft,
          //     end: Alignment.centerRight,
          //     colors: [
          //   //    isExpanded ? colors.unSelected : colors.settingsGradientColor1,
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
                      ScreensTracing.languageSettingsScreen.name,
                      ScreensTracing
                          .languageSettingsScreen.action.languageScreenButton);
                  controller.selectedSettingsIndex.value = isExpanded ? 7 : 9;
                },
                child: Container(
                  height: 50.h,
                  padding: EdgeInsets.symmetric(
                    horizontal: Get.width * commonSize.paddingWidth,
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        AssetUrl.language_icon,
                        color: AppTheme.isLightTheme.value
                            ? colors.darkGreyIcon
                            : colors.white,
                        scale: 3.5,
                      ),
                      10.width,
                      commonWidgets.mediumText(
                        text: "languageSetting".tr,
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
                            InkWell(
                              splashColor: colors.transparent,
                              focusColor: colors.transparent,
                              highlightColor: colors.transparent,
                              hoverColor: colors.transparent,
                              onTap: () {
                                locator<UserTracing>().trace(
                                    "",
                                    ScreensTracing.languageSettingsScreen.name,
                                    ScreensTracing.languageSettingsScreen.action
                                        .languageTapped,
                                    params: {"language": "en"});
                                controller.selectedLanguage.value = "en";
                                controller.selectedLanguage.refresh();
                                controller.updateLanguageApiCall(
                                    language: "en");
                              },
                              child: Container(
                                padding:
                                    EdgeInsets.symmetric(horizontal: 8.0.sp),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                        color: Colors.white.withOpacity(0.2),
                                        width: 0.5),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(left: 20.w),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          // Title text
                                          commonWidgets.mediumText(
                                            text: "English",
                                            Color: AppTheme.isLightTheme.value
                                                ? colors.darkGreyIcon
                                                : colors.white,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w500,
                                          ),

                                          // Obx(() =>
                                          //     controller.selectedLanguage.value ==
                                          //             "english"
                                          //         ? Icon(
                                          //             Icons.check,
                                          //             color: Colors.white,
                                          //             size: 20.0.sp,
                                          //           )
                                          //         : SizedBox())
                                          Obx(
                                            () => Transform.scale(
                                              scale: 1.0,
                                              child: Radio<String>(
                                                value: "en",
                                                groupValue: controller
                                                    .selectedLanguage.value,
                                                onChanged: (value) {
                                                  if (value != null) {
                                                    controller.selectedLanguage
                                                        .value = value;
                                                    controller.selectedLanguage
                                                        .refresh();
                                                    controller
                                                        .updateLanguageApiCall(
                                                            language: value);
                                                  }
                                                },
                                                activeColor:
                                                    colors.buttonGradient2,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                            InkWell(
                              splashColor: colors.transparent,
                              focusColor: colors.transparent,
                              highlightColor: colors.transparent,
                              hoverColor: colors.transparent,
                              onTap: () {
                                locator<UserTracing>().trace(
                                    "",
                                    ScreensTracing.languageSettingsScreen.name,
                                    ScreensTracing.languageSettingsScreen.action
                                        .languageTapped,
                                    params: {"language": "hi"});
                                controller.selectedLanguage.value = "hi";
                                controller.selectedLanguage.refresh();
                                controller.updateLanguageApiCall(
                                    language: "hi");
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                        color: Colors.white.withOpacity(0.2),
                                        width: 0.5),
                                  ),
                                ),
                                padding:
                                    EdgeInsets.symmetric(horizontal: 8.0.sp),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(left: 20.w),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          // Title text
                                          commonWidgets.mediumText(
                                            text: "Hindi",
                                            Color: AppTheme.isLightTheme.value
                                                ? colors.darkGreyIcon
                                                : colors.white,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w500,
                                          ),

                                          // Obx(() =>
                                          //     controller.selectedLanguage.value ==
                                          //             "hindi"
                                          //         ? Icon(
                                          //             Icons.check,
                                          //             color: Colors.white,
                                          //             size: 20.0.sp,
                                          //           )
                                          //         : SizedBox())
                                          Obx(
                                            () => Transform.scale(
                                              scale: 1.0,
                                              child: Radio<String>(
                                                value: "hi",
                                                groupValue: controller
                                                    .selectedLanguage.value,
                                                onChanged: (value) {
                                                  if (value != null) {
                                                    controller.selectedLanguage
                                                        .value = value;
                                                    controller.selectedLanguage
                                                        .refresh();
                                                    controller
                                                        .updateLanguageApiCall(
                                                            language: value);
                                                  }
                                                },
                                                activeColor:
                                                    colors.buttonGradient2,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                            InkWell(
                              splashColor: colors.transparent,
                              focusColor: colors.transparent,
                              highlightColor: colors.transparent,
                              hoverColor: colors.transparent,
                              onTap: () {
                                locator<UserTracing>().trace(
                                    "",
                                    ScreensTracing.languageSettingsScreen.name,
                                    ScreensTracing.languageSettingsScreen.action
                                        .languageTapped,
                                    params: {"language": "bn"});
                                controller.selectedLanguage.value = "bn";
                                controller.selectedLanguage.refresh();
                                controller.updateLanguageApiCall(
                                    language: "bn");
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                        color: Colors.white.withOpacity(0.2),
                                        width: 0.5),
                                  ),
                                ),
                                padding:
                                    EdgeInsets.symmetric(horizontal: 8.0.sp),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(left: 20.w),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          // Title text
                                          commonWidgets.mediumText(
                                            text: "Bengali",
                                            Color: AppTheme.isLightTheme.value
                                                ? colors.darkGreyIcon
                                                : colors.white,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w500,
                                          ),

                                          // Obx(() =>
                                          //     controller.selectedLanguage.value ==
                                          //             'bengali'
                                          //         ? Icon(
                                          //             Icons.check,
                                          //             color: Colors.white,
                                          //             size: 20.0.sp,
                                          //           )
                                          //         : SizedBox())
                                          Obx(
                                            () => Transform.scale(
                                              scale: 1.0,
                                              child: Radio<String>(
                                                value: "bn",
                                                groupValue: controller
                                                    .selectedLanguage.value,
                                                onChanged: (value) {
                                                  if (value != null) {
                                                    controller.selectedLanguage
                                                        .value = value;
                                                    controller.selectedLanguage
                                                        .refresh();
                                                    controller
                                                        .updateLanguageApiCall(
                                                            language: value);
                                                  }
                                                },
                                                activeColor:
                                                    colors.buttonGradient2,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                            InkWell(
                              splashColor: colors.transparent,
                              focusColor: colors.transparent,
                              highlightColor: colors.transparent,
                              hoverColor: colors.transparent,
                              onTap: () {
                                locator<UserTracing>().trace(
                                    "",
                                    ScreensTracing.languageSettingsScreen.name,
                                    ScreensTracing.languageSettingsScreen.action
                                        .languageTapped,
                                    params: {"language": "gj"});
                                controller.selectedLanguage.value = "gj";
                                controller.selectedLanguage.refresh();
                                controller.updateLanguageApiCall(
                                    language: "gj");
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                        color: Colors.white.withOpacity(0.2),
                                        width: 0.5),
                                  ),
                                ),
                                padding:
                                    EdgeInsets.symmetric(horizontal: 8.0.sp),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(left: 20.w),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          // Title text
                                          commonWidgets.mediumText(
                                            text: "Gujarati",
                                            Color: AppTheme.isLightTheme.value
                                                ? colors.darkGreyIcon
                                                : colors.white,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w500,
                                          ),

                                          // Obx(() =>
                                          //     controller.selectedLanguage.value ==
                                          //             "gujrati"
                                          //         ? Icon(
                                          //             Icons.check,
                                          //             color: Colors.white,
                                          //             size: 20.0.sp,
                                          //           )
                                          //         : SizedBox())
                                          Obx(
                                            () => Transform.scale(
                                              scale: 1.0,
                                              child: Radio<String>(
                                                value: "gj",
                                                groupValue: controller
                                                    .selectedLanguage.value,
                                                onChanged: (value) {
                                                  if (value != null) {
                                                    controller.selectedLanguage
                                                        .value = value;
                                                    controller.selectedLanguage
                                                        .refresh();
                                                    controller
                                                        .updateLanguageApiCall(
                                                            language: value);
                                                  }
                                                },
                                                activeColor:
                                                    colors.buttonGradient2,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                            InkWell(
                              splashColor: colors.transparent,
                              focusColor: colors.transparent,
                              highlightColor: colors.transparent,
                              hoverColor: colors.transparent,
                              onTap: () {
                                locator<UserTracing>().trace(
                                    "",
                                    ScreensTracing.languageSettingsScreen.name,
                                    ScreensTracing.languageSettingsScreen.action
                                        .languageTapped,
                                    params: {"language": "te"});
                                controller.selectedLanguage.value = "te";
                                controller.selectedLanguage.refresh();
                                controller.updateLanguageApiCall(
                                    language: "te");
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                        color: Colors.white.withOpacity(0.2),
                                        width: 0.5),
                                  ),
                                ),
                                padding:
                                    EdgeInsets.symmetric(horizontal: 8.0.sp),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(left: 20.w),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          // Title text
                                          commonWidgets.mediumText(
                                            text: "Telugu",
                                            Color: AppTheme.isLightTheme.value
                                                ? colors.darkGreyIcon
                                                : colors.white,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          // Obx(() =>
                                          //     controller.selectedLanguage.value ==
                                          //             "telgu"
                                          //         ? Icon(
                                          //             Icons.check,
                                          //             color: Colors.white,
                                          //             size: 20.0.sp,
                                          //           )
                                          //         : SizedBox()),
                                          Obx(
                                            () => Transform.scale(
                                              scale: 1.0,
                                              child: Radio<String>(
                                                value: "te",
                                                groupValue: controller
                                                    .selectedLanguage.value,
                                                onChanged: (value) {
                                                  if (value != null) {
                                                    controller.selectedLanguage
                                                        .value = value;
                                                    controller.selectedLanguage
                                                        .refresh();
                                                    controller
                                                        .updateLanguageApiCall(
                                                            language: value);
                                                  }
                                                },
                                                activeColor:
                                                    colors.buttonGradient2,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                            InkWell(
                              splashColor: colors.transparent,
                              focusColor: colors.transparent,
                              highlightColor: colors.transparent,
                              hoverColor: colors.transparent,
                              onTap: () {
                                locator<UserTracing>().trace(
                                    "",
                                    ScreensTracing.languageSettingsScreen.name,
                                    ScreensTracing.languageSettingsScreen.action
                                        .languageTapped,
                                    params: {"language": "mr"});
                                controller.selectedLanguage.value = "mr";
                                controller.selectedLanguage.refresh();
                                controller.updateLanguageApiCall(
                                    language: "mr");
                              },
                              child: Container(
                                padding:
                                    EdgeInsets.symmetric(horizontal: 8.0.sp),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(left: 20.w),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          // Title text
                                          commonWidgets.mediumText(
                                            text: "Marathi",
                                            Color: AppTheme.isLightTheme.value
                                                ? colors.darkGreyIcon
                                                : colors.white,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w500,
                                          ),

                                          // controller.selectedLanguage.value ==
                                          //         "maratha"
                                          //     ? Icon(
                                          //         Icons.check,
                                          //         color: Colors.white,
                                          //         size: 20.0.sp,
                                          //       )
                                          //     : SizedBox()
                                          Obx(
                                            () => Transform.scale(
                                              scale: 1.0,
                                              child: Radio<String>(
                                                value: "mr",
                                                groupValue: controller
                                                    .selectedLanguage.value,
                                                onChanged: (value) {
                                                  if (value != null) {
                                                    controller.selectedLanguage
                                                        .value = value;
                                                    controller.selectedLanguage
                                                        .refresh();
                                                    controller
                                                        .updateLanguageApiCall(
                                                            language: value);
                                                  }
                                                },
                                                activeColor:
                                                    colors.buttonGradient2,
                                              ),
                                            ),
                                          ),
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
