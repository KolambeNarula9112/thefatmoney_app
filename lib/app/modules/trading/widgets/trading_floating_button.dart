import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../di/di.dart';
import '../../../../main.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../subscription/controllers/subscription_controller.dart';
import '../controllers/trading_controller.dart';
import 'watchlist_view.dart';

class TradingFloatingButton extends StatefulWidget {
  const TradingFloatingButton({
    super.key,
  });

  @override
  State<TradingFloatingButton> createState() => _NewLoanFloatingAction();
}

class _NewLoanFloatingAction extends State<TradingFloatingButton> {
  final TradingController tradingController = Get.find<TradingController>();
  final SubscriptionController subscriptionController =
      Get.find<SubscriptionController>();
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Obx(
          () => (tradingController.selectedIndex.value == 5 ||
                  tradingController.selectedIndex.value == 3)
              ? Container()
              : Positioned(
                  bottom: subscriptionController
                              .userSubscriptionPlanModel.value?.status !=
                          "active"
                      ? 100.h
                      : 80.h,
                  right: 5.w,
                  child: GestureDetector(
                    onTap: () {
                      if (tradingController.selectedIndex.value == 1) {
                        locator<UserTracing>().trace(
                            "",
                            ScreensTracing.watchListCreationScreen,
                            "Create Watchlist Button Tapped");
                        showWatchlistCreationSheet(context, tradingController);
                      } else {
                        locator<UserTracing>().trace(
                            "",
                            ScreensTracing.addBrokerScreen.name,
                            ScreensTracing
                                .addBrokerScreen.action.tradingFloatingButton);
                        Get.toNamed(Routes.CONNECT_BROKER);
                      }
                    },
                    child: Container(
                      key: tradingController.selectedIndex.value == 3
                          ? null
                          : tradingController.selectedIndex.value == 0
                              ? addPortfolioKey
                              : tradingController.selectedIndex.value == 4
                                  ? addOrdersKey
                                  : tradingController.selectedIndex.value == 1
                                      ? addWatchlistKey
                                      : null,
                      height: 55.h,
                      width: 55.w,
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            colors.buttonGradient1,
                            colors.buttonGradient2
                          ],
                        ),
                      ),
                      child: InkWell(
                        child: Icon(Icons.add, color: colors.white, size: 30.r),
                      ),
                    ),
                  ),
                ),
        )
      ],
    );
  }
}
