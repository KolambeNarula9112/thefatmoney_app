import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grouped_list/grouped_list.dart';
import 'package:intl/intl.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:thefatmoney/generated/locales.g.dart';

import '../../../../../../di/di.dart';
import '../../../../../theme/app_colors.dart';
import '../../../../../utils/common_widgets.dart';
import '../../../../../utils/tracing/user_tracing.dart';
import '../../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../../controllers/accounting_controller.dart';
import '../../../controllers/accounting_dash_board_controller.dart';
import '../../../controllers/add_entries_controller.dart';
import '../../../controllers/loading_controller.dart';
import '../../../controllers/new_transaction_controller.dart';
import '../../../controllers/stats_controller.dart';
import '../../../widgets/loader_utils.dart';
import '../add_entries_view.dart';
import 'transaction_utils.dart';

class IncomeTransactionWidget extends StatefulWidget {
  const IncomeTransactionWidget({super.key});

  @override
  State<IncomeTransactionWidget> createState() =>
      _IncomeTransactionWidgetState();
}

class _IncomeTransactionWidgetState extends State<IncomeTransactionWidget> {
  final accountingController = Get.find<AccountingController>();
  final controller = Get.find<NewTransactionController>();
  final dashboardController = Get.find<AccountingDashboardController>();
  final statsController = Get.find<StatsController>();
  final addEntriesController = Get.find<AddEntriesController>();
  final loadingController = Get.find<LoadingController>();
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return controller.incomeTransactionReport.isEmpty
          ? controller.isLoading.value ||
                  controller.expenseLoading.value ||
                  controller.incomeLoading.value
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
              : CommonWidgets().noDataWidget(height: Get.height * 0.43)
          : Padding(
              padding: EdgeInsets.only(top: 10.0.h, bottom: 80.0.h),
              child: GroupedListView<dynamic, String>(
                shrinkWrap: true,
                elements: controller.incomeTransactionReport,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.only(bottom: 50),
                groupBy: (element) {
                  return element['date'];
                },
                order: controller.timeOrderConfig.toLowerCase() == "desc"
                    ? GroupedListOrder.DESC
                    : GroupedListOrder.ASC,
                groupSeparatorBuilder: (String groupByValue) {
                  if (!controller.incomeExpandedGroups
                      .containsKey(groupByValue)) {
                    controller.incomeExpandedGroups[groupByValue] = true;
                  }

                  return Obx(() => GestureDetector(
                        onTap: () {
                          controller.incomeExpandedGroups[groupByValue] =
                              !(controller.incomeExpandedGroups[groupByValue] ??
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
                            // height: 44.0.h,
                            //   decoration: BoxDecoration(

                            // height: 44.0.h,
                            decoration: BoxDecoration(
                              color: colors.mediumBlue.withOpacity(0.25),
                              // color: Color(0xFF2885FF)
                              //     .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8.0.r),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      controller.incomeExpandedGroups[
                                                  groupByValue] ??
                                              true
                                          ? Icons.keyboard_arrow_up
                                          : Icons.keyboard_arrow_down,
                                      color: white,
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
                      ));
                },
                itemBuilder: (context, element) {
                  final groupKey = element['date'];

                  return Obx(
                    () {
                      if (!(controller.incomeExpandedGroups[groupKey] ??
                          true)) {
                        return const SizedBox.shrink();
                      }

                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: colors.white.withOpacity(0.2)),
                          color: colors.transactionCard,
                        ),
                        margin: EdgeInsets.only(
                          left: 16.0.w,
                          bottom: 4.0.h,
                          right: 16.0.w,
                        ),
                        child: ListView.separated(
                          padding: EdgeInsets.zero,
                          reverse: controller.timeOrderConfig.toLowerCase() ==
                              "desc",
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (BuildContext context, int index) {
                            String? productName =
                                element['transactions'][index]['productName'];
                            String parentCategoryName = "";

                            var productCategory = accountingController
                                .categories.value
                                .firstWhereOrNull(
                              (ac) =>
                                  ac.identifier ==
                                  element['transactions'][index]['productId'],
                            );

                            if (productCategory != null) {
                              if (productCategory.parentCategory != null &&
                                  productCategory.parentCategory!.displayName !=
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
                                [index]['transactionTypeDetail']['identifier'];
                            var subCategoryName = element['transactions'][index]
                                ['transactionTypeDetail']['name'];

                            var category = accountingController.categories.value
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
                                  if (transaction['transactionTypeIdentifier']
                                          .toString()
                                          .toLowerCase() !=
                                      "transfer") {
                                    locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing
                                            .editTransactionScreen.name,
                                        ScreensTracing.transactionScreen.action
                                            .transactionScreenSuspenseTransacton,
                                        params: {"transaction": transaction});
                                    Get.to(() => AddEntriesView(), arguments: {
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
                                      ScreensTracing.transactionScreen.action
                                          .transactionScreenTransactonTapped,
                                      params: {"transaction": transaction});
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
                              amount: element['transactions'][index]['amount'],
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
                                  ? element['transactions'][index]['metadata']
                                      ['source']
                                  : "M",
                            );
                          },
                          separatorBuilder: (BuildContext context, int index) {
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
              ));
    });
  }
}
