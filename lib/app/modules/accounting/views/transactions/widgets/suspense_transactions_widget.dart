import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grouped_list/grouped_list.dart';
import 'package:intl/intl.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/accounting_dash_board_controller.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/new_transaction_controller.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/stats_controller.dart';
import 'package:thefatmoney/app/utils/common_widgets.dart';
import 'package:thefatmoney/generated/locales.g.dart';

import '../../../../../theme/app_colors.dart';
import '../../../controllers/accounting_controller.dart';
import '../../../controllers/add_entries_controller.dart';
import '../../../controllers/loading_controller.dart';
import '../../../widgets/loader_utils.dart';
import '../add_entries_view.dart';
import 'transaction_utils.dart';

class SuspenseTransactionsWidget extends StatefulWidget {
  const SuspenseTransactionsWidget({super.key});

  @override
  State<SuspenseTransactionsWidget> createState() =>
      _SuspenseTransactionsWidget();
}

class _SuspenseTransactionsWidget extends State<SuspenseTransactionsWidget> {
  final accountingController = Get.find<AccountingController>();
  final controller = Get.find<NewTransactionController>();
  final dashboardController = Get.find<AccountingDashboardController>();
  final statsController = Get.find<StatsController>();
  final addEntriesController = Get.find<AddEntriesController>();
  final loadingController = Get.find<LoadingController>();
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadSuspenseData();
    });
  }

  Future<void> loadSuspenseData() async {
    try {
      controller.suspenseLoading.value = true;
      List<DateTime> dates =
          await accountingController.getSelectedGroupWiseDate();
      await controller.getSuspenseTransactionReport(dates,
          accountingController: accountingController, force: true);
      controller.suspenseLoading.value = false;
    } catch (e) {
      controller.suspenseLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return controller.suspenseLoading.value
          ? ListView.builder(
              itemCount: 5,
              itemBuilder: (BuildContext context, int index) {
                return Padding(
                  padding: EdgeInsets.only(
                    left: 12.0.w,
                    right: 12.0.w,
                  ),
                  child: loaderUtils.transactionLoader(),
                );
              })
          : Visibility(
              visible: controller.suspenseReport.isNotEmpty,
              replacement:
                  CommonWidgets().noDataWidget(height: Get.height * 0.43),
              child: Padding(
                  padding: EdgeInsets.only(top: 10.0.h, bottom: 80.0.h),
                  child: GroupedListView<dynamic, String>(
                    shrinkWrap: true,
                    elements: controller.suspenseReport,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.only(bottom: 50),
                    groupBy: (element) {
                      return element['date'];
                    },
                    order: controller.timeOrderConfig.toLowerCase() == "desc"
                        ? GroupedListOrder.DESC
                        : GroupedListOrder.ASC,
                    groupSeparatorBuilder: (String groupByValue) {
                      if (!controller.suspenseExpandedGroups
                          .containsKey(groupByValue)) {
                        controller.suspenseExpandedGroups[groupByValue] = true;
                      }

                      return Obx(() => GestureDetector(
                            onTap: () {
                              controller.suspenseExpandedGroups[groupByValue] =
                                  !(controller.suspenseExpandedGroups[
                                          groupByValue] ??
                                      true);
                            },
                            child: Padding(
                              padding: EdgeInsets.only(
                                  left: 16.0.w,
                                  bottom: 10.0.h,
                                  top: 10.h,
                                  right: 16.0.w),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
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
                                          controller.suspenseExpandedGroups[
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
                                    //  (!controller.isFilterApplied.value &&
                                    //         (controller.selectedTransactionValue
                                    //                     .value
                                    //                     .toLowerCase() ==
                                    //                 "" ||
                                    //             controller
                                    //                     .selectedTransactionValue
                                    //                     .value
                                    //                     .toLowerCase() ==
                                    //                 "all"))
                                    //     ? GestureDetector(
                                    //         onTap: () {
                                    //           Get.to(() =>
                                    //               TransactionCategoryView());
                                    //         },
                                    //         behavior:
                                    //             HitTestBehavior.translucent,
                                    //         child: Container(
                                    //           height: 22.0.h,
                                    //           width: 28.0.w,
                                    //           decoration: BoxDecoration(
                                    //             color: colors.textButtonColor,
                                    //             borderRadius:
                                    //                 BorderRadius.circular(6.r),
                                    //           ),
                                    //           child: Icon(
                                    //             Icons
                                    //                 .keyboard_arrow_right_rounded,
                                    //             color: Colors.white,
                                    //             size: 15.0.sp,
                                    //           ),
                                    //         ),
                                    //       )
                                    //     : Container(),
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
                          if (!(controller.suspenseExpandedGroups[groupKey] ??
                              true)) {
                            return const SizedBox.shrink();
                          }

                          return Container(
                            margin: EdgeInsets.only(
                              left: 16.0.w,
                              bottom: 4.0.h,
                              right: 16.0.w,
                            ),
                            child: ListView.separated(
                              padding: EdgeInsets.zero,
                              reverse:
                                  controller.timeOrderConfig.toLowerCase() ==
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
                                  if (productCategory.parentCategory != null &&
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
                                var categoryIdentifier = element['transactions']
                                        [index]['transactionTypeDetail']
                                    ['identifier'];
                                var subCategoryName = element['transactions']
                                    [index]['transactionTypeDetail']['name'];

                                var category = accountingController
                                    .categories.value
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
                                bool isSuspense = element['transactions'][index]
                                        ['transactionTypeDetail']['name'] ==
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
                                      transactionUtils.showTransactionDetails(
                                          context,
                                          controller,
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
                                return SizedBox(height: 8.h);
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
            );
    });
  }
}
