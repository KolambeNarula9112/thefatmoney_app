import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pagepilot/pagepilot.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:thefatmoney/app/modules/Settings/controllers/settings_controller.dart';
import 'package:thefatmoney/app/utils/common_widgets/common_extension.dart';
import 'package:thefatmoney/app/utils/common_widgets/loader.dart';

import '../../../../../di/di.dart';
import '../../../../data/models/users/user_model.dart';
import '../../../../routes/app_pages.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/storage/prefs_key.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../../new_acc_dashboard/controller/acc_bottom_bar_controller.dart';

class TourGuideWidget extends StatelessWidget {
  const TourGuideWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SettingsController>();

    return Obx(() {
      final isExpanded = controller.selectedSettingsIndex.value == 10;

      return Container(
        margin: EdgeInsets.only(bottom: 10.h),
        decoration: BoxDecoration(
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
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  controller.selectedSettingsIndex.value = isExpanded ? 7 : 10;
                },
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 15.h),
                  color: Colors.transparent,
                  child: Row(
                    children: [
                      Image.asset(
                        AssetUrl.tourguide,
                        color: AppTheme.isLightTheme.value
                            ? colors.darkGreyIcon
                            : colors.white,
                        scale: 2.5,
                      ),
                      18.width,
                      commonWidgets.mediumText(
                        text: "tourGuide".tr,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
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
                          size: 20.r,
                          color: AppTheme.isLightTheme.value
                              ? colors.lightGreyColor
                              : colors.white.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (isExpanded)
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 12.w),
                  height: 1,
                  color: Colors.white.withOpacity(0.2),
                ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: isExpanded ? null : 0,
                child: isExpanded
                    ? Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 8.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // GestureDetector(
                            //   onTap: () {
                            //     // TODO: Implement start tour functionality
                            //   },
                            //   child: Padding(
                            //     padding: EdgeInsets.symmetric(vertical: 8.h),
                            //     child: Row(
                            //       mainAxisAlignment:
                            //           MainAxisAlignment.spaceBetween,
                            //       children: [
                            //         commonWidgets.mediumText(
                            //           text: "startTour".tr,
                            //           fontSize: 13.sp,
                            //           fontWeight: FontWeight.w500,
                            //           Color: colors.white,
                            //         ),
                            //         Container(

                            //           width: 24.r,
                            //           height: 24.r,
                            //           padding: EdgeInsets.all(6.r),
                            //           decoration: BoxDecoration(
                            //             color: colors.white,
                            //             shape: BoxShape.circle,
                            //           ),
                            //           child: Icon(
                            //             Icons.play_arrow,
                            //             color: colors.ScaffoldGradient1,
                            //             size: 14.r,
                            //           ),
                            //         ),
                            //       ],
                            //     ),
                            //   ),
                            // ),
                            // Container(
                            //   height: 1,
                            //   color: Colors.white.withOpacity(0.2),
                            // ),
                            GestureDetector(
                              onTap: () {
                                // TODO: Implement reset tours functionality
                              },
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.h),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    commonWidgets.mediumText(
                                      text: "resetAllTours".tr,
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w500,
                                      Color: colors.white,
                                    ),
                                    GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () {
                                        final pagepilotPlugin = Pagepilot();
                                        var currentUserStr =
                                            box.read(PrefsKey.currentUser);
                                        dynamic currentUserJson =
                                            jsonDecode(currentUserStr);
                                        UserModel user =
                                            UserModel.fromJson(currentUserJson);
                                        pagepilotPlugin.resetAllTour(user.id);
                                        customLoader.showLoader();
                                        Future.delayed(
                                          const Duration(seconds: 5),
                                          () {
                                            customLoader.stopLoader();
                                            WidgetsBinding.instance
                                                .addPostFrameCallback((_) {
                                              locator<UserTracing>().trace(
                                                  "",
                                                  ScreensTracing
                                                      .accDashboardScreen.name,
                                                  "Tour Button Tapped");
                                              final controller = Get.find<
                                                  AccBottomBarController>();
                                              controller.changeSelectedIndex(5);
                                              Get.offAllNamed(
                                                  Routes.NEW_BOTTOM_BAR);
                                            });
                                          },
                                        );
                                      },
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          commonWidgets.mediumText(
                                            text: "reset".tr,
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w500,
                                            Color: colors.blueColor,
                                          ),
                                          SizedBox(width: 4.w),
                                          Icon(Icons.refresh,
                                              color: colors.blueColor,
                                              size: 16.r),
                                        ],
                                      ),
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
