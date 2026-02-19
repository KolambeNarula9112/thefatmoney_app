import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pagepilot/widgets/page_pilot_banner.dart';
import 'package:skeletons/skeletons.dart';

import '../../../../di/di.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/amount_util.dart';
import '../../../utils/deep_link/deep_link.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../loan/widgets/insurance_widget.dart';
import '../controllers/trading_controller.dart';
import '../widgets/stock_widget.dart';

class TradingDashboardView extends StatefulWidget {
  const TradingDashboardView({super.key});

  @override
  State<TradingDashboardView> createState() => _TradingDashboardViewState();
}

class _TradingDashboardViewState extends State<TradingDashboardView> {
  ValueNotifier<String> selectedHomeTab = ValueNotifier("Stocks");
  bool hasData = false;

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return GetBuilder(
        init: TradingController(),
        builder: (TradingController tradingController) {
          hasData = true;
          return Obx(
            () => Padding(
              padding: EdgeInsets.only(top: 15),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    if (tradingController.selectedTabIndex.value == 0)
                      ValueListenableBuilder(
                        valueListenable: tradingController.selectedHomeTab,
                        builder: (context, String selectedTabValue, child) =>
                            Container(
                          color: isDark ? Colors.transparent : Colors.white,
                          child: Column(
                            children: [
                              Obx(
                                () => (tradingController.userPortfolioSummary
                                                .value.portfolios ??
                                            [])
                                        .isEmpty
                                    ? NoFound(
                                        amountText: "₹ 0.00",
                                        titleText: "noInvestment".tr,
                                        buttonText: "getStarted".tr,
                                        onButtonPressed: () {
                                          locator<UserTracing>().trace(
                                              "",
                                              ScreensTracing
                                                  .addBrokerScreen.name,
                                              ScreensTracing
                                                  .addBrokerScreen
                                                  .action
                                                  .connectBrokerScreenButton);
                                          Get.toNamed(Routes.CONNECT_BROKER);
                                        },
                                      )
                                    : tradingController.isLoading.value
                                        ? Padding(
                                            padding: EdgeInsets.only(
                                                left: 12.0.w, right: 12.0.w),
                                            child: SkeletonAvatar(
                                              style: SkeletonAvatarStyle(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.r),
                                                  width: double.maxFinite,
                                                  height: 100.h),
                                            ),
                                          )
                                        : Padding(
                                            padding: EdgeInsets.all(12.r),
                                            child: GestureDetector(
                                              onTap: () {
                                                // Add your onTap logic here
                                              },
                                              child: Container(
                                                padding: EdgeInsets.only(
                                                    left: 16.w,
                                                    right: 16.w,
                                                    top: 16.h,
                                                    bottom: 8.h),
                                                decoration: BoxDecoration(
                                                  border: Border.all(
                                                    color: Color(0xFFECF5FF)
                                                        .withOpacity(0.15),
                                                    width: 1,
                                                  ),
                                                  gradient:
                                                      const LinearGradient(
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                    colors: [
                                                      Color(0xFF15265C),
                                                      Color(0xFF1E3683),
                                                      Color(0xFF15265C),
                                                    ],
                                                    stops: [0.0, 0.536, 1.0],
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Text("Invested",
                                                            style: TextStyle(
                                                                fontSize: 12.sp,
                                                                color: Colors
                                                                    .white)),
                                                        SizedBox(height: 4),
                                                        Text(
                                                          formatAmount(
                                                              tradingController
                                                                      .userPortfolioSummary
                                                                      .value
                                                                      .invested ??
                                                                  0.00),
                                                          style: TextStyle(
                                                              fontSize: 14.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              color:
                                                                  Colors.white),
                                                        ),
                                                      ],
                                                    ),
                                                    Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Text("Current",
                                                            style: TextStyle(
                                                                fontSize: 12.sp,
                                                                color: Colors
                                                                    .white)),
                                                        SizedBox(height: 4),
                                                        Text(
                                                          formatAmount(
                                                              tradingController
                                                                      .userPortfolioSummary
                                                                      .value
                                                                      .current ??
                                                                  0.00),
                                                          style: TextStyle(
                                                              fontSize: 14.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              color:
                                                                  Colors.white),
                                                        ),
                                                      ],
                                                    ),
                                                    Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text("P&L",
                                                            style: TextStyle(
                                                                color: Colors
                                                                    .white,
                                                                fontSize:
                                                                    12.sp)),
                                                        SizedBox(height: 4),
                                                        Text(
                                                          formatAmount(
                                                              tradingController
                                                                      .userPortfolioSummary
                                                                      .value
                                                                      .pnl ??
                                                                  0.00),
                                                          style: TextStyle(
                                                              color: (tradingController
                                                                              .userPortfolioSummary
                                                                              .value
                                                                              .pnl ??
                                                                          0.00) >=
                                                                      0
                                                                  ? Color(
                                                                      0xFF0FBA00)
                                                                  : Colors.red,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              fontSize: 14.sp),
                                                        ),
                                                        Text(
                                                          (tradingController
                                                                          .userPortfolioSummary
                                                                          .value
                                                                          .pnlPct ??
                                                                      0.00)
                                                                  .toString() +
                                                              "%",
                                                          style: TextStyle(
                                                              color: (tradingController
                                                                              .userPortfolioSummary
                                                                              .value
                                                                              .pnlPct ??
                                                                          0.00) >=
                                                                      0
                                                                  ? Color(
                                                                      0xFF0FBA00)
                                                                  : Colors.red,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              fontSize: 12.sp),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                              ),
                              SizedBox(
                                height: 5.h,
                              ),
                              if (selectedTabValue == "Overview")
                                PagePilotBanner(
                                  identifier: "trading",
                                  backgroundcolor: Colors.transparent,
                                  titleStyle: TextStyle(color: Colors.cyan),
                                  descriptionStyle:
                                      TextStyle(color: Colors.black),
                                  itemHeight: 157,
                                  autoplay: true,
                                  deepLinkPrefix: "thefatmoney://",
                                  onDeeplinkTap: (String link) {
                                    DeepLink.handleDeepLinkRouting(
                                        action: link, fromScreen: "banner");
                                  },
                                  itemWidth: double.infinity,
                                  radius: 10,
                                  autoplayDelay: 5000,
                                  bottomIndicatorColor: colors.blueColor,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ValueListenableBuilder(
                        valueListenable: selectedHomeTab,
                        builder: (context, String selectedTabValue, child) =>
                            StocksScreen(tradingController: tradingController))
                  ],
                ),
              ),
            ),
          );
        });
  }
}
