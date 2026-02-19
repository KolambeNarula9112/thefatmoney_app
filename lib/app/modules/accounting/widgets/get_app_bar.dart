import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../di/di.dart';
import '../../../core/constants/asset_url.dart';
import '../../../data/models/users/user_model.dart';
import '../../../data/services/auth_service.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/common_widgets/loader.dart';
import '../../../utils/constant/padding_side.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../Settings/controllers/settings_controller.dart';
import '../../Settings/views/userData.dart';
import '../../bottomBar/controller/bottom_bar_controller.dart';
import '../../new_acc_dashboard/controller/acc_bottom_bar_controller.dart';
import '../controllers/accounting_controller.dart';
import '../controllers/accounting_dash_board_controller.dart';
import '../controllers/new_transaction_controller.dart';
import '../controllers/stats_controller.dart';

class GetAppBar extends StatefulWidget {
  const GetAppBar({super.key});

  @override
  State<GetAppBar> createState() => _NewGetAppBar();
}

class _NewGetAppBar extends State<GetAppBar> {
  final NewTransactionController transactionsController =
      Get.find<NewTransactionController>();
  final accountingController = Get.find<AccountingController>();
  final dashboardController = Get.find<AccountingDashboardController>();
  final accBottomBarController = Get.find<AccBottomBarController>();

  final statsController = Get.find<StatsController>();
  final bottomBarController = Get.find<BottomBarController>();
  final settingsController = Get.find<SettingsController>();
  @override
  void initState() {
    super.initState();
  }

  void refresh(dates, selectedGroup) async {
    dashboardController.isLoading.value = true;

    dashboardController.expenseData.clear();
    dashboardController.incomeData.clear();
    dashboardController.checkCurrentMonth(accountingController);
    await dashboardController.getWalletReport(dates, selectedGroup,
        accountingController: accountingController, force: true);
    await accountingController.getBudget(
        force: true,
        dates: dates,
        isIncludedPrevious: true,
        selectedGroup: accountingController.selectedGroup.value,
        controller: dashboardController);
    // await dashboardController.getCurrentBalance();

    await dashboardController.getWalletReportForGraph(dates,
        accountingController: accountingController, force: true);

    await dashboardController.getParentWiseSubcategory(
        accountingController: accountingController, force: true);
    await dashboardController.getExpenseAndIncomeCategoryWise(
        force: true, accountingController: accountingController);

    dashboardController.isLoading.value = false;
  }

  getAppBar(UserModel currentUser, int index, BuildContext context) {
    switch (index) {
      case 0: //dashboard
        return commonWidgets.accountingAppBar(
          settingsController: settingsController,
          accBottomBarController: accBottomBarController,
          controller: accountingController,
          context: context,
          onValuesChanged: (dates, selectedGroup) async {
            refresh(dates, selectedGroup);

            transactionsController.getTransactionReport(dates,
                accountingController: accountingController, force: true);
            await transactionsController.getIncomeTransactionReport(dates,
                accountingController: accountingController, force: true);

            await transactionsController.getExpenseTransactionReport(dates,
                accountingController: accountingController, force: true);

            transactionsController.getSuspenseTransactionReport(dates,
                accountingController: accountingController, force: true);
          },
          onChange: (dates, selectedGroup) async {
            dashboardController.changeTabIndex(1, context);
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              transactionsController.selectedTabValue.value = 0;
              await transactionsController.getTransactionReport(dates,
                  accountingController: accountingController, force: true);
            });
          },
          actions: [],
        );
      case 1: //transactions
        return commonWidgets.accountingAppBar(
          settingsController: settingsController,
          accBottomBarController: accBottomBarController,
          controller: accountingController,
          context: context,
          onValuesChanged: (dates, selectedGroup) async {
            await transactionsController.getTransactionReport(dates,
                accountingController: accountingController, force: true);
            await transactionsController.getIncomeTransactionReport(dates,
                accountingController: accountingController, force: true);

            await transactionsController.getExpenseTransactionReport(dates,
                accountingController: accountingController, force: true);

            await transactionsController.getSuspenseTransactionReport(dates,
                accountingController: accountingController, force: true);
            dashboardController.checkCurrentMonth(accountingController);
            await dashboardController.getWalletReport(dates, selectedGroup,
                accountingController: accountingController, force: true);

            await accountingController.getBudget(
                force: true,
                dates: dates,
                isIncludedPrevious: true,
                selectedGroup: accountingController.selectedGroup.value,
                controller: dashboardController);
            // await dashboardController.getCurrentBalance();

            await dashboardController.getWalletReportForGraph(dates,
                accountingController: accountingController, force: true);

            await dashboardController.getParentWiseSubcategory(
              accountingController: accountingController,
              force: true,
            );
            await dashboardController.getExpenseAndIncomeCategoryWise(
                force: true, accountingController: accountingController);
          },
          onChange: (dates, selectedGroup) async {
            await transactionsController.getTransactionReport(dates,
                accountingController: accountingController, force: true);
          },
          actions: [],
        );
      case 2: //stats
        return commonWidgets.accountingAppBar(
          settingsController: settingsController,
          accBottomBarController: accBottomBarController,
          controller: accountingController,
          context: context,
          onValuesChanged: (dates, group) async {
            refresh(dates, group);

            await transactionsController.getTransactionReport(dates,
                accountingController: accountingController, force: true);
            await transactionsController.getIncomeTransactionReport(dates,
                accountingController: accountingController, force: true);

            await transactionsController.getExpenseTransactionReport(dates,
                accountingController: accountingController, force: true);

            await transactionsController.getSuspenseTransactionReport(dates,
                accountingController: accountingController, force: true);
          },
          onChange: (dates, selectedGroup) async {
            dashboardController.changeTabIndex(1, context);
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              transactionsController.selectedTabValue.value = 0;
              await transactionsController.getTransactionReport(dates,
                  accountingController: accountingController, force: true);
            });
          },
          actions: [],
        );
      case 3: //account
        return commonWidgets.accountingAppBar(
          settingsController: settingsController,
          accBottomBarController: accBottomBarController,
          controller: accountingController,
          context: context,
          onValuesChanged: (dates, group) async {
            refresh(dates, group);

            transactionsController.getTransactionReport(dates,
                accountingController: accountingController, force: true);
            await transactionsController.getIncomeTransactionReport(dates,
                accountingController: accountingController, force: true);

            await transactionsController.getExpenseTransactionReport(dates,
                accountingController: accountingController, force: true);

            transactionsController.getSuspenseTransactionReport(dates,
                accountingController: accountingController, force: true);
          },
          onChange: (dates, selectedGroup) async {
            dashboardController.changeTabIndex(1, context);
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              transactionsController.selectedTabValue.value = 0;
              await transactionsController.getTransactionReport(dates,
                  accountingController: accountingController, force: true);
            });
          },
          actions: [],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    String currentUserStr = box.read(PrefsKey.currentUser);
    dynamic currentUserJson = jsonDecode(currentUserStr);
    UserModel currentUser = UserModel.fromJson(currentUserJson);

    return Obx(() {
      int selectedTab = dashboardController.selectedTabIndex.value;

      BoxDecoration? tabBackgroundDecoration;
      if (selectedTab == 1 || selectedTab == 2 || selectedTab == 3) {
        tabBackgroundDecoration = BoxDecoration(
            image: DecorationImage(
          image: AssetImage(AssetUrl.dashboard),
          fit: BoxFit.cover,
        ));
      } else {
        tabBackgroundDecoration = BoxDecoration(
          color: colors.ScaffoldGradient2,
        );
      }

      return Container(
        decoration: tabBackgroundDecoration,
        child: Column(
          children: [
            getAppBar(currentUser, selectedTab, context),
            commonWidgets.accountingTabBar(dashboardController, context),
            Expanded(
              child: dashboardController.screens[selectedTab],
            ),
          ],
        ),
      );
    });
  }
}
