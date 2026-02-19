import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:thefatmoney/di/di.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../common_widgets.dart';
import '../tracing/user_tracing.dart';
import '../tracing/user_tracing_screens_name.dart';
import 'style_decoration.dart';

SettingsDialog settingsDialog = SettingsDialog();

class SettingsDialog {
  AlertDialog optionsDialog(
      {void Function()? onCloseTap,
      required String title,
      required Function(int index) onSelected,
      required List options,
      required int selectedIndex}) {
    return AlertDialog(
      backgroundColor: colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(horizontal: Get.width * 0.12),
      contentPadding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      content: Container(
        width: Get.width,
        padding: EdgeInsets.only(bottom: 20.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [colors.ScaffoldGradient1, colors.ScaffoldGradient2],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title with close button
            Padding(
              padding: EdgeInsets.only(top: 20.h, left: 20.w, right: 20.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  commonWidgets.semiBoldText(
                    text: title,
                    fontSize: 14.sp,
                    Color: colors.white,
                  ),
                  InkWell(
                    onTap: onCloseTap ?? () => Get.back(),
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 18.sp,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10.h),
            ListView.builder(
              itemCount: options.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (BuildContext context, int index) {
                return InkWell(
                  onTap: () => onSelected(index),
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 25.w, vertical: 3.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            commonWidgets.mediumText(
                              text: options[index],
                              Color: colors.white,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w400,
                            ),
                            if (index == selectedIndex)
                              Icon(Icons.check, color: colors.blueColor),
                          ],
                        ),
                        if (index != options.length - 1)
                          Divider(
                            color: colors.white.withOpacity(0.2),
                            height: 20.h,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  AlertDialog showOnOffDialog({
    required String title,
    String? desc,
    required bool isOn,
    required void Function() onOnTap,
    required void Function() onOffTap,
  }) {
    return AlertDialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      contentPadding: EdgeInsets.zero,
      insetPadding: EdgeInsets.symmetric(horizontal: Get.width * 0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      content: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          gradient: LinearGradient(
            colors: [colors.ScaffoldGradient1, colors.ScaffoldGradient2],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                commonWidgets.semiBoldText(
                  text: title,
                  fontSize: 14.sp,
                  Color: colors.white,
                ),
                GestureDetector(
                  onTap: () {
                    locator<UserTracing>().trace(ScreensTracing.backButton,
                        ScreensTracing.backButton, ScreensTracing.backButton);
                    Get.back();
                  },
                  child: Icon(
                    Icons.close,
                    color: colors.white,
                    size: 18.sp,
                  ),
                ),
              ],
            ),
            if (desc != null) ...[
              SizedBox(height: 8.h),
              commonWidgets.regularText(
                text: desc,
                Color: colors.white,
                fontSize: 12.sp,
              ),
            ],
            SizedBox(height: 25.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                commonWidgets.settingDialogBorderButton(
                  width: 100.h,
                  decoration: BoxDecoration(
                    color: !isOn ? colors.blueColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(8.r),
                    //  border: Border.all(color: colors.white),
                  ),
                  onTap: onOffTap,
                  eventName: "off",
                  textColor: colors.white,
                ),
                commonWidgets.settingDialogBorderButton(
                  width: 100.0,
                  decoration: BoxDecoration(
                    color: isOn ? colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white),
                  ),
                  onTap: onOnTap,
                  eventName: "ON",
                  textColor: Colors.white,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
// Container languageContainer(
//     {required void Function() onCloseTap,
//     required Function(int index) onSelected,
//     required List options,
//     required int selectedIndex}) {
//   return Container(
//       // height: Get.height * 0.225,
//       padding: const EdgeInsets.only(top: 5, bottom: 5, left: 20, right: 20),
//       margin: const EdgeInsets.symmetric(horizontal: 20),
//       decoration: BoxDecoration(
//         color: color.white,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Column(
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               commonWidgets.semiBoldText(
//                   text: "languageSetting".tr,
//                   fontSize: 16.0,
//                   Color: color.blackFont),
//               IconButton(onPressed: onCloseTap, icon: const Icon(Icons.close))
//             ],
//           ),
//           10.height,
//           ListView.builder(
//             itemCount: options.length,
//             shrinkWrap: true,
//             itemBuilder: (BuildContext context, int index) {
//               return SizedBox(
//                 height: 45,
//                 child: InkWell(
//                   onTap: () {
//                     onSelected(index);
//                   },
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           commonWidgets.mediumText(
//                               text: options[index],
//                               Color: color.darkGreyFont,
//                               fontSize: 12.0),
//                           Visibility(
//                               visible: index == selectedIndex,
//                               child: Icon(
//                                 Icons.check,
//                                 color: color.blueColor,
//                               ))
//                         ],
//                       ),
//                       Visibility(
//                         visible: index != options.length - 1,
//                         child: Divider(
//                           color: color.darkGreyFont,
//                           // indent: 10,
//                           // endIndent: 10,
//                           height: 20,
//                         ),
//                       )
//                     ],
//                   ),
//                 ),
//               );
//             },
//           )
//         ],
//       ));
// }

/*
  Container screenStartContainer(
      {required void Function() onCloseTap,
      required Function(int index) onSelected,
      required List options,
      required int selectedIndex}) {
    return Container(
        height: Get.height * 0.225,
        padding: const EdgeInsets.only(top: 5, bottom: 5, left: 20, right: 20),
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: color.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                commonWidgets.semiBoldText(
                    text: "languageSetting".tr,
                    fontSize: 16.0,
                    Color: color.blackFont),
                IconButton(onPressed: onCloseTap, icon: const Icon(Icons.close))
              ],
            ),
            10.height,
            ListView.builder(
              itemCount: options.length,
              shrinkWrap: true,
              itemBuilder: (BuildContext context, int index) {
                return SizedBox(
                  height: 45,
                  child: InkWell(
                    onTap: () {
                      onSelected(index);
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            commonWidgets.mediumText(
                                text: options[index],
                                Color: color.darkGreyFont,
                                fontSize: 12.0),
                            Visibility(
                                visible: index == selectedIndex,
                                child: Icon(
                                  Icons.check,
                                  color: color.blueColor,
                                ))
                          ],
                        ),
                        Visibility(
                          visible: index != options.length - 1,
                          child: Divider(
                            color: color.darkGreyFont,
                            // indent: 10,
                            // endIndent: 10,
                            height: 20,
                          ),
                        )
                      ],
                    ),
                  ),
                );
              },
            )
          ],
        ));
  }

  Container weekStartDateContainer(
      {required void Function() onCloseTap,
      required Function(int index) onSelected,
      required List options,
      required int selectedIndex}) {
    return Container(
        height: Get.height * 0.225,
        padding: const EdgeInsets.only(top: 5, bottom: 5, left: 20, right: 20),
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: color.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                commonWidgets.semiBoldText(
                    text: "languageSetting".tr,
                    fontSize: 16.0,
                    Color: color.blackFont),
                IconButton(onPressed: onCloseTap, icon: const Icon(Icons.close))
              ],
            ),
            10.height,
            ListView.builder(
              itemCount: options.length,
              shrinkWrap: true,
              itemBuilder: (BuildContext context, int index) {
                return SizedBox(
                  height: 45,
                  child: InkWell(
                    onTap: () {
                      onSelected(index);
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            commonWidgets.mediumText(
                                text: options[index],
                                Color: color.darkGreyFont,
                                fontSize: 12.0),
                            Visibility(
                                visible: index == selectedIndex,
                                child: Icon(
                                  Icons.check,
                                  color: color.blueColor,
                                ))
                          ],
                        ),
                        Visibility(
                          visible: index != options.length - 1,
                          child: Divider(
                            color: color.darkGreyFont,
                            // indent: 10,
                            // endIndent: 10,
                            height: 20,
                          ),
                        )
                      ],
                    ),
                  ),
                );
              },
            )
          ],
        ));
  }

  Container incomeExpenseColorContainer(
      {required void Function() onCloseTap,
      required Function(int index) onSelected,
      required List options,
      required int selectedIndex}) {
    return Container(
        height: Get.height * 0.225,
        padding: const EdgeInsets.only(top: 5, bottom: 5, left: 20, right: 20),
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: color.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                commonWidgets.semiBoldText(
                    text: "languageSetting".tr,
                    fontSize: 16.0,
                    Color: color.blackFont),
                IconButton(onPressed: onCloseTap, icon: const Icon(Icons.close))
              ],
            ),
            10.height,
            ListView.builder(
              itemCount: options.length,
              shrinkWrap: true,
              itemBuilder: (BuildContext context, int index) {
                return SizedBox(
                  height: 45,
                  child: InkWell(
                    onTap: () {
                      onSelected(index);
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            commonWidgets.mediumText(
                                text: options[index],
                                Color: color.darkGreyFont,
                                fontSize: 12.0),
                            Visibility(
                                visible: index == selectedIndex,
                                child: Icon(
                                  Icons.check,
                                  color: color.blueColor,
                                ))
                          ],
                        ),
                        Visibility(
                          visible: index != options.length - 1,
                          child: Divider(
                            color: color.darkGreyFont,
                            // indent: 10,
                            // endIndent: 10,
                            height: 20,
                          ),
                        )
                      ],
                    ),
                  ),
                );
              },
            )
          ],
        ));
  }

  Container timeInputContainer(
      {required void Function() onCloseTap,
      required Function(int index) onSelected,
      required List options,
      required int selectedIndex}) {
    return Container(
        height: Get.height * 0.225,
        padding: const EdgeInsets.only(top: 5, bottom: 5, left: 20, right: 20),
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: color.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                commonWidgets.semiBoldText(
                    text: "languageSetting".tr,
                    fontSize: 16.0,
                    Color: color.blackFont),
                IconButton(onPressed: onCloseTap, icon: const Icon(Icons.close))
              ],
            ),
            10.height,
            ListView.builder(
              itemCount: options.length,
              shrinkWrap: true,
              itemBuilder: (BuildContext context, int index) {
                return SizedBox(
                  height: 45,
                  child: InkWell(
                    onTap: () {
                      onSelected(index);
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            commonWidgets.mediumText(
                                text: options[index],
                                Color: color.darkGreyFont,
                                fontSize: 12.0),
                            Visibility(
                                visible: index == selectedIndex,
                                child: Icon(
                                  Icons.check,
                                  color: color.blueColor,
                                ))
                          ],
                        ),
                        Visibility(
                          visible: index != options.length - 1,
                          child: Divider(
                            color: color.darkGreyFont,
                            // indent: 10,
                            // endIndent: 10,
                            height: 20,
                          ),
                        )
                      ],
                    ),
                  ),
                );
              },
            )
          ],
        ));
  } */
