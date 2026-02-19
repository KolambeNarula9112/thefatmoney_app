import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:skeletons/skeletons.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';

import '../../../data/network/api_repo/trading_api_repo/trading_api.dart';
import '../model/stock_price_model.dart';
import '../views/stock_analysis_chart_fullscreen.dart';

class StockAnalysisChart extends StatefulWidget {
  final String? securityId;
  const StockAnalysisChart({Key? key, this.securityId}) : super(key: key);

  @override
  State<StockAnalysisChart> createState() => _StockAnalysisChartState();
}

class _StockAnalysisChartState extends State<StockAnalysisChart> {
  String _chartType = "line";
  num selectedYearRange = 12;
  List<StockPriceTimeSery> candles = [];
  bool themeIsDark = false;
  ValueNotifier<double> maxHigh = ValueNotifier(0.0);
  ValueNotifier<double> minLow = ValueNotifier(0.0);
  late TrackballBehavior _trackballBehaviorLine;
  late TrackballBehavior _trackballBehaviorBar;

  @override
  void initState() {
    _trackballBehaviorLine = TrackballBehavior(
        tooltipSettings: const InteractiveTooltip(
            canShowMarker: false, format: 'point.y • point.x'),
        enable: true,
        activationMode: ActivationMode.singleTap);
    _trackballBehaviorBar = TrackballBehavior(
        tooltipSettings: const InteractiveTooltip(
            canShowMarker: false,
            format:
                'Date: point.x\nLow: point.low\nHigh: point.high\nOpen: point.open\nClose: point.close'),
        enable: true,
        activationMode: ActivationMode.singleTap);
    fetchCandles().then((value) {
      if (mounted) {
        setState(() {
          candles = value;
          debugPrint(candles
              .map((e) => e.close)
              .reduce((value, element) => value! < element! ? value : element)
              .toString());
          debugPrint(candles
              .map((e) => e.close)
              .reduce((value, element) => value! > element! ? value : element)
              .toString());
        });
      }
      calculateMinMaxValues(candles, selectedYearRange);
    });
    super.initState();
  }

  Future<List<StockPriceTimeSery>> fetchCandles() async {
    TimeSeriesModel? stockAnalysisChartModel =
        await tradingApis.getInstrumentTimeSeriesById(
      instrumentId: Uri.encodeComponent(widget.securityId ?? ''),
      from: DateFormat('yyyy-MM-dd')
          .format(DateTime.now()
              .subtract(Duration(days: (selectedYearRange * 30).toInt())))
          .toString(),
      to: DateFormat('yyyy-MM-dd').format(DateTime.now()).toString(),
    );
    final rows = stockAnalysisChartModel.rows ?? [];
    
    // Sort by date ascending
    rows.sort((a, b) {
      final dateA = DateTime.parse(a.date ?? DateTime.now().toString());
      final dateB = DateTime.parse(b.date ?? DateTime.now().toString());
      return dateA.compareTo(dateB);
    });
    
    // Remove duplicates based on date (keep first occurrence)
    final Map<String, StockPriceTimeSery> uniqueMap = {};
    for (var row in rows) {
      if (row.date != null && !uniqueMap.containsKey(row.date)) {
        uniqueMap[row.date!] = row;
      }
    }
    
    return uniqueMap.values.toList();
  }

  updateSelectedDateRange(range) {
    setState(() {
      selectedYearRange = range;
    });
    fetchCandles().then((value) {
      if (mounted) {
        setState(() {
          candles = value;
          debugPrint(candles
              .map((e) => e.close)
              .reduce((value, element) => value! < element! ? value : element)
              .toString());
          debugPrint(candles
              .map((e) => e.close)
              .reduce((value, element) => value! > element! ? value : element)
              .toString());
        });
        calculateMinMaxValues(candles, selectedYearRange);
      }
    });
  }

  calculateMinMaxValues(
      List<StockPriceTimeSery>? candles, num selectedYearRange) {
    if (candles != null && candles.isNotEmpty) {
      // Extracting all close values as doubles, filtering out nulls
      final closes = candles
          .map((candle) => candle.close)
          .where((val) => val != null)
          .map((val) => val!.toDouble())
          .toList();
      
      if (closes.isEmpty) {
        maxHigh.value = 100.0;
        minLow.value = 0.0;
        return;
      }
      
      double maxValue = closes.reduce((a, b) => a > b ? a : b);
      double minValue = closes.reduce((a, b) => a < b ? a : b);
      
      // If all values are equal, add a small range
      if (maxValue == minValue) {
        final base = maxValue;
        maxValue = base + (base * 0.1).abs() + 1.0;
        minValue = base - (base * 0.1).abs() - 1.0;
        if (minValue < 0) minValue = 0;
      } else {
        // Add 10% padding for better visualization
        final range = maxValue - minValue;
        final padding = range * 0.1;
        maxHigh.value = maxValue + padding;
        minLow.value = minValue - padding;
        if (minLow.value < 0) minLow.value = 0;
        return;
      }
      
      maxHigh.value = maxValue;
      minLow.value = minValue;
    }
    debugPrint('maxHigh: ${maxHigh.value}, minLow: ${minLow.value}');
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Column(children: [
        Container(
            height: 200.h,
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: candles.isEmpty
                ? SkeletonAvatar(
                    style: SkeletonAvatarStyle(
                      borderRadius: BorderRadius.circular(8.r),
                      width: double.infinity,
                      height: 200.h,
                    ),
                  )
                : ValueListenableBuilder(
              valueListenable: maxHigh,
              builder: (context, double maxHighValue, child) =>
                  ValueListenableBuilder(
                valueListenable: minLow,
                builder: (context, double minLowValue, child) =>
                    SfCartesianChart(
                        plotAreaBorderColor: Colors.transparent,
                        borderWidth: 0,
                        borderColor: Colors.transparent,
                        plotAreaBorderWidth: 0,
                        enableAxisAnimation: false,
                        // zoomPanBehavior: ZoomPanBehavior(
                        //   enablePinching: true,
                        //   enablePanning: true,
                        //   enableSelectionZooming: true,
                        // ),
                        trackballBehavior: _chartType == 'line'
                            ? _trackballBehaviorLine
                            : _trackballBehaviorBar,
                        // tooltipBehavior: TooltipBehavior(
                        //     enable: true,
                        //     builder: (dynamic data,
                        //         dynamic point,
                        //         dynamic series,
                        //         int pointIndex,
                        //         int seriesIndex) {
                        //       var dateString =
                        //           '${(point.x.day)}-${(point.x.month)}-${(point.x.year)}';
                        //       return Container(
                        //           padding: const EdgeInsets.all(10),
                        //           child: _chartType == 'line'
                        //               ? Text(
                        //                   '$dateString: ₹${point.y}',
                        //                   style: const TextStyle(
                        //                       color: Colors.black),
                        //                 )
                        //               : Column(
                        //                   mainAxisAlignment:
                        //                       MainAxisAlignment.start,
                        //                   crossAxisAlignment:
                        //                       CrossAxisAlignment.start,
                        //                   mainAxisSize: MainAxisSize.min,
                        //                   children: [
                        //                     Text(
                        //                       dateString,
                        //                       style: const TextStyle(
                        //                           color: Colors.white),
                        //                     ),
                        //                     Text(
                        //                       'Low: ₹${point.low}',
                        //                       style: const TextStyle(
                        //                           color: Colors.white),
                        //                     ),
                        //                     Text(
                        //                       'High: ₹${point.high}',
                        //                       style: const TextStyle(
                        //                           color: Colors.white),
                        //                     ),
                        //                     Text(
                        //                       'Open: ₹${point.open}',
                        //                       style: const TextStyle(
                        //                           color: Colors.white),
                        //                     ),
                        //                     Text(
                        //                       'Close: ₹${point.close}',
                        //                       style: const TextStyle(
                        //                           color: Colors.white),
                        //                     ),
                        //                   ],
                        //                 ));
                        //     }),

                        // tooltipBehavior: TooltipBehavior(enable: true, header: ""),
                        primaryYAxis: NumericAxis(
                            // isVisible: false,
                            labelStyle: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w400,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                            majorGridLines: MajorGridLines(
                                color:
                                    const Color(0xFF000000).withOpacity(0.08)),
                            majorTickLines: const MajorTickLines(
                                width: 0, color: Colors.transparent),
                            borderColor: Colors.transparent,
                            axisLine: const AxisLine(
                                width: 0, color: Colors.transparent),
                            borderWidth: 0,
                            maximum: candles.isNotEmpty && maxHighValue > 0 ? maxHighValue : null,
                            minimum: candles.isNotEmpty && minLowValue >= 0 ? minLowValue : null,
                            opposedPosition: true,
                            isVisible: false,
                            interactiveTooltip: const InteractiveTooltip(
                              enable:
                                  true, // when crosshair is used, this controls whether tooltip shows on y-axis
                            )),
                        primaryXAxis: DateTimeCategoryAxis(
                          dateFormat: selectedYearRange == 1
                              ? DateFormat('dd MMM')
                              : DateFormat('dd MMM yy'),
                          labelStyle: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                          // isVisible: false,
                          majorGridLines: MajorGridLines(
                              color: const Color(0xFF000000).withOpacity(0.03)),
                          majorTickLines: const MajorTickLines(
                              width: 0, color: Colors.transparent),
                          axisLine: const AxisLine(
                              width: 0, color: Colors.transparent),
                          borderColor: Colors.transparent, borderWidth: 0,
                          autoScrollingMode: AutoScrollingMode.end,
                          autoScrollingDeltaType: DateTimeIntervalType.months,
                          //maximum: DateTime(2021, 1, 1),
                          // minimum: DateTime(2022, 8, 30),
                          // visibleMinimum: candles.first.date,
                          // visibleMaximum: DateTime.now(),
                          // set maximum value from the range controller
                          // visibleMaximum: rangeController.end,
                          // set minimum value from the range controller
                          // visibleMinimum: rangeController.start,
                          interactiveTooltip: const InteractiveTooltip(
                            enable:
                                true, // when crosshair is used, this controls whether tooltip shows on y-axis
                          ),
                        ),
                        series: <CartesianSeries>[
                      // Renders CandleSeries
                      if (_chartType == "holc")
                        CandleSeries<StockPriceTimeSery, DateTime>(
                          dataSource: candles,
                          xValueMapper: (StockPriceTimeSery data, _) =>
                              DateTime.parse(
                                  data.date ?? DateTime.now().toString()),
                          lowValueMapper: (StockPriceTimeSery data, _) =>
                              (data.low ?? 0).toDouble(),
                          highValueMapper: (StockPriceTimeSery data, _) =>
                              (data.high ?? 0).toDouble(),
                          openValueMapper: (StockPriceTimeSery data, _) =>
                              (data.open ?? 0).toDouble(),
                          closeValueMapper: (StockPriceTimeSery data, _) =>
                              (data.close ?? 0).toDouble(),
                          animationDuration: 0,
                          enableSolidCandles: true,
                        ),

                      if (_chartType == "line")
                        SplineAreaSeries<StockPriceTimeSery, DateTime>(
                            dataSource: candles,
                            // borderColor: L_PRIMARY_COLOR,
                            borderWidth: 1.28.w,
                            xValueMapper: (StockPriceTimeSery data, _) =>
                                DateTime.parse(
                                    data.date ?? DateTime.now().toString()),
                            yValueMapper: (StockPriceTimeSery data, _) =>
                                (data.close ?? 0).toDouble(),
                            gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  const Color(0xFF00BA8F).withOpacity(0.3),
                                  const Color(0xFFFFFFFF).withOpacity(0.0),
                                ]))
                    ]),
              ),
            )),
        SizedBox(height: 10.h),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _timeButton(() {
                    updateSelectedDateRange(1);
                  }, 1, "1M", isDark),
                  _timeButton(() {
                    updateSelectedDateRange(3);
                  }, 3, "3M", isDark),
                  _timeButton(() {
                    updateSelectedDateRange(6);
                  }, 6, "6M", isDark),
                  _timeButton(() {
                    updateSelectedDateRange(12);
                  }, 12, "1Y", isDark),
                ],
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: candles.isEmpty ? null : () {
                      Get.to(
                        () => StockAnalysisChartFullScreen(
                          securityId: widget.securityId,
                          initialCandles: candles,
                          initialSelectedYearRange: selectedYearRange,
                          initialMaxHigh: maxHigh.value,
                          initialMinLow: minLow.value,
                        ),
                      );
                    },
                    child: Opacity(
                      opacity: candles.isEmpty ? 0.3 : 1.0,
                      child: SvgPicture.asset('assets/icons/maximize.svg',
                          color: isDark ? Colors.white : null),
                    ),
                  ),
                  SizedBox(
                    width: 13.w,
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _chartType != "line"
                            ? _chartType = "line"
                            : _chartType = "holc";
                      });
                    },
                    child: _chartType == "line"
                        ? SvgPicture.asset(
                            'assets/icons/chart_line.svg',
                            color: isDark ? colors.blueColor : null,
                          )
                        : Image.asset('assets/icons/chart_bar.png',
                            color: isDark ? colors.blueColor : null),
                  ),
                ],
              )
            ],
          ),
        ),
      ]),
    );
  }

  Widget _timeButton(
      void Function()? onTap, int timePreiod, String text, bool isDark) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 24.h,
        width: 37.w,
        margin: EdgeInsets.only(right: 8.w),
        decoration: BoxDecoration(
            color: selectedYearRange == timePreiod ? Color(0xFF2885FF) : null,
            borderRadius: BorderRadius.circular(4.r)),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w400,
                color: Colors.white),
          ),
        ),
      ),
    );
  }
}
