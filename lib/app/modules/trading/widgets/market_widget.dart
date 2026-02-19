import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../model/stock_price_model.dart';
import 'helper.dart';

class MarketStockWidget extends StatefulWidget {
  final String marketName;
  final String title;
  const MarketStockWidget(
      {Key? key, required this.marketName, required this.title})
      : super(key: key);

  @override
  State<MarketStockWidget> createState() => _MarketStockWidgetState();
}

class _MarketStockWidgetState extends State<MarketStockWidget> {
  StockPriceModel? stockModel;
  List<StockPriceTimeSery> timeSeries = [];
  bool stockPriceLoading = false;
  bool stockCandleLoading = false;
  double maxHigh = 0;
  double minLow = 0;

  @override
  void initState() {
    fetchStockPrice();
    fetchCandles();
    super.initState();
  }

  fetchCandles() async {
    if (mounted) {
      setState(() {
        stockCandleLoading = true;
      });
    }
    List<StockPriceTimeSery> stockChartData = [];
    List<StockPriceModel> marketListData = [
      StockPriceModel(
        securityId: "AAPL",
        exchange: "NASDAQ",
        cp: 2.5,
        changeInAbsoluteValue: 3.2,
        lastPrice: 150.75,
        currentPrice: 153.95,
        lowPrice: 149.50,
        highPrice: 155.00,
        openPrice: 151.00,
        volume: 1200000,
        updateDate: "2025-03-10",
      ),
      StockPriceModel(
        securityId: "GOOGL",
        exchange: "NASDAQ",
        cp: -1.2,
        changeInAbsoluteValue: -15.6,
        lastPrice: 2800.50,
        currentPrice: 2784.90,
        lowPrice: 2775.25,
        highPrice: 2825.00,
        openPrice: 2795.30,
        volume: 850000,
        updateDate: "2025-03-10",
      ),
      StockPriceModel(
        securityId: "TSLA",
        exchange: "NASDAQ",
        cp: 4.3,
        changeInAbsoluteValue: 10.5,
        lastPrice: 850.30,
        currentPrice: 860.80,
        lowPrice: 845.50,
        highPrice: 870.00,
        openPrice: 852.75,
        volume: 2000000,
        updateDate: "2025-03-10",
      ),
    ];
    stockModel = marketListData
        .firstWhere((element) => element.securityId == widget.marketName);
    timeSeries = stockChartData;
    maxHigh = timeSeries.map((candle) => candle.high).reduce(
            (maxValue, currentValue) => (maxValue! > currentValue!)
                ? maxValue.ceilToDouble()
                : currentValue.ceilToDouble()) ??
        0;

    minLow = timeSeries.map((candle) => candle.low).reduce(
            (minValue, currentValue) => (minValue! < currentValue!)
                ? minValue.floorToDouble()
                : currentValue.floorToDouble()) ??
        0;
    stockCandleLoading = false;
    if (mounted) {
      setState(() {});
    }
  }

  fetchStockPrice() async {
    if (mounted) {
      setState(() {
        stockPriceLoading = true;
      });
    }

    if (mounted) {
      setState(() {
        stockPriceLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
        height: 70,
        margin: EdgeInsets.only(right: 5, left: 5),
        padding: EdgeInsets.only(right: 8, left: 8, top: 6, bottom: 6),
        decoration: BoxDecoration(
          border: Border.all(
              color: isDark
                  ? Color(0xFFFBFBFB).withOpacity(0.12)
                  : Colors.grey.withOpacity(0.2)),
          color: isDark ? Color(0xFF1A1329) : Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF343434),
                    ),
                  ),
                  Text(
                    formatNumericCurrency(stockModel?.currentPrice ?? 0),
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white : Colors.black),
                  ),
                  Text(
                    ((stockModel?.cp ?? 0).isNegative)
                        ? "${stockModel?.cp?.toStringAsFixed(2)}%"
                        : "+${stockModel?.cp?.toStringAsFixed(2)}%",
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: (stockModel?.cp ?? 0).isNegative
                            ? Colors.red
                            : Colors.green),
                  )
                ]),
            Container(
                margin: EdgeInsets.only(left: 3),
                height: 41,
                width: 70,
                child: SfCartesianChart(
                    margin: EdgeInsets.zero,
                    plotAreaBorderColor: Colors.transparent,
                    borderWidth: 0,
                    borderColor: Colors.transparent,
                    plotAreaBorderWidth: 0,
                    enableAxisAnimation: false,
                    primaryYAxis: NumericAxis(
                        isVisible: false,
                        // isVisible: false,

                        majorTickLines: const MajorTickLines(width: 0),
                        borderColor: Colors.transparent,
                        axisLine: const AxisLine(width: 0),
                        borderWidth: 0,
                        maximum: maxHigh + 100,
                        minimum: minLow - 100,
                        opposedPosition: true,
                        interactiveTooltip: const InteractiveTooltip(
                          enable:
                              false, // when crosshair is used, this controls whether tooltip shows on y-axis
                        )),
                    primaryXAxis: DateTimeCategoryAxis(
                      isVisible: false,
                      majorTickLines: const MajorTickLines(width: 0),
                      axisLine: const AxisLine(width: 0),
                      borderColor: Colors.transparent,
                      borderWidth: 0,
                      autoScrollingMode: AutoScrollingMode.end,
                      autoScrollingDeltaType: DateTimeIntervalType.months,
                      // visibleMinimum: timeSeries.first.date,
                      // visibleMaximum: DateTime.now(),
                      interactiveTooltip: const InteractiveTooltip(
                        enable:
                            false, // when crosshair is used, this controls whether tooltip shows on y-axis
                      ),
                    ),
                    series: <CartesianSeries>[
                      SplineAreaSeries<StockPriceTimeSery, DateTime>(
                        dataSource: timeSeries,
                        borderColor: (stockModel?.cp ?? 0).isNegative
                            ? Colors.red
                            : Colors.green,
                        borderWidth: 1.28,
                        xValueMapper: (StockPriceTimeSery data, _) => DateTime
                            .parse(data.date.toString()),
                        yValueMapper: (StockPriceTimeSery data, _) =>
                            data.close,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            isDark
                                ? (stockModel?.cp ?? 0).isNegative
                                    ? Color(0xFF992069)
                                    : Color(0xFF20993B)
                                : (stockModel?.cp ?? 0).isNegative
                                    ? const Color(0xFFF1CAC2)
                                    : const Color(0xFFC1F0E5),
                            isDark
                                ? (stockModel?.cp ?? 0).isNegative
                                    ? Color(0xFF891394).withOpacity(0)
                                    : Color(0xFF135E94).withOpacity(0)
                                : (stockModel?.cp ?? 0).isNegative
                                    ? const Color(0xFFF8E8E5).withOpacity(0)
                                    : const Color(0xFFEFF9F8).withOpacity(0),
                          ],
                        ),
                      )
                    ])),
          ],
        ));
  }
}
