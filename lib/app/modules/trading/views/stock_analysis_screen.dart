import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:skeletons/skeletons.dart';
import 'package:thefatmoney/app/modules/trading/views/trading_screen.dart';

import '../../../../di/di.dart';
import '../../../data/models/trading/instrument_model.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../Settings/views/userData.dart';
import '../../utilities/widgets/news_section_widget.dart';
import '../../utilities/widgets/news_widget_all.dart';
import '../controllers/trading_controller.dart';
import '../widgets/card_expandable_simple.dart';
import '../widgets/fundamental_widget.dart';
import '../widgets/performance_widget.dart';
import '../widgets/stock_analysis_chart.dart';
import '../widgets/stock_buy_sell.dart';
import '../widgets/watchlist_view.dart';
import 'search_stock_screen.dart';

class StockAnalysisScreen extends StatefulWidget {
  const StockAnalysisScreen({Key? key}) : super(key: key);

  @override
  State<StockAnalysisScreen> createState() => _StockAnalysisScreenState();
}

class _StockAnalysisScreenState extends State<StockAnalysisScreen> {
  // final ProfileController profileController = Get.find<ProfileController>();
  // final OverviewController overviewControll?er = Get.find<OverviewController>();
  final TradingController tradingController = Get.find<TradingController>();
  double miniCardHeight = 50.h;
  double miniCardWidth = 0.28.sw;
  String? instrumentId;
  InstrumentData? stock;
  ValueNotifier<bool> isLoading = ValueNotifier(false);
  final GlobalKey _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    instrumentId = Get.parameters["instrumentId"];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (instrumentId != null && instrumentId != "-") {
        fetchData();
      }
    });
  }

  Future<void> fetchData() async {
    if (instrumentId != null) {
      // Loading.show("");
      isLoading.value = true;
      try {
        InstrumentData? stockData = await tradingController.getInstrumentById(
            instrumentId: instrumentId ?? "");

        // StockPriceModel? stockAnalysisModel =
        //     await SummaryService().getStockPriceData(securityId ?? "");
        // List<StocksData> stockAlreadyInWatchList =
        //     controller.watchList?.stocksData ?? [];
        // isWatchListed =
        //     stockAlreadyInWatchList.any((StocksData s) => s.code == securityId);

        // Loading.dismiss();
        if (mounted) {
          setState(() {
            // _stockAnalysisModel = stockAnalysisModel;
            this.stock = stockData;
          });
        }
      } catch (e) {
        // print('Error fetching stock data: $e');
      } finally {
        isLoading.value = false;
      }
    }
  }

  double _calculateModalHeight(BuildContext context, int watchlistCount) {
    double baseStructureHeight = 180.h;
    double itemHeight = 48.h;
    double contentHeight = baseStructureHeight + (watchlistCount * itemHeight);
    double maxHeight = MediaQuery.of(context).size.height * 0.7;
    double minHeight = MediaQuery.of(context).size.height * 0.3;
    if (contentHeight < minHeight) {
      return minHeight;
    } else if (contentHeight > maxHeight) {
      return maxHeight;
    } else {
      return contentHeight;
    }
  }

  double _calculateListViewHeight(BuildContext context, int watchlistCount) {
    double itemHeight = 40.0;
    double buttonsAreaHeight = 100.0;
    double maxAvailableHeight =
        MediaQuery.of(context).size.height * 0.4 - buttonsAreaHeight;

    double calculatedHeight = watchlistCount * itemHeight;
    return calculatedHeight > maxAvailableHeight
        ? maxAvailableHeight
        : calculatedHeight;
  }

  void showAddToWatchlistModal(BuildContext context) {
    String? selectedWatchlistId;
    final parentContext = context;
    final cachedWatchlists = List.from(tradingController.watchList);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2C51AD), Color(0xFF0E0837)],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
          top: 25.h,
          left: 20.w,
          right: 20.w,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: cachedWatchlists.isEmpty
                ? MediaQuery.of(context).size.height * 0.2
                : _calculateModalHeight(context, cachedWatchlists.length),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.zero,
                child: Align(
                  alignment: Alignment.center,
                  child: Container(
                    margin: EdgeInsets.only(left: 14.74.w),
                    width: 44.05.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 25.h),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'addStockTo'.tr,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(height: 20.h),
              Expanded(
                child: cachedWatchlists.isEmpty
                    ? Column(
                        children: [
                          Text(
                            'noWatchlistsAvailable'.tr,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14.sp,
                            ),
                          ),
                          SizedBox(height: 20.h),
                          GestureDetector(
                            onTap: () {
                              locator<UserTracing>().trace(
                                "",
                                ScreensTracing.stockAnalysisScreen.name,
                                ScreensTracing.stockAnalysisScreen.action
                                    .stockAnalysisScreenCreateWatchListButton,
                              );
                              Future.delayed(Duration(milliseconds: 300), () {
                                showWatchlistCreationSheet(
                                    parentContext, tradingController);
                              });
                            },
                            child: Row(
                              children: [
                                Icon(Icons.add_circle_outline,
                                    color: Colors.white, size: 20.sp),
                                SizedBox(width: 12.w),
                                Text(
                                  'createNewWatchlistButton'.tr,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : StatefulBuilder(
                        builder: (context, setState) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Scrollable list area
                              Expanded(
                                child: ListView.builder(
                                  padding: EdgeInsets.zero,
                                  itemCount: cachedWatchlists.length,
                                  itemBuilder: (context, index) {
                                    final watchlist = cachedWatchlists[index];
                                    final isSelected =
                                        selectedWatchlistId == watchlist.id;
                                    return GestureDetector(
                                      onTap: () {
                                        locator<UserTracing>().trace(
                                          "",
                                          ScreensTracing
                                              .stockAnalysisScreen.name,
                                          ScreensTracing
                                              .stockAnalysisScreen
                                              .action
                                              .stockAnalysisScreenAddStockToWatchListButton,
                                        );
                                        setState(() {
                                          selectedWatchlistId = watchlist.id;
                                        });
                                      },
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                            vertical: 12.h),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Padding(
                                                padding: EdgeInsets.only(
                                                    right: 12.w),
                                                child: Text(
                                                  watchlist.name ?? '',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 12.sp,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Container(
                                              width: 20.w,
                                              height: 20.h,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(4.r),
                                                color: Colors.transparent,
                                                border: Border.all(
                                                  color: isSelected
                                                      ? const Color(0xFF00C8FF)
                                                      : Colors.grey,
                                                  width: 2,
                                                ),
                                              ),
                                              child: isSelected
                                                  ? const Center(
                                                      child: Icon(
                                                        Icons.check,
                                                        color: Colors.white,
                                                        size: 14,
                                                      ),
                                                    )
                                                  : null,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),

                              // Bottom Fixed Section
                              SizedBox(height: 10.h),
                              Container(
                                  height: 1.h,
                                  color: Colors.white.withOpacity(0.2)),
                              SizedBox(height: 16.h),

                              GestureDetector(
                                onTap: () {
                                  locator<UserTracing>().trace(
                                    "",
                                    ScreensTracing.watchListCreationScreen,
                                    ScreensTracing.stockAnalysisScreen.action
                                        .stockAnalysisScreenCreateWatchListButton,
                                  );
                                  Future.delayed(Duration(milliseconds: 300),
                                      () {
                                    showWatchlistCreationSheet(
                                        parentContext, tradingController);
                                  });
                                },
                                child: Row(
                                  children: [
                                    Icon(Icons.add_circle_outline,
                                        color: Colors.white, size: 20.sp),
                                    SizedBox(width: 12.w),
                                    Text(
                                      'createNewWatchlistButton'.tr,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              SizedBox(height: 12.h),
                              SizedBox(
                                width: double.infinity,
                                child: Opacity(
                                  opacity:
                                      selectedWatchlistId != null ? 1.0 : 0.3,
                                  child: commonWidgets.primaryButton(
                                    selectedWatchlistId != null,
                                    eventName: 'saveEvent'.tr,
                                    onTap: selectedWatchlistId != null
                                        ? () async {
                                            if (stock != null &&
                                                selectedWatchlistId != null) {
                                              final selectedWatchlist =
                                                  cachedWatchlists.firstWhere(
                                                      (w) =>
                                                          w.id ==
                                                          selectedWatchlistId);

                                              bool stockExists =
                                                  selectedWatchlist.instruments
                                                          ?.any(
                                                        (instrument) =>
                                                            instrument.symbol ==
                                                                stock?.symbol &&
                                                            instrument
                                                                    .exchange ==
                                                                stock?.exchange,
                                                      ) ??
                                                      false;

                                              if (stockExists) {
                                                Navigator.pop(context);
                                                await Future.delayed(Duration(
                                                    milliseconds: 300));

                                                commonWidgets.showCustomToast(
                                                  parentContext,
                                                  message:
                                                      "stockAlreadyInWatchlist"
                                                          .tr
                                                          .replaceAll(
                                                              '{name}',
                                                              selectedWatchlist
                                                                      .name ??
                                                                  ""),
                                                  icon: Icon(Icons.info,
                                                      color: colors.white),
                                                  iconBackgroundColor:
                                                      colors.blueColor,
                                                  backgroundColor:
                                                      colors.utilityToastColor,
                                                  duration: const Duration(
                                                      seconds: 4),
                                                );
                                                return;
                                              }
                                              locator<UserTracing>().trace(
                                                  "",
                                                  ScreensTracing
                                                      .stockAnalysisScreen.name,
                                                  ScreensTracing
                                                      .stockAnalysisScreen
                                                      .action
                                                      .stockAnalysisScreenSaveStockToWatchListButton,
                                                  params: {
                                                    "watchList_name":
                                                        selectedWatchlist.name
                                                  });

                                              try {
                                                await tradingController
                                                    .addStockToWatchList(
                                                  data: {
                                                    "data": {
                                                      "name": selectedWatchlist
                                                          .name,
                                                      "instruments": [
                                                        ...?selectedWatchlist
                                                            .instruments
                                                            ?.map((e) =>
                                                                e.toJson())
                                                            .toList(),
                                                        {
                                                          "symbol":
                                                              stock?.symbol,
                                                          "exchange":
                                                              stock?.exchange,
                                                          "name": stock?.name,
                                                          "instrumentId": stock
                                                              ?.instrumentDataId,
                                                        }
                                                      ]
                                                    }
                                                  },
                                                  watchListId:
                                                      selectedWatchlistId!,
                                                );

                                                Navigator.pop(context);
                                                await Future.delayed(Duration(
                                                    milliseconds: 300));

                                                commonWidgets.showCustomToast(
                                                  parentContext,
                                                  message:
                                                      "stockAddedSuccessfully"
                                                          .tr
                                                          .replaceAll(
                                                              '{name}',
                                                              selectedWatchlist
                                                                      .name ??
                                                                  ""),
                                                  icon: Icon(Icons.check_circle,
                                                      color: colors.white),
                                                  iconBackgroundColor:
                                                      Colors.green,
                                                  backgroundColor:
                                                      const Color(0xFFECFFEA),
                                                  duration: const Duration(
                                                      seconds: 4),
                                                );
                                              } catch (e) {
                                                Navigator.pop(context);
                                                await Future.delayed(Duration(
                                                    milliseconds: 300));

                                                commonWidgets.showCustomToast(
                                                  parentContext,
                                                  message:
                                                      "failedToAddStock".tr,
                                                  icon: Icon(
                                                      Icons.error_outline,
                                                      color: colors.white),
                                                  iconBackgroundColor:
                                                      Colors.red,
                                                  backgroundColor:
                                                      colors.utilityToastColor,
                                                  duration: const Duration(
                                                      seconds: 4),
                                                );
                                              }
                                            }
                                          }
                                        : null,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
              // SizedBox(height: 4.h),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: AppTheme.updatedTheme,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: isDark
            ? const Color.fromARGB(0, 195, 28, 28)
            : const Color(0xFFECF5FF),
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(120),
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
            child: Container(
              color: colors.appbar,
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Padding(
                          padding: EdgeInsets.only(
                              left: 18.w, bottom: 15.h, top: 15.h),
                          child: Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFE7EDF8),
                            ),
                            child: Container(
                              width: 40,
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
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 5.h),
                            child: Text(
                              stock?.symbol ?? "",
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                                color: colors.white,
                              ),
                            ),
                          ),
                        ),
                        GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              showAddToWatchlistModal(context);
                            },
                            child: SvgPicture.asset("assets/icons/fav.svg")),
                        SizedBox(width: 14.w),
                        GestureDetector(
                          onTap: () {
                            locator<UserTracing>().trace(
                                ScreensTracing.backButton,
                                ScreensTracing.backButton,
                                ScreensTracing.backButton);
                            Get.back();
                            locator<UserTracing>().trace(
                                "",
                                ScreensTracing.searchStockScreen,
                                "Search Stock Button Tapped");
                            Get.to(() => SearchStockScreen());
                          },
                          child: Icon(
                            Icons.search,
                            size: 20.sp,
                          ),
                        ),
                        SizedBox(width: 14.w),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: isLoading,
                builder: (context, bool isLoadingValue, child) {
                  if (isLoadingValue) {
                    return SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 20.w, vertical: 26.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SkeletonAvatar(
                              style: SkeletonAvatarStyle(
                                width: 200.w,
                                height: 20.h,
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                            ),
                            SizedBox(height: 12.h),
                            SkeletonAvatar(
                              style: SkeletonAvatarStyle(
                                width: 120.w,
                                height: 32.h,
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                            ),
                            SizedBox(height: 8.h),
                            SkeletonAvatar(
                              style: SkeletonAvatarStyle(
                                width: 80.w,
                                height: 18.h,
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                            ),
                            SizedBox(height: 20.h),
                            SkeletonAvatar(
                              style: SkeletonAvatarStyle(
                                width: double.infinity,
                                height: 200.h,
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                            SizedBox(height: 20.h),
                            SkeletonAvatar(
                              style: SkeletonAvatarStyle(
                                width: double.infinity,
                                height: 150.h,
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (stock == null) {
                    return Center(
                      child: Text(
                        'noDataAvailable'.tr,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.sp,
                        ),
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 26.h,
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding:
                                            EdgeInsets.symmetric(vertical: 5.h),
                                        child: ConstrainedBox(
                                          constraints: BoxConstraints(
                                            maxWidth: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.85,
                                          ),
                                          child: Text(
                                            maxLines: 2,
                                            softWrap: true,
                                            overflow: TextOverflow.ellipsis,
                                            stock?.name ?? stock?.symbol ?? "",
                                            style: TextStyle(
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Text(
                                        "₹${stock?.ltp ?? 0.00}",
                                        style: const TextStyle(
                                            fontSize: 25,
                                            fontWeight: FontWeight.w500),
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        "${(stock?.changePct ?? 0).toStringAsFixed(2)}%",
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                          color: (stock?.changePct ?? 0) >= 0
                                              ? Colors.green
                                              : Colors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 10.h,
                            ),
                            CardSimple(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 0, vertical: 10.h),
                              margin: EdgeInsets.symmetric(
                                  horizontal: 16.w, vertical: 10.h),
                              borderRadius: 10.r,
                              color: Colors.transparent,
                              border: isDark
                                  ? Border.all(color: Colors.transparent)
                                  : null,
                              boxShadow: [],
                              child:
                                  StockAnalysisChart(securityId: instrumentId),
                            ),
                            SizedBox(height: 2.h),
                            CardExpandableSimple(
                              initiallyExpanded: true,
                              title: "performance".tr,
                              child: PerformanceWidget(
                                  instrumentId: instrumentId ?? "",
                                  currentPrice: stock?.ltp?.toDouble()),
                            ),
                            SizedBox(height: 10.h),
                            // CardExpandableSimple(
                            //   initiallyExpanded: true,
                            //   title: "fundamentalAnalysis".tr,
                            //   child: FundamentalWidget(
                            //       instrumentId: instrumentId ?? ""),
                            // ),
                            // CardExpandableSimple(
                            //   title: "Technical Indicators",
                            //   child: TechnicalWidget(
                            //       securityId: securityId ?? "",
                            //       name: stock?.name ?? ""),
                            // ),
                            // CardExpandableSimple(
                            //   title: "Industry Analysis",
                            //   child: IndustryWidget(
                            //     industryId: stock?.industry ?? "",
                            //   ),
                            // ),
                            SizedBox(height: 15.h),
                            NewsSectionWidget(
                              isDark: isDark,
                              sourceScreen: "${stock?.symbol} News",
                              searchKeyword: "${stock?.symbol}+stock+news",
                              onViewAll: () {
                                Get.back();
                                tradingController.selectedIndex.value = 3;
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            // SafeArea(
            //   top: false,
            //   left: false,
            //   right: false,
            //   bottom: true,
            //   child: Container(
            //     padding: EdgeInsets.only(
            //         top: 10.h, bottom: 15.h, left: 15.w, right: 15.w),
            //     decoration: BoxDecoration(
            //       color: colors.bottomBar,
            //       border: Border(
            //         top: BorderSide(
            //             width: 1.w,
            //             color:
            //                 isDark ? Colors.white.withOpacity(0.2) : Colors.grey),
            //       ),
            //     ),
            //     child: ValueListenableBuilder(
            //     valueListenable: isLoading,
            //     builder: (context, bool isLoadingValue, child) => isLoadingValue
            //         ? SizedBox()
            //         : Row(
            //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //             children: [
            //               Expanded(
            //                 child: commonWidgets.primaryButton(true,
            //                     decoration: BoxDecoration(
            //                       color: Color(0xFFFF2121),
            //                       borderRadius: BorderRadius.circular(10.r),
            //                     ), onTap: () {
            //                   showModalBottomSheet(
            //                       context: context,
            //                       isScrollControlled: true,
            //                       barrierColor: Colors.black.withOpacity(0.25),
            //                       shape: RoundedRectangleBorder(
            //                         borderRadius: BorderRadius.only(
            //                           topRight: Radius.circular(10.r),
            //                           topLeft: Radius.circular(10.r),
            //                         ),
            //                       ),
            //                       builder: (context) => Padding(
            //                             padding: EdgeInsets.only(
            //                               bottom: MediaQuery.of(context)
            //                                   .viewInsets
            //                                   .bottom,
            //                             ),
            //                             child: SingleChildScrollView(
            //                               child: SingleStockBuySell(
            //                                 direction: "sell",
            //                                 instrumentId: instrumentId ?? "",
            //                                 stock: stock!.symbol ?? "",
            //                                 price: num.parse(
            //                                     (stock?.ltp ?? 0).toString()),
            //                                 exchange: stock?.exchange,
            //                               ),
            //                             ),
            //                           ));
            //                 }, eventName: "sell".tr),
            //               ),
            //               SizedBox(
            //                 width: 15.w,
            //               ),
            //               Expanded(
            //                 child: commonWidgets.primaryButton(
            //                   true,
            //                   decoration: BoxDecoration(
            //                     color: Color(0xFF00BA8F),
            //                     borderRadius: BorderRadius.circular(10.r),
            //                   ),
            //                   onTap: () {
            //                     showModalBottomSheet(
            //                         context: context,
            //                         isScrollControlled: true,
            //                         barrierColor:
            //                             Colors.black.withOpacity(0.25),
            //                         shape: RoundedRectangleBorder(
            //                           borderRadius: BorderRadius.only(
            //                             topRight: Radius.circular(10.r),
            //                             topLeft: Radius.circular(10.r),
            //                           ),
            //                         ),
            //                         builder: (context) {
            //                           return Padding(
            //                             padding: EdgeInsets.only(
            //                               bottom: MediaQuery.of(context)
            //                                   .viewInsets
            //                                   .bottom,
            //                             ),
            //                             child: SingleChildScrollView(
            //                               child: SingleStockBuySell(
            //                                 direction: "buy",
            //                                 instrumentId: instrumentId ?? "",
            //                                 stock: stock?.symbol ?? "",
            //                                 price: num.parse(
            //                                     (stock?.ltp ?? 0).toString()),
            //                                 exchange: stock?.exchange ?? "",
            //                               ),
            //                             ),
            //                           );
            //                         });
            //                   },
            //                   eventName: "buy".tr,
            //                 ),
            //               ),
            //             ],
            //           ),
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}

class CardSimple extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? color;
  final List<BoxShadow>? boxShadow;
  final BoxBorder? border;

  const CardSimple(
      {Key? key,
      required this.child,
      this.padding,
      this.margin,
      this.color,
      this.boxShadow,
      this.border,
      this.borderRadius = 4.0})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      // color: cardColor,
      margin: margin ??
          const EdgeInsets.only(right: 10.0, left: 10.0, top: 10, bottom: 10),
      padding: padding ??
          const EdgeInsets.only(right: 10.0, left: 10.0, top: 10, bottom: 10),
      decoration: BoxDecoration(
          color: color ?? (isDark ? Colors.black : Colors.white),
          borderRadius: BorderRadius.circular(borderRadius),
          border: border ??
              (isDark
                  ? Border.all(color: Colors.white.withOpacity(0.2))
                  : null),
          boxShadow: boxShadow ??
              const [
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, 0.1),
                  spreadRadius: 1,
                  blurRadius: 2,
                  offset: Offset(0, 0), // changes position of shadow
                ),
              ]),
      // decoration: BoxDecoration(
      //   boxShadow: const [
      //     BoxShadow(blurRadius: 1, color: Colors.black12, offset: Offset(0, 1))
      //   ], // Make rounded corner of border

      //   borderRadius: BorderRadius.only(
      //       topRight: Radius.circular(borderRadius),
      //       bottomRight: Radius.circular(borderRadius),
      //       topLeft: Radius.circular(borderRadius),
      //       bottomLeft: Radius.circular(borderRadius)),
      // ),
      child: child,
    );
  }
}
