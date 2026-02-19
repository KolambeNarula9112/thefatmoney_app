import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grouped_list/grouped_list.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/accounting_controller.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/accounting_dash_board_controller.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/stats_controller.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';
import 'package:thefatmoney/app/theme/app_theme.dart';
import 'package:thefatmoney/app/utils/common_widgets/common_extension.dart';
import 'package:thefatmoney/app/utils/storage/prefs_key.dart';
import 'package:thefatmoney/generated/locales.g.dart';

import '../../../../../di/di.dart';
import '../../../../data/models/wallet/dataStore.dart';
import '../../../../utils/amount_util.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../controllers/add_entries_controller.dart';
import '../../controllers/loading_controller.dart';
import '../../controllers/new_transaction_controller.dart';
import '../../widgets/loader_utils.dart';
import '../transactions/add_entries_view.dart';
import '../transactions/widgets/transaction_utils.dart';

class SubCategoryPieChartView extends StatefulWidget {
  ExpenseDataModel expenseDataModel;

  SubCategoryPieChartView({
    super.key,
    required this.expenseDataModel,
  });

  @override
  State<SubCategoryPieChartView> createState() =>
      _SubCategoryPieChartViewState();
}

class _SubCategoryPieChartViewState extends State<SubCategoryPieChartView>
    with SingleTickerProviderStateMixin {
  Color getRandomColor() {
    final random = Random();
    return Color.fromRGBO(
      random.nextInt(256), // Red value
      random.nextInt(256), // Green value
      random.nextInt(256), // Blue value
      1, // Alpha value (opacity)
    );
  }

  final controller = Get.find<StatsController>();
  final dashboardController = Get.find<AccountingDashboardController>();
  final accountingController = Get.find<AccountingController>();
  final tController = Get.find<NewTransactionController>();
  final addEntriesController = Get.find<AddEntriesController>();
  final loadingController = Get.find<LoadingController>();
  List<DateTime> dates = [];

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) => fetch());
    super.initState();
  }

  @override
  void dispose() {
    controller.tabIndex.value = 0;
    super.dispose();
  }

  void fetch() async {
    controller.isLoading.value = true;
    tController.statsIdentifiers.clear();
    tController.statsIdentifiers.add(widget.expenseDataModel.id.toString());
    dates = await accountingController.getSelectedGroupWiseDate();
    await tController.getSubCategoryTransactionReport(
      dates,
      accountingController: accountingController,
      force: true,
    );

    try {
      controller.expenseSubData.clear();
      controller.mergedSubcategoryData.clear();

      final dates = await accountingController.getSelectedGroupWiseDate();
      controller.expenseDataId.value = widget.expenseDataModel.id.toString();

      await controller.getParentWiseSubcategory(
        widget.expenseDataModel.id.toString(),
        accountingController: accountingController,
        dashboardController: dashboardController,
        flag: 0,
        dates: dates,
      );

      if (tController.subCategoryReport.isNotEmpty) {
        // Flatten transactions
        final allTxns = <dynamic>[];
        for (final entry in tController.subCategoryReport) {
          final date = entry['date'];
          final txns = entry is Map ? entry['transactions'] : null;
          if (txns is List && txns.isNotEmpty) {
            for (final tx in txns) {
              tx['date'] = date;
            }
            allTxns.addAll(txns);
          }
        }

        // Sort transactions based on timeOrder
        if (tController.timeOrder.value.toUpperCase() == "DESC") {
          allTxns.sort(
              (a, b) => b['transactionDate'].compareTo(a['transactionDate']));
        } else {
          allTxns.sort(
              (a, b) => a['transactionDate'].compareTo(b['transactionDate']));
        }

        final subcategoryWithTransactions = <Map<String, dynamic>>[];

        // Group by transactionTypeIdentifier
        final groupedTransactions = <String, List<dynamic>>{};
        for (final txn in allTxns) {
          controller.statsTypeId.value =
              txn['transactionTypeIdentifier']?.toString() ?? "";
          if (controller.statsTypeId.value.isNotEmpty) {
            (groupedTransactions[controller.statsTypeId.value] ??= []).add(txn);
          }
        }

        // Add "All" category if applicable
        if (controller.hasSubCategories.value) {
          subcategoryWithTransactions.add({
            "type": "all".tr,
            "transactions": allTxns,
          });
        }

        // Build subcategories
        final List<Map<String, dynamic>> normalSubs = [];
        Map<String, dynamic>? otherSub;

        for (final sub in controller.expenseSubData) {
          final subId = sub.id.toString();
          final subTransactions = groupedTransactions[subId];
          if (subTransactions != null && subTransactions.isNotEmpty) {
            // Sort each subcategory transactions
            if (tController.timeOrder.value.toUpperCase() == "DESC") {
              subTransactions.sort((a, b) =>
                  b['transactionDate'].compareTo(a['transactionDate']));
            } else {
              subTransactions.sort((a, b) =>
                  a['transactionDate'].compareTo(b['transactionDate']));
            }

            final data = {
              "subcategoryId": subId,
              "subcategoryName": sub.displayName ?? "Unknown",
              "transactions": subTransactions,
            };

            // ✅ If category name is "Other" (case-insensitive), store separately
            if ((sub.categoryName ?? "").trim().toLowerCase() == "others") {
              otherSub = data;
            } else {
              normalSubs.add(data);
            }
          }
        }

        // ✅ Add "Other" at the end if it exists
        subcategoryWithTransactions.addAll(normalSubs);
        if (otherSub != null) subcategoryWithTransactions.add(otherSub);

        // ✅ Update controller list
        controller.mergedSubcategoryData.assignAll(subcategoryWithTransactions);

        controller.isLoading.value = false;
      }
    } finally {
      controller.isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final setting = box.read(PrefsKey.settings);

    final List<Color> randomColors = List.generate(
      controller.expenseSubData
          .where((esd) => esd.expensePercentage != 0.0)
          .toList()
          .length,
      (_) => getRandomColor(),
    );

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size(Get.width, Get.height * 0.08),
        child: AppBar(
          elevation: 0,
          backgroundColor: colors.appbar,
          foregroundColor: colors.appbar,
          surfaceTintColor: colors.appbar,
          shadowColor: colors.transparent,
          leadingWidth: 80,
          titleSpacing: 2,
          leading: Padding(
            padding: EdgeInsets.all(8.r),
            child: GestureDetector(
              onTap: () async {
                locator<UserTracing>().trace(ScreensTracing.backButton,
                    ScreensTracing.backButton, ScreensTracing.backButton);
                Get.back();
              },
              child: Container(
                height: 32.h,
                width: 32.w,
                decoration: BoxDecoration(
                  color: colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_back,
                  color: colors.black,
                  size: 24.r,
                ),
              ),
            ),
          ),
          title: commonWidgets.mediumText(
            text: widget.expenseDataModel.displayName.toString(),
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            Color: AppTheme.getBrightness(lightThemecolor: colors.blueColor),
          ),
        ),
      ),
      body: Stack(
        children: [
          Container(
            height: Get.height,
            width: Get.width,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(AssetUrl.dashboard),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SafeArea(
              child: Obx(
            () => controller.isLoading.value
                ? loaderUtils.subCategoryLoader()
                : Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                            left: 16.0.w, right: 16.0.w, top: 20.0.h),
                        child: Row(
                          children: [
                            Text(
                              "${widget.expenseDataModel.displayName.toString()}",
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14.0.sp),
                            ),
                            SizedBox(
                              width: 4.0.w,
                            ),
                            Text(
                              "${formatAmount(widget.expenseDataModel.expenseAmount.toString())}",
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14.0.sp,
                                  color: colors.redColor),
                            ),
                          ],
                        ),
                      ),
                      20.height,
                      Obx(() {
                        final expenseData = controller.expenseSubData
                            .where((esd) => esd.expensePercentage != 0.0)
                            .toList();

                        return expenseData.isEmpty
                            ? CommonWidgets().noDataWidget(height: 500.0.h)
                            : controller.hasSubCategories.value
                                ? Padding(
                                    padding: EdgeInsets.only(
                                        left: 16.0.w, right: 16.0.w),
                                    child: Container(
                                      padding: EdgeInsets.all(5.r),
                                      height: 250.0.h,
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(10.0.r),
                                        border: Border.all(
                                          color: const Color(0xffECF5FF26)
                                              .withOpacity(0.15),
                                          width: 1.0.w,
                                        ),
                                        color: const Color(0xFF111D43),
                                      ),
                                      child: Center(
                                        child: SfCircularChart(
                                          backgroundColor: Colors.transparent,
                                          margin: EdgeInsets.zero,
                                          palette: expenseData
                                              .map((e) =>
                                                  e.color ?? Colors.white)
                                              .toList(),
                                          series: <PieSeries<ExpenseDataModel,
                                              String>>[
                                            PieSeries<ExpenseDataModel, String>(
                                              animationDuration: 0,
                                              dataSource: expenseData,
                                              radius: '45%',
                                              xValueMapper:
                                                  (ExpenseDataModel data, _) =>
                                                      data.displayName,
                                              yValueMapper:
                                                  (ExpenseDataModel data, _) =>
                                                      num.tryParse(data
                                                          .expenseAmount
                                                          .toString()) ??
                                                      0,
                                              dataLabelMapper:
                                                  (ExpenseDataModel data, _) {
                                                final category =
                                                    data.displayName ?? '';
                                                final percentage =
                                                    (data.expensePercentage *
                                                            100)
                                                        .toStringAsFixed(2);
                                                return "$category\n$percentage%";
                                              },

                                              dataLabelSettings:
                                                  DataLabelSettings(
                                                isVisible: true,
                                                labelPosition:
                                                    ChartDataLabelPosition
                                                        .outside,
                                                labelIntersectAction:
                                                    LabelIntersectAction.shift,
                                                overflowMode:
                                                    OverflowMode.shift,
                                                connectorLineSettings:
                                                    const ConnectorLineSettings(
                                                  type: ConnectorType.line,
                                                  length:
                                                      '30%', // more space from chart
                                                  width: 1.2,
                                                ),
                                                textStyle: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10.0.sp,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),

                                              // 🔹 Keep slices clean (no auto explode)
                                              explodeAll: false,
                                              enableTooltip: true,
                                              legendIconType:
                                                  LegendIconType.circle,
                                            ),
                                          ],
                                          tooltipBehavior: accountingController
                                              .tooltipBehavior,
                                          legend:
                                              const Legend(isVisible: false),
                                        ),
                                      ),
                                    ),
                                  )
                                : Container();
                      }),
                      Obx(() {
                        final subcategories = controller.mergedSubcategoryData;

                        if (subcategories.isEmpty) {
                          return Container();
                        }

                        return Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              controller.hasSubCategories.value
                                  ? SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                            left: 12.0.w,
                                            right: 12.0.w,
                                            top: 10.0.h),
                                        child: Row(
                                          children: List.generate(
                                              subcategories.length, (index) {
                                            final sub = subcategories[index];
                                            final isSelected =
                                                controller.tabIndex.value ==
                                                    index;

                                            return InkWell(
                                              onTap: () {
                                                controller.tabIndex.value =
                                                    index;
                                              },
                                              child: Container(
                                                padding: EdgeInsets.only(
                                                    left: 6.0.w,
                                                    right: 6.0.w,
                                                    top: 6.0.h,
                                                    bottom: 6.0.h),
                                                margin: EdgeInsets.only(
                                                    left: 6.0.w,
                                                    right: 6.0.w,
                                                    top: 6.0.h,
                                                    bottom: 6.0.h),
                                                // width: 80.0.w,
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    commonWidgets.mediumText(
                                                      text:
                                                          sub['subcategoryName'] ??
                                                              "all".tr,
                                                      fontSize: 14.0,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      Color: AppTheme
                                                              .isLightTheme
                                                              .value
                                                          ? colors.blueColor
                                                          : colors.white,
                                                    ),
                                                    10.height,
                                                    Opacity(
                                                      opacity: isSelected
                                                          ? 1.0
                                                          : 0.0,
                                                      child: Container(
                                                        height: 3,
                                                        width: 50.0.w,
                                                        decoration:
                                                            BoxDecoration(
                                                                gradient:
                                                                    LinearGradient(
                                                                        colors: [
                                                              Color(0xFF003464)
                                                                  .withValues(
                                                                      alpha: 0),
                                                              Color(0xFF2885FF),
                                                              Color(0xFF003464)
                                                                  .withValues(
                                                                      alpha: 0),
                                                            ])),
                                                      ),
                                                    )
                                                  ],
                                                ),
                                              ),
                                            );
                                          }),
                                        ),
                                      ),
                                    )
                                  : Container(),
                              Expanded(
                                child: Obx(() {
                                  final index = controller.tabIndex.value;
                                  final sub = subcategories[index];
                                  final transactions =
                                      sub['transactions'] as List;

                                  if (transactions.isEmpty) {
                                    return Container();
                                  }

                                  return GroupedListView<dynamic, String>(
                                    shrinkWrap: true,
                                    elements: transactions,
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: EdgeInsets.only(bottom: 16.0.h),
                                    groupBy: (element) {
                                      return element['date'] ?? "";
                                    },
                                    groupComparator: (value1, value2) {
                                      // Sort groups (months) by date
                                      return tController.timeOrder.value
                                                  .toUpperCase() ==
                                              "DESC"
                                          ? value2.compareTo(value1)
                                          : value1.compareTo(value2);
                                    },
                                    itemComparator: (item1, item2) {
                                      // Sort items within each group by transactionDate
                                      final date1 = item1['transactionDate']
                                              ?.toString() ??
                                          '';
                                      final date2 = item2['transactionDate']
                                              ?.toString() ??
                                          '';
                                      return tController.timeOrder.value
                                                  .toUpperCase() ==
                                              "DESC"
                                          ? date2.compareTo(date1)
                                          : date1.compareTo(date2);
                                    },
                                    groupSeparatorBuilder:
                                        (String groupByValue) {
                                      if (!tController.categoryExpandedGroups
                                          .containsKey(groupByValue)) {
                                        tController.categoryExpandedGroups[
                                            groupByValue] = true;
                                      }

                                      return Obx(() => GestureDetector(
                                            onTap: () {
                                              tController
                                                      .categoryExpandedGroups[
                                                  groupByValue] = !(tController
                                                          .categoryExpandedGroups[
                                                      groupByValue] ??
                                                  true);
                                              tController
                                                  .isCategoryTransactionExpanded
                                                  .refresh();
                                            },
                                            child: Padding(
                                              padding: EdgeInsets.only(
                                                  left: 16.0.w,
                                                  top: 10.h,
                                                  right: 16.0.w),
                                              child: Container(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 12,
                                                  vertical: 14.h,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: colors.mediumBlue
                                                      .withOpacity(0.25),
                                                  // color: Color(0xFF2885FF)
                                                  //     .withValues(alpha: 0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.0.r),
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Icon(
                                                          (tController.categoryExpandedGroups[
                                                                      groupByValue] ??
                                                                  true)
                                                              ? Icons
                                                                  .keyboard_arrow_up
                                                              : Icons
                                                                  .keyboard_arrow_down,
                                                          color: colors.white,
                                                          size: 18.0.sp,
                                                        ),
                                                        SizedBox(
                                                          width: 8.0.w,
                                                        ),
                                                        Text(
                                                          () {
                                                            final date =
                                                                DateTime.parse(
                                                                    groupByValue);
                                                            final monthNames = [
                                                              LocaleKeys.jan.tr,
                                                              LocaleKeys.feb.tr,
                                                              LocaleKeys.mar.tr,
                                                              LocaleKeys.apr.tr,
                                                              LocaleKeys.may.tr,
                                                              LocaleKeys.jun.tr,
                                                              LocaleKeys.jul.tr,
                                                              LocaleKeys.aug.tr,
                                                              LocaleKeys.sep.tr,
                                                              LocaleKeys.oct.tr,
                                                              LocaleKeys.nov.tr,
                                                              LocaleKeys.dec.tr,
                                                            ];
                                                            return monthNames[
                                                                date.month - 1];
                                                          }(),
                                                          style: GoogleFonts
                                                              .poppins(
                                                            fontSize: 12.0.sp,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: Colors.white,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ));
                                    },
                                    itemBuilder: (context, element) {
                                      return Obx(() {
                                        final groupDate = element['date'] ?? "";
                                        final isExpanded =
                                            tController.categoryExpandedGroups[
                                                    groupDate] ??
                                                true;
                                        if (!isExpanded) {
                                          return const SizedBox.shrink();
                                        }
                                        final String? resolvedProductName =
                                            (() {
                                          final raw =
                                              element['productName'] as String?;
                                          final prod = accountingController
                                              .categories
                                              .firstWhereOrNull((c) =>
                                                  c.identifier ==
                                                  element['productId']);
                                          if (prod == null) return raw;
                                          final parent =
                                              prod.parentCategory?.displayName;
                                          if (parent != null &&
                                              parent.isNotEmpty)
                                            return '$parent/${prod.displayName ?? ''}';
                                          return prod.displayName ?? raw;
                                        })();

                                        debugPrint(
                                            'Resolved productName: $resolvedProductName');

                                        var subCategoryName =
                                            element['transactionTypeDetail']
                                                    ['name'] ??
                                                "";
                                        final categoryIdentifier =
                                            element['transactionTypeDetail']
                                                ['identifier'];
                                        final category = accountingController
                                            .categories
                                            .firstWhereOrNull(
                                          (ac) =>
                                              ac.identifier ==
                                              categoryIdentifier,
                                        );
                                        if (category != null &&
                                            category.displayName != null &&
                                            category.displayName!.isNotEmpty) {
                                          subCategoryName =
                                              category.displayName!;
                                        }

                                        return Padding(
                                          padding: EdgeInsets.only(
                                              left: 16.0.w,
                                              right: 16.0.w,
                                              top: 8.0.h),
                                          child: transactionUtils
                                              .transactionContainer(
                                            context: context,
                                            onTap: () {
                                              // final transaction = element;
                                              final isSuspense =
                                                  element['transactionTypeDetail']
                                                          ['name'] ==
                                                      'Suspense';

                                              transactionUtils
                                                  .showTransactionDetails(
                                                context,
                                                tController,
                                                element,
                                                0, // not using inner index anymore
                                                resolvedProductName,
                                                dashboardController,
                                                accountingController,
                                                controller,
                                                addEntriesController,
                                                loadingController,
                                                isTransactionCategoryView: true,
                                                isStatsView: true,
                                                transactionView: "statsView",
                                              );
                                            },
                                            amount: element['amount'],
                                            categoryParentName:
                                                element['categoryParentName'] ??
                                                    "",
                                            description: element['description'],
                                            isCredit:
                                                element['isCredit'] == true,
                                            productName: resolvedProductName,
                                            subCategoryName: subCategoryName,
                                            isSuspense:
                                                element['transactionTypeDetail']
                                                        ['name'] ==
                                                    'Suspense',
                                            createdAt:
                                                element['transactionDate'],
                                            source: element['metadata'] != null
                                                ? element['metadata']['source']
                                                : "M",
                                            showBorder: true,
                                          ),
                                        );
                                      });
                                    },
                                    useStickyGroupSeparators: false,
                                    floatingHeader: false,
                                    stickyHeaderBackgroundColor:
                                        colors.transparent,
                                  );
                                }),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
          )),
        ],
      ),
    );
  }
}
