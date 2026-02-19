import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../../../di/di.dart';
import '../../../core/constants/asset_url.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/constant/padding_side.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/trading_controller.dart';

class BrokerConnectSuccessScreen extends StatefulWidget {
  const BrokerConnectSuccessScreen({super.key});

  @override
  State<BrokerConnectSuccessScreen> createState() =>
      _BrokerConnectSuccessScreenState();
}

class _BrokerConnectSuccessScreenState
    extends State<BrokerConnectSuccessScreen> {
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

                commonWidgets.basicAppBar(),
                SizedBox(height: 24.h),

                // Success icon
                SvgPicture.asset(
                  AssetUrl.check,
                  width: 42.w,
                ),

                24.verticalSpace,

                // Completion text
                Text(
                  "Account Connected",
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                8.verticalSpace,

                // Description text
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Text(
                    "We are analyzing your portfolio to create personalized recommendations with custom strategies",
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
                      onTap: () {
                        TradingController tradingController =
                            Get.find<TradingController>();
                        tradingController.selectedIndex.value = 0;
                        locator<UserTracing>()
                            .trace("", ScreensTracing.tradingScreen, "Broker Connection Success");
                        Get.offAllNamed(Routes.TRADING_SCREEN);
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
