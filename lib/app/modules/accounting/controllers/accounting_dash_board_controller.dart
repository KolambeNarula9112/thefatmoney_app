import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:thefatmoney/app/data/models/users/user_model.dart';
import 'package:thefatmoney/app/utils/common_widgets.dart';
import 'package:thefatmoney/main.dart';
import 'package:uuid/uuid.dart';

import '../../../../di/di.dart';
import '../../../core/constants/tenant_id.dart';
import '../../../core/network/api_service.dart';
import '../../../data/models/attachment/attachment_credentials_model.dart';
import '../../../data/models/sms_model/suspense_model.dart';
import '../../../data/models/wallet/categories_model.dart';
import '../../../data/models/wallet/dataStore.dart';
import '../../../data/services/accounts_service.dart';
import '../../../data/services/common_service.dart';
import '../../../data/services/wallet_service.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/common_widgets/style_decoration.dart';
import '../../../utils/constant/toasts.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../views/account/account_view.dart';
import '../views/dashboard/dashboard.dart';
import '../views/stats/stats_view.dart';
import '../views/transactions/transactions_view.dart';
import 'accounting_controller.dart';
import 'new_transaction_controller.dart';

class AccountingDashboardController extends GetxController
    with GetTickerProviderStateMixin {
  dynamic expenseReport;

  dynamic incomeReport;

  dynamic totalReport;

  dynamic categoryReport;

  dynamic transactionCountReport;

  dynamic monthlyTransactionCountReport;

  RxDouble maxIncome = 0.0.obs;

  RxDouble maxExpense = 0.0.obs;

  double monthlyStatsInterval = 10;

  RxDouble maxIncomeExpense = 0.0.obs;

  dynamic totalExpenseForGraph = 0.0.obs;

  RxDouble totalBalance = 0.0.obs;

  RxDouble totalIncome = 0.0.obs;

  RxDouble totalExpense = 0.0.obs;

  RxDouble monthlyTotalExpense = 0.0.obs;

  RxDouble monthlyTotalIncome = 0.0.obs;

  RxList<double> percentage = <double>[].obs;

  dynamic preBal = 0.0;

  dynamic preIncome = 0.0;

  dynamic preExpense = 0.0;

  Map<String, dynamic> settingConfig = {};

  RxList<ExpenseDataModel> expenseDataForGraph = <ExpenseDataModel>[].obs;

  RxList<IncomeDataModel> incomeDataForGraph = <IncomeDataModel>[].obs;

  RxList<ExpenseDataModel> expenseData = <ExpenseDataModel>[].obs;

  RxList<IncomeDataModel> incomeData = <IncomeDataModel>[].obs;

  RxList<dynamic> categoryData = <dynamic>[].obs;

  RxList<dynamic> monthlyCategoryData = <dynamic>[].obs;

  dynamic monthlyExpenseReport;

  dynamic monthlyIncomeReport;

  RxList<ExpenseDataModel> monthlyExpenseData = <ExpenseDataModel>[].obs;

  RxList<IncomeDataModel> monthlyIncomeData = <IncomeDataModel>[].obs;

  RxInt selectedIndex = 0.obs;

  RxInt selectedTransactionsTab = 0.obs;

  Rx<ExpenseDataModel> selectedExpenseSlice = ExpenseDataModel().obs;

  Rx<IncomeDataModel> selectedIncomeSlice = IncomeDataModel().obs;

  RxInt selectedTabIndex = 0.obs;

  List<Widget> screens = <Widget>[
    AccountingDashboardView(),
    TransactionsView(),
    StatsView(),
    AccountView(),
  ];

  RxBool isLoading = false.obs;

  RxDouble tempTotalExpense = 0.0.obs;

  RxDouble tempTotalIncome = 0.0.obs;

  RxDouble totalMonthlyBudget = 0.0.obs;

  TabController? tabController;

  TextEditingController groupController =
      TextEditingController(text: "Select Group");

  TextEditingController amountController = TextEditingController();

  TextEditingController descriptionController = TextEditingController();
  TextEditingController reconfirmdescriptionController =
      TextEditingController();

  TextEditingController parentAccountCategoryName = TextEditingController();

  TextEditingController subAccountCategoryController = TextEditingController();

  RxString parentCategoryId = ''.obs;

  RxList<ExpenseDataModel> categoryWiseList = <ExpenseDataModel>[].obs;

  RxList<ExpenseDataModel> bankSubCategories = <ExpenseDataModel>[].obs;

  RxList<ExpenseDataModel> creditCardSubCategories = <ExpenseDataModel>[].obs;

  RxInt selectedCategoryIndex = 0.obs;

  RxBool isDeleteCategoriesOn = false.obs;

  RxString parentIdentifier = "".obs;

  RxString selectedCategoryType = "".obs;

  RxBool isRunningBackgroundService = false.obs;

  RxBool expenseBookMark = false.obs;

  bool isSubCategoryOff = false;

  bool isAutoCompleteOn = false;

  RxString selectedCategoryIdentifier = ''.obs;

  RxBool isVisible = true.obs;

  RxInt selectedAccountIndex = 0.obs;

  RxDouble assetsBalance = 0.0.obs;

  RxDouble liabilitiesBalance = 0.0.obs;

  RxDouble userCurrentBalance = 0.0.obs;

  // dynamic incomeReport;

  RxString selectedAccountIdentifier = "".obs;

  RxList<ExpenseDataModel> categoriesToShow = <ExpenseDataModel>[].obs;

  List<String> param = ["Today's Balance".tr, "Assets".tr, "Liabilities".tr];

  RxString documentUrl = "".obs;

  RxList<SuspenseData> message = <SuspenseData>[].obs;

  RxDouble suspenseTotalAmount = 0.0.obs;

  RxString selectedEntryDatetime = "".obs;

  RxString apiDateTime = "".obs;

  RxString selectedDatetime = "".obs;

  TextEditingController expenseAmount = TextEditingController();

  TextEditingController expenseNote = TextEditingController();

  TextEditingController expenseDesc = TextEditingController();

  TextEditingController incomeAmount = TextEditingController();

  RxString selectedIncomeCategoryIdentifier = "".obs;

  RxString selectedIncomeAccountIdentifier = "".obs;

  RxString selectedCurrencyType = "INR".obs;

  Rx<IconData> selectedIcon = Icons.currency_rupee.obs;

  final picker = ImagePicker();

  late File image;

  var uuid = const Uuid();

  RxBool isUserBank = false.obs;

  RxBool hasCheckedAccounts = false.obs;

  RxBool isSaveEnabled = false.obs;

  RxString selectedBankValue = RxString('');

  RxString selectedCreditCardValue = RxString('');

  RxString parentCategoryText = ''.obs;

  RxDouble totalBankBalance = 0.0.obs;

  RxString subAccountText = ''.obs;

  RxString descriptionText = ''.obs;

  RxInt selectedBankIndex = (-1).obs;

  RxInt selectedCreditCardIndex = (-1).obs;

  RxList<ExpenseDataModel> bankSubcategories = <ExpenseDataModel>[].obs;

  RxList<ExpenseDataModel> creditCardSubcategories = <ExpenseDataModel>[].obs;

  RxList<ExpenseDataModel> bankCategoryWiseList = <ExpenseDataModel>[].obs;

  RxList<ExpenseDataModel> creditCardCategoryWiseList =
      <ExpenseDataModel>[].obs;

  RxDouble suspenseAmount = 0.0.obs;

  RxDouble suspenseCount = 0.0.obs;

  TextEditingController customBankNameController = TextEditingController();

  RxDouble totalInflowCount = 0.0.obs;
  RxDouble totalOutflowCount = 0.0.obs;

  RxDouble monthlyInflowCount = 0.0.obs;
  RxDouble monthlyOutflowCount = 0.0.obs;

  RxBool showOutflowGraph = false.obs;
  RxBool showInflowGraph = false.obs;
  RxBool showOutflowTransactionsList = false.obs;
  RxBool showInflowTransactionList = false.obs;
  RxBool isCurrentMonth = false.obs;
  RxBool isButtonDisabled = false.obs;
  RxBool isMessageSyncing = false.obs;
  RxBool isManualSyncing = false.obs;

  @override
  void onInit() {
    super.onInit();

    // Initialize reactive variables

    parentCategoryText.value = '';

    subAccountText.value = '';

    descriptionText.value = '';

    isSaveEnabled.value = false;

    selectedBankValue.value = '';

    selectedCreditCardValue.value = '';

    selectedBankIndex.value = -1;

    selectedCreditCardIndex.value = -1;
  }

  @override
  void onClose() {
    expenseReport = null;

    incomeReport = null;

    totalReport = null;

    suspenseAmount.value = 0.0;

    totalBalance = 0.0.obs;

    totalIncome = 0.0.obs;

    totalExpense = 0.0.obs;

    percentage = <double>[].obs;

    preBal = 0.0;

    preIncome = 0.0;

    preExpense = 0.0;

    // Reset reactive variables

    isSaveEnabled.value = false;

    selectedBankValue.value = '';

    selectedCreditCardValue.value = '';

    parentCategoryText.value = '';

    subAccountText.value = '';

    descriptionText.value = '';

    selectedBankIndex.value = -1;

    selectedCreditCardIndex.value = -1;
    customBankNameController.dispose();

    super.onClose();
  }

  Future<void> fetchData(
      {required AccountingController accountingController}) async {
    // isLoading.value = true;
    await getExpenseAndIncomeCategoryWise(
        force: true, accountingController: accountingController);
    await getParentWiseSubcategory(accountingController: accountingController);
    CategoryRow? userBank =
        accountingController.subAccountsCategories.firstWhereOrNull(
      (sac) =>
          sac.parentCategory!.name?.toLowerCase() == "bank".tr.toLowerCase(),
    );

    CategoryRow? userCreditCard =
        accountingController.subAccountsCategories.firstWhereOrNull(
      (sac) =>
          sac.parentCategory!.displayName?.toLowerCase() ==
          "creditCards".tr.toLowerCase(),
    );

    isUserBank.value = (userBank != null || userCreditCard != null);
    isUserBank.refresh();
    isLoading.value = false;
  }

  void resetDropdownValues() {
    selectedBankValue.value = '';

    selectedCreditCardValue.value = '';

    parentCategoryText.value = '';

    subAccountText.value = '';

    descriptionText.value = '';

    isSaveEnabled.value = false;

    selectedBankIndex.value = -1;

    selectedCreditCardIndex.value = -1;
  }

  checkCurrentMonth(AccountingController controller) async {
    List<DateTime> dates = await controller.getSelectedGroupWiseDate();
    print("Dates: $dates");

    final now = DateTime.now();
    bool result = false;

    if (dates.isNotEmpty) {
      final lastDate = dates.last;

      // If current date's month/year is less than lastDate's month/year → false
      if (now.year < lastDate.year ||
          (now.year == lastDate.year && now.month < lastDate.month)) {
        result = false;
      } else {
        // Otherwise check if current month/year matches lastDate's month/year
        result = now.year == lastDate.year && now.month == lastDate.month;
      }
    }

    isCurrentMonth.value = result;
    isCurrentMonth.refresh();
  }

  bool isBankCategory(int index) {
    return categoriesToShow[index].displayName.toString().toLowerCase() ==
        "bank".tr.toLowerCase();
  }

  // Helper method to check if a category is credit card

  bool isCreditCardCategory(int index) {
    return categoriesToShow[index].displayName.toString().toLowerCase() ==
        "creditCards".tr.toLowerCase();
  }

  void toggleBankExpansion(int index,
      {required AccountingController accountingController}) async {
    if (selectedBankIndex.value == index) {
      selectedBankIndex.value = -1; // Collapse

      bankCategoryWiseList.clear();
    } else {
      selectedBankIndex.value = index; // Expand

      selectedCategoryIdentifier.value = categoriesToShow[index].identifier!;

      // Get bank subcategories

      await getBankSubcategories(accountingController: accountingController);
    }
  }

  void toggleCreditCardExpansion(int index,
      {required AccountingController accountingController}) async {
    if (selectedCreditCardIndex.value == index) {
      selectedCreditCardIndex.value = -1; // Collapse

      creditCardCategoryWiseList.clear();
    } else {
      selectedCreditCardIndex.value = index; // Expand

      selectedCategoryIdentifier.value = categoriesToShow[index].identifier!;

      // Get credit card subcategories

      await getCreditCardSubcategories(
          accountingController: accountingController);
    }
  }

  Future<void> getBankSubcategories(
      {required AccountingController accountingController}) async {
    try {
      bankCategoryWiseList.clear();

      String bankIdentifier = selectedCategoryIdentifier.value;

      //  print("Getting bank subcategories for identifier: $bankIdentifier");

      for (int i = 0; i < accountingController.allSubCategories.length; i++) {
        if (accountingController
                .allSubCategories[i].parentCategory!.identifier ==
            bankIdentifier) {
          Map<String, dynamic> metadata =
              accountingController.allSubCategories[i].metadata ??
                  {'accountNumber': null};

          ExpenseDataModel expenseDataModel = ExpenseDataModel(
            categoryName: accountingController.allSubCategories[i].name,
            displayName: accountingController.allSubCategories[i].displayName,
            expenseAmount: totalReport != null
                ? totalReport[
                        accountingController.allSubCategories[i].identifier] ??
                    0.0
                : 0.0,
            budgetAmount: 0.0,
            expensePercentage: 0.0,
            identifier: accountingController.allSubCategories[i].identifier,
            id: accountingController.allSubCategories[i].id,
            color: styleAndDecoration.hexToColor(
                accountingController.allSubCategories.value[i].color ??
                    "#000000"),
            date: DateTime.now().toString(),
            accountNumber: metadata['accountNumber'],
          );

          bankCategoryWiseList.add(expenseDataModel);

          //   print("Added bank subcategory: ${expenseDataModel.categoryName}");
        }
      }

      bankCategoryWiseList.refresh();

      update();

      //   print("Total bank subcategories found: ${bankCategoryWiseList.length}");
    } catch (e) {
      log("Exception in getting bank subcategories===>$e");
    }
  }

  Future<void> getCreditCardSubcategories(
      {required AccountingController accountingController}) async {
    try {
      creditCardCategoryWiseList.clear();

      String creditCardIdentifier = selectedCategoryIdentifier.value;

      // print(

      //     "Getting credit card subcategories for identifier: $creditCardIdentifier");

      for (int i = 0; i < accountingController.allSubCategories.length; i++) {
        if (accountingController
                .allSubCategories[i].parentCategory!.identifier ==
            creditCardIdentifier) {
          Map<String, dynamic> metadata =
              accountingController.allSubCategories[i].metadata ??
                  {'accountNumber': null};

          ExpenseDataModel expenseDataModel = ExpenseDataModel(
            categoryName: accountingController.allSubCategories[i].name,
            displayName: accountingController.allSubCategories[i].displayName,
            expenseAmount: totalReport != null
                ? totalReport[
                        accountingController.allSubCategories[i].identifier] ??
                    0.0
                : 0.0,
            budgetAmount: 0.0,
            expensePercentage: 0.0,
            identifier: accountingController.allSubCategories[i].identifier,
            id: accountingController.allSubCategories[i].id,
            color: styleAndDecoration.hexToColor(
                accountingController.allSubCategories.value[i].color ??
                    "#000000"),
            date: DateTime.now().toString(),
            accountNumber: metadata['accountNumber'],
          );

          creditCardCategoryWiseList.add(expenseDataModel);

          // print(

          //     "Added credit card subcategory: ${expenseDataModel.categoryName}");
        }
      }

      creditCardCategoryWiseList.refresh();

      update();

      // print(

      //     "Total credit card subcategories found: ${creditCardCategoryWiseList.length}");
    } catch (e) {
      log("Exception in getting credit card subcategories===>$e");
    }
  }

  bool isCategoryExpanded(int index) {
    if (isBankCategory(index)) {
      return selectedBankIndex.value == index &&
          bankCategoryWiseList.isNotEmpty;
    } else if (isCreditCardCategory(index)) {
      return selectedCreditCardIndex.value == index &&
          creditCardCategoryWiseList.isNotEmpty;
    }

    return false;
  }

  void updateParentCategoryText(String value) {
    parentCategoryText.value = value;

    parentAccountCategoryName.text = value;

    // Reset dropdown values when parent category changes

    if (selectedBankValue.value.isNotEmpty ||
        selectedCreditCardValue.value.isNotEmpty) {
      selectedBankValue.value = '';

      selectedCreditCardValue.value = '';

      subAccountCategoryController.clear();

      descriptionController.clear();
      reconfirmdescriptionController.clear();
    }
  }

  getUserBank({required AccountingController accountingController}) {
    // log("sub categories====><${accountingController.subAccountsCategories.}");

    for (var sac in accountingController.subAccountsCategories) {
      print("Category:223311 '${sac.parentCategory?.name}'");
    }

    final userBank = accountingController.subAccountsCategories
        .firstWhereOrNull((sac) =>
            sac.parentCategory?.name.toString().trim().toLowerCase() ==
            "bank".tr.toLowerCase());

    final userCreditCard = accountingController.subAccountsCategories
        .firstWhereOrNull((sac) =>
            sac.parentCategory?.name.toString().trim() ==
            "creditCards".tr.toLowerCase());

    isUserBank.value = (userBank != null && userCreditCard != null);

    isUserBank.refresh();

    update();
  }

  changeTabIndex(int i, BuildContext context) {
    selectedTabIndex.value = i;
  }

  getAsyncInit(dates, group,
      {bool quiet = false,
      required AccountingController accountingController}) async {
    // getSettingsConfig();

    try {
      await getWalletReport(dates, group,
          accountingController: accountingController, force: true);

      await getWalletReportForGraph(dates,
          accountingController: accountingController);

      await fetchData(accountingController: accountingController);
    } catch (e) {
      log("Exception in ayncInit dashboard controller===>$e");
    }
  }

  getSettingsConfig() {
    try {
      final tempSetting = box.read(PrefsKey.settings);

      if (tempSetting.containsKey("otherSettings")) {
        settingConfig = tempSetting['otherSettings']['incomeExpenseColor'];

        if (tempSetting['otherSettings']["incomeExpenseColor"]['option']
                .toString()
                .toLowerCase() ==
            "c") {
          settingConfig = {
            "income": {"color": "#89E05D"},
            "expense": {"color": "#F15555"},
            "option": "C"
          };
        }

        if (tempSetting['otherSettings']["incomeExpenseColor"]['option']
                .toString()
                .toLowerCase() ==
            "b") {
          settingConfig = {
            "income": {"color": "#0100FF"},

            "expense": {"color": "#FFBFCB"}, //FEBDC9

            "option": "B"
          };
        }

        if (tempSetting['otherSettings']["incomeExpenseColor"]['option']
                .toString()
                .toLowerCase() ==
            "a") {
          settingConfig = {
            "income": {"color": "#027F02"}, //#87E05D

            "expense": {"color": "#FFBFCB"}, //FEBDC9

            "option": "A"
          };
        }
      } else if (tempSetting.containsKey("categorySettings")) {
        if (tempSetting['categorySettings']['subCategory'] == "off") {
          isSubCategoryOff = true;
        } else {
          isSubCategoryOff = false;
        }

        if (tempSetting['categorySettings']['autocomplete']
                .toString()
                .toLowerCase() ==
            "off") {
          isAutoCompleteOn = false;
        } else {
          isAutoCompleteOn = true;
        }

        print(
            "Zfkjsfjhsdfjghdsz ${tempSetting['categorySettings']['subCategory']}");

        print("dfdujfguydhsdfas $isSubCategoryOff");
      }

      update();
    } catch (e) {
      log("Exception in getting settingsConfig====>$e");
    }
  }

  getWalletReport(List<DateTime> dates, String selectedGroup,
      {bool force = false,
      required AccountingController accountingController}) async {
    try {
      if (force) {
        expenseData.clear();
        incomeData.clear();
        categoryData.clear();
        expenseReport = null;
        incomeReport = null;
        totalReport = null;
        transactionCountReport = null;
        suspenseAmount.value = 0.0;
        suspenseCount.value = 0.0;
        totalInflowCount.value = 0.0;
        totalOutflowCount.value = 0.0;
        assetsBalance.value = 0.0;
        liabilitiesBalance.value = 0.0;
      }

      final endDate = dates[1].toString().split(" ").first;

      final data = await WalletService.getStatistics(
          endDate: endDate,
          group: selectedGroup.toLowerCase(),
          startDate: dates[0].toString().split(" ").first,
          isIncludedPrevious: false);

      if (data.isNotEmpty) {
        final reportData = data.firstWhere(
          (item) => item["date"] == endDate,
          orElse: () => data.last,
        );

        expenseReport = reportData["groupedDebitAmounts"] ?? {};

        incomeReport = reportData["groupedCreditAmounts"] ?? {};

        totalReport = reportData["totalAmounts"] ?? {};

        categoryReport = reportData["groupedAmounts"] ?? {};

        transactionCountReport = reportData["groupedTransactions"];

        suspenseAmount.value = reportData["groupedAmounts"]["SUSPENSE"] ?? 0.0;

        suspenseCount.value =
            reportData["groupedTransactions"]["SUSPENSE"] ?? 0.0;

        totalInflowCount.value =
            reportData["groupedTransactions"]["Income"] ?? 0.0;

        totalOutflowCount.value =
            reportData["groupedTransactions"]["Expense"] ?? 0.0;

        totalBalance.value = double.parse(
            (reportData['groupedAmounts']['IncomeExpenseBalance'] ?? 00)
                .toString());

        totalExpense.value = double.parse(
            (reportData['groupedDebitAmounts']["Expense"] ?? 0.0).toString());

        totalIncome.value = double.parse(
            (reportData['groupedCreditAmounts']["Income"] ?? 0.0).toString());

        assetsBalance.value = double.parse(
            (reportData['groupedAmounts']["Assets"] ?? 0.0).toString());

        liabilitiesBalance.value = double.parse(
            (reportData['groupedAmounts']['Liabilities'] ?? 0.0).toString());

        totalInflowCount.refresh();
        totalOutflowCount.refresh();
        suspenseCount.refresh();

        await getExpenseAndIncome(accountingController: accountingController);
      } else {
        expenseReport = null;
        incomeReport = null;
        totalReport = null;
        categoryReport = null;
        transactionCountReport = null;
        suspenseAmount.value = 0.0;
        suspenseCount.value = 0.0;
        totalBalance.value = 0.0;
        totalExpense.value = 0.0;
        totalIncome.value = 0.0;
        totalInflowCount.value = 0.0;
        totalOutflowCount.value = 0.0;
        assetsBalance.value = 0.0;
        liabilitiesBalance.value = 0.0;

        await getExpenseAndIncome(accountingController: accountingController);
      }

      update();
    } catch (e) {
      log("Exception in getting Wallet Report===>$e");
    }
  }

  getMonthlyWalletReport(List<DateTime> dates, String selectedGroup,
      {bool force = false,
      required AccountingController accountingController}) async {
    try {
      if (force) {
        monthlyCategoryData.clear();
        monthlyExpenseData.clear();
        monthlyIncomeData.clear();
        monthlyExpenseReport = null;
        monthlyIncomeReport = null;
        monthlyTransactionCountReport = null;
        monthlyInflowCount.value = 0.0;
        monthlyOutflowCount.value = 0.0;
        monthlyTotalExpense.value = 0.0;
        monthlyTotalIncome.value = 0.0;
      }

      final endDate = dates[0].toString().split(" ").first;

      final data = await WalletService.getStatistics(
          endDate: dates[0].toString().split(" ").first,
          group: selectedGroup.toLowerCase(),
          startDate: dates[1].toString().split(" ").first,
          isIncludedPrevious: false);

      if (data.isNotEmpty) {
        final reportData = data.firstWhere(
          (item) => item["date"] == endDate,
          orElse: () => data.last,
        );

        monthlyExpenseReport = reportData["groupedDebitAmounts"] ?? {};

        monthlyIncomeReport = reportData["groupedCreditAmounts"] ?? {};

        monthlyTransactionCountReport = reportData["groupedTransactions"];

        monthlyInflowCount.value =
            reportData["groupedTransactions"]["Income"] ?? 0.0;

        monthlyOutflowCount.value =
            reportData["groupedTransactions"]["Expense"] ?? 0.0;

        monthlyTotalExpense.value = double.parse(
            (reportData['groupedDebitAmounts']["Expense"] ?? 0.0).toString());

        monthlyTotalIncome.value = double.parse(
            (reportData['groupedCreditAmounts']["Income"] ?? 0.0).toString());

        totalInflowCount.refresh();
        totalOutflowCount.refresh();
        suspenseCount.refresh();
        monthlyTotalIncome.refresh();
        monthlyTotalExpense.refresh();

        await getMonthlyExpenseAndIncome(
            accountingController: accountingController);
      } else {
        monthlyExpenseReport.clear();
        monthlyIncomeReport.clear();
        monthlyIncomeData.clear();
        monthlyExpenseData.clear();
        monthlyTransactionCountReport.clear();
        monthlyInflowCount.value = 0.0;
        monthlyOutflowCount.value = 0.0;
        monthlyTotalExpense.value = 0.0;
        monthlyTotalIncome.value = 0.0;
        await getMonthlyExpenseAndIncome(
            accountingController: accountingController);
      }

      update();
    } catch (e) {
      log("Exception in getting Wallet Report===>$e");
    }
  }

  getMonthlyExpenseAndIncome(
      {required AccountingController accountingController}) async {
    try {
      tempTotalExpense.value = 0.0;

      tempTotalIncome.value = 0.0;

      monthlyExpenseData.clear();

      monthlyIncomeData.clear();

      RxList<CategoryRow> expensesCategories =
          accountingController.expenseCategories;

      RxList<CategoryRow> incomeCategories =
          accountingController.incomeCategories;

      for (int a = 0; a < expensesCategories.value.length; a++) {
        if (monthlyExpenseReport != null &&
            monthlyExpenseReport
                .containsKey(expensesCategories.value[a].identifier)) {
          tempTotalExpense.value +=
              monthlyExpenseReport[expensesCategories.value[a].identifier];
        }
      }

      for (int a = 0; a < incomeCategories.value.length; a++) {
        if (monthlyIncomeReport != null &&
            monthlyIncomeReport
                .containsKey(incomeCategories.value[a].identifier)) {
          tempTotalIncome.value +=
              monthlyIncomeReport[incomeCategories.value[a].identifier];
        }
      }

      for (int i = 0; i < expensesCategories.value.length; i++) {
        final identifier = expensesCategories.value[i].identifier;

        if (monthlyExpenseReport != null &&
            monthlyExpenseReport.containsKey(identifier) &&
            monthlyExpenseReport[identifier] != 0) {
          bool alreadyExists =
              monthlyExpenseData.any((e) => e.id == identifier);
          if (!alreadyExists) {
            final dsa = tempTotalExpense.value < 0
                ? tempTotalExpense.value * -1
                : tempTotalExpense.value;

            ExpenseDataModel expenseDataModel = ExpenseDataModel(
                categoryName: expensesCategories.value[i].name,
                displayName: expensesCategories.value[i].displayName,
                expenseAmount: monthlyExpenseReport[identifier],
                budgetAmount: 0.0,
                expensePercentage: dsa == 0
                    ? 0
                    : (monthlyExpenseReport[identifier] < 0.0
                        ? monthlyExpenseReport[identifier] * -1.0 / dsa
                        : monthlyExpenseReport[identifier] * 1.0 / dsa),
                color: styleAndDecoration
                    .hexToColor(expensesCategories.value[i].color ?? "000000"),
                date: DateTime.now().toString(),
                id: identifier,
                count: monthlyTransactionCountReport[identifier]);

            monthlyExpenseData.add(expenseDataModel);
          }
        }
      }

      log("expense dataaa====>${expenseData}");

      for (int i = 0; i < incomeCategories.value.length; i++) {
        final identifier = incomeCategories.value[i].identifier;

        if (identifier!.isEmpty || identifier == "") continue;

        if (monthlyIncomeReport != null &&
            monthlyIncomeReport.containsKey(identifier) &&
            monthlyIncomeReport[identifier] != null &&
            monthlyIncomeReport[identifier] != 0) {
          final dsa = tempTotalIncome.value < 0
              ? tempTotalIncome.value * -1
              : tempTotalIncome.value;

          IncomeDataModel incomeDataModel = IncomeDataModel(
              categoryName: incomeCategories.value[i].name,
              displayName: incomeCategories.value[i].displayName,
              expenseAmount: monthlyIncomeReport[identifier] * 1.0,
              budgetAmount: 0.0,
              expensePercentage: dsa == 0
                  ? 0.0
                  : (monthlyIncomeReport[identifier] < 0.0
                      ? monthlyIncomeReport[identifier] * -1 / dsa
                      : monthlyIncomeReport[identifier] * 1.0 / dsa),
              color: styleAndDecoration
                  .hexToColor(incomeCategories.value[i].color ?? "000000"),
              date: DateTime.now().toString(),
              id: identifier,
              count: monthlyTransactionCountReport[identifier]);

          monthlyIncomeData.add(incomeDataModel);
        }
      }
      monthlyExpenseData.refresh();

      monthlyIncomeData.refresh();

      monthlyCategoryData.clear();
      monthlyCategoryData.addAll(monthlyExpenseData);
      monthlyCategoryData.addAll(monthlyIncomeData);

      monthlyCategoryData.refresh();

      update();
    } catch (e) {
      log("Exception in getting expense and income=====>$e");
    }
  }

  getWalletReportForGraph(
    List<DateTime> dates, {
    bool force = false,
    required AccountingController accountingController,
  }) async {
    try {
      if (force || expenseDataForGraph.isEmpty || incomeDataForGraph.isEmpty) {
        expenseDataForGraph.clear();
        incomeDataForGraph.clear();
      } else {
        return;
      }

      String group =
          accountingController.selectedGroup.toLowerCase() == "monthly"
              ? "daily"
              : accountingController.selectedGroup.toLowerCase();

      // ✅ DO NOT override `dates`, instead use the parameter
      List<DateTime> finalDates = [];

      if (dates.isNotEmpty) {
        // ✅ Use the given list directly
        finalDates = dates;
      } else {
        // ✅ fallback: generate based on `group`
        DateTime now = DateTime.now();
        if (group == "daily") {
          DateTime start = DateTime(now.year, now.month, 1);
          DateTime end = DateTime(now.year, now.month + 1, 0);
          DateTime current = start;
          while (current.isBefore(end) || current.isAtSameMomentAs(end)) {
            finalDates.add(current);
            current = current.add(const Duration(days: 1));
          }
        } else if (group == "monthly") {
          for (int i = 1; i <= 12; i++) {
            finalDates.add(DateTime(now.year, i, 1));
          }
        } else if (group == "quarterly") {
          for (int q = 0; q < 4; q++) {
            int month = (q * 3) + 1;
            finalDates.add(DateTime(now.year, month, 1));
          }
        }
      }

      final data = await WalletService.getStatistics(
        endDate: DateFormat("yyyy-MM-dd").format(finalDates.last),
        group: group,
        startDate: DateFormat("yyyy-MM-dd").format(finalDates.first),
        isIncludedPrevious: false,
      );

      log("graph ka data===>$data");

      Map<String, Map<String, dynamic>> apiDataMap = {};
      for (var item in data) {
        apiDataMap[item['date']] = item;
      }

      for (DateTime date in finalDates) {
        String dateKey = DateFormat("yyyy-MM-dd").format(date);

        double expense = 0.0;
        double income = 0.0;
        double incomeExpenseBalance = 0.0;

        if (apiDataMap.containsKey(dateKey)) {
          var item = apiDataMap[dateKey]!;
          expense =
              double.parse("${item['groupedDebitAmounts']['Expense'] ?? 0.0}");
          income =
              double.parse("${item['groupedCreditAmounts']['Income'] ?? 0.0}");
          if (item['groupedAmounts'] != null) {
            incomeExpenseBalance = double.parse(
                "${item['groupedAmounts']['IncomeExpenseBalance'] ?? 0.0}");
          }
        }

        // Expense Model
        ExpenseDataModel expenseDataModel = ExpenseDataModel(
          categoryName: "",
          expenseAmount: expense,
          budgetAmount: 0.0,
          expensePercentage: 0.0,
          color: Colors.white,
          date: dateKey,
        );
        expenseDataForGraph.add(expenseDataModel);

        if (expense > maxExpense.value) maxExpense.value = expense;
        if (income > maxIncome.value) maxIncome.value = income;
        if (incomeExpenseBalance > maxIncomeExpense.value) {
          maxIncomeExpense.value = incomeExpenseBalance;
        }

        totalExpenseForGraph.value += expense;

        // Income Model
        IncomeDataModel incomeDataModel = IncomeDataModel(
          categoryName: "",
          displayName: "",
          expenseAmount: income,
          budgetAmount: 0.0,
          expensePercentage: 0.0,
          color: Colors.white,
          date: dateKey,
          incomeExpenseBalance: incomeExpenseBalance,
        );
        incomeDataForGraph.add(incomeDataModel);
      }

      // Calculate interval for graph scale
      if (maxIncome.value >= maxExpense.value) {
        String str = "1";
        for (int i = 1; i < maxIncome.toString().split(".")[0].length; i++) {
          str += "0";
        }
        double roundSize = double.parse(str);
        monthlyStatsInterval =
            ((maxIncome / 5).round() / roundSize).round() * roundSize;
      } else {
        String str = "1";
        for (int i = 1; i < maxExpense.toString().split(".")[0].length; i++) {
          str += "0";
        }
        double roundSize = double.parse(str);
        monthlyStatsInterval =
            ((maxExpense / 5).round() / roundSize).round() * roundSize;
      }

      expenseDataForGraph.refresh();
      incomeDataForGraph.refresh();
      update();
    } catch (e) {
      log("Exception in getting wallet report for graph===>$e");
    }
  }

  getWalletReportForTotalAmount(List<DateTime> dates, String selectedGroup,
      {bool force = false}) async {
    try {
      final data = await WalletService.getStatistics(
          endDate: dates[1].toString().split(" ").first,
          group: selectedGroup.toLowerCase(),
          startDate: dates[0].toString().split(" ").first,
          isIncludedPrevious: true);

      if (data.length == 2) {
        totalExpense.value = double.parse(
            (data[1]['groupedDebitAmounts']["Expense"] ?? 0.0).toString());

        incomeReport = data[1]["groupedCreditAmounts"];

        totalIncome.value = double.parse(
            (data[1]['groupedCreditAmounts']["Income"] ?? 0.0).toString());

        totalBalance.value = double.parse(
            (data[1]['groupedAmounts']['IncomeExpenseBalance'] ?? 0.0)
                .toString());

        preBal = data[0]['groupedAmounts']['IncomeExpenseBalance'] ?? 0.0;

        preIncome = data[0]['groupedCreditAmounts']["Income"] ?? 0.0;

        preExpense = data[0]['groupedDebitAmounts']["Expense"] ?? 0.0;

        percentage.clear();

        percentage.add(((totalBalance.value - preBal) /
                (preBal == 0.0 ? 1 : preBal) *
                100) ??
            0.00);

        percentage.add(((totalIncome.value - preIncome) /
                (preIncome == 0.0 ? 1 : preIncome) *
                100) ??
            0.00);

        percentage.add(((totalExpense.value - preExpense) /
                (preExpense == 0.0 ? 1 : preExpense) *
                100) ??
            0.00);
      } else if (data.length == 1) {
        String endDate = dates.last.toString().split(" ").first.toString();

        if (endDate == data[0]["date"]) {
          totalExpense.value = double.tryParse(
                  (data[0]["groupedDebitAmounts"]["Expense"]).toString()) ??
              0.0;

          incomeReport = data[0]["groupedCreditAmounts"];

          totalIncome.value = double.tryParse(
                  (data[0]['groupedCreditAmounts']['Income']).toString()) ??
              0.0;

          totalBalance.value = double.tryParse(data[0]['groupedAmounts']
                      ['IncomeExpenseBalance']
                  .toString()) ??
              0.0;

          percentage.clear();

          percentage.add(((totalBalance.value - preBal) /
                  (preBal == 0.0 ? 1 : preBal) *
                  100) ??
              0.00);

          percentage.add(((totalIncome.value - preIncome) /
                  (preIncome == 0.0 ? 1 : preIncome) *
                  100) ??
              0.00);

          percentage.add(((totalExpense.value - preExpense) /
                  (preExpense == 0.0 ? 1 : preExpense) *
                  100) ??
              0.00);

          percentage.refresh();
        }
      } else {
        totalBalance.value = 0.0;

        totalIncome.value = 0.0;

        totalExpense.value = 0.0;

        percentage.clear();

        percentage.refresh();
      }

      percentage.refresh();

      totalBalance.refresh();

      totalIncome.refresh();

      totalExpense.refresh();
    } catch (e) {
      log("Exception in getting wallet report for total amount===>$e");
    }
  }

  getExpenseAndIncome(
      {required AccountingController accountingController}) async {
    try {
      tempTotalExpense.value = 0.0;

      tempTotalIncome.value = 0.0;

      RxList<CategoryRow> expensesCategories =
          accountingController.expenseCategories;

      RxList<CategoryRow> incomeCategories =
          accountingController.incomeCategories;

      for (int a = 0; a < expensesCategories.value.length; a++) {
        if (expenseReport != null &&
            expenseReport.containsKey(expensesCategories.value[a].identifier)) {
          tempTotalExpense.value +=
              expenseReport[expensesCategories.value[a].identifier];
        }
      }

      for (int a = 0; a < incomeCategories.value.length; a++) {
        if (incomeReport != null &&
            incomeReport.containsKey(incomeCategories.value[a].identifier)) {
          tempTotalIncome.value +=
              incomeReport[incomeCategories.value[a].identifier];
        }
      }

      // expenseData.clear();

      // incomeData.clear();

      // categoryData.clear();

      for (int i = 0; i < expensesCategories.value.length; i++) {
        final identifier = expensesCategories.value[i].identifier;

        if (expenseReport != null &&
            expenseReport.containsKey(identifier) &&
            expenseReport[identifier] != 0) {
          bool alreadyExists = expenseData.any((e) => e.id == identifier);
          if (!alreadyExists) {
            final dsa = tempTotalExpense.value < 0
                ? tempTotalExpense.value * -1
                : tempTotalExpense.value;

            ExpenseDataModel expenseDataModel = ExpenseDataModel(
                categoryName: expensesCategories.value[i].name,
                displayName: expensesCategories.value[i].displayName,
                expenseAmount: expenseReport[identifier],
                budgetAmount: 0.0,
                expensePercentage: dsa == 0
                    ? 0
                    : (expenseReport[identifier] < 0.0
                        ? expenseReport[identifier] * -1.0 / dsa
                        : expenseReport[identifier] * 1.0 / dsa),
                color: styleAndDecoration
                    .hexToColor(expensesCategories.value[i].color ?? "000000"),
                date: DateTime.now().toString(),
                id: identifier,
                count: transactionCountReport[identifier]);

            // expenseData.add(expenseDataModel);
            if (!expenseData.any((item) => item.id == expenseDataModel.id)) {
              expenseData.add(expenseDataModel);
            }
          }
        }
      }

      log("expense dataaa====>${expenseData}");

      for (int i = 0; i < incomeCategories.value.length; i++) {
        final identifier = incomeCategories.value[i].identifier;

        if (identifier!.isEmpty || identifier == "") continue;

        if (incomeReport != null &&
            incomeReport.containsKey(identifier) &&
            incomeReport[identifier] != null &&
            incomeReport[identifier] != 0) {
          final dsa = tempTotalIncome.value < 0
              ? tempTotalIncome.value * -1
              : tempTotalIncome.value;

          IncomeDataModel incomeDataModel = IncomeDataModel(
              categoryName: incomeCategories.value[i].name,
              displayName: incomeCategories.value[i].displayName,
              expenseAmount: incomeReport[identifier] * 1.0,
              budgetAmount: 0.0,
              expensePercentage: dsa == 0
                  ? 0.0
                  : (incomeReport[identifier] < 0.0
                      ? incomeReport[identifier] * -1 / dsa
                      : incomeReport[identifier] * 1.0 / dsa),
              color: styleAndDecoration
                  .hexToColor(incomeCategories.value[i].color ?? "000000"),
              date: DateTime.now().toString(),
              id: identifier,
              count: transactionCountReport[identifier]);

          // incomeData.add(incomeDataModel);
          if (!incomeData.any((item) => item.id == incomeDataModel.id)) {
            incomeData.add(incomeDataModel);
          }
        }
      }

      categoryData.addAll(expenseData);

      categoryData.addAll(incomeData);

      expenseData.refresh();

      incomeData.refresh();

      categoryData.refresh();

      update();
    } catch (e) {
      log("Exception in getting expense and income=====>$e");
    }
  }

  Future<bool> addSubCategory(List<DateTime> dates, String selectedGroup,
      {String? customBankName,
      required AccountingController accountingController}) async {
    try {
      categoryWiseList.clear();

      if (parentCategoryId.value == null || parentCategoryId.value.isEmpty) {
        Toasty.showGeneralToast(
            message:
                "Parent category is required. Please select a category first.");
        return false;
      }

      if (selectedCategoryType.value == null ||
          selectedCategoryType.value.isEmpty) {
        Toasty.showGeneralToast(
            message:
                "Category type is required. Please select a category first.");
        return false;
      }

      Map<String, dynamic> data = {
        "data": {
          "amount": amountController.text,
          "categoryType": selectedCategoryType.value,
          "description": descriptionController.text,
          "identifier": uuid.v4(),
          "name": customBankName?.isNotEmpty == true
              ? customBankName
              : subAccountCategoryController.text,
          "parentCategory": parentCategoryId.value,
          "parentCategoryIdentifier": parentIdentifier.value,
          "thirdParty": false,
        }
      };

      if (descriptionController.text.isNotEmpty) {
        data["data"]["metadata"] = {
          "accountNumber": descriptionController.text,
        };
      }

      // debugPrint("Adding sub category with data: $data");

      final isSuccess = await CommonService.addCategories(data: data);

      if (isSuccess) {
        // parentAccountCategoryName.clear();

        // subAccountCategoryController.clear();

        // descriptionController.clear();

        //  Get.back();

        await accountingController.getCategories();
        await getWalletReport(dates, selectedGroup,
            accountingController: accountingController, force: true);

        await getParentWiseSubcategory(
            accountingController: accountingController);
        return true;
      } else {
        return false;
      }
    } catch (e) {
      log("Exception in adding sub category ===> $e");

      return false;
    }
  }

  addCategory(Map<String, dynamic> data,
      {required AccountingController accountingController}) async {
    try {
      final isSuccess = await CommonService.addCategories(data: data);
      locator<UserTracing>().trace(ScreensTracing.backButton,
          ScreensTracing.backButton, ScreensTracing.backButton);

      Get.back();

      if (isSuccess) {
        locator<UserTracing>().trace(ScreensTracing.backButton,
            ScreensTracing.backButton, ScreensTracing.backButton);
        Get.back();

        await accountingController.getCategories();

        List<DateTime> dates =
            await accountingController.getSelectedGroupWiseDate();

        await getAsyncInit(dates, accountingController.selectedGroup.value,
            accountingController: accountingController);
      } else {
        debugPrint('failed');
      }
    } catch (e) {
      log("Excepting in adding category===>$e");
    }
  }

  updateCategory(String id, Map<String, dynamic> data,
      {required AccountingController accountingController}) async {
    try {
      final isSuccess =
          await CommonService.updateCategories(data: data, id: id);

      if (isSuccess) {
        locator<UserTracing>().trace(ScreensTracing.backButton,
            ScreensTracing.backButton, ScreensTracing.backButton);
        Get.back();

        await accountingController.getCategories();

        List<DateTime> dates =
            await accountingController.getSelectedGroupWiseDate();

        await getAsyncInit(dates, accountingController.selectedGroup.value,
            accountingController: accountingController);
      } else {
        debugPrint("Failed");
      }
    } catch (e) {
      log("Exception in updating category===>$e");
    }
  }

  getParentWiseSubcategory(
      {required AccountingController accountingController,
      bool force = false}) async {
    try {
      if (force ||
          bankSubCategories.isEmpty ||
          creditCardSubCategories.isEmpty ||
          categoryWiseList.isEmpty) {
        categoryWiseList.clear();
        bankSubCategories.clear();
        creditCardSubCategories.clear();
        // isLoading.value = true;
      } else {
        return;
      }

      Set<String> bankIdentifiers = {};
      Set<String> creditCardIdentifiers = {};

      for (int i = 0; i < accountingController.allSubCategories.length; i++) {
        final subCategory = accountingController.allSubCategories[i];
        final parentName =
            subCategory.parentCategory?.displayName?.toLowerCase() ?? '';

        Map<String, dynamic> metadata =
            subCategory.metadata ?? {'accountNumber': null};

        DateTime? createdAtDate;
        if (subCategory.createdAt != null &&
            subCategory.createdAt!.isNotEmpty) {
          try {
            createdAtDate = DateTime.parse(subCategory.createdAt!);
          } catch (e) {
            log("Error parsing createdAt for ${subCategory.name}: $e");
            createdAtDate = null;
          }
        }

        ExpenseDataModel expenseDataModel = ExpenseDataModel(
          categoryName: subCategory.name,
          displayName: subCategory.displayName,
          expenseAmount: totalReport != null
              ? totalReport[subCategory.identifier] ?? 0.0
              : 0.0,
          budgetAmount: 0.0,
          expensePercentage: 0.0,
          identifier: subCategory.identifier,
          id: subCategory.id,
          color: styleAndDecoration.hexToColor(subCategory.color ?? "#000000"),
          date: DateTime.now().toString(),
          accountNumber: metadata['accountNumber'],
          createdAt: createdAtDate,
        );

        categoryWiseList.add(expenseDataModel);

        if (parentName == "bank".tr.toLowerCase()) {
          if (!bankIdentifiers.contains(subCategory.identifier)) {
            bankSubCategories.add(expenseDataModel);
            bankIdentifiers.add(subCategory.identifier.toString());
          }
        } else if (parentName == "creditCards".tr.toLowerCase()) {
          if (!creditCardIdentifiers.contains(subCategory.identifier)) {
            creditCardSubCategories.add(expenseDataModel);
            creditCardIdentifiers.add(subCategory.identifier.toString());
          }
        }
      }

      bankSubCategories.sort((a, b) {
        final aDate = a.createdAt ?? DateTime(1970);
        final bDate = b.createdAt ?? DateTime(1970);
        return bDate.compareTo(aDate);
      });

      creditCardSubCategories.sort((a, b) {
        final aDate = a.createdAt ?? DateTime(1970);
        final bDate = b.createdAt ?? DateTime(1970);
        return bDate.compareTo(aDate);
      });

      categoryWiseList.refresh();
      bankSubCategories.refresh();
      creditCardSubCategories.refresh();

      update();
    } catch (e) {
      log("Exception in getting parent wise category===>$e");
    }
  }

  void clearGroupController() {
    groupController.clear();
  }

  getBalances(List<DateTime> dates, String selectedGroup,
      {required AccountingController accountingController}) async {
    try {
      List<DateTime> dateRanges = dates;

      print("selectedGroup==>${selectedGroup}");

      final data = await WalletService.getStatistics(
          endDate: dateRanges[1].toString().split(" ").first,
          group: selectedGroup.toLowerCase(),
          startDate: dateRanges[0].toString().split(" ").first,
          isIncludedPrevious: false);

      if (data.length != 0) {
        incomeReport = data[0]["groupedAmounts"];

        assetsBalance.value = double.parse(
            (data[0]['groupedAmounts']["Assets"] ?? 0.0).toString());

        liabilitiesBalance.value = double.parse(
            (data[0]['groupedAmounts']['Liabilities'] ?? 0.0).toString());

        totalBalance.value = double.parse(
            (data[0]['groupedAmounts']['AssetLiabilityBalance'] ?? 0.0)
                .toString());
      } else {
        incomeReport = null;

        assetsBalance.value = 0.0;

        liabilitiesBalance.value = 0.0;

        totalBalance.value = 0.0;
      }

      getExpenseAndIncome(accountingController: accountingController);
      assetsBalance.refresh();
      liabilitiesBalance.refresh();
      totalBalance.refresh();
      update();
    } catch (e) {
      log("Exception in getting balanes===>$e");
    }
  }

  getCurrentBalance() async {
    try {
      final data = await WalletService.getUserCurrentBalance();
      if (data.length != 0) {
        userCurrentBalance.value =
            double.parse((data[0]['amount'] ?? 0.0).toString());
      } else {
        incomeReport = null;

        userCurrentBalance.value = 0.0;
      }

      userCurrentBalance.refresh();
      update();
    } catch (e) {
      log("Exception in getting balanes===>$e");
    }
  }

  getExpenseAndIncomeCategoryWise(
      {bool force = false,
      required AccountingController accountingController}) async {
    try {
      categoriesToShow.clear();

      for (int i = 0; i < accountingController.accountsCategories.length; i++) {
        ExpenseDataModel expenseDataModel = ExpenseDataModel(
          categoryName: accountingController.accountsCategories[i].name,
          expenseAmount: totalReport != null
              ? totalReport[
                      accountingController.accountsCategories[i].identifier] ??
                  0.0
              : 0.0,
          budgetAmount: 0.0,
          expensePercentage: 0.0,
          identifier: accountingController.accountsCategories[i].identifier,
          id: accountingController.accountsCategories[i].id,
          color: styleAndDecoration.hexToColor(
              accountingController.accountsCategories[i].color ?? "#000000"),
          date: DateTime.now().toString(),
          categoryType: accountingController.accountsCategories[i].categoryType,
          thirdParty: accountingController.accountsCategories[i].thirdParty,
          displayName: accountingController.accountsCategories[i].displayName,
        );

        categoriesToShow.add(expenseDataModel);
      }

      log("account categories====>${accountingController.accountsCategories[1].identifier}");

      update();
    } catch (e) {
      log("Exception in getting category wise expense and income===>$e");
    }
  }

  uploadAvatar(File _image, BuildContext context) async {
    try {
      var uuid = Uuid();

      String fileId = uuid.v4();

      List<String> parts = _image.path.split(".");

      String fileExtension = parts[parts.length - 1];

      String fileName = "$fileId.$fileExtension";

      AttachmentCredentialsModel? attachCreds = await getSecureStorageToken(
        storageId: "transactionsAttachment",
        fileName: fileName,
      );
    } catch (e) {
      log("Exception in uploading avatar===>$e");
    }
  }

  Future getImage(ImageSource source, BuildContext context) async {
    try {
      final pickedFile = await picker.pickImage(source: source);

      if (pickedFile != null) {
        File _image = File(pickedFile.path);

        uploadAvatar(_image, context);
      } else {
        print("user cancelled");
      }
    } catch (e) {
      log("Exception in getting image===>$e");
    }
  }

  Future<AttachmentCredentialsModel> getSecureStorageToken(
      {required String storageId, required String fileName}) async {
    try {
      String url =
          'tenant/$appTenantId/file/credentials?filename=$fileName&storageId=$storageId';

      var response = await ApiService.get(url);

      if (response.statusCode == 200) {
        // final jsonResponse = jsonDecode(response.data);

        AttachmentCredentialsModel creds =
            AttachmentCredentialsModel.fromJson(response.data);

        return creds;
      } else {
        throw Exception(response.statusMessage);
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  void syncMailDataIsolate(Map<String, dynamic> params) async {
    RootIsolateToken? rootIsolateToken = params['rootIsolateToken'];
    BackgroundIsolateBinaryMessenger.ensureInitialized(rootIsolateToken!);
    SendPort sendPort = params['sendPort'];
    String userId = params['userId'];
    try {
      bool isSynced = await CommonService.extractMail(userId);

      if (isSynced) {
        final accountingController = Get.find<AccountingController>();
        List<DateTime> dates =
            await accountingController.getSelectedGroupWiseDate();
        await getWalletReport(dates, accountingController.selectedGroup.value,
            accountingController: accountingController, force: true);

        await getExpenseAndIncomeCategoryWise(
            force: true, accountingController: accountingController);

        await getParentWiseSubcategory(
          accountingController: accountingController,
          force: true,
        );

        // await getCurrentBalance();

        sendPort.send('Mail data synced successfully!');
      } else {
        sendPort.send('Failed to sync mail data.');
      }
    } catch (e) {
      sendPort.send('Error: $e');
    }
  }

  Future<void> syncMailApiCall(BuildContext context) async {
    String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
    dynamic currentUserJson = jsonDecode(currentUserStr);
    UserModel currentUser = UserModel.fromJson(currentUserJson);

    if (isRunningBackgroundService.value) return;

    // Start background service
    isRunningBackgroundService.value = true;

    commonWidgets.showCustomToast(
      context,
      message:
          "Your account sync request is in progress. You'll be notified once it's complete.",
      icon: Icon(Icons.info, color: colors.white),
      iconBackgroundColor: colors.blueColor,
      backgroundColor: colors.utilityToastColor,
      duration: const Duration(seconds: 4),
    );

    String userId = currentUser.id ?? "";
    bool success = await CommonService.extractMail(userId);

    if (success) {
      //
      // commonWidgets.showCustomToast(context,
      //     message: "Mail data extraction successful!",
      //     icon: Icon(Icons.check, color: colors.white),
      //     iconBackgroundColor: colors.greenColor,
      //     backgroundColor: colors.successMessageColor,
      //     duration: const Duration(seconds: 4));
    } else {
      commonWidgets.showCustomToast(
        context,
        message: "Failed to extract mail data.",
        icon: Icon(Icons.close, color: colors.white),
        iconBackgroundColor: colors.redColor,
        backgroundColor: colors.errorMessageColor,
        duration: const Duration(seconds: 4),
      );
    }

    // End background service
    isRunningBackgroundService.value = false;
  }

  static void deleteAccountApiCall(Map<String, dynamic> params) async {
    RootIsolateToken? rootIsolateToken = params['rootIsolateToken'];

    BackgroundIsolateBinaryMessenger.ensureInitialized(rootIsolateToken!);

    SendPort sendPort = params['sendPort'];

    var payload = params['payload'];

    String tenantId = params['tenantId'];

    String token = params['token'];

    try {
      bool isDeleted = await AccountsService.deleteCategoriesWithWapas(
        payload: payload,
        tenantId: tenantId,
        token: token,
      );

      if (isDeleted) {
        sendPort.send('Account Deleted Successfully!');
      } else {
        sendPort.send('Error while deleting account. Please try again later');
      }
    } catch (e) {
      sendPort.send('Error: ${e.toString()}');
    }
  }

  Future<void> runInBackground(payload, tenantId, token, action,
      {required AccountingController accountingController,
      required NewTransactionController transactionsController}) async {
    final receivePort = ReceivePort();

    RootIsolateToken? rootIsolateToken = RootIsolateToken.instance;

    isRunningBackgroundService.value = true;
    isRunningBackgroundService.refresh();

    // Convert payload to serializable format
    String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
    dynamic currentUserJson = jsonDecode(currentUserStr);
    UserModel currentUser = UserModel.fromJson(currentUserJson);
    Map<String, dynamic> serializableData = {
      'sendPort': receivePort.sendPort,

      'rootIsolateToken': rootIsolateToken,

      'tenantId': tenantId.toString(), // Ensure it's a string
      'userId': currentUser.id,
      'token': token.toString(), // Ensure it's a string

      'payload': _makeSerializable(payload), // Clean the payload
    };

    try {
      if (action == "sync") {
        await Isolate.spawn(syncMailDataIsolate, serializableData);
      } else {
        await Isolate.spawn(deleteAccountApiCall, serializableData);
      }
    } catch (e) {
      print('Error spawning isolate: $e');
      isRunningBackgroundService.value = false;
      return;
    }

    receivePort.listen((message) async {
      try {
        print(message);
        await Future.delayed(const Duration(seconds: 4));
        // Close the "Deleting your account..." dialog immediately when response arrives
        if (Navigator.canPop(navigatorKey.currentContext!)) {
          Navigator.pop(navigatorKey.currentContext!);
        }

        expenseData.clear();
        incomeData.clear();

        await accountingController.getCategories(quiet: true);

        List<DateTime> dates =
            await accountingController.getSelectedGroupWiseDate();

        await getAsyncInit(dates, accountingController.selectedGroup.value,
            quiet: true, accountingController: accountingController);

        await transactionsController.getTransactionReport(dates,
            accountingController: accountingController, force: true);

        await transactionsController.getSuspenseTransactionReport(dates,
            accountingController: accountingController, force: true);
        await transactionsController.getIncomeTransactionReport(dates,
            accountingController: accountingController, force: true);

        await transactionsController.getExpenseTransactionReport(dates,
            accountingController: accountingController, force: true);

        await getExpenseAndIncomeCategoryWise(
          force: true,
          accountingController: accountingController,
        );

        await getAsyncInit(dates, accountingController.selectedGroup.value,
            quiet: true, accountingController: accountingController);
        // await getCurrentBalance();
        await getWalletReport(dates, accountingController.selectedGroup.value,
            accountingController: accountingController, force: true);
        await getParentWiseSubcategory(
          accountingController: accountingController,
          force: true,
        );
        update();
        if (message == 'Account Deleted Successfully!') {
          commonWidgets.showCustomToast(
            navigatorKey.currentContext!,
            message: 'accountDeletedSuccessfully'.tr,
            icon: Icon(Icons.check, color: colors.white),
            iconBackgroundColor: colors.greenFont,
            backgroundColor: colors.white,
            duration: const Duration(seconds: 4),
          );
        } else {
          Toasty.showGeneralToast(message: message);
        }

        isRunningBackgroundService.value = false;
        isRunningBackgroundService.refresh();
        receivePort.close();
      } catch (e) {
        print('Error in receive port listener: $e');
      }
    });
  }
// Helper method to make data serializable

  dynamic _makeSerializable(dynamic data) {
    if (data == null) return null;

    if (data is String || data is num || data is bool) {
      return data;
    }

    if (data is List) {
      return data.map((item) => _makeSerializable(item)).toList();
    }

    if (data is Map) {
      Map<String, dynamic> result = {};

      data.forEach((key, value) {
        try {
          var serializedValue = _makeSerializable(value);

          result[key.toString()] = serializedValue;
        } catch (e) {
          print('Skipping non-serializable value for key $key: $e');
        }
      });

      return result;
    }

    if (data.runtimeType.toString().contains('Model') ||
        data.runtimeType.toString().contains('Data')) {
      try {
        return data.toJson();
      } catch (e) {
        print('Cannot serialize object of type ${data.runtimeType}: $e');

        return data.toString(); // Fallback to string representation
      }
    }

    // For other objects, return string representation

    return data.toString();
  }
}
