import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/app/utils/common_widgets/common_extension.dart';

import '../../../../data/models/wallet/categories_model.dart';
import '../../../../theme/app_colors.dart';
import '../../controllers/accounting_controller.dart';
import '../../controllers/accounting_dash_board_controller.dart';
import '../../controllers/new_transaction_controller.dart';
import '../../controllers/stats_controller.dart';
import '../../widgets/loader_utils.dart';
import 'dashboard_inflow_stats.dart';
import 'dashboard_outflow_stats.dart';
import 'widgets/add_bank_account.dart';
import 'widgets/balance_income_expense_section.dart';
import 'widgets/budget/budget_list.dart';
import 'widgets/budget/total_budget.dart';

class AccountingDashboardView extends StatefulWidget {
  const AccountingDashboardView({super.key});

  @override
  State<AccountingDashboardView> createState() =>
      _AccountingDashboardViewState();
}

class _AccountingDashboardViewState extends State<AccountingDashboardView> {
  final accountingController = Get.find<AccountingController>();
  final controller = Get.find<AccountingDashboardController>();
  final NewTransactionController transactionsController =
      Get.find<NewTransactionController>();
  CategoryRow? userBank;
  CategoryRow? userCreditCard;
  final statsController = Get.find<StatsController>();

  @override
  void initState() {
    super.initState();
  }

  fetchBankList() async {
    await controller.getExpenseAndIncomeCategoryWise(
        force: true, accountingController: accountingController);

    await controller.getParentWiseSubcategory(
      accountingController: accountingController,
      force: true,
    );
  }

  void refresh() async {
    await _loadDashboardData(force: true);
  }

  /// Common function to load dashboard data
  Future<void> _loadDashboardData({bool force = false}) async {
    controller.isLoading.value = true;
    controller.checkCurrentMonth(accountingController);

    await accountingController.getCategories(quiet: true);
    List<DateTime> dates =
        await accountingController.getSelectedGroupWiseDate();

    await controller.getExpenseAndIncomeCategoryWise(
        force: force, accountingController: accountingController);

    await controller.getParentWiseSubcategory(
      accountingController: accountingController,
      force: force,
    );

    await controller.getWalletReport(
      dates,
      accountingController.selectedGroup.value,
      force: force,
      accountingController: accountingController,
    );

    await accountingController.getBudget(
        dates: dates,
        selectedGroup: accountingController.selectedGroup.value,
        force: force,
        controller: controller);

    controller.isLoading.value = false;
  }

  @override
  Widget build(BuildContext context) {
    // controller.getSettingsConfig();
    return RefreshIndicator(
      onRefresh: () async => refresh(),
      child: Column(
        children: [
          Obx(() {
            return controller.isLoading.value
                ? Padding(
                    padding: EdgeInsets.only(
                        left: 16.0.w,
                        right: 16.0.w,
                        bottom: 10.0.h,
                        top: 20.0.h),
                    child: loaderUtils.balanceLoader(),
                  )
                : (controller.bankSubCategories.isNotEmpty ||
                        controller.creditCardSubCategories.isNotEmpty)
                    ? BalanceIncomeExpenseSection(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.0, 0.31],
                          colors: [
                            colors.gradientColorr,
                            colors.appbargradientColor,
                          ],
                        ),
                      )
                    : Padding(
                        padding: EdgeInsets.only(
                          top: 14.0.h,
                          left: 16.0.w,
                          right: 16.w,
                          bottom: 5.h,
                        ),
                        child: Container(
                          height: 132.0.h,
                          width: 336.0.w,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(0xffECF5FF).withOpacity(0.15),
                              width: 1.w,
                            ),
                            borderRadius: BorderRadius.circular(10.r),
                            color: colors.accountingCardColor,
                          ),
                          child: AddBankAccount(),
                        ),
                      );
          }),
          SizedBox(height: 7.h),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Obx(() => controller.isUserBank.value == true
                      ? 7.height
                      : 5.height),
                  Padding(
                    padding: EdgeInsets.only(
                      left: 16.0.w,
                      right: 16.0.w,
                    ),
                    child: DashboardOutflowStats(),
                  ),
                  12.height,
                  Padding(
                    padding: EdgeInsets.only(
                      left: 16.0.w,
                      right: 16.0.w,
                    ),
                    child: DashboardInflowStats(),
                  ),
                  12.height,
                  Obx(
                    () => controller.isLoading.value
                        ? Padding(
                            padding: EdgeInsets.only(
                                left: 16.0.w, right: 16.0.w, top: 10.0.h),
                            child: loaderUtils.parentCategoryLoader(),
                          )
                        : Container(
                            margin: EdgeInsets.only(left: 16.w, right: 16.w),
                            padding: EdgeInsets.only(
                                left: 12.w, right: 12.w, top: 10.0.h),
                            decoration: BoxDecoration(
                              gradient: accountingController.budgetData.isEmpty
                                  ? LinearGradient(
                                      colors: [
                                        Color(0xff15265C),
                                        Color(0xff1E3683),
                                        Color(0xff15265C),
                                      ],
                                    )
                                  : null,
                              color: accountingController.budgetData.isEmpty
                                  ? null
                                  : colors.accountingCardColor,
                              border: Border.all(
                                color: Color(0xffECF5FF).withOpacity(0.15),
                                width: 1.w,
                              ),
                              borderRadius: BorderRadius.circular(9.r),
                            ),
                            child: Column(
                              children: [
                                TotalBudget(),
                                BudgetList(),
                              ],
                            )),
                  ),
                  70.height,
                  100.height,
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
