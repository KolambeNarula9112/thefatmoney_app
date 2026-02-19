import 'package:get/get.dart';

import 'accounting_controller.dart';
import 'accounting_dash_board_controller.dart';
import 'new_transaction_controller.dart';

class LoadingController extends GetxController {
  loadTransactionDashboard(
      {required NewTransactionController transactionController,
      required AccountingController accountingController,
      required AccountingDashboardController dashboardController}) async {
    transactionController.isLoading.value = true;
    transactionController.suspenseLoading.value = true;
    List<DateTime> dates =
        await accountingController.getSelectedGroupWiseDate();
    await transactionController.getTransactionReport(dates,
        accountingController: accountingController, force: true);
    await transactionController.getIncomeTransactionReport(dates,
        accountingController: accountingController, force: true);

    await transactionController.getExpenseTransactionReport(dates,
        accountingController: accountingController, force: true);

    await transactionController.getSuspenseTransactionReport(dates,
        accountingController: accountingController, force: true);
    transactionController.isLoading.value = false;
    transactionController.suspenseLoading.value = false;
  }

  loadDashboard(
      {required NewTransactionController transactionController,
      required AccountingController accountingController,
      required AccountingDashboardController dashboardController}) async {
    dashboardController.isLoading.value = true;
    List<DateTime> dates =
        await accountingController.getSelectedGroupWiseDate();
    dashboardController.checkCurrentMonth(accountingController);

    await accountingController.getBudget(
        force: true,
        dates: dates,
        isIncludedPrevious: true,
        selectedGroup: accountingController.selectedGroup.value,
        controller: dashboardController);
    dashboardController.isLoading.value = false;
  }

  loadCategoryDashboard(
      {required NewTransactionController transactionController,
      required AccountingController accountingController,
      required AccountingDashboardController dashboardController}) async {
    transactionController.categoryLoading.value = true;
    transactionController.groupedTabs.clear();
    transactionController.categoryLoading.value = true;

    transactionController.summaryIdentifiers.refresh();

    try {
      dashboardController.monthlyCategoryData.clear();
      await dashboardController.getMonthlyWalletReport(
          transactionController.categoryDates, "monthly",
          force: true, accountingController: accountingController);
      // Fetch the category-wise report
      await transactionController.getCategoryWiseTransactionReport(
        transactionController.categoryDates,
        accountingController: accountingController,
        force: true,
      );

      if (transactionController.categoryWiseReport.isNotEmpty) {
        final allTxns = <dynamic>[];

        for (final group in transactionController.categoryWiseReport) {
          final date = group['date']; // <- capture the date
          final txns = group is Map ? group['transactions'] : null;
          if (txns is List && txns.isNotEmpty) {
            for (final tx in txns) {
              // Add the group's date into each transaction
              tx['date'] = date;
            }
            allTxns.addAll(txns);
          }
        }

        final groupedTransactions = <String, List<dynamic>>{};
        for (final txn in allTxns) {
          transactionController.categoryTxnTypeId.value =
              txn['transactionTypeIdentifier']?.toString() ?? "";
          if (transactionController.categoryTxnTypeId.value.isNotEmpty) {
            (groupedTransactions[
                    transactionController.categoryTxnTypeId.value] ??= [])
                .add(txn);
          }
        }

        final tabs = <Map<String, dynamic>>[];

        if (groupedTransactions.length > 1) {
          tabs.add({
            "type": "all".tr,
            "transactions": allTxns,
          });
        }

        groupedTransactions.forEach((type, txns) {
          final matchedCategory = accountingController.categories.firstWhere(
            (cat) => cat.identifier == type,
          );

          tabs.add({
            "type": matchedCategory?.displayName ??
                type, // fallback in case not found
            "transactions": txns,
          });
        });

        transactionController.groupedTabs.assignAll(tabs);

        double total = 0.0;
        for (final txn in allTxns) {
          total += double.tryParse(txn['amount'].toString()) ?? 0.0;
        }
        if (allTxns.isEmpty) {
          transactionController.categoryAmount.value = 0.0;
          transactionController.categoryAmount.refresh();
        } else {
          transactionController.categoryAmount.value = total;
          transactionController.categoryAmount.refresh();
        }

        transactionController.categoryLoading.value = false;
      } else {
        transactionController.categoryAmount.value = 0.0;
        transactionController.categoryAmount.refresh();
      }
    } catch (e) {}
  }
}
