import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../data/models/wallet/categories_model.dart';
import '../../../data/models/wallet/dataStore.dart';
import '../../../data/services/wallet_service.dart';
import '../../../utils/common_widgets/style_decoration.dart';
import '../../../utils/storage/prefs_key.dart';
import 'accounting_controller.dart';
import 'accounting_dash_board_controller.dart';

class StatsController extends GetxController with GetTickerProviderStateMixin {
  dynamic expenseReport;
  dynamic incomeReport;

  // var isUserScrolling = false.obs;
  // var isUserScrollingTapTime = Rx<DateTime?>(null);
  final touchStartPosition = Rx<Offset?>(null);
  final touchStartTime = Rx<DateTime?>(null);
  final RxDouble scrollThreshold = 12.0.obs; // optimal for charts
  final RxInt timeThreshold = 120.obs; // optimal for charts

  RxBool isUserScrolling = false.obs;
  // RxBool isSubCategoryOff = false.obs;

  RxList<ExpenseDataModel> expenseDataForGraph = <ExpenseDataModel>[].obs;
  RxList<IncomeDataModel> incomeDataForGraph = <IncomeDataModel>[].obs;
  double maxIncome = 0.0;
  double maxExpense = 0.0;
  TabController? tabController;
  TabController? subTabController;
  RxInt tabIndex = 0.obs;
  RxInt subTabIndex = 0.obs;
  dynamic expenseReportForTotal;
  dynamic totalBalance = 0.0;
  RxString selectedParentCategory = "".obs;
  RxString selectedParentCategoryExpense = "".obs;
  int lastSelectedExpenseSlice = -1;
  int lastSelectedIncomeSlice = -1;
  RxBool isLoading = false.obs;
  String settingConfig = "";
  bool isSubCategoryOff = false;
  RxList<ExpenseDataModel> expenseSubData = <ExpenseDataModel>[].obs;
  RxList<IncomeDataModel> incomeSubData = <IncomeDataModel>[].obs;

  RxList<CategoryRow> categoryWiseExpenseList = <CategoryRow>[].obs;
  RxList<CategoryRow> categoryWiseIncomeList = <CategoryRow>[].obs;
  RxList<String> subCategoryIdentifier = <String>[].obs;
  RxDouble tempTotalSubExpense = 0.0.obs;
  RxDouble tempTotalSubIncome = 0.0.obs;
  RxString parentCategory = "".obs;
  RxList transactionReport = [].obs;
  final ScrollController scrollController = ScrollController();
  RxDouble categoryTotalAmount = 0.0.obs;
  RxDouble parentCtaegoryExpense = 0.0.obs;
  RxBool showOutflowGraph = true.obs;
  RxBool showInflowGraph = true.obs;
  RxList<Map<String, dynamic>> mergedSubcategoryData =
      <Map<String, dynamic>>[].obs;
  RxBool hasSubCategories = false.obs;
  RxString statsTypeId = "".obs;
  RxString expenseDataId = "".obs;

  subCategoryTabController(int length, bool isIncome, List<DateTime> dates) {
    try {
      print("fjsfsjksf");
      subTabController = TabController(
        initialIndex: 0,
        length: length,
        vsync: this,
      );
    } catch (e) {
      log("Exception in Sub Category TabController===>$e");
    }
  }

  getSettingsConfig() {
    try {
      final tempSetting = box.read(PrefsKey.settings);
      if (tempSetting.containsKey("otherSettings")) {
        settingConfig = tempSetting['otherSettings']['timeInput'];
      }
      if (tempSetting.containsKey("categorySettings")) {
        if (tempSetting['categorySettings']['subCategory'] == "off") {
          isSubCategoryOff = true;
        } else {
          isSubCategoryOff = false;
        }
      }
      update();
    } catch (e) {
      log("Exception in settings config stats controller===>$e");
    }
  }

  getWalletReport(List<DateTime> dates, String selectedGroup) async {
    try {
      final data = await WalletService.getStatistics(
        endDate: dates[1].toString().split(" ").first,
        group: selectedGroup.toLowerCase(),
        startDate: dates[0].toString().split(" ").first,
      );
      if (data.length > 0) {
        expenseReport = data[0]["groupedDebitAmounts"];
        incomeReport = data[0]["groupedCreditAmounts"];

        getWalletReportForTotalAmount(dates, selectedGroup);
      } else {
        print("NEW USER WITH NO DATA");
      }
    } catch (e) {
      log("Exception in getting wallet report====>$e");
    }
  }

  getWalletReportForTotalAmount(
      List<DateTime> dates, String selectedGroup) async {
    try {
      List<DateTime> dateRanges = dates;
      final data = await WalletService.getStatistics(
          endDate: dateRanges[1].toString().split(" ").first,
          group: selectedGroup.toLowerCase(),
          startDate: dateRanges[0].toString().split(" ").first,
          isIncludedPrevious: true);

      if (data.length == 2) {
        expenseReportForTotal = data[1]["groupedDebitAmounts"];
        final prevExpense = data[0]["groupedDebitAmounts"] ?? 0.0;
        final prevTotalExpense = prevExpense["Expense"] ?? 0.0;
        incomeReport = data[1]["groupedCreditAmounts"];
        final prevIncome = data[0]["groupedCreditAmounts"];
        final prevTotalIncome = prevIncome["Income"] ?? 0.0;
        totalBalance = data[1]['groupedAmounts']['IncomeExpenseBalance'] ?? 0.0;
        final prevTotalBalance = data[0]['groupedAmounts']['AMOUNT'] ?? 0.0;
      } else if (data.length == 1) {
        String endDate = dateRanges.last.toString().split(" ").toString();
        if (endDate == data[0]["date"]) {
          expenseReportForTotal = data[0]["groupedDebitAmounts"];
          incomeReport = data[0]["groupedCreditAmounts"];
          totalBalance = data[0]['groupedAmounts']['AMOUNT'];
        } else if (data.length == 0) {
          totalBalance = 0;
        }
      }

      // await getExpenseAndIncome();}
    } catch (e) {
      log("Exception in getting wallet report for total amount===>$e");
    }
  }

  ///todo modify this function

  getParentWiseSubcategory(
    String id, {
    required int flag,
    required List<DateTime> dates,
    required AccountingController accountingController,
    required AccountingDashboardController dashboardController,
  }) async {
    try {
      categoryWiseExpenseList.clear();
      categoryWiseIncomeList.clear();

      if (flag == 0) {
        categoryWiseExpenseList.addAll(
          accountingController.subExpenseCategories.where(
            (sub) => sub.parentCategory?.identifier == id,
          ),
        );
        hasSubCategories.value = true;

        if (categoryWiseExpenseList.isEmpty) {
          categoryWiseExpenseList.addAll(
            accountingController.expenseCategories.where(
              (cat) => cat.identifier == id,
            ),
          );
          hasSubCategories.value = false;
        }

        print("Expense list count: ${categoryWiseExpenseList.length}");
      } else {
        categoryWiseIncomeList.addAll(
          accountingController.incomeCategories.where(
            (cat) => cat.identifier == id,
          ),
        );
        hasSubCategories.value = false;
      }

      categoryWiseExpenseList
          .sort((a, b) => (a.name ?? "").compareTo(b.name ?? ""));
      categoryWiseIncomeList
          .sort((a, b) => (a.name ?? "").compareTo(b.name ?? ""));

      for (int i = 0; i < categoryWiseIncomeList.length; i++) {
        print("Categories ==> ${categoryWiseIncomeList[i].name ?? ""}");
      }

      filterSubCategoryExpense(
        flag,
        dates,
        id,
        dashboardController: dashboardController,
        accountingController: accountingController,
      );
    } catch (e) {
      log("Exception in getting parent wise sub category ==> $e");
    }
  }

  ///todo - modify this functions

  filterSubCategoryExpense(int flag, List<DateTime> dates, String id,
      {required AccountingDashboardController dashboardController,
      required AccountingController accountingController}) async {
    try {
      tempTotalSubExpense.value = 0.0;
      tempTotalSubIncome.value = 0.0;
      expenseSubData.clear();
      incomeSubData.clear();
      if (flag == 0) {
        for (int i = 0; i < categoryWiseExpenseList.length; i++) {
          if (dashboardController.expenseReport
              .containsKey(categoryWiseExpenseList[i].identifier)) {
            print("vsjgdhgx ${categoryWiseExpenseList[i].identifier}");
            ExpenseDataModel expenseDataModel = ExpenseDataModel(
              categoryName: categoryWiseExpenseList[i].name,
               displayName: categoryWiseExpenseList.value[i].displayName,
              expenseAmount: dashboardController
                  .expenseReport[categoryWiseExpenseList.value[i].identifier],
              budgetAmount: 0.0,
              expensePercentage: dashboardController.expenseReport[
                          categoryWiseExpenseList.value[i].identifier] ==
                      null
                  ? 0.0
                  : dashboardController.expenseReport[
                          categoryWiseExpenseList[i].identifier] /
                      dashboardController.expenseReport[id],
              color: categoryWiseExpenseList[i].color == null
                  ? Colors.white.withOpacity(0.7)
                  : styleAndDecoration
                      .hexToColor(categoryWiseExpenseList[i].color!),
              date: DateTime.now().toString(),
              id: categoryWiseExpenseList[i].identifier,
            );
            expenseSubData.add(expenseDataModel);
            tempTotalSubExpense.value += dashboardController.expenseReport[
                    categoryWiseExpenseList.value[i].identifier] ??
                0.0;
          }
        }
        // subCategoryTabController(expenseSubData.length,false, dates);
      } else {
        for (int i = 0; i < categoryWiseIncomeList.length; i++) {
          if (dashboardController.incomeReport
              .containsKey(categoryWiseIncomeList[i].identifier)) {
            // categoryWiseList.add(subExpensesCategories.value[i]);
            IncomeDataModel incomeDataModel = IncomeDataModel(
              categoryName: categoryWiseIncomeList[i].name,
               displayName: categoryWiseIncomeList.value[i].displayName,
              expenseAmount: dashboardController
                      .incomeReport[categoryWiseIncomeList[i].identifier] *
                  1.0,
              budgetAmount: 0.0,
              expensePercentage: dashboardController
                          .incomeReport[categoryWiseIncomeList[i].identifier] ==
                      null
                  ? 0.0
                  : dashboardController
                          .incomeReport[categoryWiseIncomeList[i].identifier] /
                      dashboardController.incomeReport[id],
              color: styleAndDecoration
                  .hexToColor(categoryWiseIncomeList[i].color!),
              date: DateTime.now().toString(),
              id: categoryWiseIncomeList[i].identifier,
            );
            incomeSubData.add(incomeDataModel);
          }
          tempTotalSubIncome.value += dashboardController.incomeReport[
                  accountingController.incomeCategories.value[i].identifier] ??
              0.0;
        }
        // subCategoryTabController(incomeSubData.length,true, dates);
      }
      expenseSubData.refresh();
      incomeSubData.refresh();

      getWalletReportForGraph(dates,
          accountingController: accountingController);
    } catch (e) {
      log("Exception in filtering sub category expense=====>$e");
    }
  }

  getTransactionReport(dates) async {
    print("Dfhdgshvdsj ${subCategoryIdentifier.value}");
    try {
      transactionReport.clear();
      var transactionResponse = await WalletService.getReport(
        endDate: dates.last.toString().split(" ").first,
        startDate: dates.first.toString().split(" ").first,
        transactionType: subCategoryIdentifier.value,
        orderBy: settingConfig,
      );

      List transactionReportList = List.from(transactionResponse);
      transactionReportList = transactionReportList
          .where((reportItem) => reportItem["transactions"] != null
              ? List.from(reportItem["transactions"]).length > 0
              : false)
          .toList();

      transactionReport.value = transactionReportList;
      print("Data is $transactionReport");
      transactionReport.refresh();
    } catch (e) {
      log("Exception in getting transaction report===>$e");
    }
  }

  getWalletReportForGraph(List<DateTime> dates,
      {required AccountingController accountingController}) async {
    try {
      incomeDataForGraph.clear();
      List<DateTime> dateRanges = [
        DateTime(DateTime.now().year, 1, 1),
        DateTime(DateTime.now().year, 12, 31),
      ];
      final data = await WalletService.getStatistics(
          endDate: DateFormat("yyyy-MM-dd").format(dateRanges.last).toString(),
          // endDate: "${selectedYear.value}-01-01",
          group: accountingController.selectedGroup.value.toLowerCase() ==
                  "monthly"
              ? "daily"
              : accountingController.selectedGroup.value.toLowerCase(),
          startDate:
              DateFormat("yyyy-MM-dd").format(dateRanges.first).toString(),
          // startDate: "${selectedYear.value}-12-31",
          isIncludedPrevious: false);
      print("DEBITDATA>> ${data}");
      for (int i = 0; i < data.length; i++) {
        print("fsjryfgsad ${data[i]['groupedDebitAmounts']['AMOUNT']}");
        double expense = 0.0;
        double income = 0.0;
        double incomeExpenseBalance = 0.0;
        if (data[i]['groupedDebitAmounts'].length > 0) {
          expense = double.parse(
              "${data[i]['groupedDebitAmounts']['Expense'] ?? 0.0}");
        }
        if (data[i]['groupedDebitAmounts'].length > 0) {
          income = double.parse(
              "${data[i]['groupedCreditAmounts']['Income'] ?? 0.0}");
        }

        if (data[i]['groupedAmounts'].length > 0) {
          // expense =
          // double.parse("${data[i]['groupedDebitAmounts']['Expense'] ?? 0.0}");

          // incomeExpenseBalance = double.parse(
          //     "${data[i]['groupedAmounts']['IncomeExpenseBalance'] ?? 0.0}");

          incomeExpenseBalance = double.parse(
              "${data[i]['groupedAmounts'][subCategoryIdentifier.isNotEmpty ? subCategoryIdentifier[0] : data[i]['groupedAmounts'].keys.first] ?? 0.0}");
        }
        ExpenseDataModel expenseDataModel = ExpenseDataModel(
          categoryName: "",
          expenseAmount: expense,
          budgetAmount: 0.0,
          expensePercentage: 0.0,
          color: Colors.white,
          date: data[i]['date'],
        );
        expenseDataForGraph.add(expenseDataModel);
        if (expense > maxExpense) {
          maxExpense = expense;
        }
        if (income > maxIncome) {
          maxIncome = income;
        }
        // totalExpenseForGraph.value = totalExpenseForGraph.value + expense;

        IncomeDataModel incomeDataModel = IncomeDataModel(
            categoryName: "",
            expenseAmount: income,
            budgetAmount: 0.0,
            expensePercentage: 0.0,
            color: Colors.white,
            date: data[i]['date'],
            incomeExpenseBalance: incomeExpenseBalance);
        incomeDataForGraph.add(incomeDataModel);
      }
      //fill empty
      DateTime now = DateTime.now();
      int fillTillMonth = 12;
      if (accountingController.selectedYear.value.trim() ==
          now.year.toString()) {
        fillTillMonth = now.month;
      }
      if (data.length < fillTillMonth) {
        int month = now.month;
        for (int i = data.length + 1; i <= fillTillMonth; i++) {
          month = month + 1;
          ExpenseDataModel expenseDataModel = ExpenseDataModel(
            categoryName: "",
            expenseAmount: 0.0,
            budgetAmount: 0.0,
            expensePercentage: 0.0,
            color: Colors.white,
            date: DateTime(now.year, month, 30).toString(),
          );
          expenseDataForGraph.add(expenseDataModel);
          IncomeDataModel incomeDataModel = IncomeDataModel(
            categoryName: "",
            expenseAmount: 0.0,
            budgetAmount: 0.0,
            expensePercentage: 0.0,
            color: Colors.white,
            date: DateTime(now.year, month, 30).toString(),
            incomeExpenseBalance: 0,
          );
          incomeDataForGraph.add(incomeDataModel);
        }
      }
      expenseDataForGraph();
      incomeDataForGraph.refresh();
      update();
    } catch (e) {
      log("exception======>$e");
    }
  }
}
