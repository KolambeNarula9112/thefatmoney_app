import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pagepilot/pagepilot.dart';

import '../../../../../../main.dart';
import '../../../../../routes/app_pages.dart';
import '../../../../../theme/app_colors.dart';
import '../../../../../utils/common_widgets.dart';
import '../../../../../utils/common_widgets/common_extension.dart';
import '../../../../new_acc_dashboard/controller/acc_bottom_bar_controller.dart';
import '../../../controllers/accounting_controller.dart';
import '../../../controllers/accounting_dash_board_controller.dart';
import '../../../controllers/new_transaction_controller.dart';
import '../../../widgets/loader_utils.dart';

class BudgetWidget extends StatefulWidget {
  const BudgetWidget({super.key});

  @override
  State<BudgetWidget> createState() => _BudgetWidget();
}

class _BudgetWidget extends State<BudgetWidget> with RouteAware {
  final accountingController = Get.find<AccountingController>();
  final controller = Get.find<NewTransactionController>();
  final dashboardController = Get.find<AccountingDashboardController>();
  final accBottomBarController = Get.find<AccBottomBarController>();
  final _pagepilotPlugin = Pagepilot();

  @override
  void initState() {
    super.initState();
    _pagepilotPlugin.show(
      keys: {"#addBudgetKey": addBudgetKey},
      context: context,
      screen: Routes.BUDGET,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void didPopNext() {
    // _pagepilotPlugin.dispose();
  }

  @override
  void didPushNext() {
    _pagepilotPlugin.dispose();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _refreshBudget() async {
    List<DateTime> dates =
        await accountingController.getSelectedGroupWiseDate();

    await dashboardController.getWalletReport(
        dates, accountingController.selectedGroup.value,
        accountingController: accountingController, force: true);

    await accountingController.getBudget(
        force: true,
        dates: dates,
        isIncludedPrevious: true,
        selectedGroup: accountingController.selectedGroup.value,
        controller: dashboardController);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLoading = (accountingController.isLoading.value ||
          dashboardController.isLoading.value);
      final selectedTab = controller.selectedTabValue.value;
      final budgetList = accountingController.budgetData
          .where((item) => item.budgetAmount != 0)
          .toList();

      return Padding(
        padding: EdgeInsets.only(left: 16.w, right: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            10.height,
            if (isLoading)
              Expanded(child: loaderUtils.budgetLoader())
            else if (selectedTab == 1 ||
                accBottomBarController.selectedIndex.value == 3) ...[
              if (budgetList.isNotEmpty)
                // Padding(
                //   padding: EdgeInsets.only(top: 12.0.h),
                //   child: Text(
                //     "${accountingController.selectedGroup.value} Budget",
                //     style: GoogleFonts.poppins(
                //         fontWeight: FontWeight.w600,
                //         fontSize: 14.0.sp,
                //         color: Colors.white),
                //   ),
                // ),
                SizedBox(height: 16.h),
              // Total Budget
              Obx(
                () => commonWidgets.transactionBudgetContainer(
                  context: context,
                  parentCategoryId: null,
                  budgetId: null,
                  alertFrequency: null,
                  category: "${"total".tr} ${"monthlyBudget".tr}",
                  expense: dashboardController.totalMonthlyBudget.value,
                  categoryColor: colors.transparent,
                  isBoxWrapped: false,
                  textColor: colors.greenFont,
                  isSetting: false,
                  totalBudget: accountingController.totalBudget.value,
                ),
              ),
              5.height,

              budgetList.isNotEmpty
                  ? Expanded(
                      child: RefreshIndicator(
                        onRefresh: _refreshBudget,
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: 5.0.h,
                          ),
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(16.r),
                            margin: EdgeInsets.only(
                                bottom: MediaQuery.of(context).padding.bottom +
                                    35.h),
                            decoration: BoxDecoration(
                              color: colors.transactionCard,
                              border: Border.all(
                                  color: colors.white.withOpacity(0.2)),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: ListView.separated(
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
                              itemCount:
                                  accountingController.budgetData.value.length +
                                      (dashboardController.expenseReport == null
                                          ? 0
                                          : 0),
                              physics: const AlwaysScrollableScrollPhysics(),
                              shrinkWrap: true,
                              padding: EdgeInsets.only(
                                  bottom: 5.h, left: 0.w, right: 5.w),
                              itemBuilder: (BuildContext context, int index) {
                                return Obx(
                                  () => commonWidgets
                                      .transactionBudgetContainerList(
                                          controller: accountingController,
                                          dashboardController:
                                              dashboardController,
                                          context: context,
                                          parentCategoryId: accountingController
                                                  .budgetData[index]
                                                  .parentCategoryId ??
                                              "",
                                          budgetId: accountingController.budgetData[index].budgetId ??
                                              "",
                                          alertFrequency: accountingController.budgetData[index].metadata != null
                                              ? accountingController
                                                      .budgetData[index]
                                                      .metadata
                                                      ?.alertFrequency ??
                                                  "low"
                                              : "low",
                                          category: accountingController
                                              .budgetData[index].displayName
                                              .toString(),
                                          expense: dashboardController.expenseReport != null
                                              ? accountingController
                                                      .budgetData[index]
                                                      .totalExpenseAmount /* dashboardController.expenseReport[accountingController.budgetData[index].identifier] */ ??
                                                  "0.00"
                                              : "0.00",
                                          categoryColor: accountingController.budgetData[index].color ?? Colors.white,
                                          isBoxWrapped: true,
                                          textColor: colors.greenFont,
                                          isSetting: false,
                                          totalBudget: accountingController.budgetData[index].budgetAmount,
                                          isRecurring: accountingController.budgetData[index].isRecurBudget,
                                          onChanged: () async {
                                            dashboardController
                                                .isLoading.value = true;
                                            List<DateTime> dates =
                                                await accountingController
                                                    .getSelectedGroupWiseDate();
                                            await dashboardController
                                                .getWalletReport(
                                                    dates,
                                                    accountingController
                                                        .selectedGroup.value,
                                                    accountingController:
                                                        accountingController,
                                                    force: true);
                                            await accountingController
                                                .getBudget(
                                                    force: true,
                                                    dates: dates,
                                                    isIncludedPrevious: true,
                                                    selectedGroup:
                                                        accountingController
                                                            .selectedGroup
                                                            .value,
                                                    controller:
                                                        dashboardController);
                                            dashboardController
                                                .isLoading.value = false;
                                          }),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    )
                  : commonWidgets.noDataWidget(height: 500.h)
            ],
          ],
        ),
      );
    });
  }
}
