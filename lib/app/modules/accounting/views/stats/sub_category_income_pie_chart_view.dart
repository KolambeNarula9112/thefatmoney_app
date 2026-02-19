import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grouped_list/grouped_list.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:thefatmoney/generated/locales.g.dart';

import '../../../../../di/di.dart';
import '../../../../data/models/wallet/dataStore.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/amount_util.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/storage/prefs_key.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../controllers/accounting_controller.dart';
import '../../controllers/accounting_dash_board_controller.dart';
import '../../controllers/add_entries_controller.dart';
import '../../controllers/loading_controller.dart';
import '../../controllers/new_transaction_controller.dart';
import '../../controllers/stats_controller.dart';
import '../../widgets/loader_utils.dart';
import '../transactions/add_entries_view.dart';
import '../transactions/widgets/transaction_utils.dart';

class SubCategoryIncomePieChartView extends StatefulWidget {
  IncomeDataModel incomeDataModel;

  SubCategoryIncomePieChartView({
    super.key,
    required this.incomeDataModel,
  });

  @override
  State<SubCategoryIncomePieChartView> createState() =>
      _SubCategoryIncomePieChartViewState();
}

class _SubCategoryIncomePieChartViewState
    extends State<SubCategoryIncomePieChartView> {
  final controller = Get.find<StatsController>();
  final dashboardController = Get.find<AccountingDashboardController>();
  final accountingController = Get.find<AccountingController>();
  final tController = Get.find<NewTransactionController>();
  final addEntriesController = Get.find<AddEntriesController>();
  final loadingController = Get.find<LoadingController>();
  int _dataVersion = 0;
  Color getRandomColor() {
    final random = Random();
    return Color.fromRGBO(
      random.nextInt(256), // Red value
      random.nextInt(256), // Green value
      random.nextInt(256), // Blue value
      1, // Alpha value (opacity)
    );
  }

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
    tController.statsIdentifiers.add(widget.incomeDataModel.id.toString());

    final dates = await accountingController.getSelectedGroupWiseDate();

    await tController.getSubCategoryTransactionReport(
      dates,
      accountingController: accountingController,
      force: true,
    );

    try {
      controller.mergedSubcategoryData.clear();

      await controller.getParentWiseSubcategory(
        widget.incomeDataModel.id.toString(),
        accountingController: accountingController,
        dashboardController: dashboardController,
        flag: 1, // ✅ Income flag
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

        final subcategoryWithTransactions = <Map<String, dynamic>>[];

        // Group by transactionTypeIdentifier
        final groupedTransactions = <String, List<dynamic>>{};
        for (final txn in allTxns) {
          final typeId = txn['transactionTypeIdentifier']?.toString();
          if (typeId != null && typeId.isNotEmpty) {
            (groupedTransactions[typeId] ??= []).add(txn);
          }
        }

        if (controller.hasSubCategories.value) {
          subcategoryWithTransactions.add({
            "type": "all".tr,
            "transactions": allTxns,
          });
        }

        // Build subcategories
        for (final sub in controller.incomeSubData) {
          final subId = sub.id.toString();
          final subTransactions = groupedTransactions[subId];
          if (subTransactions != null && subTransactions.isNotEmpty) {
            subcategoryWithTransactions.add({
              "subcategoryId": subId,
              "subcategoryName": sub.displayName ?? "Unknown",
              "transactions": subTransactions,
            });
          }
        }

        // ✅ assignAll for reactivity
        controller.mergedSubcategoryData.assignAll(subcategoryWithTransactions);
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
                  // padding: EdgeInsets.all(8),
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
              text: widget.incomeDataModel.displayName.toString(),
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
              Color: AppTheme.getBrightness(lightThemecolor: colors.blueColor),
            ),
          ),
        ),
        body: Stack(children: [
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
              child: Obx(() => controller.isLoading.value
                  ? loaderUtils.subCategoryLoader()
                  : Column(
                      children: [
                        SizedBox(
                          height: 20.0.h,
                        ),
                        Padding(
                          padding: EdgeInsets.only(left: 16.0.w, right: 16.0.w),
                          child: Obx(() {
                            if (controller.incomeSubData.isNotEmpty) {
                              return Row(
                                children: [
                                  Text(
                                    controller.incomeSubData[0].displayName
                                        .toString(),
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14.0.sp,
                                    ),
                                  ),
                                  SizedBox(width: 4.0.w),
                                  Text(
                                    formatAmount(controller
                                        .incomeSubData[0].expenseAmount
                                        .toString()),
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14.0.sp,
                                      color: colors.greenFont,
                                    ),
                                  )
                                ],
                              );
                            } else {
                              return Container();
                            }
                          }),
                        ),
                        SizedBox(
                          height: 20.0.h,
                        ),
                        Obx(() {
                          final incomeData = controller.incomeSubData
                              .where((isd) => isd.expensePercentage != 0.0)
                              .toList();

                          return incomeData.isEmpty
                              ? CommonWidgets().noDataWidget(height: 500)
                              : controller.hasSubCategories.value
                                  ? Padding(
                                      padding: EdgeInsets.only(
                                          left: 12.0.w, right: 12.0.w),
                                      child: Container(
                                          padding: EdgeInsets.all(5.r),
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
                                          child: SfCircularChart(
                                            key: ValueKey(_dataVersion),
                                            backgroundColor: Colors.transparent,
                                            margin: EdgeInsets.zero,
                                            palette: incomeData
                                                .map((e) =>
                                                    e.color ?? Colors.white)
                                                .toList(),
                                            series: <PieSeries<IncomeDataModel,
                                                String>>[
                                              PieSeries<IncomeDataModel,
                                                  String>(
                                                animationDuration: 0,
                                                radius: "45%",
                                                dataSource: incomeData,
                                                xValueMapper:
                                                    (IncomeDataModel data, _) =>
                                                        data.displayName ?? '',
                                                yValueMapper:
                                                    (IncomeDataModel data, _) =>
                                                        num.tryParse(data
                                                            .expenseAmount
                                                            .toString()) ??
                                                        0,
                                                dataLabelSettings:
                                                    DataLabelSettings(
                                                        margin: EdgeInsets.zero,
                                                        builder: (data,
                                                            point,
                                                            series,
                                                            pointIndex,
                                                            seriesIndex) {
                                                          final percentage =
                                                              (data.expensePercentage *
                                                                      100)
                                                                  .toStringAsFixed(
                                                                      2);
                                                          return Container(
                                                            constraints:
                                                                BoxConstraints(
                                                                    maxWidth:
                                                                        100.w),
                                                            child: Text(
                                                              "${data.displayName.toString()} ($percentage%)",
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              softWrap: true,
                                                              overflow:
                                                                  TextOverflow
                                                                      .visible,
                                                              style: TextStyle(
                                                                color: Colors
                                                                    .white,
                                                                fontSize: 10.sp,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                        isVisible: true,
                                                        labelIntersectAction:
                                                            LabelIntersectAction
                                                                .shift,
                                                        labelPosition:
                                                            ChartDataLabelPosition
                                                                .outside,
                                                        connectorLineSettings:
                                                            ConnectorLineSettings(
                                                                type:
                                                                    ConnectorType
                                                                        .line,
                                                                length: '35%')),
                                                enableTooltip: true,
                                                legendIconType:
                                                    LegendIconType.circle,
                                                explodeAll: false,
                                              ),
                                            ],
                                            tooltipBehavior:
                                                accountingController
                                                    .tooltipBehavior,
                                            legend:
                                                const Legend(isVisible: false),
                                          )),
                                    )
                                  : Container();
                        }),
                        Obx(() {
                          final subcategories =
                              controller.mergedSubcategoryData;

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
                                              left: 12.0.w, right: 12.0.w),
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
                                                  margin: EdgeInsets.symmetric(
                                                      horizontal: 6.w,
                                                      vertical: 10.h),
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: 14.w,
                                                      vertical: 8.h),
                                                  decoration: BoxDecoration(
                                                    color: isSelected
                                                        ? AppTheme
                                                            .getBrightness(
                                                            lightThemecolor:
                                                                colors
                                                                    .blueColor,
                                                          )
                                                        : Colors.white
                                                            .withOpacity(0.2),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            20.r),
                                                  ),
                                                  child:
                                                      commonWidgets.mediumText(
                                                    text:
                                                        sub['subcategoryName'] ??
                                                            "Unknown",
                                                    fontSize: 12.0,
                                                    Color: isSelected
                                                        ? colors.black
                                                        : AppTheme
                                                            .getBrightness(
                                                            lightThemecolor:
                                                                colors
                                                                    .blackFont5,
                                                          ),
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
                                      order: tController.timeOrderConfig
                                                  .toLowerCase() ==
                                              "desc"
                                          ? GroupedListOrder.DESC
                                          : GroupedListOrder.ASC,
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
                                                  //  height: 44.0.h,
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
                                                              final monthNames =
                                                                  [
                                                                LocaleKeys
                                                                    .jan.tr,
                                                                LocaleKeys
                                                                    .feb.tr,
                                                                LocaleKeys
                                                                    .mar.tr,
                                                                LocaleKeys
                                                                    .apr.tr,
                                                                LocaleKeys
                                                                    .may.tr,
                                                                LocaleKeys
                                                                    .jun.tr,
                                                                LocaleKeys
                                                                    .jul.tr,
                                                                LocaleKeys
                                                                    .aug.tr,
                                                                LocaleKeys
                                                                    .sep.tr,
                                                                LocaleKeys
                                                                    .oct.tr,
                                                                LocaleKeys
                                                                    .nov.tr,
                                                                LocaleKeys
                                                                    .dec.tr,
                                                              ];
                                                              return monthNames[
                                                                  date.month -
                                                                      1];
                                                            }(),
                                                            style: GoogleFonts
                                                                .poppins(
                                                              fontSize: 12.0.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              color:
                                                                  Colors.white,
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
                                          final groupDate =
                                              element['date'] ?? "";
                                          final isExpanded = tController
                                                      .categoryExpandedGroups[
                                                  groupDate] ??
                                              true;
                                          if (!isExpanded) {
                                            return const SizedBox.shrink();
                                          }
                                          final String? resolvedProductName =
                                              (() {
                                            final raw = element['productName']
                                                as String?;
                                            final prod = accountingController
                                                .categories
                                                .firstWhereOrNull((c) =>
                                                    c.identifier ==
                                                    element['productId']);
                                            if (prod == null) return raw;
                                            final parent = prod
                                                .parentCategory?.displayName;
                                            if (parent != null &&
                                                parent.isNotEmpty)
                                              return '$parent/${prod.displayName ?? ''}';
                                            return prod.displayName ?? raw;
                                          })();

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
                                              category
                                                  .displayName!.isNotEmpty) {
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
                                                final transaction = element;
                                                final isSuspense = transaction[
                                                            'transactionTypeDetail']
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
                                                  isTransactionCategoryView:
                                                      true,
                                                  isStatsView: true,
                                                );
                                              },
                                              amount: element['amount'],
                                              categoryParentName: element[
                                                      'categoryParentName'] ??
                                                  "",
                                              description:
                                                  element['description'],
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
                                              source:
                                                  element['metadata'] != null
                                                      ? element['metadata']
                                                          ['source']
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
                    )))
        ]));
  }
}
