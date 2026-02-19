import 'dart:async';
import 'dart:developer';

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
import 'sub_category_pie_chart_view.dart';

class OutflowStats extends StatefulWidget {
  const OutflowStats({
    super.key,
  });

  @override
  State<OutflowStats> createState() => _OutflowStatsState();
}

class _OutflowStatsState extends State<OutflowStats> {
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
        if (controller.showOutflowGraph.value) {
          return loaderUtils.parentCategoryLoader();
        } else {
          return loaderUtils.parentCategoryListLoader();
        }
      }
      return controller.showOutflowGraph.value
          ? Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0.r),
                border: Border.all(
                  color: Color(0xffECF5FF26).withValues(alpha: 0.15),
                  width: 1.0.w,
                ),
                color: const Color(0xFF111D43),
              ),
              child: Obx(
                () => dashboardController.expenseData.isEmpty
                    ? Padding(
                        padding: EdgeInsets.all(8.0.r),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Obx(
                              () => Text(
                                "${accountingController.selectedGroup.value.tr} ${"expense".tr}",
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
                                    dashboardController.totalExpense.value),
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.0.sp,
                                  color: colors.redColor,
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
                            padding: EdgeInsets.only(left: 8.0.w),
                            child: Row(
                              children: [
                                Obx(
                                  () => Text(
                                    "${accountingController.selectedGroup.value.tr} ${"expense".tr}",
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
                                    controller.showOutflowGraph.value = true;
                                    controller.showOutflowGraph.refresh();
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(8.r),
                                    child: Image.asset(
                                      AssetUrl.graph_icon,
                                      height: 16.0.h,
                                      width: 16.0.w,
                                      color: controller.showOutflowGraph.value
                                          ? colors.mediumBlue
                                          : colors.white
                                              .withValues(alpha: 0.25),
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
                                          .statsScreenOutflowListButton,
                                    );
                                    controller.showOutflowGraph.value = false;
                                    controller.showOutflowGraph.refresh();
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(8.r),
                                    child: Image.asset(
                                      AssetUrl.listview,
                                      height: 16.h,
                                      width: 16.h,
                                      color: !controller.showOutflowGraph.value
                                          ? colors.mediumBlue
                                          : colors.white
                                              .withValues(alpha: 0.25),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 1.0.h),
                          Padding(
                            padding: EdgeInsets.only(left: 8.0.w),
                            child: Align(
                              alignment: Alignment.topLeft,
                              child: Obx(
                                () => Text(
                                  formatAmount(
                                      dashboardController.totalExpense.value),
                                  style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12.0.sp,
                                      color: colors.redColor),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 8.0.h,
                          ),
                          ScrollSafeChart(
                            child: SfCircularChart(
                              selectionGesture: ActivationMode.singleTap,
                              backgroundColor: Colors.transparent,
                              margin: EdgeInsets.zero,
                              palette: dashboardController.expenseData
                                  .map((e) => e.color ?? Colors.white)
                                  .toList(),
                              series: <PieSeries<ExpenseDataModel, String>>[
                                PieSeries<ExpenseDataModel, String>(
                                  onPointTap:
                                      (ChartPointDetails details) async {
                                    if (!controller.isUserScrolling.value &&
                                        !controller.isSubCategoryOff) {
                                      final idx = details.pointIndex;
                                      if (idx != null &&
                                          idx >= 0 &&
                                          idx <
                                              dashboardController
                                                  .expenseData.length) {
                                        locator<UserTracing>().trace(
                                            "",
                                            ScreensTracing
                                                .subCategoryExpensePieChartScreen
                                                .name,
                                            ScreensTracing.subCategoryExpensePieChartScreen.action.expensePieChartTapped,
                                            params: {
                                              "Expense": dashboardController
                                                  .expenseData[idx]
                                            });
                                        await Get.to(
                                            () => SubCategoryPieChartView(
                                                  expenseDataModel:
                                                      dashboardController
                                                          .expenseData[idx],
                                                ));
                                      }
                                    }
                                  },
                                  animationDuration: 0,
                                  dataSource: dashboardController.expenseData,
                                  radius: '55%',
                                  xValueMapper: (ExpenseDataModel data, _) =>
                                      data.categoryName,
                                  yValueMapper: (ExpenseDataModel data, _) =>
                                      num.parse(data.expenseAmount.toString()),
                                  dataLabelMapper: (ExpenseDataModel data, _) {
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
                                    // if (data.expensePercentage < 0.05) return "";
                                    return "$displayName\n$percentage%";
                                  },
                                  dataLabelSettings: DataLabelSettings(
                                      labelAlignment:
                                          ChartDataLabelAlignment.outer,
                                      margin: EdgeInsets.zero,
                                      textStyle: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontSize: 8.0.sp,
                                          fontWeight: FontWeight.w500),
                                      isVisible: true,
                                      labelIntersectAction:
                                          LabelIntersectAction.shift,
                                      overflowMode: OverflowMode.shift,
                                      labelPosition:
                                          ChartDataLabelPosition.outside,
                                      connectorLineSettings:
                                          ConnectorLineSettings(
                                              type: ConnectorType.line,
                                              length: '35%')),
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
                              // onChartTouchInteractionMove: (tapArgs) {
                              //   controller.isUserScrolling.value = true;
                              //   log("111111111111111111111111111111111`111111111111111111 dsfgdfgdfgdfg");
                              // },
                              // onChartTouchInteractionDown: (tapArgs) {
                              //   controller.isUserScrolling.value = false;
                              //   log("222222222222222222222222222222222222222222 ${controller.isUserScrolling.value}");
                              // },
                              // onChartTouchInteractionUp: (tapArgs) {
                              //   log("3333333333333333333333333333333333333");
                              // },
                              onDataLabelTapped: (selectionArgs) async {
                                final idx = selectionArgs.pointIndex;
                                if (idx != null &&
                                    idx >= 0 &&
                                    idx <
                                        dashboardController
                                            .expenseData.length) {
                                  locator<UserTracing>().trace(
                                      "",
                                      ScreensTracing
                                          .subCategoryExpensePieChartScreen
                                          .name,
                                      ScreensTracing
                                          .subCategoryExpensePieChartScreen
                                          .action
                                          .expensePieChartTapped,
                                      params: {
                                        "Expense":
                                            dashboardController.expenseData[idx]
                                      });
                                  await Get.to(() => SubCategoryPieChartView(
                                        expenseDataModel: dashboardController
                                            .expenseData[idx],
                                      ));
                                }

                                // if (controller.isUserScrolling.value ||
                                //    controller.isSubCategoryOff) return;
                                // if (controller.isUserScrolling.value == false &&
                                //     !controller.isSubCategoryOff) {
                                //   final tappedIndex = selectionArgs.pointIndex;
                                //   ExpenseDataModel expense = dashboardController
                                //       .expenseData[tappedIndex];

                                //   Get.to(
                                //     () => SubCategoryPieChartView(
                                //       expenseDataModel: expense,
                                //     ),
                                //   );
                                // }
                                // controller.isUserScrolling.value = false;
                              },
                            ),
                          )
                        ],
                      ),
              ))
          : Container(
              decoration: BoxDecoration(
                color: colors.transactionCard,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: colors.white.withValues(alpha: 0.2),
                ),
              ),
              padding: EdgeInsets.only(
                left: 20.0.w,
                right: 12.0.w,
                top: 16.0.h,
              ),
              child: Obx(() => dashboardController.expenseData.isEmpty
                  ? Padding(
                      padding: EdgeInsets.all(8.0.r),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Obx(
                            () => Text(
                              "${accountingController.selectedGroup.value.tr} ${"expense".tr}",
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
                                  dashboardController.totalExpense.value),
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 12.0.sp,
                                color: colors.redColor,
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
                                "${accountingController.selectedGroup.value.tr} ${"expense".tr}",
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
                                controller.showOutflowGraph.value = true;
                                controller.showOutflowGraph.refresh();
                              },
                              child: Container(
                                padding: EdgeInsets.all(8.r),
                                child: Image.asset(
                                  AssetUrl.graph_icon,
                                  height: 16.0.h,
                                  width: 16.0.w,
                                  color: controller.showOutflowGraph.value
                                      ? colors.mediumBlue
                                      : colors.white.withValues(alpha: 0.25),
                                ),
                              ),
                            ),
                            SizedBox(width: 2.w),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                controller.showOutflowGraph.value = false;
                                controller.showOutflowGraph.refresh();
                              },
                              child: Container(
                                padding: EdgeInsets.all(8.r),
                                child: Image.asset(
                                  AssetUrl.listview,
                                  height: 16.h,
                                  width: 16.h,
                                  color: !controller.showOutflowGraph.value
                                      ? colors.mediumBlue
                                      : colors.white.withValues(alpha: 0.25),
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
                              "${formatAmount(dashboardController.totalExpense.value)}",
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.0.sp,
                                  color: colors.redColor),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 8.0.h,
                        ),
                        ListView.separated(
                          itemCount: dashboardController.expenseData.length,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.only(bottom: 20.0.h),
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            final item = dashboardController.expenseData[index];
                            String type = accountingController.categories
                                .firstWhere(
                                    (value) => value.identifier == item.id)
                                .categoryType
                                .toString();

                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () async {
                                if (!controller.isSubCategoryOff) {
                                  locator<UserTracing>().trace(
                                      "",
                                      ScreensTracing
                                          .subCategoryExpensePieChartScreen
                                          .name,
                                      ScreensTracing
                                          .subCategoryExpensePieChartScreen
                                          .action
                                          .expenseListTileTapped,
                                      params: {"Expense": item});
                                  Get.to(() => SubCategoryPieChartView(
                                        expenseDataModel: item,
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
                                                "${(item.count ?? 0.0).toInt()} ${type == "Expense" ? "${"expense".tr}" : "Inflow"}",
                                                style: GoogleFonts.poppins(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 11.0.sp,
                                                  color: Colors.white
                                                      .withValues(alpha: 0.5),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const Spacer(),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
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
                            color: Colors.white.withValues(alpha: 0.15),
                            thickness: 1,
                            height: 16.0.h,
                          ),
                        ),
                      ],
                    )));
    });
  }
}
