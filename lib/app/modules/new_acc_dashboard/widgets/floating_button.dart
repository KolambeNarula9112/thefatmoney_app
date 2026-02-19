import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../di/di.dart';
import '../../../../main.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../accounting/controllers/accounting_controller.dart';
import '../../accounting/controllers/accounting_dash_board_controller.dart';
import '../../accounting/controllers/new_transaction_controller.dart';
import '../../accounting/controllers/stats_controller.dart';
import '../../accounting/views/transactions/add_entries_view.dart';
import '../../bottomBar/controller/bottom_bar_controller.dart';
import '../../subscription/controllers/subscription_controller.dart';
import '../controller/acc_bottom_bar_controller.dart';

class AccFloatingButton extends StatefulWidget {
  const AccFloatingButton({super.key});

  @override
  State<AccFloatingButton> createState() => _AccFloatingButton();
}

class _AccFloatingButton extends State<AccFloatingButton>
    with TickerProviderStateMixin {
  final NewTransactionController transactionsController =
      Get.find<NewTransactionController>();
  final accountingController = Get.find<AccountingController>();
  final dashboardController = Get.find<AccountingDashboardController>();
  final SubscriptionController subscriptionController =
      Get.find<SubscriptionController>();

  final statsController = Get.find<StatsController>();
  final bottomBarController = Get.put(BottomBarController());
  final controller = Get.find<AccBottomBarController>();

  int accountingTabIndex = 0;
  late AnimationController _syncAnimationController;

  @override
  void initState() {
    super.initState();

    // Initialize animation controller for sync rotation
    _syncAnimationController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );

    if (Get.parameters['accountingTabIndex'] != null) {
      accountingTabIndex =
          int.parse(Get.parameters['accountingTabIndex'] ?? "0");
      Get.parameters.remove('accountingTabIndex');
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        dashboardController.changeTabIndex(accountingTabIndex, context);
      });
    }
  }

  @override
  void dispose() {
    _syncAnimationController.dispose();
    super.dispose();
  }

  void fetch() async {
    List<DateTime> dates =
        await accountingController.getSelectedGroupWiseDate();
    await dashboardController.getAsyncInit(
        dates, accountingController.selectedGroup.value,
        accountingController: accountingController);

    await accountingController.getBudget(
        controller:
            dashboardController); //for updating budget after  adding any expense
  }

  routeToAddEntries() {
    locator<UserTracing>().trace(
        "", ScreensTracing.addTransactionScreen.name, "Floating Button Tapped");
    Get.to(() => AddEntriesView(), arguments: {'record': null, 'action': null});
    //     ?.then((value) async {
    //   if (value["isRefresh"] == true) {
    //     List<DateTime> dates =
    //         await accountingController.getSelectedGroupWiseDate();

    //     transactionsController.getTransactionReport(dates,
    //         accountingController: accountingController, force: true);
    //     transactionsController.getIncomeTransactionReport(dates,
    //         accountingController: accountingController, force: true);

    //     transactionsController.getExpenseTransactionReport(dates,
    //         accountingController: accountingController, force: true);

    //     transactionsController.getSuspenseTransactionReport(dates,
    //         accountingController: accountingController, force: true);

    //     //to reflect changes in total bar and dashboard graphs
    //     fetch();
    //   }
    // });
  }

  fabClickHandler(int index) {
    switch (index) {
      case 0: //transactions

        routeToAddEntries();

        break;
      case 3: //budget

        {
          locator<UserTracing>().trace(
              "", ScreensTracing.addBudgetScreen, "Floating Button Tapped");
          Get.toNamed(Routes.ADD_BUDGET_VIEW);
        }

        break;
      case 2: //dashboard
        bool hasBankOrCreditCard =
            accountingController.subAccountsCategories.any(
          (subAccount) {
            String parentCategoryName =
                subAccount.parentCategory?.name.toString().toLowerCase() ?? '';
            return parentCategoryName == "bank" ||
                parentCategoryName == "creditcard";
          },
        );
        if (hasBankOrCreditCard) {
          locator<UserTracing>().trace(
              "",
              ScreensTracing.addTransactionScreen.name,
              "Floating Button Tapped");
          Get.to(() => AddEntriesView(),
              arguments: {'record': null, 'action': null})?.then((value) async {
            if (value["isRefresh"] == true) {
              setState(() {
                fetch();
              });
            }
          });
        } else {
          locator<UserTracing>().trace(
              "", ScreensTracing.addAccountScreen, "Floating Button Tapped");
          Get.toNamed(Routes.ADD_ACCOUNT_VIEW);
        }

        break;
      case 1: //stats

        if (transactionsController.selectedTabValue.value == 1) {
          locator<UserTracing>().trace(
              "", ScreensTracing.addBudgetScreen, "Floating Button Tapped");
          Get.toNamed(Routes.ADD_BUDGET_VIEW);
        } else {
          bool hasBankOrCreditCard =
              accountingController.subAccountsCategories.any(
            (subAccount) {
              String parentCategoryName =
                  subAccount.parentCategory?.name.toString().toLowerCase() ??
                      '';
              return parentCategoryName == "bank" ||
                  parentCategoryName == "creditcard";
            },
          );
          if (hasBankOrCreditCard) {
            // current tab
            int currentStatsTab = statsController.tabIndex.value;
            locator<UserTracing>().trace(
                "",
                ScreensTracing.addTransactionScreen.name,
                "Floating Button Tapped");

            Get.to(() => AddEntriesView(), arguments: {
              'record': null,
              'action': null,
              'initialTabIndex': currentStatsTab // passes the index
            })?.then((value) async {
              if (value != null && value["isRefresh"] == true) {
                List<DateTime> dates =
                    await accountingController.getSelectedGroupWiseDate();
                statsController.getWalletReportForTotalAmount(
                  dates,
                  accountingController.selectedGroup.value,
                );
                transactionsController.getTransactionReport(dates,
                    accountingController: accountingController, force: true);
                transactionsController.getIncomeTransactionReport(dates,
                    accountingController: accountingController, force: true);

                transactionsController.getExpenseTransactionReport(dates,
                    accountingController: accountingController, force: true);

                transactionsController.getSuspenseTransactionReport(dates,
                    accountingController: accountingController, force: true);
                //to reflect changes in total bar and dashboard graphs
                fetch();
              }
            });
          } else {
            locator<UserTracing>().trace(
                "", ScreensTracing.addAccountScreen, "Floating Button Tapped");
            Get.toNamed(Routes.ADD_ACCOUNT_VIEW);
          }
        }

        break;

      case 4: //account

        dashboardController.selectedAccountIndex.value = -1; // Reset to hide
        if (transactionsController.selectedTabValue.value == 1) {
          locator<UserTracing>().trace(
              "", ScreensTracing.addBudgetScreen, "Floating Button Tapped");
          Get.toNamed(Routes.ADD_BUDGET_VIEW);
        } else {
          bool hasBankOrCreditCard =
              accountingController.subAccountsCategories.any(
            (subAccount) {
              String parentCategoryName =
                  subAccount.parentCategory?.name.toString().toLowerCase() ??
                      '';
              return parentCategoryName == "bank" ||
                  parentCategoryName == "creditcard";
            },
          );
          // if (hasBankOrCreditCard) {
          //   Get.to(() => AddEntriesView(),
          //           arguments: {'record': null, 'action': null})
          //       ?.then((value) async {
          //     if (value["isRefresh"] == true) {
          //       List<DateTime> dates =
          //           await accountingController.getSelectedGroupWiseDate();
          //       dashboardController.getBalances(
          //         dates,
          //         accountingController.selectedGroup.value,
          //       );
          //       transactionsController.getTransactionReport(dates);

          //       //to reflect changes in total bar and dashboard graphs
          //       fetch();
          //     }
          //   });
          // } else {
          locator<UserTracing>().trace(
              "", ScreensTracing.addAccountScreen, "Floating Button Tapped");
          Get.toNamed(Routes.ADD_ACCOUNT_VIEW);
          // }
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () {
        // Check if syncing is in progress
        bool isSyncing = dashboardController.isRunningBackgroundService.value;

        // Start/stop animation based on syncing state
        if (isSyncing && !_syncAnimationController.isAnimating) {
          _syncAnimationController.repeat();
        } else if (!isSyncing && _syncAnimationController.isAnimating) {
          _syncAnimationController.stop();
          _syncAnimationController.reset();
        }
        return Padding(
          padding: EdgeInsets.only(
              bottom: subscriptionController
                          .userSubscriptionPlanModel.value?.status !=
                      "active"
                  ? 140.h
                  : 80.h,
              right: 10.w),
          child: GestureDetector(
            onTap: isSyncing
                ? null
                : () {
                    // Disable tap for case 3 and syncing handled by isSyncing
                    if (dashboardController.selectedTabIndex.value == 3) return;

                    fabClickHandler(controller.selectedIndex.value);
                  },
            onDoubleTap: isSyncing
                ? null
                : () {
                    // Double-tap disabled while syncing by isSyncing
                    if ((transactionsController.selectedTabValue.value == 1 ||
                            transactionsController.selectedTabValue.value ==
                                2) &&
                        dashboardController.selectedTabIndex.value == 1) {
                      routeToAddEntries();
                    }
                  },
            child: AnimatedBuilder(
              animation: _syncAnimationController,
              builder: (context, child) {
                return Transform.rotate(
                  angle: isSyncing
                      ? _syncAnimationController.value * 2 * math.pi
                      : 0,
                  child: Container(
                    key: controller.selectedIndex.value == 3
                        ? addBudgetKey
                        : controller.selectedIndex.value == 0
                            ? addTransactionKey
                            : controller.selectedIndex.value == 4
                                ? addAccountKey
                                : controller.selectedIndex.value == 1
                                    ? addStatsKey
                                    : null,
                    height: 55.h,
                    width: 55.w,
                    padding: EdgeInsets.all(12.h),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          colors.buttonGradient1,
                          colors.buttonGradient2
                        ],
                      ),
                    ),
                    child: Icon(
                      isSyncing ? Icons.sync : Icons.add,
                      color: colors.white,
                      size: 30,
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
