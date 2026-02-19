import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../../theme/app_colors.dart';
import '../../../../../../utils/common_widgets.dart';
import '../../../../../../utils/storage/prefs_key.dart';
import '../../../../controllers/accounting_controller.dart';
import '../../../../controllers/accounting_dash_board_controller.dart';
import '../../../../controllers/new_transaction_controller.dart';
import '../../../../controllers/stats_controller.dart';

class BudgetList extends StatefulWidget {
  const BudgetList({super.key});

  @override
  State<BudgetList> createState() => _BudgetList();
}

class _BudgetList extends State<BudgetList> {
  final accountingController = Get.find<AccountingController>();
  final controller = Get.find<AccountingDashboardController>();
  final NewTransactionController transactionsController =
      Get.find<NewTransactionController>();

  final statsController = Get.put(StatsController());
  @override
  Widget build(BuildContext context) {
    final setting = box.read(PrefsKey.settings);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Obx(
          () => Visibility(
            visible: accountingController.budgetData.value.isNotEmpty,
            child: Column(
              children: [
                Container(
                  height: 1.0.h,
                  decoration:
                      BoxDecoration(color: Colors.white.withOpacity(0.15)),
                ),
                SizedBox(
                  height: 12.0.h,
                ),
                Obx(
                  () => ListView.separated(
                    separatorBuilder: (context, index) => Column(
                      children: [
                        Container(
                          height: 1.0.h,
                          width: Get.width,
                          decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15)),
                        ),
                        SizedBox(height: 15.h),
                      ],
                    ),
                    itemCount: accountingController.budgetData.value.length +
                        (controller.expenseReport == null ? 0 : 0),
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    padding:
                        EdgeInsets.only(bottom: 5.h, left: 0.w, right: 5.w),
                    itemBuilder: (BuildContext context, int index) {
                      return GestureDetector(
                        onTap: () {
                          if (setting["categorySettings"]["subCategory"]
                                  .toString()
                                  .toLowerCase() ==
                              "on") {
                            controller.selectedTransactionsTab.value = 1;
                            controller.selectedIndex.value = 1;
                            controller.selectedTabIndex.value = 1;
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              transactionsController.selectedTabValue.value = 1;
                            });
                          }
                        },
            child: Obx(
              () => commonWidgets.transactionBudgetContainerList(
                controller: accountingController,
                dashboardController: controller,
                context: context,
                parentCategoryId: accountingController
                    .budgetData[index].parentCategoryId ??
                  "",
                budgetId: accountingController.budgetData[index].budgetId ??
                  "",
                alertFrequency:
                  accountingController.budgetData[index].metadata != null
                    ? accountingController.budgetData[index]
                        .metadata?.alertFrequency ??
                      "low"
                    : "low",
                category: accountingController
                  .budgetData[index].displayName
                  .toString(),
                expense: controller.expenseReport != null
                  ? controller.expenseReport[accountingController.budgetData[index].identifier] ??
                    "0.00"
                  : "0.00",
                categoryColor:
                  accountingController.budgetData[index].color ??
                    Colors.white,
                isBoxWrapped: true,
                textColor: colors.greenFont,
                isSetting: false,
                totalBudget: accountingController.budgetData[index].budgetAmount,
                isRecurring: accountingController.budgetData[index].isRecurBudget ?? false,
                onChanged: () async {
                controller.isLoading.value = true;
                List<DateTime> dates =
                  await accountingController
                    .getSelectedGroupWiseDate();
                await controller.getWalletReport(dates,
                  accountingController.selectedGroup.value,
                  accountingController: accountingController,
                  force: true);
                await accountingController.getBudget(
                  force: true,
                  dates: dates,
                  isIncludedPrevious: true,
                  selectedGroup: accountingController
                    .selectedGroup.value,
                  controller: controller);
                controller.isLoading.value = false;
                }),
            ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
