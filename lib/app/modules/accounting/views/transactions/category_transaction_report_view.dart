import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grouped_list/grouped_list.dart';
import 'package:intl/intl.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/stats_controller.dart';
import 'package:thefatmoney/app/utils/common_widgets.dart';

import '../../../../../di/di.dart';
import '../../../../../generated/locales.g.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/amount_util.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../controllers/accounting_controller.dart';
import '../../controllers/accounting_dash_board_controller.dart';
import '../../controllers/add_entries_controller.dart';
import '../../controllers/loading_controller.dart';
import '../../controllers/new_transaction_controller.dart';
import '../../widgets/loader_utils.dart';
import 'add_entries_view.dart';
import 'widgets/transaction_utils.dart';

class CategoryTransactionReportView extends StatefulWidget {
  final String? CategoryName;
  final dynamic expenseAmount;
  final String? categoryType;
  final String? identifier;
  final List<DateTime>? dates;
  CategoryTransactionReportView(
      {super.key,
      this.CategoryName,
      this.expenseAmount,
      this.categoryType,
      this.identifier,
      this.dates});

  @override
  State<CategoryTransactionReportView> createState() =>
      _CategoryTransactionReportViewState();
}

class _CategoryTransactionReportViewState
    extends State<CategoryTransactionReportView> {
  final dashboardController = Get.find<AccountingDashboardController>();
  final accountingController = Get.find<AccountingController>();
  final tController = Get.find<NewTransactionController>();
  final statsController = Get.find<StatsController>();
  final addEntriesController = Get.find<AddEntriesController>();
  final loadingController = Get.find<LoadingController>();

  @override
  void initState() {
    //clear expanded groups so all are open by default
    tController.categoryExpandedGroups.clear();
    loadData();
    super.initState();
  }

  void loadData() async {
    tController.groupedTabs.clear();
    tController.categoryLoading.value = true;
    tController.summaryIdentifiers.clear();
    tController.summaryIdentifiers.add(widget.identifier ?? "");
    tController.summaryIdentifiers.refresh();

    try {
      // Fetch the category-wise report
      await tController.getCategoryWiseTransactionReport(
        tController.categoryDates,
        accountingController: accountingController,
        force: true,
      );

      if (tController.categoryWiseReport.isNotEmpty) {
        final allTxns = <dynamic>[];

        // Flatten transactions
        for (final group in tController.categoryWiseReport) {
          final date = group['date'];
          final txns = group is Map ? group['transactions'] : null;
          if (txns is List && txns.isNotEmpty) {
            for (final tx in txns) {
              tx['date'] = date;
            }
            allTxns.addAll(txns);
          }
        }
        if (tController.timeOrder.value == "ASC") {
          allTxns.sort(
              (a, b) => b['transactionDate'].compareTo(a['transactionDate']));
        } else {
          allTxns.sort(
              (a, b) => a['transactionDate'].compareTo(b['transactionDate']));
        }

        // Group by transactionTypeIdentifier
        final groupedTransactions = <String, List<dynamic>>{};
        for (final txn in allTxns) {
          tController.categoryTxnTypeId.value =
              txn['transactionTypeIdentifier']?.toString() ?? "";
          if (tController.categoryTxnTypeId.value.isNotEmpty) {
            (groupedTransactions[tController.categoryTxnTypeId.value] ??= [])
                .add(txn);
          }
        }

        final tabs = <Map<String, dynamic>>[];

        // Add "All" tab if multiple groups exist
        if (groupedTransactions.length > 1) {
          tabs.add({
            "type": "all".tr,
            "transactions": allTxns,
          });
        }

        // Prepare normal + "Other" categories separately
        final normalTabs = <Map<String, dynamic>>[];
        Map<String, dynamic>? otherTab;

        groupedTransactions.forEach((type, txns) {
          final matchedCategory = accountingController.categories.firstWhere(
            (cat) => cat.identifier == type,
          );

          final categoryName =
              (matchedCategory?.displayName ?? type).toString();

          final data = {
            "type": categoryName,
            "transactions": txns,
          };

          // ✅ If name is "Other", store it separately
          if (categoryName.trim().toLowerCase() == "others") {
            otherTab = data;
          } else {
            normalTabs.add(data);
          }
        });

        // ✅ Combine results with "Other" at the end
        tabs.addAll(normalTabs);
        if (otherTab != null) tabs.add(otherTab ?? {});

        // Assign the ordered list
        tController.groupedTabs.assignAll(tabs);

        // Calculate total amount
        double total = 0.0;
        for (final txn in allTxns) {
          total += double.tryParse(txn['amount'].toString()) ?? 0.0;
        }
        tController.categoryAmount.value = total;
        tController.categoryAmount.refresh();
      }
    } finally {
      tController.categoryLoading.value = false;
    }
  }

  String buildFullCategoryName(var category) {
    List<String> names = [];
    var current = category;

    while (current != null) {
      if (current.displayName != null && current.displayName!.isNotEmpty) {
        names.insert(0, current.displayName!);
      }
      current = current.parentCategory;
    }

    return names.join("/");
  }

  @override
  void dispose() {
    super.dispose();
    tController.tabIndex.value = 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: commonWidgets.customAppBarWithBack(
        title: widget.CategoryName.toString(),
        onBackTap: () async {
          tController.categoryIdentifiers.clear();
          locator<UserTracing>().trace(ScreensTracing.backButton,
              ScreensTracing.backButton, ScreensTracing.backButton);
          Get.back();
        },
      ),
      body: PopScope(
        canPop: true,
        onPopInvoked: (value) async {
          tController.categoryIdentifiers.clear();
        },
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(AssetUrl.dashboard),
              fit: BoxFit.cover,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 10.h),
                Container(
                  margin: EdgeInsets.all(5.r),
                  height: 85.h,
                  width: double.infinity,
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        colors.gradientBgColor1,
                        colors.gradientBgColor2
                      ],
                    ),
                    borderRadius: BorderRadius.circular(9.r),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "${widget.CategoryName} ",
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w400, fontSize: 12.sp),
                        ),
                        5.height,
                        Obx(() => AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: tController.categoryLoading.value
                                  ? Container(
                                      key: ValueKey('loader'),
                                      height: 20.h,
                                      width: 60.w,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        borderRadius:
                                            BorderRadius.circular(6.r),
                                      ),
                                    )
                                  : Text(
                                      formatAmount(
                                          tController.categoryAmount.value),
                                      key: ValueKey('text'),
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 14.sp,
                                        color: widget.categoryType
                                                    ?.toLowerCase() ==
                                                "expense"
                                            ? colors.redFont
                                            : colors.greenFont,
                                      ),
                                    ),
                            ))
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  height: 10.0.h,
                ),
                Obx(() => tController.categoryLoading.value
                    ? Container()
                    : tController.groupedTabs.isEmpty
                        ? Container()
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Padding(
                              padding:
                                  EdgeInsets.only(left: 4.0.w, right: 4.0.w),
                              child: Row(
                                children: List.generate(
                                    tController.groupedTabs.length, (index) {
                                  final sub = tController.groupedTabs[index];
                                  final isSelected =
                                      tController.tabIndex.value == index;

                                  return InkWell(
                                    onTap: () {
                                      tController.tabIndex.value = index;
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
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          commonWidgets.mediumText(
                                            text: sub['type'] ?? "Unknown",
                                            fontSize: 14.0,
                                            fontWeight: FontWeight.w400,
                                            Color: AppTheme.isLightTheme.value
                                                ? colors.blueColor
                                                : colors.white,
                                          ),
                                          10.height,
                                          Opacity(
                                            opacity: isSelected ? 1.0 : 0.0,
                                            child: Container(
                                              height: 3,
                                              width: 50.0.w,
                                              decoration: BoxDecoration(
                                                  gradient:
                                                      LinearGradient(colors: [
                                                Color(0xFF003464)
                                                    .withValues(alpha: 0),
                                                Color(0xFF2885FF),
                                                Color(0xFF003464)
                                                    .withValues(alpha: 0),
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
                          )),
                Expanded(
                  child: Obx(() {
                    if (tController.categoryLoading.value)
                      return ListView.builder(
                          shrinkWrap: true,
                          itemCount: 3,
                          itemBuilder: (BuildContext context, int index) =>
                              loaderUtils.transactionLoader());

                    if (tController.groupedTabs.isEmpty) {
                      if (tController.categoryLoading.value)
                        return const SizedBox();
                      return CommonWidgets().noDataWidget(height: 200);
                    }
                    final currentTab =
                        tController.groupedTabs[tController.tabIndex.value];
                    final txns = (currentTab['transactions'] as List?) ??
                        []; // 👈 null-safe

                    return GroupedListView<dynamic, String>(
                      shrinkWrap: true,
                      elements: txns,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(bottom: 50),
                      groupBy: (element) {
                        return element['date'];
                      },
                      order: tController.timeOrderConfig.toLowerCase() == "desc"
                          ? GroupedListOrder.DESC
                          : GroupedListOrder.ASC,
                      groupSeparatorBuilder: (String groupByValue) {
                        if (!tController.categoryExpandedGroups
                            .containsKey(groupByValue)) {
                          tController.categoryExpandedGroups[groupByValue] =
                              true;
                        }
                        return Obx(() {
                          final isExpanded = tController
                                  .categoryExpandedGroups[groupByValue] ??
                              true;
                          return GestureDetector(
                            onTap: () {
                              tController.categoryExpandedGroups[groupByValue] =
                                  !isExpanded;
                              tController.categoryExpandedGroups.refresh();
                            },
                            child: Padding(
                              padding: EdgeInsets.only(
                                  left: 16.0.w,
                                  bottom: 5.0.h,
                                  top: 10.h,
                                  right: 16.0.w),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 14.h,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.mediumBlue.withOpacity(0.25),
                                  // color: Color(0xFF2885FF)
                                  //     .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8.0.r),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          isExpanded
                                              ? Icons.keyboard_arrow_down
                                              : Icons.keyboard_arrow_up,
                                          color: colors.white,
                                          size: 18.0.sp,
                                        ),
                                        SizedBox(
                                          width: 8.0.w,
                                        ),
                                        Text(
                                          () {
                                            final date =
                                                DateTime.parse(groupByValue);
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
                                            return monthNames[date.month - 1];
                                          }(),
                                          style: GoogleFonts.poppins(
                                            fontSize: 12.0.sp,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        });
                      },
                      itemBuilder: (context, element) {
                        final groupKey = element['date'];
                        return Obx(() {
                          final isExpanded =
                              tController.categoryExpandedGroups[groupKey] ??
                                  true;
                          if (!isExpanded) return SizedBox.shrink();
                          final String? resolvedProductName = (() {
                            final raw = element['productName'] as String?;
                            final prod = accountingController.categories
                                .firstWhereOrNull(
                              (c) => c.identifier == element['productId'],
                            );
                            if (prod == null) return raw;
                            final parent = prod.parentCategory?.displayName;
                            if (parent != null && parent.isNotEmpty) {
                              return '$parent/${prod.displayName ?? ''}';
                            }
                            return prod.displayName ?? raw;
                          })();

                          debugPrint(
                              'Resolved productName (category view): $resolvedProductName');

                          var subCategoryName =
                              element['transactionTypeDetail']['name'] ?? "";
                          final categoryIdentifier =
                              element['transactionTypeDetail']['identifier'];
                          final category =
                              accountingController.categories.firstWhereOrNull(
                            (ac) => ac.identifier == categoryIdentifier,
                          );
                          if (category != null &&
                              category.displayName != null &&
                              category.displayName!.isNotEmpty) {
                            subCategoryName = category.displayName!;
                          }

                          return Padding(
                            padding: EdgeInsets.only(
                                left: 12.0.w, right: 12.0.w, top: 8.0.h),
                            child: transactionUtils.transactionContainer(
                              context: context,
                              showingBorder: true,
                              onTap: () {
                                final isSuspense =
                                    element['transactionTypeDetail']['name'] ==
                                        'Suspense';

                                if (isSuspense) {
                                  if (element['transactionTypeIdentifier']
                                          .toString()
                                          .toLowerCase() !=
                                      "transfer") {
                                    locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing
                                            .editTransactionScreen.name,
                                        ScreensTracing.transactionScreen.action
                                            .transactionScreenSuspenseTransacton,
                                        params: {"transaction": element});
                                    Get.to(() => AddEntriesView(), arguments: {
                                      'record': element,
                                      'action': "edit",
                                    });
                                  }
                                } else {
                                  locator<UserTracing>().trace(
                                      "",
                                      ScreensTracing
                                          .detailTransactionScreen.name,
                                      ScreensTracing.transactionScreen.action
                                          .transactionScreenSuspenseTransacton,
                                      params: {"transaction": element});
                                  transactionUtils.showTransactionDetails(
                                      context,
                                      tController,
                                      element,
                                      0, // not using inner index anymore
                                      resolvedProductName,
                                      dashboardController,
                                      accountingController,
                                      statsController,
                                      addEntriesController,
                                      loadingController,
                                      isTransactionCategoryView: true,
                                      isCategoryView: true,
                                      transactionView: "categoryView");
                                }
                              },
                              amount: element['amount'],
                              categoryParentName:
                                  element['categoryParentName'] ?? "",
                              description: element['description'],
                              isCredit: element['isCredit'] == true,
                              productName: resolvedProductName,
                              subCategoryName: subCategoryName,
                              isSuspense: element['transactionTypeDetail']
                                      ['name'] ==
                                  'Suspense',
                              createdAt: element['transactionDate'],
                              source: element['metadata'] != null
                                  ? element['metadata']['source']
                                  : "M",
                            ),
                          );
                        });
                      },
                      // useStickyGroupSeparators: true,
                      // floatingHeader: false,
                      // stickyHeaderBackgroundColor:
                      //     colors.mediumBlue.withOpacity(0.25),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
