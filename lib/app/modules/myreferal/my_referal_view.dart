import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/app/modules/Settings/controllers/settings_controller.dart';
import 'package:thefatmoney/app/modules/myreferal/invite_view.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';
import 'package:thefatmoney/app/theme/app_theme.dart';
import 'package:thefatmoney/app/utils/common_widgets.dart';

import '../../../di/di.dart';
import '../../utils/tracing/user_tracing.dart';
import '../../utils/tracing/user_tracing_screens_name.dart';

class MyReferralView extends StatefulWidget {
  const MyReferralView({super.key});

  @override
  State<MyReferralView> createState() => _MyReferralViewState();
}

class _MyReferralViewState extends State<MyReferralView> {
  late final SettingsController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<SettingsController>();
    controller.loadReferrals();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: commonWidgets.settingAppbar(
        title: "myReferral".tr,
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: AppTheme.updatedTheme,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
                child: Obx(() => controller.referralLoading.value
                    ? Center(
                        child: CircularProgressIndicator(
                          color: colors.blueColor,
                        ),
                      )
                    : controller.errorMessage.value != null
                        ? Center(
                            child: Padding(
                              padding: EdgeInsets.all(12.r),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    color: colors.white,
                                    size: 48.sp,
                                  ),
                                  SizedBox(height: 16.h),
                                  Text(
                                    controller.errorMessage.value!,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: colors.white,
                                      fontSize: 14.sp,
                                    ),
                                  ),
                                  SizedBox(height: 16.h),
                                  ElevatedButton(
                                    onPressed: controller.loadReferrals,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: colors.buttonGradient1,
                                    ),
                                    child: Text("retry".tr),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : controller.referrals.isEmpty
                            ? commonWidgets.noDataWidget(
                                height: 500,
                                message: "noReferralFound".tr,
                              )
                            : RefreshIndicator(
                                onRefresh: controller.loadReferrals,
                                child: Column(
                                  children: [
                                    Container(
                                      margin: EdgeInsets.symmetric(
                                          horizontal: 16.w, vertical: 8.h),
                                      padding: EdgeInsets.all(12.r),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 3,
                                            child: Text(
                                              "name".tr,
                                              textAlign: TextAlign.left,
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w600,
                                                color: colors.white
                                                    .withOpacity(0.6),
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 24.w),
                                          Expanded(
                                            flex: 3,
                                            child: Text(
                                              "refCode".tr,
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w600,
                                                color: colors.white
                                                    .withOpacity(0.6),
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 24.w),
                                          Expanded(
                                            flex: 4,
                                            child: Text(
                                              "phone".tr,
                                              textAlign: TextAlign.right,
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w600,
                                                color: colors.white
                                                    .withOpacity(0.6),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Data rows - no headers repeated
                                    Expanded(
                                      child: ListView.builder(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 16.w),
                                        itemCount: controller.referrals.length,
                                        itemBuilder: (context, index) {
                                          final referral =
                                              controller.referrals[index];
                                          return Column(
                                            children: [
                                              Container(
                                                margin: EdgeInsets.only(
                                                    bottom: 4.h),
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 16.r,
                                                    vertical: 8.h),
                                                child: Row(
                                                  children: [
                                                    // Name value left aligned
                                                    Expanded(
                                                      flex: 3,
                                                      child: Text(
                                                        (referral['fullName'] ??
                                                                'N/A')
                                                            .toString(),
                                                        textAlign:
                                                            TextAlign.left,
                                                        style: TextStyle(
                                                          fontSize: 13.sp,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: colors.white,
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 24.w),

                                                    // Referral Code value center aligned
                                                    Expanded(
                                                      flex: 3,
                                                      child: Text(
                                                        (referral['referralCode'] ??
                                                                '')
                                                            .toString(),
                                                        textAlign:
                                                            TextAlign.center,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          fontSize: 13.sp,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: colors.white,
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 24.w),

                                                    // Phone value right aligned
                                                    Expanded(
                                                      flex: 4,
                                                      child: Text(
                                                        (referral['phoneNumber'] ??
                                                                'N/A')
                                                            .toString(),
                                                        textAlign:
                                                            TextAlign.right,
                                                        style: TextStyle(
                                                          fontSize: 13.sp,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: colors.white,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              // Add divider between items (except for the last item)
                                              if (index <
                                                  controller.referrals.length -
                                                      1)
                                                Padding(
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: 20.w),
                                                  child: Divider(
                                                    color: colors.white
                                                        .withOpacity(0.2),
                                                    thickness: 1,
                                                    height: 8.h,
                                                  ),
                                                ),
                                            ],
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ))),
            Padding(
              padding: EdgeInsets.all(16.r),
              child: SizedBox(
                width: double.infinity,
                height: 50.h,
                child: ElevatedButton(
                  onPressed: () {
                    locator<UserTracing>().trace(ScreensTracing.backButton,
                        ScreensTracing.backButton, ScreensTracing.backButton);
                    Get.back();
                  },
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          colors.buttonGradient1,
                          colors.buttonGradient2,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      child: Text(
                        "referNow".tr,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
