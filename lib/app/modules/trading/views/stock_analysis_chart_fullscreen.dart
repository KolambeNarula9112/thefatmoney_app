import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:skeletons/skeletons.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../../../data/network/api_repo/trading_api_repo/trading_api.dart';
import '../../../theme/app_colors.dart';
import '../model/stock_price_model.dart';

class StockAnalysisChartFullScreen extends StatefulWidget {
  final String? securityId;
  final List<StockPriceTimeSery>? initialCandles;
  final num? initialSelectedYearRange;
  final double? initialMaxHigh;
  final double? initialMinLow;
  const StockAnalysisChartFullScreen(
      {Key? key, this.securityId, this.initialCandles, this.initialSelectedYearRange, this.initialMaxHigh, this.initialMinLow})
      : super(key: key);

  @override
  State<StockAnalysisChartFullScreen> createState() =>
      _StockAnalysisChartFullScreenState();
}

class _StockAnalysisChartFullScreenState
    extends State<StockAnalysisChartFullScreen> {
  late num selectedYearRange;
  late List<StockPriceTimeSery> candles;
  ValueNotifier<double> maxHigh = ValueNotifier(0.0);
  ValueNotifier<double> minLow = ValueNotifier(0.0);
  late TrackballBehavior _trackballBehaviorLine;

  @override
  void initState() {
    super.initState();
    debugPrint('=== FULLSCREEN CHART initState START ===');
    // Initialize with passed data or defaults
    candles = widget.initialCandles ?? [];
    selectedYearRange = widget.initialSelectedYearRange ?? 12;
    debugPrint('Candles count: ${candles.length}');
    
    if (candles.length > 500) {
     // debugPrint('Applying LTTB sampling from ${candles.length} to ~500 points');
      candles = _lttbDownsample(candles, 500);
      //debugPrint('Sampled to ${candles.length} candles');
    }
    
   // debugPrint('Selected year range: $selectedYearRange');
    
    // Lock orientation to landscape
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _trackballBehaviorLine = TrackballBehavior(
        tooltipSettings: const InteractiveTooltip(
            canShowMarker: false, format: 'point.y • point.x'),
        enable: true,
        activationMode: ActivationMode.singleTap);
  //  debugPrint('Trackball behavior initialized');
    if (widget.initialMaxHigh != null && widget.initialMinLow != null) {
     // debugPrint('Using pre-calculated min/max values');
      maxHigh.value = widget.initialMaxHigh!;
      minLow.value = widget.initialMinLow!;
     // debugPrint('maxHigh: ${maxHigh.value}, minLow: ${minLow.value}');
    } else if (candles.isEmpty) {
      //debugPrint('No initial candles, fetching from API...');
      fetchCandles().then((value) {
        ////debugPrint('Fetched ${value.length} candles');
        if (mounted) {
          setState(() {
            candles = value;
          });
        }
        calculateMinMaxValues(candles, selectedYearRange);
      });
    } else {
     // debugPrint('Calculating min/max values from candles');
      calculateMinMaxValues(candles, selectedYearRange);
    }
   // debugPrint('=== FULLSCREEN CHART initState END ===');
  }

  @override
  void dispose() {
    //debugPrint('=== FULLSCREEN CHART dispose START ===');
    // Reset orientation to portrait when leaving
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]).then((_) {
    //  debugPrint('Orientation reset to portrait');
    });
    super.dispose();
    //debugPrint('=== FULLSCREEN CHART dispose END ===');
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
        });
        calculateMinMaxValues(candles, selectedYearRange);
      }
    });
  }

  calculateMinMaxValues(
      List<StockPriceTimeSery>? candles, num selectedYearRange) {
   // debugPrint('calculateMinMaxValues called with ${candles?.length ?? 0} candles');
    if (candles != null && candles.isNotEmpty) {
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

      if (maxValue == minValue) {
        final base = maxValue;
        maxValue = base + (base * 0.1).abs() + 1.0;
        minValue = base - (base * 0.1).abs() - 1.0;
        if (minValue < 0) minValue = 0;
      } else {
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

  // Largest Triangle Three Buckets (LTTB) downsampling algorithm
  List<StockPriceTimeSery> _lttbDownsample(
      List<StockPriceTimeSery> data, int threshold) {
    if (data.length <= threshold) return data;

    final sampled = <StockPriceTimeSery>[];
  
    sampled.add(data[0]);
    final bucketSize = (data.length - 2) / (threshold - 2);

    int a = 0;

    for (int i = 0; i < threshold - 2; i++) {
      int avgRangeStart = ((i + 1) * bucketSize).floor() + 1;
      int avgRangeEnd = ((i + 2) * bucketSize).floor() + 1;
      if (avgRangeEnd >= data.length) avgRangeEnd = data.length;

      double avgX = 0;
      double avgY = 0;
      int avgRangeLength = avgRangeEnd - avgRangeStart;

      for (int j = avgRangeStart; j < avgRangeEnd; j++) {
        avgX += j.toDouble();
        avgY += (data[j].close ?? 0).toDouble();
      }
      avgX /= avgRangeLength;
      avgY /= avgRangeLength;
      int rangeStart = ((i + 0) * bucketSize).floor() + 1;
      int rangeEnd = ((i + 1) * bucketSize).floor() + 1;
      final pointAX = a.toDouble();
      final pointAY = (data[a].close ?? 0).toDouble();

      double maxArea = -1;
      int maxAreaPoint = rangeStart;

      for (int j = rangeStart; j < rangeEnd; j++) {
        final pointX = j.toDouble();
        final pointY = (data[j].close ?? 0).toDouble();
        
        final area = ((pointAX - avgX) * (pointY - pointAY) -
                (pointAX - pointX) * (avgY - pointAY))
            .abs();

        if (area > maxArea) {
          maxArea = area;
          maxAreaPoint = j;
        }
      }

      sampled.add(data[maxAreaPoint]);
      a = maxAreaPoint;
    }
    sampled.add(data[data.length - 1]);

    return sampled;
  }

  @override
  Widget build(BuildContext context) {
    // debugPrint('=== FULLSCREEN CHART build START ===');
    // debugPrint('Building with ${candles.length} candles');
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B1831) : Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // Chart (Full screen with minimal padding)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              child: candles.isEmpty
                      ? SkeletonAvatar(
                          style: SkeletonAvatarStyle(
                            borderRadius: BorderRadius.circular(8.r),
                            width: double.infinity,
                            height: double.infinity,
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
                              trackballBehavior: _trackballBehaviorLine,
                              primaryYAxis: NumericAxis(
                                labelStyle: TextStyle(
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w400,
                                  color: isDark ? Colors.white : Colors.black,
                                ),
                                majorGridLines: MajorGridLines(
                                    color: const Color(0xFF000000)
                                        .withOpacity(0.08)),
                                majorTickLines: const MajorTickLines(
                                    width: 0, color: Colors.transparent),
                                borderColor: Colors.transparent,
                                axisLine: const AxisLine(
                                    width: 0, color: Colors.transparent),
                                borderWidth: 0,
                                maximum: candles.isNotEmpty && maxHighValue > 0
                                    ? maxHighValue
                                    : null,
                                minimum: candles.isNotEmpty && minLowValue >= 0
                                    ? minLowValue
                                    : null,
                                opposedPosition: true,
                                interactiveTooltip: const InteractiveTooltip(
                                  enable: true,
                                ),
                              ),
                              primaryXAxis: DateTimeCategoryAxis(
                                dateFormat: selectedYearRange == 1
                                    ? DateFormat('dd MMM')
                                    : DateFormat('dd MMM yy'),
                                labelStyle: TextStyle(
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w400,
                                  color: isDark ? Colors.white : Colors.black,
                                ),
                                majorGridLines: MajorGridLines(
                                    color: const Color(0xFF000000)
                                        .withOpacity(0.03)),
                                majorTickLines: const MajorTickLines(
                                    width: 0, color: Colors.transparent),
                                axisLine: const AxisLine(
                                    width: 0, color: Colors.transparent),
                                borderColor: Colors.transparent,
                                borderWidth: 0,
                                autoScrollingMode: AutoScrollingMode.end,
                                autoScrollingDeltaType:
                                    DateTimeIntervalType.months,
                                interactiveTooltip: const InteractiveTooltip(
                                  enable: true,
                                ),
                              ),
                              series: <CartesianSeries>[
                                SplineAreaSeries<StockPriceTimeSery, DateTime>(
                                      dataSource: candles,
                                      borderWidth: 2.w,
                                      xValueMapper:
                                          (StockPriceTimeSery data, _) =>
                                              DateTime.parse(data.date ??
                                                  DateTime.now().toString()),
                                      yValueMapper:
                                          (StockPriceTimeSery data, _) =>
                                              (data.close ?? 0).toDouble(),
                                      gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            const Color(0xFF00BA8F)
                                                .withOpacity(0.3),
                                            const Color(0xFFFFFFFF)
                                                .withOpacity(0.0),
                                          ]))
                              ],
                            ),
                          ),
                        ),
              ),
            Positioned(
              top: 8.h,
              left: 8.w,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon:  Icon(Icons.arrow_back, color: Colors.white),
                  iconSize: 24,
                  onPressed: () async {
                    // Reset orientation first
                    await SystemChrome.setPreferredOrientations([
                      DeviceOrientation.portraitUp,
                      DeviceOrientation.portraitDown,
                    ]);
                    // Small delay to let orientation settle
                    await Future.delayed(const Duration(milliseconds: 100));
                    // Then navigate back
                    if (mounted) Get.back();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
    
  }

}
