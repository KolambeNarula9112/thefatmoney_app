import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../di/di.dart';
import '../../../core/constants/asset_url.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../auth/view/auth_view.dart';

class GetStarted extends StatelessWidget {
  const GetStarted({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: AppTheme.getBackgroundDecoration(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            Center(
              child: Image.asset(
                !AppTheme.isLightTheme.value
                    ? AssetUrl.logoWhite
                    : AssetUrl.logo,
                scale: 3,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "manageAllYourFinances".tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.white,
                fontSize: 40.sp,
                fontWeight: FontWeight.w400,
                height: 1.3,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              "manageFinancesDescription".tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.white,
                fontSize: 16.sp,
              ),
            ),
            SizedBox(height: 37.h),
            Container(
              width: double.infinity,
              height: 60.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: LinearGradient(
                  colors: [
                    colors.buttonGradient1,
                    colors.buttonGradient2,
                  ],
                ),
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () async {
                  await UserTracing.facebookAppEvents
                      .setAdvertiserTracking(enabled: false);
                  UserTracing.facebookAppEvents.logEvent(name: "GetStarted");
                  locator<UserTracing>().trace(
                      "", ScreensTracing.loginScreen, "Send Code Button Tapped");
                  // locator<UserTracing>().trace("", ScreensTracing.loginScreen,
                  //     "Send Code Button Tapped");
                  Get.to(() => AuthView());
                },
                child: Text(
                  "getStarted".tr,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
