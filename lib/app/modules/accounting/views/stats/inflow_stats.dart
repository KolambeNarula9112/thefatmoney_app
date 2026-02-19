import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../../../../../di/di.dart';
import '../../../../core/constants/asset_url.dart';
import '../../../../data/models/wallet/dataStore.dart';
import '../../../../theme/app_colors.dart';
import '../../../../utils/amount_util.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/storage/prefs_key.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../controllers/accounting_controller.dart';
import '../../controllers/accounting_dash_board_controller.dart';
import '../../controllers/new_transaction_controller.dart';
import '../../controllers/stats_controller.dart';
import '../../widgets/loader_utils.dart';
import 'scroll_safeChart.dart';
import 'sub_category_income_pie_chart_view.dart';

class InflowStats extends StatefulWidget {
  final bool isDashBoardView;
  const InflowStats({super.key, required this.isDashBoardView});

  @override
  State<InflowStats> createState() => _InflowStatsState();
}

class _InflowStatsState extends State<InflowStats> {
  final controller = Get.find<StatsController>();
  final accountingController = Get.find<AccountingController>();
  final dashboardController = Get.find<AccountingDashboardController>();
  final setting = box.read(PrefsKey.settings);
  final NewTransactionController transactionsController =
      Get.find<NewTransactionController>();
  bool _isScrolling = false;
  Timer? _scrollResetTimer;
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (dashboardController.isLoading.value) {
        if (controller.showInflowGraph.value) {
          return loaderUtils.parentCategoryLoader();
        } else {
          return loaderUtils.parentCategoryListLoader();
        }
      }
      return controller.showInflowGraph.value
          ? Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0.r),
                border: Border.all(
                  color: const Color(0xffECF5FF26).withOpacity(0.15),
                  width: 1.0.w,
                ),
                color: colors.transactionCard,
              ),
              child: Obx(
                () => dashboardController.incomeData.isEmpty
                    ? Padding(
                        padding: EdgeInsets.all(8.0.r),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Obx(
                              () => Text(
                                "${accountingController.selectedGroup.value.tr} ${"income".tr}",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14.0.sp,
                                  color: colors.white,
                                ),
                              ),
                            ),
                            SizedBox(height: 4.0.h),
                            Obx(
                              () => Text(
                                formatAmount(
                                    dashboardController.totalIncome.value),
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.0.sp,
                                  color: colors.greenFont,
                                ),
                              ),
                            ),
                            CommonWidgets().noDataWidget(
                              height: 200.0.h,
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: Row(
                              children: [
                                Obx(
                                  () => Text(
                                    "${accountingController.selectedGroup.value.tr} ${"income".tr}",
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14.0.sp,
                                      color: colors.white,
                                    ),
                                  ),
                                ),
                                Spacer(),
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () {
                                    locator<UserTracing>().trace(
                                      "",
                                      ScreensTracing.statsScreen.name,
                                      ScreensTracing.statsScreen.action
                                          .statsScreenInflowChartButton,
                                    );
                                    controller.showInflowGraph.value = true;
                                    controller.showInflowGraph.refresh();
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(8.r),
                                    child: Image.asset(
                                      AssetUrl.graph_icon,
                                      height: 16.0.h,
                                      width: 16.0.w,
                                      color: controller.showInflowGraph.value
                                          ? colors.mediumBlue
                                          : colors.white.withOpacity(0.25),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 2.w),
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () {
                                    locator<UserTracing>().trace(
                                      "",
                                      ScreensTracing.statsScreen.name,
                                      ScreensTracing.statsScreen.action
                                          .statsScreenInflowListButton,
                                    );
                                    controller.showInflowGraph.value = false;
                                    controller.showInflowGraph.refresh();
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(8.r),
                                    child: Image.asset(
                                      AssetUrl.listview,
                                      height: 16.h,
                                      width: 16.h,
                                      color: !controller.showInflowGraph.value
                                          ? colors.mediumBlue
                                          : colors.white.withOpacity(0.25),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 1.0.h),
                          Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: Align(
                              alignment: Alignment.topLeft,
                              child: Obx(
                                () => Text(
                                  formatAmount(
                                      dashboardController.totalIncome.value),
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.0.sp,
                                    color: colors.greenFont,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 8.0.h),
                          ScrollSafeChart(
                            child: SfCircularChart(
                              selectionGesture: ActivationMode.singleTap,
                              backgroundColor: Colors.transparent,
                              margin: EdgeInsets.zero,
                              palette: dashboardController.incomeData
                                  .map((e) => e.color ?? Colors.white)
                                  .toList(),
                              series: <PieSeries<IncomeDataModel, String>>[
                                PieSeries<IncomeDataModel, String>(
                                  onPointTap:
                                      (ChartPointDetails details) async {
                                    if (!controller.isUserScrolling.value &&
                                        !controller.isSubCategoryOff) {
                                      final tappedIndex = details.pointIndex;
                                      if (tappedIndex == null) return;
                                      if (tappedIndex < 0 ||
                                          tappedIndex >=
                                              dashboardController
                                                  .incomeData.length) return;

                                      final income = dashboardController
                                          .incomeData[tappedIndex];
                                      locator<UserTracing>().trace(
                                          "",
                                          ScreensTracing
                                              .subCategoryIncomePieChartScreen
                                              .name,
                                          ScreensTracing
                                              .subCategoryIncomePieChartScreen
                                              .action
                                              .incomePieChartTapped);
                                      await Get.to(
                                          () => SubCategoryIncomePieChartView(
                                                incomeDataModel: income,
                                              ));
                                    }
                                  },
                                  animationDuration: 0,
                                  dataSource: dashboardController.incomeData,
                                  radius: '55%',
                                  xValueMapper: (IncomeDataModel data, _) =>
                                      data.categoryName,
                                  yValueMapper: (IncomeDataModel data, _) =>
                                      num.parse(data.expenseAmount.toString()),
                                  dataLabelMapper: (IncomeDataModel data, _) {
                                    final category = data.displayName ?? '';
                                    final percentage =
                                        (data.expensePercentage * 100)
                                            .toStringAsFixed(2)
                                            .replaceFirst("Infinity", "100");

                                    // If name is too long, truncate with ellipsis
                                    String displayName = category.length > 12
                                        ? "${category.substring(0, 8)}..."
                                        : category;

                                    // Put percentage on a new line
                                    return "$displayName\n$percentage%";
                                  },
                                  dataLabelSettings: DataLabelSettings(
                                      labelAlignment:
                                          ChartDataLabelAlignment.outer,
                                      textStyle: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontSize: 8.0.sp,
                                          fontWeight: FontWeight.w500),
                                      margin: EdgeInsets.zero,
                                      isVisible: true,
                                      labelIntersectAction:
                                          LabelIntersectAction.shift,
                                      overflowMode: OverflowMode.shift,
                                      labelPosition:
                                          ChartDataLabelPosition.outside,
                                      connectorLineSettings:
                                          ConnectorLineSettings(
                                              type: ConnectorType.line,
                                              length: '25%')),
                                  enableTooltip: true,
                                  selectionBehavior: SelectionBehavior(
                                    enable: false,
                                  ),
                                ),
                              ],
                              tooltipBehavior:
                                  accountingController.tooltipBehavior,
                              legend: const Legend(isVisible: false),
                              onChartTouchInteractionDown: (tapArgs) {
                                controller.touchStartPosition.value =
                                    tapArgs.position;
                                controller.touchStartTime.value =
                                    DateTime.now();
                                controller.isUserScrolling.value = false;
                              },
                              onChartTouchInteractionMove: (tapArgs) {
                                if (controller.touchStartPosition.value !=
                                        null &&
                                    controller.touchStartTime.value != null) {
                                  final distance = (tapArgs.position -
                                          controller.touchStartPosition.value!)
                                      .distance;
                                  final duration = DateTime.now()
                                      .difference(
                                          controller.touchStartTime.value!)
                                      .inMilliseconds;

                                  if (distance >
                                          controller.scrollThreshold.value &&
                                      duration >
                                          controller.timeThreshold.value) {
                                    controller.isUserScrolling.value = true;
                                  }
                                }
                              },
                              onChartTouchInteractionUp: (tapArgs) {
                                Future.delayed(Duration(milliseconds: 80), () {
                                  controller.isUserScrolling.value = false;
                                  controller.touchStartPosition.value = null;
                                  controller.touchStartTime.value = null;
                                });
                              },
                              onDataLabelTapped: (selectionArgs) async {
                                if (!controller.isUserScrolling.value &&
                                    !controller.isSubCategoryOff) {
                                  final tappedIndex = selectionArgs.pointIndex;
                                  if (tappedIndex == null) return;
                                  if (tappedIndex < 0 ||
                                      tappedIndex >=
                                          dashboardController.incomeData.length)
                                    return;

                                  final income = dashboardController
                                      .incomeData[tappedIndex];

                                  await Get.to(
                                      () => SubCategoryIncomePieChartView(
                                            incomeDataModel: income,
                                          ));
                                  locator<UserTracing>().trace(
                                      "",
                                      ScreensTracing
                                          .subCategoryIncomePieChartScreen.name,
                                      ScreensTracing
                                          .subCategoryIncomePieChartScreen
                                          .action
                                          .incomePieChartTapped);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
              ))
          : Container(
              padding:
                  EdgeInsets.only(left: 20.0.w, right: 12.0.w, top: 16.0.h),
              decoration: BoxDecoration(
                color: colors.transactionCard,
                border: Border.all(color: colors.white.withOpacity(0.2)),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Obx(() => dashboardController.incomeData.isEmpty
                  ? Padding(
                      padding: EdgeInsets.all(8.0.r),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Obx(
                            () => Text(
                              "${accountingController.selectedGroup.value.tr} ${"income".tr}",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 14.0.sp,
                                color: colors.white,
                              ),
                            ),
                          ),
                          SizedBox(height: 4.0.h),
                          Obx(
                            () => Text(
                              formatAmount(
                                  dashboardController.totalIncome.value),
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 12.0.sp,
                                color: colors.greenFont,
                              ),
                            ),
                          ),
                          CommonWidgets().noDataWidget(
                            height: 200.0.h,
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        Row(
                          children: [
                            Obx(
                              () => Text(
                                "${accountingController.selectedGroup.value.tr} ${"income".tr}",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14.0.sp,
                                  color: colors.white,
                                ),
                              ),
                            ),
                            Spacer(),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                locator<UserTracing>().trace(
                                  "",
                                  ScreensTracing.statsScreen.name,
                                  ScreensTracing.statsScreen.action
                                      .statsScreenOutflowChartButton,
                                );
                                controller.showInflowGraph.value = true;
                                controller.showInflowGraph.refresh();
                              },
                              child: Container(
                                padding: EdgeInsets.all(8.r),
                                child: Image.asset(
                                  AssetUrl.graph_icon,
                                  height: 16.0.h,
                                  width: 16.0.w,
                                  color: controller.showInflowGraph.value
                                      ? colors.mediumBlue
                                      : colors.white.withOpacity(0.25),
                                ),
                              ),
                            ),
                            SizedBox(width: 2.w),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                locator<UserTracing>().trace(
                                  "",
                                  ScreensTracing.statsScreen.name,
                                  ScreensTracing.statsScreen.action
                                      .statsScreenInflowListButton,
                                );
                                controller.showInflowGraph.value = false;
                                controller.showInflowGraph.refresh();
                              },
                              child: Container(
                                padding: EdgeInsets.all(8.r),
                                child: Image.asset(
                                  AssetUrl.listview,
                                  height: 16.h,
                                  width: 16.h,
                                  color: !controller.showInflowGraph.value
                                      ? colors.mediumBlue
                                      : colors.white.withOpacity(0.25),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 1.0.h),
                        Align(
                          alignment: Alignment.topLeft,
                          child: Obx(
                            () => Text(
                              formatAmount(
                                  dashboardController.totalIncome.value),
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 12.0.sp,
                                color: colors.greenFont,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 8.0.h),
                        ListView.separated(
                          itemCount: dashboardController.incomeData.length,
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          padding: const EdgeInsets.only(bottom: 20),
                          itemBuilder: (context, index) {
                            final item = dashboardController.incomeData[index];
                            String type = accountingController.categories
                                .firstWhere(
                                    (value) => value.identifier == item.id)
                                .categoryType
                                .toString();

                            return InkWell(
                              onTap: () async {
                                if (!controller.isSubCategoryOff) {
                                  locator<UserTracing>().trace(
                                      "",
                                      ScreensTracing
                                          .subCategoryIncomePieChartScreen.name,
                                      ScreensTracing
                                          .subCategoryIncomePieChartScreen
                                          .action
                                          .incomeListTileTapped);
                                  Get.to(() => SubCategoryIncomePieChartView(
                                        incomeDataModel: item,
                                      ));
                                }
                              },
                              child: Padding(
                                padding:
                                    EdgeInsets.only(top: 5.0.h, bottom: 5.0.h),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: Get.width * 0.77,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.displayName.toString(),
                                                style: GoogleFonts.poppins(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 13.0.sp,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              Text(
                                                "${(item.count ?? 0.0).toInt()} ${type == "Expense" ? "${"expense".tr}" : "${"income".tr}"}",
                                                style: GoogleFonts.poppins(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 11.0.sp,
                                                  color: Colors.white
                                                      .withOpacity(0.5),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const Spacer(),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Row(
                                                children: [
                                                  Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment.end,
                                                    children: [
                                                      Text(
                                                        formatAmount(
                                                            item.expenseAmount),
                                                        style:
                                                            GoogleFonts.poppins(
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          fontSize: 12.0.sp,
                                                          color:
                                                              type.toLowerCase() ==
                                                                      "expense"
                                                                  ? colors
                                                                      .redColor
                                                                  : colors
                                                                      .greenFont,
                                                        ),
                                                      ),
                                                      Text(
                                                        "${((item.expensePercentage) * 100).toStringAsFixed(2)}%",
                                                        style:
                                                            GoogleFonts.poppins(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                                fontSize:
                                                                    10.0.sp,
                                                                color: Colors
                                                                    .white),
                                                      )
                                                    ],
                                                  ),
                                                  SizedBox(width: 5.0.w),
                                                  Icon(
                                                    Icons.arrow_forward_ios,
                                                    size: 12.0.sp,
                                                    color:
                                                        const Color(0xFF0069CA),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                          separatorBuilder: (context, index) => Divider(
                            color: Colors.white.withOpacity(0.15),
                            thickness: 1,
                            height: 16.0.h,
                          ),
                        ),
                      ],
                    )),
            );
    });
  }
}
