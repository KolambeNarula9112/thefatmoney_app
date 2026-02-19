import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../../../di/di.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/trading_controller.dart';
import '../widgets/search_component.dart';
import 'search_stock_screen.dart';

class TopStocksExpandedScreen extends StatefulWidget {
  final bool isGainerStocks;
  const TopStocksExpandedScreen({super.key, required this.isGainerStocks});

  @override
  State<TopStocksExpandedScreen> createState() =>
      _TopStocksExpandedScreenState();
}

class _TopStocksExpandedScreenState extends State<TopStocksExpandedScreen> {
  final TradingController tradingController = Get.find<TradingController>();
  int offset = 10;
  final _debouncer = Debouncer(delay: Duration(milliseconds: 500));

  ValueNotifier<bool> isMarketPlaceSort = ValueNotifier<bool>(false);
  ValueNotifier<bool> isPnlSort = ValueNotifier<bool>(false);
  ValueNotifier<bool> searchActive = ValueNotifier<bool>(false);

  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      offset = 0;
      widget.isGainerStocks
          ? await tradingController.getInstrumentTopGainer(offset: offset)
          : await tradingController.getInstrumentTopLooser(offset: offset);
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: AppTheme.maindashboardTheme,
      child: Scaffold(
        backgroundColor: isDark
            ? const Color.fromARGB(0, 195, 28, 28)
            : const Color(0xFFECF5FF),
        appBar: _buildAppBar(),
        body: Container(
          transform: Matrix4.translationValues(0, -20, 0),
          height: Get.height,
          width: Get.width,
          decoration: AppTheme.billTheme,
          child: Padding(
            padding: EdgeInsets.only(
                left: 10.w, right: 10.w, top: 40.h, bottom: 20.h),
            child: Column(
              children: [
                _buildTableHeader(),
                Divider(
                  color: isDark
                      ? Colors.white.withOpacity(0.2)
                      : Colors.black.withOpacity(0.1),
                  height: 20.h,
                ),
                Expanded(child: _buildStockList()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(120),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        child: Container(
          color: colors.appbar,
          child: SafeArea(
            child: Row(
              children: [
                Padding(
                  padding: EdgeInsets.only(left: 18.w, bottom: 15.h, top: 15.h),
                  child: CircleAvatar(
                    backgroundColor: const Color(0xFFE7EDF8),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black),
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
                SizedBox(width: 12.w),
                Expanded(
                  child: ValueListenableBuilder(
                    valueListenable: searchActive,
                    builder: (context, bool searchActiveValue, child) {
                      return searchActiveValue
                          ? SizedBox(
                              height: 40.h,
                              child: SearchComponent(
                                enabled: true,
                                controller: searchController,
                                suffixIcon: IconButton(
                                  icon: Icon(Icons.close,
                                      color: Colors.white, size: 16.r),
                                  onPressed: () {
                                    FocusScope.of(context).unfocus();
                                    searchController.clear();
                                    searchActive.value = false;
                                    widget.isGainerStocks
                                        ? tradingController.searchGainers("")
                                        : tradingController.searchLosers("");
                                  },
                                ),
                                onChange: (value) {
                                  _debouncer(() {
                                    widget.isGainerStocks
                                        ? tradingController.searchGainers(value)
                                        : tradingController.searchLosers(value);
                                  });
                                },
                                toScreen: "home_screen",
                                width: MediaQuery.of(context).size.width * 0.65,
                                hintText: '${"search".tr}...',
                              ),
                            )
                          : Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    widget.isGainerStocks
                                        ? "todaysGainers".tr
                                        : "todaysLosers".tr,
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => searchActive.value = true,
                                  child: Icon(Icons.search, size: 20.sp),
                                ),
                              ],
                            );
                    },
                  ),
                ),
                SizedBox(width: 14.w),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTableHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _headerCell("stock".tr),
        ValueListenableBuilder(
          valueListenable: isMarketPlaceSort,
          builder: (context, bool val, _) => GestureDetector(
            onTap: () {
              isMarketPlaceSort.value = !val;
              widget.isGainerStocks
                  ? tradingController.sortGainersByLTP(isMarketPlaceSort.value)
                  : tradingController.sortLosersByLTP(isMarketPlaceSort.value);
            },
            child: _headerCell("marketPrice".tr, sortable: true),
          ),
        ),
        ValueListenableBuilder(
          valueListenable: isPnlSort,
          builder: (context, bool val, _) => GestureDetector(
            onTap: () {
              isPnlSort.value = !val;
              widget.isGainerStocks
                  ? tradingController.sortGainersByPNL(isPnlSort.value)
                  : tradingController.sortLosersByPNL(isPnlSort.value);
            },
            child: _headerCell(
                widget.isGainerStocks ? "gainers".tr : "loosers".tr,
                sortable: true),
          ),
        ),
      ],
    );
  }

  Widget _headerCell(String text, {bool sortable = false}) {
    return Row(
      children: [
        Text(
          text,
          style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              color: const Color(0xFFB0B2BA)),
        ),
        if (sortable) ...[
          SizedBox(width: 5.w),
          SvgPicture.asset("assets/icons/up_down.svg", width: 5.3.w),
        ],
      ],
    );
  }

  Widget _buildStockList() {
    return Obx(() {
      final isInitialLoading = widget.isGainerStocks
          ? tradingController.isTopGainerLoading.value
          : tradingController.isTopLooserLoading.value;

      if (isInitialLoading) {
        return Center(
          child: CircularProgressIndicator(
            color: colors.mediumBlue,
          ),
        );
      }

      final stocks = widget.isGainerStocks
          ? tradingController.gainingStocks
          : tradingController.topLooserStocks;

      if (stocks.isEmpty) {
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

      return NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification scrollInfo) {
          if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
            if (widget.isGainerStocks) {
              if (tradingController.canLoadMoreGainers &&
                  !tradingController.isLoadingMoreGainers.value) {
                offset += 10;
                tradingController.getInstrumentTopGainer(offset: offset);
              }
            } else {
              if (tradingController.canLoadMoreLoosers &&
                  !tradingController.isLoadingMoreLoosers.value) {
                offset += 10;
                tradingController.getInstrumentTopLooser(offset: offset);
              }
            }
          }
          return false;
        },
        child: ListView.builder(
          itemCount: stocks.length + 1,
          cacheExtent: 500,
          itemBuilder: (context, index) {
            if (index == stocks.length) {
              return Obx(() {
                final isLoadingMore = widget.isGainerStocks
                    ? tradingController.isLoadingMoreGainers.value
                    : tradingController.isLoadingMoreLoosers.value;
                return isLoadingMore
                    ? Padding(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        child: Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colors.mediumBlue,
                            ),
                          ),
                        ),
                      )
                    : const SizedBox.shrink();
              });
            }

            final stock = stocks[index];
            return RepaintBoundary(
              child: GestureDetector(
                key: ValueKey(stock.id ?? stock.symbol ?? index),
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  locator<UserTracing>().trace(
                      "",
                      ScreensTracing.stockAnalysisScreen.name,
                      ScreensTracing.stockAnalysisScreen.action
                          .stockAnalysisScreenStockButton,
                      params: {"stock_name": "${stock.name ?? ""} "});
                  Get.toNamed(Routes.STOCK_ANALYSIS, parameters: {
                    "instrumentId": stock.symbol ?? "",
                  });
                },
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                            flex: 2,
                            child: Text(stock.symbol ?? "N/A",
                                style: TextStyle(fontSize: 14.sp))),
                        Expanded(
                            flex: 2,
                            child: Text((stock.ltp ?? 0).toStringAsFixed(2),
                                style: TextStyle(fontSize: 14.sp))),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                stock.pnl?.toStringAsFixed(2) ?? "N/A",
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: (stock.pnl ?? 0) > 0
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ),
                              Text(
                                "${stock.pnlPct?.toStringAsFixed(2) ?? "N/A"}%",
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: (stock.pnlPct ?? 0) > 0
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Divider(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white.withOpacity(0.2)
                          : Colors.black.withOpacity(0.1),
                      height: 20.h,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    });
  }
}
