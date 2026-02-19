import 'package:flutter/material.dart';

import '../model/stock_model.dart';

class WatchListTableItem extends StatefulWidget {
  final String securityId;
  const WatchListTableItem({Key? key, required this.securityId})
      : super(key: key);

  @override
  State<WatchListTableItem> createState() => _WatchListTableItemState();
}

class _WatchListTableItemState extends State<WatchListTableItem> {
  StockModel? stockPriceModel;
  // final WatchListController controller = Get.find<WatchListController>();
  // final InstrumentController instrumentController =
  //     Get.find<InstrumentController>();
  // ValueNotifier<List<StockPriceTimeSery>> timeSeries =
  //     ValueNotifier(<StockPriceTimeSery>[]);

  ValueNotifier<bool> stockPriceLoading = ValueNotifier(false);
  ValueNotifier<bool> stockCandleLoading = ValueNotifier(false);
  ValueNotifier<double> maxHigh = ValueNotifier(0.0);
  ValueNotifier<double> minLow = ValueNotifier(0.0);
  @override
  void initState() {
    super.initState();
    fetchStockPrice();
    fetchCandles();
  }

  fetchStockPrice() async {
    if (mounted) {
      stockPriceLoading.value = true;
    }
    stockPriceModel = StockModel(
      securityId: widget.securityId,
      name: "TCS",
      price: 1000.0,
      cp: 1.5,
    );
    // await instrumentController.fetchById(id: widget.securityId);
    // StockPriceModel stockPriceModel =
    //     await SummaryService().getStockPriceData(widget.securityId);
    stockPriceLoading.value = false;

    if (mounted) {
      setState(() {
        // this.stockPriceModel = stockPriceModel;
      });
    }
  }

  fetchCandles() async {
    if (mounted) {
      stockCandleLoading.value = true;
    }
    // StockAnalysisChartModel? stockAnalysisChartModel = await AnalysisService()
    //     .getStockAnalysisChart(Uri.encodeComponent(widget.securityId),
    //         Utils.calculateTimePeriod(3), "close");
    // timeSeries.value = stockAnalysisChartModel.timeSeries ?? [];
    // maxHigh.value = timeSeries.value.isEmpty
    //     ? 0
    //     : timeSeries.value.map((candle) {
    //           if (candle.values == null) {
    //             return 0.0;
    //           } else {
    //             return candle.values?[0];
    //           }
    //         }).reduce((maxValue, currentValue) => (maxValue! > currentValue!)
    //             ? maxValue.ceilToDouble()
    //             : currentValue.ceilToDouble()) ??
    //         0;

    // minLow.value = timeSeries.value.isEmpty
    //     ? 0
    //     : timeSeries.value.map((candle) {
    //           if (candle.values == null) {
    //             return 0.0;
    //           } else {
    //             return candle.values?[0];
    //           }
    //         }).reduce((minValue, currentValue) => (minValue! < currentValue!)
    //             ? minValue.floorToDouble()
    //             : currentValue.floorToDouble()) ??
    //         0;

    stockCandleLoading.value = false;
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
        margin: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        padding: EdgeInsets.zero,
        child: ValueListenableBuilder(
          valueListenable: stockPriceLoading,
          builder: (context, bool stockPriceLoadingValue, child) => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 35,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        stockPriceLoadingValue
                            ? SizedBox()
                            : Text(
                                "${stockPriceModel?.securityId}",
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontWeight: FontWeight.w500, fontSize: 14),
                              ),
                        SizedBox(height: 3),
                        stockPriceLoadingValue
                            ? SizedBox()
                            : Text(
                                // controller.watchList.isNotEmpty
                                //     ? DateFormat("dd-MM-yyyy")
                                //         .format(DateTime.parse(controller
                                //             .watchList.first.createdAt!))
                                //         .toString()
                                // :
                                "01-01-2023",
                                style: TextStyle(
                                    fontWeight: FontWeight.w400,
                                    color: Color(0xFFB7B7B7),
                                    fontSize: 12),
                              ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 26,
                    child: stockPriceLoadingValue
                        ? SizedBox()
                        : Text(
                            "${stockPriceModel?.price}",
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontWeight: FontWeight.w500, fontSize: 14),
                          ),
                  ),
                  Expanded(
                    flex: 20,
                    child: stockPriceLoadingValue
                        ? Container()
                        : Text(
                            (stockPriceModel?.cp ?? 0).isNegative
                                ? "${(stockPriceModel?.cp ?? 0).toStringAsFixed(2)}%"
                                : "+${(stockPriceModel?.cp ?? 0).toStringAsFixed(2)}%",
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: (stockPriceModel?.cp ?? 0).isNegative
                                    ? Colors.red
                                    : Colors.green),
                          ),
                  ),
                  // Expanded(
                  //   flex: 25,
                  //   child: ValueListenableBuilder(
                  //     valueListenable: timeSeries,
                  //     builder: (context,
                  //             List<StockPriceTimeSery> timeSeriesvalue,
                  //             child) =>
                  //         Container(
                  //             margin: EdgeInsets.only(left: 3),
                  //             height: 28,
                  //             // width: 34,
                  //             child: timeSeriesvalue.isEmpty
                  //                 ? SkeletonAvatar(
                  //                     style: SkeletonAvatarStyle(
                  //                         borderRadius:
                  //                             BorderRadius.circular(8),
                  //                         // width: 34,
                  //                         height: 29),
                  //                   )
                  //                 : ValueListenableBuilder(
                  //                     valueListenable: maxHigh,
                  //                     builder: (context, double maxHighvalue,
                  //                             child) =>
                  //                         ValueListenableBuilder(
                  //                       valueListenable: minLow,
                  //                       builder: (context, double minLowvalue,
                  //                               child) =>
                  //                           SfCartesianChart(
                  //                               onChartTouchInteractionMove:
                  //                                   (tapArgs) {
                  //                                 locator<UserTracing>().trace(
                  //                                     "watchlist_screen",
                  //                                     ScreensTracing
                  //                                         .stockAnalysisScreen
                  //                                         .name,
                  //                                     ScreensTracing
                  //                                         .watchlistScreen
                  //                                         .action
                  //                                         .watchListScreenListItem,
                  //                                     params: {
                  //                                       "securityId":
                  //                                           widget.securityId
                  //                                     });
                  //                                 Get.toNamed(
                  //                                     StockAnalysisScreen
                  //                                         .routeName,
                  //                                     parameters: {
                  //                                       "securityId":
                  //                                           widget.securityId
                  //                                     });
                  //                               },
                  //                               margin: EdgeInsets.zero,
                  //                               plotAreaBorderColor:
                  //                                   Colors.transparent,
                  //                               borderWidth: 0,
                  //                               borderColor: Colors.transparent,
                  //                               plotAreaBorderWidth: 0,
                  //                               enableAxisAnimation: false,
                  //                               primaryYAxis: NumericAxis(
                  //                                   isVisible: false,
                  //                                   // isVisible: false,

                  //                                   majorTickLines:
                  //                                       const MajorTickLines(
                  //                                           width: 0),
                  //                                   borderColor:
                  //                                       Colors.transparent,
                  //                                   axisLine: const AxisLine(
                  //                                       width: 0),
                  //                                   borderWidth: 0,
                  //                                   maximum: maxHighvalue,
                  //                                   minimum: minLowvalue,
                  //                                   opposedPosition: true,
                  //                                   interactiveTooltip:
                  //                                       const InteractiveTooltip(
                  //                                     enable:
                  //                                         false, // when crosshair is used, this controls whether tooltip shows on y-axis
                  //                                   )),
                  //                               primaryXAxis: DateTimeAxis(
                  //                                 isVisible: false,
                  //                                 majorTickLines:
                  //                                     const MajorTickLines(
                  //                                         width: 0),
                  //                                 axisLine:
                  //                                     const AxisLine(width: 0),
                  //                                 borderColor:
                  //                                     Colors.transparent,
                  //                                 borderWidth: 0,
                  //                                 autoScrollingMode:
                  //                                     AutoScrollingMode.end,
                  //                                 autoScrollingDeltaType:
                  //                                     DateTimeIntervalType
                  //                                         .months,
                  //                                 visibleMinimum:
                  //                                     timeSeriesvalue
                  //                                         .first.date,
                  //                                 visibleMaximum:
                  //                                     DateTime.now(),
                  //                                 interactiveTooltip:
                  //                                     const InteractiveTooltip(
                  //                                   enable:
                  //                                       false, // when crosshair is used, this controls whether tooltip shows on y-axis
                  //                                 ),
                  //                               ),
                  //                               series: <CartesianSeries>[
                  //                             SplineAreaSeries<
                  //                                 StockPriceTimeSery, DateTime>(
                  //                               dataSource: timeSeriesvalue,
                  //                               borderColor:
                  //                                   (stockPriceModel?.cp ?? 0)
                  //                                           .isNegative
                  //                                       ? isDark
                  //                                           ? D_RED_COLOR
                  //                                           : RED_COLOR
                  //                                       : GREEN_COLOR,
                  //                               borderWidth: 1,
                  //                               xValueMapper:
                  //                                   (StockPriceTimeSery data,
                  //                                           _) =>
                  //                                       data.date,
                  //                               yValueMapper:
                  //                                   (StockPriceTimeSery data,
                  //                                           _) =>
                  //                                       data.values?[0],
                  //                               gradient: LinearGradient(
                  //                                 begin: Alignment.topCenter,
                  //                                 end: Alignment.bottomCenter,
                  //                                 colors: [
                  //                                   isDark
                  //                                       ? (stockPriceModel
                  //                                                       ?.cp ??
                  //                                                   0)
                  //                                               .isNegative
                  //                                           ? Color(0xFF992069)
                  //                                           : Color(0xFF20993B)
                  //                                       : (stockPriceModel
                  //                                                       ?.cp ??
                  //                                                   0)
                  //                                               .isNegative
                  //                                           ? const Color(
                  //                                               0xFFF1CAC2)
                  //                                           : const Color(
                  //                                               0xFFC1F0E5),
                  //                                   isDark
                  //                                       ? (stockPriceModel
                  //                                                       ?.cp ??
                  //                                                   0)
                  //                                               .isNegative
                  //                                           ? Color(0xFF891394)
                  //                                               .withOpacity(0)
                  //                                           : Color(0xFF135E94)
                  //                                               .withOpacity(0)
                  //                                       : (stockPriceModel
                  //                                                       ?.cp ??
                  //                                                   0)
                  //                                               .isNegative
                  //                                           ? const Color(
                  //                                                   0xFFF8E8E5)
                  //                                               .withOpacity(0)
                  //                                           : const Color(
                  //                                                   0xFFEFF9F8)
                  //                                               .withOpacity(0),
                  //                                 ],
                  //                               ),
                  //                             )
                  //                           ]),
                  //                     ),
                  //                   )),
                  //   ),
                  // ),

                  //  InkWell(
                  //   onTap: () async {
                  //     if (await showDialog(
                  //       context: context,
                  //       builder: (context) => const ShowAlert(
                  //         dialogTitle: Text("Remove"),
                  //         dialogContent: Text("Are you sure continue?"),
                  //         textOK: "OK",
                  //         textCancel: "Cancel",
                  //       ),
                  //     )) {
                  //       await controller.removeFromWatchList(item);
                  //       controller.syncOverview(true);
                  //     }
                  //   },
                  //   child: Padding(
                  //     padding: EdgeInsets.all(6),
                  //     child: SvgPicture.asset(
                  //       "assets/icons/icon_trash.svg",
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ],
          ),
        ));
  }
}
