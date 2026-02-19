import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grouped_list/grouped_list.dart';
import 'package:intl/intl.dart';
import 'package:thefatmoney/app/utils/constant/padding_side.dart';
import 'package:thefatmoney/generated/locales.g.dart';

import '../../../../../../di/di.dart';
import '../../../../../theme/app_colors.dart';
import '../../../../../utils/common_widgets.dart';
import '../../../../../utils/tracing/user_tracing.dart';
import '../../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../../../new_acc_dashboard/controller/acc_bottom_bar_controller.dart';
import '../../../controllers/accounting_controller.dart';
import '../../../controllers/accounting_dash_board_controller.dart';
import '../../../controllers/add_entries_controller.dart';
import '../../../controllers/loading_controller.dart';
import '../../../controllers/new_transaction_controller.dart';
import '../../../controllers/stats_controller.dart';
import '../../../widgets/loader_utils.dart';
import '../add_entries_view.dart';
import '../transaction_category_view.dart';
import 'transaction_utils.dart';

class AllTransactions extends StatefulWidget {
  const AllTransactions({super.key});
  @override
  State<AllTransactions> createState() => _AllTransactions();
}

class _AllTransactions extends State<AllTransactions> {
  final dashboardController = Get.find<AccountingDashboardController>();
  final accountingController = Get.find<AccountingController>();
  final tController = Get.find<NewTransactionController>();
  final statsController = Get.find<StatsController>();
  final addEntriesController = Get.find<AddEntriesController>();
  final accBottomBarController = Get.find<AccBottomBarController>();
  final loadingController = Get.find<LoadingController>();
  @override
  void initState() {
    super.initState();
  }

  Future<void> _loadInitialData() async {
    try {
      List<DateTime> dates =
          await accountingController.getSelectedGroupWiseDate();
      await tController.getTransactionReport(dates,
          accountingController: accountingController);
    } catch (e) {
      print('Error loading initial data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Visibility(
        visible: tController.selectedTabValue.value == 0,
        child: RefreshIndicator(
          color: colors.blueColor,
          onRefresh: () async {
            List<DateTime> dates =
                await accountingController.getSelectedGroupWiseDate();
            await tController.getTransactionReport(dates,
                accountingController: accountingController, force: true);
            await tController.getSuspenseTransactionReport(dates,
                accountingController: accountingController, force: true);
            await tController.getIncomeTransactionReport(dates,
                accountingController: accountingController, force: true);

            await tController.getExpenseTransactionReport(dates,
                accountingController: accountingController, force: true);
            await dashboardController.getWalletReport(
                dates, accountingController.selectedGroup.value,
                accountingController: accountingController, force: true);

            // await dashboardController.getCurrentBalance();
          },
          child: Container(
            height: (accBottomBarController.selectedIndex.value == 0 &&
                    tController.selectedTabValue.value == 0)
                ? Get.height * 0.60
                : Get.height * 0.50,
            child: tController.transactionReport.isEmpty
                ? (tController.isLoading.value ||
                        dashboardController.isLoading.value)
                    ? ListView.builder(
                        shrinkWrap: true,
                        itemCount: 3,
                        itemBuilder: (BuildContext context, int index) =>
                            loaderUtils.transactionLoader())
                    : SingleChildScrollView(
                        physics: AlwaysScrollableScrollPhysics(),
                        child: CommonWidgets()
                            .noDataWidget(height: Get.height * 0.43),
                      )
                : Visibility(
                    visible: tController.transactionReport.runtimeType != Map,
                    child: GroupedListView<dynamic, String>(
                      shrinkWrap: true,
                      elements: tController.transactionReport,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(bottom: 50),
                      groupBy: (element) {
                        return element['date'];
                      },
                      order: tController.timeOrderConfig.toLowerCase() == "desc"
                          ? GroupedListOrder.DESC
                          : GroupedListOrder.ASC,
                      groupSeparatorBuilder: (String groupByValue) {
                        if (!tController.expandedGroups
                            .containsKey(groupByValue)) {
                          tController.expandedGroups[groupByValue] = true;
                        }

                        return Obx(() => GestureDetector(
                              onTap: () {
                                tController.expandedGroups[groupByValue] =
                                    !(tController
                                            .expandedGroups[groupByValue] ??
                                        true);
                              },
                              child: Padding(
                                padding: EdgeInsets.only(
                                    left: 16.0.w,
                                    // bottom: 5.0.h,
                                    top: 16.h,
                                    right: 16.0.w),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 14.h,
                                  ),
                                  // height: 44.0.h,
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
                                            tController.expandedGroups[
                                                        groupByValue] ??
                                                    true
                                                ? Icons.keyboard_arrow_up
                                                : Icons.keyboard_arrow_down,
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
                                      (!tController.isFilterApplied.value &&
                                              (tController.selectedTransactionValue
                                                          .value
                                                          .toLowerCase() ==
                                                      "" ||
                                                  tController
                                                          .selectedTransactionValue
                                                          .value
                                                          .toLowerCase() ==
                                                      "all"))
                                          ? GestureDetector(
                                              onTap: () {
                                                locator<UserTracing>().trace(
                                                    "",
                                                    ScreensTracing
                                                        .transactionCategoryScreen
                                                        .name,
                                                    ScreensTracing
                                                        .transactionScreen
                                                        .action
                                                        .transactionScreenSummaryButton);
                                                Get.to(() =>
                                                    TransactionCategoryView(
                                                      startDate: groupByValue,
                                                    ));
                                              },
                                              behavior:
                                                  HitTestBehavior.translucent,
                                              child: Container(
                                                width: 95.w,
                                                height: 26.h,
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 6.w,
                                                    vertical: 2.h),
                                                decoration: BoxDecoration(
                                                  color: colors.textButtonColor,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          6.r),
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Padding(
                                                      padding: EdgeInsets.only(
                                                          left: 5.w),
                                                      child: Text(
                                                        LocaleKeys.summary.tr,
                                                        style:
                                                            GoogleFonts.poppins(
                                                          fontSize: 12.0.sp,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color: Colors.white,
                                                          height: 1.0,
                                                        ),
                                                      ),
                                                    ),
                                                    Icon(
                                                      Icons
                                                          .keyboard_arrow_right_rounded,
                                                      color: Colors.white,
                                                      size: 15.0.sp,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            )
                                          : Container(),
                                    ],
                                  ),
                                ),
                              ),
                            ));
                      },
                      itemBuilder: (context, element) {
                        final groupKey = element['date'];

                        return Obx(
                          () {
                            if (!(tController.expandedGroups[groupKey] ??
                                true)) {
                              return const SizedBox.shrink();
                            }

                            return Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: colors.white.withOpacity(0.2)),
                                color: colors.transactionCard,
                              ),
                              margin: EdgeInsets.only(
                                  left: 16.0.w,
                                  bottom: 4.0.h,
                                  right: 16.0.w,
                                  top: 10.h),
                              child: ListView.separated(
                                padding: EdgeInsets.zero,
                                reverse:
                                    tController.timeOrderConfig.toLowerCase() ==
                                        "desc",
                                physics: const NeverScrollableScrollPhysics(),
                                itemBuilder: (BuildContext context, int index) {
                                  String? productName = element['transactions']
                                      [index]['productName'];
                                  String parentCategoryName = "";

                                  var productCategory = accountingController
                                      .categories.value
                                      .firstWhereOrNull(
                                    (ac) =>
                                        ac.identifier ==
                                        element['transactions'][index]
                                            ['productId'],
                                  );

                                  if (productCategory != null) {
                                    if (productCategory.parentCategory !=
                                            null &&
                                        productCategory
                                                .parentCategory!.displayName !=
                                            null) {
                                      parentCategoryName = productCategory
                                              .parentCategory!.displayName! +
                                          "/";
                                    }
                                    productName = parentCategoryName +
                                        (productCategory.displayName ?? "");
                                  }

                                  String? categoryName;
                                  String categoryParentName = "";
                                  var categoryIdentifier =
                                      element['transactions']
                                              [index]['transactionTypeDetail']
                                          ['identifier'];
                                  var subCategoryName = element['transactions']
                                      [index]['transactionTypeDetail']['name'];

                                  var category = accountingController.categories
                                      .firstWhereOrNull(
                                    (ac) => ac.identifier == categoryIdentifier,
                                  );

                                  if (category != null) {
                                    if (category.displayName != null &&
                                        category.displayName!.isNotEmpty) {
                                      subCategoryName = category.displayName!;
                                    }

                                    if (category.parentCategory != null &&
                                        category.parentCategory!.displayName !=
                                            null) {
                                      categoryParentName =
                                          category.parentCategory!.displayName!;
                                    }

                                    if (categoryParentName.isNotEmpty &&
                                        subCategoryName != null &&
                                        !subCategoryName.toLowerCase().contains(
                                            categoryParentName.toLowerCase())) {
                                      categoryName =
                                          "$categoryParentName/$subCategoryName";
                                    } else {
                                      categoryName = subCategoryName;
                                    }
                                  }
                                  bool isSuspense = element['transactions']
                                              [index]['transactionTypeDetail']
                                          ['name'] ==
                                      'Suspense';

                                  return transactionUtils.transactionContainer(
                                    context: context,
                                    onTap: () {
                                      final transaction =
                                          element['transactions'][index];
                                      final isSuspense =
                                          transaction['transactionTypeDetail']
                                                  ['name'] ==
                                              'Suspense';

                                      if (isSuspense) {
                                        if (transaction[
                                                    'transactionTypeIdentifier']
                                                .toString()
                                                .toLowerCase() !=
                                            "transfer") {
                                          locator<UserTracing>().trace(
                                              "",
                                              ScreensTracing
                                                  .editTransactionScreen.name,
                                              ScreensTracing
                                                  .transactionScreen
                                                  .action
                                                  .transactionScreenSuspenseTransacton);
                                          Get.to(() => AddEntriesView(),
                                              arguments: {
                                                'record': transaction,
                                                'action': "edit",
                                              });
                                        } else {
                                          debugPrint(
                                              "Suspense transaction failed to open the edit screen");
                                        }
                                      } else {
                                        locator<UserTracing>().trace(
                                            "",
                                            ScreensTracing
                                                .detailTransactionScreen.name,
                                            ScreensTracing
                                                .transactionScreen
                                                .action
                                                .transactionScreenTransactonTapped);
                                        transactionUtils.showTransactionDetails(
                                            context,
                                            tController,
                                            element,
                                            index,
                                            productName,
                                            dashboardController,
                                            accountingController,
                                            statsController,
                                            addEntriesController,
                                            loadingController);
                                      }
                                    },
                                    amount: element['transactions'][index]
                                        ['amount'],
                                    categoryParentName: categoryParentName,
                                    description: element['transactions'][index]
                                        ['description'],
                                    isCredit: element['transactions'][index]
                                            ['isCredit'] ==
                                        true,
                                    productName: productName,
                                    subCategoryName: subCategoryName,
                                    isSuspense: element['transactions'][index]
                                            ['transactionTypeDetail']['name'] ==
                                        'Suspense',
                                    createdAt: element['transactions'][index]
                                        ['transactionDate'],
                                    source: element['transactions'][index]
                                                ['metadata'] !=
                                            null
                                        ? element['transactions'][index]
                                            ['metadata']['source']
                                        : "M",
                                  );
                                },
                                separatorBuilder:
                                    (BuildContext context, int index) {
                                  return Divider(
                                    thickness: 0.5,
                                    color: colors.white.withOpacity(0.2),
                                  );
                                },
                                itemCount: element['transactions'].length,
                                shrinkWrap: true,
                              ),
                            );
                          },
                        );
                      },
                      useStickyGroupSeparators: false,
                      floatingHeader: false,
                      stickyHeaderBackgroundColor: colors.transparent,
                    )),
          ),
        ),
      );
    });
  }
}
