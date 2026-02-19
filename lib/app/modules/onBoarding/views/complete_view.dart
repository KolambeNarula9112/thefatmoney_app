// Screen 4: Completion Screen
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:thefatmoney/app/utils/storage/prefs_key.dart';

import '../../../../di/di.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/constant/padding_side.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../../utils/utils.dart';

class CompletionScreen extends StatefulWidget {
  final VoidCallback onBack;
  final bool? back;

  const CompletionScreen({super.key, required this.onBack, this.back = true});

  @override
  State<CompletionScreen> createState() => _CompletionScreenState();
}

class _CompletionScreenState extends State<CompletionScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Container(
          decoration: AppTheme.getBackgroundDecoration(),
          child: Padding(
            padding: EdgeInsets.only(
              left: Get.width * commonSize.paddingWidth,
              right: Get.width * commonSize.paddingWidth,
              top: Get.height * commonSize.paddingHeight,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Back button and time

                if (widget.back! != false)
                  commonWidgets.basicAppBar(
                    onTap: widget.onBack,
                  ),
                const SizedBox(height: 24),

                // Success icon
                SvgPicture.asset(
                  AssetUrl.check,
                  width: 42.w,
                ),

                24.verticalSpace,

                // Completion text
                Text(
                  "Setup Completed!",
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                8.verticalSpace,
                // Progress bar (completed)
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12.r),
                        child: Container(
                          height: 10.h,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF20FFFD), Color(0xFF0098E8)],
                            ),
                          ),
                        ),
                      ),
                    ),
                    5.horizontalSpace,
                    // Progress text
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        "2/2",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                  ],
                ),
                11.verticalSpace,

                // Description text
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Text(
                    "Your account is ready to use. Let's start managing your finances!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w400,
                      fontSize: 16.sp,
                    ),
                  ),
                ),

                30.verticalSpace,

                // Dashboard button
                Container(
                  width: double.infinity,
                  height: 50.h,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [colors.buttonGradient1, colors.buttonGradient2],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () async {
                        await box.write(PrefsKey.isProfileCompleted, true);
                        // debugPrint("🔍 COMPLETE DEBUG: Set isProfileCompleted = true");

                        Utils.loadAccountingHomeScreenData(force: true);
                        Utils.loadLoanDashboardData(force: true);
                        Utils.loadTradingDashboardData(force: true);
                        Utils.loadUtilityData(force: true);
                        locator<UserTracing>().trace(
                            "",
                            ScreensTracing.chatBotScreen.name,
                            "OnBoarding Process");
                        Get.offAllNamed(Routes.NEW_BOTTOM_BAR);
                      },
                      child: Center(
                        child: Text(
                          "Go to Dashboard",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
