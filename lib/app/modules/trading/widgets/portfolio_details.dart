import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../../../di/di.dart';
import '../../../data/models/trading/portfolio_model.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/amount_util.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../accounting/controllers/accounting_dash_board_controller.dart';
import '../controllers/trading_controller.dart';
import 'sortBy_widget.dart';

class PortfolioDetails extends StatefulWidget {
  const PortfolioDetails({super.key});

  @override
  State<PortfolioDetails> createState() => _PortfolioDetailsState();
}

class _PortfolioDetailsState extends State<PortfolioDetails> {
  final dashboardController = Get.find<AccountingDashboardController>();
  final TradingController tradingController = Get.find<TradingController>();
  CommonWidgets commonWidgets = CommonWidgets();
  ValueNotifier<PortfolioModel?> userPortfolioDetails = ValueNotifier(null);
  ValueNotifier<PortfolioModel?> userPortfolioPositionDetails =
      ValueNotifier(null);
  ValueNotifier<String> selectedTab = ValueNotifier("Holdings");
  ValueNotifier<bool> isLoading = ValueNotifier(true);
  String? broker;
  String? currentSortKey;
  PortfolioModel? originalPortfolioDetails;
  PortfolioModel? originalPositionDetails;

  @override
  void initState() {
    broker = Get.parameters["broker"];
    () async {
      isLoading.value = true;
      final data = await tradingController.getUserPortFolioDetails(broker);
      userPortfolioDetails.value = data;
      originalPortfolioDetails = data;
      isLoading.value = false;
    }();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: AppTheme.getBackgroundDecoration(),
      child: Scaffold(
        backgroundColor: isDark
            ? const Color.fromARGB(255, 14, 4, 58)
            : const Color(0xFFECF5FF),
        body: SafeArea(
          child: Column(
            children: [
              ValueListenableBuilder(
                valueListenable: userPortfolioDetails,
                builder: (context, PortfolioModel? userPortfolioDetailsValue,
                        child) =>
                    Container(
                  width: 360.w,
                  height: 86.h,
                  padding: EdgeInsets.only(top: 10.0.h, bottom: 4.w),
                  decoration: BoxDecoration(
                      color: Color(0xFF1A2668),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(12.r),
                        bottomRight: Radius.circular(12.r),
                      )),
                  child: ValueListenableBuilder(
                    valueListenable: userPortfolioDetails,
                    builder: (context,
                            PortfolioModel? userPortfolioDetailsValue, child) =>
                        Row(
                      children: [
                        Padding(
                          padding: EdgeInsets.only(left: 8.w, right: 8.w),
                          child: Container(
                            height: 40.h,
                            width: 40.w,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFE7EDF8),
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.arrow_back,
                                  color: Colors.black),
                              onPressed: () {
                                locator<UserTracing>().trace(
                                    ScreensTracing.backButton,
                                    ScreensTracing.backButton,
                                    ScreensTracing.backButton);
                                Get.back();
                              },
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        if (userPortfolioDetailsValue?.broker != null)
                          SizedBox(
                            height: 20.h,
                            width: 20.w,
                            child: Image.network(
                              userPortfolioDetailsValue?.broker?.icon ?? '',
                            ),
                          ),
                        SizedBox(width: 8.w),
                        if (userPortfolioDetailsValue?.broker != null)
                          Text(
                            "${userPortfolioDetailsValue?.broker?.displayName ?? ""} Holdings",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  color: isDark ? Colors.transparent : Colors.white,
                  child: ValueListenableBuilder(
                    valueListenable: userPortfolioDetails,
                    builder: (context,
                            PortfolioModel? userPortfolioDetailsValue, child) =>
                        ValueListenableBuilder(
                      valueListenable: userPortfolioPositionDetails,
                      builder: (context,
                              PortfolioModel? userPortfolioPositionDetailsValue,
                              child) =>
                          ValueListenableBuilder(
                        valueListenable: selectedTab,
                        builder: (context, String selectedTabValue, child) =>
                            Column(
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 10.h, horizontal: 10.w),
                              child: Row(
                                children: [
                                  // GestureDetector(
                                  //   onTap: () => selectedTab.value = "Holdings",
                                  //   child: Container(
                                  //     decoration: BoxDecoration(
                                  //       border: Border(
                                  //           bottom: BorderSide(
                                  //               color: selectedTabValue ==
                                  //                       "Holdings"
                                  //                   ? colors.blueColor
                                  //                   : Colors.transparent,
                                  //               width: 2.w)),
                                  //     ),
                                  //     child: Text(
                                  //       "Holdings (${userPortfolioDetailsValue?.holdings?.length ?? 0})",
                                  //       style: TextStyle(
                                  //         fontSize:
                                  //             selectedTabValue == "Holdings"
                                  //                 ? 16.sp
                                  //                 : 15.sp,
                                  //         fontWeight:
                                  //             selectedTabValue == "Holdings"
                                  //                 ? FontWeight.w600
                                  //                 : FontWeight.w400,
                                  //         color: selectedTabValue == "Holdings"
                                  //             ? colors.blueColor
                                  //             : Colors.white,
                                  //       ),
                                  //     ),
                                  //   ),
                                  // ),
                                  SizedBox(width: 20.w),
                                  // GestureDetector(
                                  //   onTap: () async {
                                  //     selectedTab.value = "Positions";
                                  //     userPortfolioPositionDetails.value =
                                  //         await tradingController
                                  //             .getHoldingPositions(
                                  //                 broker: tradingController
                                  //                     .availableBroker
                                  //                     .where((element) =>
                                  //                         element.broker ==
                                  //                         broker)
                                  //                     .first);
                                  //   },
                                  //   child: Container(
                                  //     decoration: BoxDecoration(
                                  //       border: Border(
                                  //           bottom: BorderSide(
                                  //               color: selectedTabValue ==
                                  //                       "Positions"
                                  //                   ? colors.blueColor
                                  //                   : Colors.transparent,
                                  //               width: 2.w)),
                                  //     ),
                                  //     child: Text(
                                  //       "Positions (${userPortfolioPositionDetailsValue?.holdings?.length ?? 0})",
                                  //       style: TextStyle(
                                  //         fontSize:
                                  //             selectedTabValue == "Positions"
                                  //                 ? 16.sp
                                  //                 : 15.sp,
                                  //         fontWeight:
                                  //             selectedTabValue == "Positions"
                                  //                 ? FontWeight.w600
                                  //                 : FontWeight.w400,
                                  //         color: selectedTabValue == "Positions"
                                  //             ? colors.blueColor
                                  //             : Colors.white,
                                  //       ),
                                  //     ),
                                  //   ),
                                  // ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(
                                  top: 0, bottom: 16, left: 12.w, right: 12.w),
                              child: GestureDetector(
                                onTap: () {},
                                child: Container(
                                    padding: EdgeInsets.only(
                                        top: 22.h,
                                        bottom: 6.h,
                                        left: 17.w,
                                        right: 17.w),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Color(0xFF15265C), // Top color
                                          Color(
                                              0xFF1E3683), // Middle color at 53.6%
                                          Color(0xFF15265C), // Bottom color
                                        ],
                                        stops: [
                                          0.0,
                                          0.536,
                                          1.0
                                        ], // Corresponding stops for each color
                                      ),
                                      border: Border.all(
                                          color: Color(0xFFECF5FF)
                                              .withOpacity(0.15)),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text("Invested",
                                                style: TextStyle(
                                                  fontSize: 12.sp,
                                                )),
                                            Text(
                                              formatAmount(
                                                  userPortfolioDetailsValue
                                                      ?.invested),
                                              style: TextStyle(
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w500),
                                            ),
                                          ],
                                        ),
                                        Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text("Current",
                                                style: TextStyle(
                                                  fontSize: 12.sp,
                                                )),
                                            Text(
                                              formatAmount(
                                                  userPortfolioDetailsValue
                                                      ?.current),
                                              style: TextStyle(
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w500),
                                            ),
                                          ],
                                        ),
                                        Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text("P&L",
                                                style: TextStyle(
                                                  fontSize: 12.sp,
                                                )),
                                            Text(
                                              formatAmount(
                                                  userPortfolioDetailsValue
                                                      ?.pnl),
                                              style: TextStyle(
                                                  fontSize: 14.sp,
                                                  color:
                                                      (userPortfolioDetailsValue
                                                                      ?.pnlPct ??
                                                                  0) <
                                                              0
                                                          ? Colors.red
                                                          : Colors.green,
                                                  fontWeight: FontWeight.w500),
                                            ),
                                            Text(
                                              "${userPortfolioDetailsValue?.pnlPct} %",
                                              style: TextStyle(
                                                  fontSize: 12.sp,
                                                  color:
                                                      (userPortfolioDetailsValue
                                                                      ?.pnlPct ??
                                                                  0) <
                                                              0
                                                          ? Colors.red
                                                          : Colors.green,
                                                  fontWeight: FontWeight.w600),
                                            ),
                                          ],
                                        ),
                                      ],
                                    )),
                              ),
                            ),
                            if (userPortfolioDetailsValue
                                    ?.holdings?.isNotEmpty ??
                                false)
                              Align(
                                alignment: Alignment.centerRight,
                                child: InkWell(
                                  onTap: () {
                                    showSortBottomSheet(context,
                                        (String? sortKey) {
                                      setState(() {
                                        currentSortKey = sortKey;
                                      });

                                      // Reset to original data = sortKey is null
                                      if (sortKey == null) {
                                        if (selectedTabValue == "Holdings") {
                                          userPortfolioDetails.value =
                                              originalPortfolioDetails;
                                        } else {
                                          userPortfolioPositionDetails.value =
                                              originalPositionDetails;
                                        }
                                        return;
                                      }

                                      final holdings = selectedTabValue ==
                                              "Holdings"
                                          ? userPortfolioDetailsValue
                                          : userPortfolioPositionDetailsValue;
                                      switch (sortKey) {
                                        case "symbol":
                                          final sortedHoldings = [
                                            ...?holdings?.holdings
                                          ]..sort((a, b) => (a.symbol ?? "")
                                              .compareTo(b.symbol ?? ""));
                                          if (selectedTabValue == "Holdings") {
                                            userPortfolioDetails.value =
                                                holdings?.copyWith(
                                              holdings: sortedHoldings,
                                            );
                                          } else {
                                            userPortfolioPositionDetails.value =
                                                holdings?.copyWith(
                                              holdings: sortedHoldings,
                                            );
                                          }
                                          break;

                                        case "change":
                                          final sortedHoldings = [
                                            ...?holdings?.holdings
                                          ]..sort((a, b) => (b.change ?? 0)
                                              .compareTo(a.change ?? 0));
                                          if (selectedTabValue == "Holdings") {
                                            userPortfolioDetails.value =
                                                holdings?.copyWith(
                                              holdings: sortedHoldings,
                                            );
                                          } else {
                                            userPortfolioPositionDetails.value =
                                                holdings?.copyWith(
                                              holdings: sortedHoldings,
                                            );
                                          }
                                          break;

                                        case "price":
                                          final sortedHoldings = [
                                            ...?holdings?.holdings
                                          ]..sort((a, b) => (b.currentPrice ??
                                                  0)
                                              .compareTo(a.currentPrice ?? 0));
                                          if (selectedTabValue == "Holdings") {
                                            userPortfolioDetails.value =
                                                holdings?.copyWith(
                                              holdings: sortedHoldings,
                                            );
                                          } else {
                                            userPortfolioPositionDetails.value =
                                                holdings?.copyWith(
                                              holdings: sortedHoldings,
                                            );
                                          }
                                          break;

                                        case "pnl":
                                          final sortedHoldings = [
                                            ...?holdings?.holdings
                                          ]..sort((a, b) => (b.pnl ?? 0)
                                              .compareTo(a.pnl ?? 0));
                                          if (selectedTabValue == "Holdings") {
                                            userPortfolioDetails.value =
                                                holdings?.copyWith(
                                              holdings: sortedHoldings,
                                            );
                                          } else {
                                            userPortfolioPositionDetails.value =
                                                holdings?.copyWith(
                                              holdings: sortedHoldings,
                                            );
                                          }
                                          break;

                                        case "pnlPct":
                                          final sortedHoldings = [
                                            ...?holdings?.holdings
                                          ]..sort((a, b) => (b.pnlPct ?? 0)
                                              .compareTo(a.pnlPct ?? 0));
                                          if (selectedTabValue == "Holdings") {
                                            userPortfolioDetails.value =
                                                holdings?.copyWith(
                                              holdings: sortedHoldings,
                                            );
                                          } else {
                                            userPortfolioPositionDetails.value =
                                                holdings?.copyWith(
                                              holdings: sortedHoldings,
                                            );
                                          }
                                          break;

                                        case "invested":
                                          final sortedHoldings = [
                                            ...?holdings?.holdings
                                          ]..sort((a, b) => ((b.quantity ?? 0) *
                                                  (b.price ?? 0))
                                              .compareTo((a.quantity ?? 0) *
                                                  (a.price ?? 0)));
                                          if (selectedTabValue == "Holdings") {
                                            userPortfolioDetails.value =
                                                holdings?.copyWith(
                                              holdings: sortedHoldings,
                                            );
                                          } else {
                                            userPortfolioPositionDetails.value =
                                                holdings?.copyWith(
                                              holdings: sortedHoldings,
                                            );
                                          }
                                          break;

                                        default:
                                          break;
                                      }
                                    }, currentSortKey: currentSortKey);
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                        right: 20.w, bottom: 10.h),
                                    child: SvgPicture.asset(
                                        "assets/icons/sort.svg"),
                                  ),
                                ),
                              ),
                            // if (controller.watchList.isNotEmpty)
                            Expanded(
                              child: ValueListenableBuilder(
                                valueListenable: isLoading,
                                builder: (context, bool isLoadingValue,
                                        child) =>
                                    isLoadingValue
                                        ? Center(
                                            child: CircularProgressIndicator(
                                              color: colors.blueColor,
                                            ),
                                          )
                                        : (userPortfolioDetailsValue
                                                    ?.holdings?.isNotEmpty ??
                                                false)
                                            ? ListView.builder(
                                                // separatorBuilder: (context, index) => const Divider(
                                                //       color: Colors.black,
                                                //     ),
                                                itemCount: selectedTabValue == "Holdings"
                                                    ? userPortfolioDetailsValue
                                                            ?.holdings
                                                            ?.length ??
                                                        0
                                                    : userPortfolioPositionDetailsValue
                                                            ?.holdings
                                                            ?.length ??
                                                        0,
                                                shrinkWrap: true,
                                                itemBuilder: ((context, index) {
                                                  final holdings = selectedTabValue ==
                                                          "Holdings"
                                                      ? (userPortfolioDetailsValue
                                                          ?.holdings?[index])
                                                      : (userPortfolioPositionDetailsValue
                                                          ?.holdings?[index]);

                                                  return GestureDetector(
                                                    onTap: () {
                                                      locator<UserTracing>().trace(
                                                          "",
                                                          ScreensTracing
                                                              .stockAnalysisScreen
                                                              .name,
                                                          ScreensTracing
                                                              .stockAnalysisScreen
                                                              .action.stockAnalysisScreenStockButton, params: {"stock_name" : holdings?.symbol ??
                                                                    ""});
                                                      Get.toNamed(
                                                          Routes.STOCK_ANALYSIS,
                                                          parameters: {
                                                            "instrumentId":
                                                                holdings?.symbol ??
                                                                    ""
                                                          });
                                                    },
                                                    child: Container(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                              horizontal: 10.w,
                                                              vertical: 10.h),
                                                      margin:
                                                          EdgeInsets.symmetric(
                                                              horizontal: 12.w,
                                                              vertical: 5.h),
                                                      decoration: BoxDecoration(
                                                        gradient:
                                                            LinearGradient(
                                                          begin: Alignment
                                                              .topCenter,
                                                          end: Alignment
                                                              .bottomCenter,
                                                          colors: [
                                                            Color(
                                                                0xFF15265C), // Top color
                                                            Color(
                                                                0xFF1E3683), // Middle color at 53.6%
                                                            Color(
                                                                0xFF15265C), // Bottom color
                                                          ],
                                                          stops: [
                                                            0.0,
                                                            0.536,
                                                            1.0
                                                          ], // Corresponding stops for each color
                                                        ),
                                                        border: Border.all(
                                                            color: Color(
                                                                    0xFFECF5FF)
                                                                .withOpacity(
                                                                    0.15)),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                      ),
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Column(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .spaceAround,
                                                              children: [
                                                                // SizedBox(
                                                                //   height: cardHeight / 5,
                                                                // ),
                                                                Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .spaceBetween,
                                                                  children: [
                                                                    Row(
                                                                      children: [
                                                                        RichText(
                                                                          text:
                                                                              TextSpan(
                                                                            text:
                                                                                '${holdings?.quantity} ',
                                                                            style:
                                                                                TextStyle(
                                                                              fontSize: 14.sp,
                                                                              // color: whiteTextColor,
                                                                              fontWeight: FontWeight.w500,
                                                                            ),
                                                                            children: <TextSpan>[
                                                                              TextSpan(
                                                                                  text: 'Qty',
                                                                                  style: TextStyle(
                                                                                    color: Colors.white,
                                                                                    fontSize: 14.sp,
                                                                                    fontWeight: FontWeight.w500,
                                                                                  )),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                                14.h,
                                                                            child: VerticalDivider(
                                                                              color: Colors.white.withOpacity(0.4),
                                                                              thickness: 1,
                                                                            )),
                                                                        RichText(
                                                                          text:
                                                                              TextSpan(
                                                                            text:
                                                                                'Avg ',
                                                                            style:
                                                                                TextStyle(
                                                                              fontSize: 14.sp,
                                                                              color: Colors.white,
                                                                              fontWeight: FontWeight.w500,
                                                                            ),
                                                                            children: <TextSpan>[
                                                                              TextSpan(text: formatAmountWithoutRupee(holdings?.price), style: TextStyle(fontSize: 14.sp, color: Colors.white, fontWeight: FontWeight.w500)),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    Text(
                                                                      "${formatAmountWithoutRupee(holdings?.pnlPct)}%",
                                                                      style:
                                                                          TextStyle(
                                                                        fontSize:
                                                                            14.sp,
                                                                        color: (holdings?.pnlPct ?? 0) >=
                                                                                0
                                                                            ? Colors.green
                                                                            : Colors.red,
                                                                        fontWeight:
                                                                            FontWeight.w500,
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                                SizedBox(
                                                                  height: MediaQuery.of(
                                                                              context)
                                                                          .size
                                                                          .height *
                                                                      0.01,
                                                                ),
                                                                Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .spaceBetween,
                                                                  children: [
                                                                    Expanded(
                                                                      child:
                                                                          Row(
                                                                        children: [
                                                                          Expanded(
                                                                            child:
                                                                                Text(
                                                                              (holdings?.symbol ?? ""),
                                                                              // maxLines: 1,
                                                                              // softWrap: false,
                                                                              // overflow:
                                                                              //     TextOverflow
                                                                              //         .fade,
                                                                              style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 14.sp),
                                                                            ),
                                                                          ),
                                                                          Text(
                                                                            formatAmountWithoutRupee(holdings?.pnl ??
                                                                                ""),
                                                                            style: TextStyle(
                                                                                fontWeight: FontWeight.w500,
                                                                                color: (holdings?.pnl ?? 0) >= 0 ? Colors.green : Colors.red,
                                                                                fontSize: 14.sp),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                                SizedBox(
                                                                  height: MediaQuery.of(
                                                                              context)
                                                                          .size
                                                                          .height *
                                                                      0.005,
                                                                ),
                                                                Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .spaceBetween,
                                                                  children: [
                                                                    RichText(
                                                                      text:
                                                                          TextSpan(
                                                                        text:
                                                                            "Invested ",
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.white,
                                                                            fontWeight: FontWeight.w400,
                                                                            fontSize: 16.sp),
                                                                        children: <TextSpan>[
                                                                          TextSpan(
                                                                              text: formatAmountWithoutRupee(
                                                                                (holdings?.quantity ?? 0) * (holdings?.price ?? 0),
                                                                              ),
                                                                              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500)),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                    RichText(
                                                                      text:
                                                                          TextSpan(
                                                                        text:
                                                                            "LTP ",
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.white,
                                                                            fontWeight: FontWeight.w400,
                                                                            fontSize: 14.sp),
                                                                        children: <TextSpan>[
                                                                          TextSpan(
                                                                              text: formatAmountWithoutRupee(holdings?.currentPrice ?? 0),
                                                                              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500)),
                                                                          TextSpan(
                                                                              text: " (${holdings?.changePct ?? 0}%)",
                                                                              style: TextStyle(color: (holdings?.changePct ?? 0) >= 0 ? Colors.green : Colors.red, fontSize: 14.sp, fontWeight: FontWeight.w500)),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),

                                                                // const SizedBox(
                                                                //     height: 30,
                                                                //     child: Divider(
                                                                //       color: Color.fromARGB(150, 0, 0, 0),
                                                                //       thickness: 2,
                                                                //     )),
                                                              ]),
                                                        ],
                                                      ),
                                                    ),
                                                  );
                                                }))
                                            : buildConnectBrokerCard(
                                                commonWidgets),
                              ),
                            ),
                          ],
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
    );
  }

  Widget buildConnectBrokerCard(CommonWidgets commonWidgets) {
    return SingleChildScrollView(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 30.h),
        decoration: BoxDecoration(
          border: Border.all(
            color: colors.lightBlueShade.withOpacity(0.15),
            width: 1,
          ),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colors.linearGradient1,
              colors.linearGradient2,
              colors.linearGradient1
            ],
          ),
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(
              'assets/icons/streamline-emojis_briefcase.png',
              height: 60.h,
            ),
            SizedBox(height: 16.h),
            Text(
              "startInvestmentJourney".tr,
              style: TextStyle(
                color: colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10.h),
            Text(
              "portfolioDescription".tr,
              style: TextStyle(
                color: colors.white.withOpacity(0.85),
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            commonWidgets.primaryButton(
              true,
              eventName: "selectBroker".tr,
              icon: const Icon(Icons.add, size: 16, color: Colors.white),
              onTap: () {
               locator<UserTracing>().trace(
                          "",
                          ScreensTracing.addBrokerScreen.name,
                          ScreensTracing.addBrokerScreen.action
                              .connectBrokerScreenButton);
                Get.toNamed(Routes.CONNECT_BROKER);
              },
              width: 240.w,
              height: 50.h,
              fontSize: 16.sp,
            )
          ],
        ),
      ),
    );
  }
}
