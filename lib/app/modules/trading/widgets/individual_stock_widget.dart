// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:thefatmoney/app/data/network/api_repo/trading_api_repo/trading_api.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';

import '../../../../di/di.dart';
import '../../../routes/app_pages.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/trading_controller.dart';
import '../model/stock_price_model.dart';
import '../model/trending_stock_model.dart';
import 'helper.dart';

class IndividualStockWidget extends StatefulWidget {
  final TopGainersData stockData;
  final bool loadChart;
  
  const IndividualStockWidget({
    Key? key,
    required this.stockData,
    this.loadChart = false, // Default to NOT loading chart to avoid API calls
  }) : super(key: key);

  @override
  State<IndividualStockWidget> createState() => _IndividualStockWidgetState();
}

class _IndividualStockWidgetState extends State<IndividualStockWidget> {
  ValueNotifier<double> maxHigh = ValueNotifier(0.0);
  ValueNotifier<double> minLow = ValueNotifier(0.0);
  ValueNotifier<List<StockPriceTimeSery>> timeSeries = ValueNotifier([]);
  ValueNotifier<bool> isLoading = ValueNotifier(false);
  TradingController tradingController = Get.find<TradingController>();
  bool _hasLoadedData = false;

  @override
  void initState() {
    super.initState();
  }

  Future<void> fetchStockPrice() async {
    if (_hasLoadedData || isLoading.value) return;
    
    isLoading.value = true;
    _hasLoadedData = true;

    try {
      final stockChartData = await tradingApis.getInstrumentTimeSeriesById(
        instrumentId: widget.stockData.id,
        from: DateFormat('yyyy-MM-dd')
            .format(DateTime.now().subtract(const Duration(days: 365))),
        to: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      );

      timeSeries.value = stockChartData.rows ?? [];

      if (timeSeries.value.isNotEmpty) {
        fetchCandles();
      }
    } catch (e) {
      print("Error fetching stock price: $e");
    } finally {
      isLoading.value = false;
    }
  }

  fetchCandles() {
    if (timeSeries.value.isEmpty) {
      maxHigh.value = 0;
      minLow.value = 0;
      return;
    }

    maxHigh.value = timeSeries.value.map((candle) => candle.close).reduce(
            (maxValue, currentValue) => (maxValue! > currentValue!)
                ? maxValue.ceilToDouble()
                : currentValue.ceilToDouble()) ??
        0;

    minLow.value = timeSeries.value.map((candle) => candle.close).reduce(
            (minValue, currentValue) => (minValue! < currentValue!)
                ? minValue.floorToDouble()
                : currentValue.floorToDouble()) ??
        0;
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Only load chart data if explicitly requested
    if (widget.loadChart && !_hasLoadedData) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        fetchStockPrice();
      });
    }
    
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        locator<UserTracing>().trace(
            "",
            ScreensTracing.stockAnalysisScreen.name,
            ScreensTracing
                .stockAnalysisScreen.action.stockAnalysisScreenStockButton,
            params: {"stock_name": widget.stockData..name});
        Get.toNamed(Routes.STOCK_ANALYSIS,
            parameters: {"instrumentId": widget.stockData.id.toString()});
      },
      child: Container(
            margin: EdgeInsets.only(right: 12.w),
            padding:
                EdgeInsets.only(right: 10.w, left: 10.w, top: 10.h, bottom: 8.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colors.linearGradient1,
                    colors.linearGradient2,
                    colors.linearGradient1,
                  ]),
              border: Border.all(
                color: isDark
                    ? Color(0xFFB0B0B0).withOpacity(0.2)
                    : const Color(0xFF000000).withOpacity(0.12),
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
                // mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 6.h),
                  Text(
                    widget.stockData.symbol ?? "",
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : const Color(0xFF343434),
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    "₹ ${formatNumericCurrency(widget.stockData.ltp)}",
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white : Colors.black),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        (widget.stockData.pnl ?? 0).isNegative
                            ? "${(widget.stockData.pnl ?? 0).toStringAsFixed(2)}%"
                            : "+${(widget.stockData.pnl ?? 0).toStringAsFixed(2)}%",
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: (widget.stockData.pnl ?? 0).isNegative
                                ? Colors.red
                                : Colors.green),
                      ),
                      // Show trending icon instead of chart when loadChart is false
                      widget.loadChart
                          ? Container(
                              margin: EdgeInsets.only(left: 3),
                              height: 20,
                              width: 34,
                              child: ValueListenableBuilder(
                                valueListenable: maxHigh,
                                builder: (context, double maxHighvalue, child) =>
                                    ValueListenableBuilder(
                                  valueListenable: minLow,
                                  builder: (context, double minLowvalue, child) =>
                                      ValueListenableBuilder(
                                    valueListenable: timeSeries,
                                    builder: (context,
                                        List<StockPriceTimeSery> timeSeriesValue,
                                        child) {
                                      if (timeSeriesValue.isEmpty) {
                                        return SizedBox();
                                      }
                                      return SfCartesianChart(
                                        margin: EdgeInsets.zero,
                                        plotAreaBorderColor: Colors.transparent,
                                        borderWidth: 0,
                                        borderColor: Colors.transparent,
                                        plotAreaBorderWidth: 0,
                                        enableAxisAnimation: false,
                                        primaryYAxis: NumericAxis(
                                            isVisible: false,
                                            majorTickLines:
                                                const MajorTickLines(width: 0),
                                            borderColor: Colors.transparent,
                                            axisLine: const AxisLine(width: 0),
                                            borderWidth: 0,
                                            maximum: maxHighvalue,
                                            minimum: minLowvalue,
                                            opposedPosition: true,
                                            interactiveTooltip:
                                                const InteractiveTooltip(
                                              enable: false,
                                            )),
                                        primaryXAxis: DateTimeAxis(isVisible: false),
                                        series: [
                                          SplineAreaSeries<StockPriceTimeSery,
                                              DateTime>(
                                            dataSource: timeSeriesValue,
                                            borderColor:
                                                (widget.stockData.pnl ?? 0).isNegative
                                                    ? Colors.red
                                                    : Colors.green,
                                            borderWidth: 1,
                                            xValueMapper: (data, _) =>
                                                DateTime.parse(data.date!),
                                            yValueMapper: (data, _) => data.close,
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                isDark
                                                    ? (widget.stockData.pnl ?? 0)
                                                            .isNegative
                                                        ? Color(0xFF992069)
                                                        : Color(0xFF20993B)
                                                    : (widget.stockData.pnl ?? 0)
                                                            .isNegative
                                                        ? const Color(0xFFF1CAC2)
                                                        : const Color(0xFFC1F0E5),
                                                isDark
                                                    ? (widget.stockData.pnl ?? 0)
                                                            .isNegative
                                                        ? Color(0xFF891394)
                                                            .withOpacity(0)
                                                        : Color(0xFF135E94)
                                                            .withOpacity(0)
                                                    : (widget.stockData.pnl ?? 0)
                                                            .isNegative
                                                        ? const Color(0xFFF8E8E5)
                                                            .withOpacity(0)
                                                        : const Color(0xFFEFF9F8)
                                                            .withOpacity(0),
                                              ],
                                            ),
                                          )
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ),
                            )
                          : Icon(
                              (widget.stockData.pnl ?? 0).isNegative
                                  ? Icons.trending_down
                                  : Icons.trending_up,
                              size: 20,
                              color: (widget.stockData.pnl ?? 0).isNegative
                                  ? Colors.red
                                  : Colors.green,
                            ),
                    ],
                  )
                ])),
    );
  }
}
