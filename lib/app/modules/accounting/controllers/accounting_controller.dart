import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/accounting_dash_board_controller.dart';
import 'package:uuid/uuid.dart';

import '../../../../di/di.dart';
import '../../../data/models/wallet/budget_model.dart';
import '../../../data/models/wallet/categories_model.dart';
import '../../../data/models/wallet/dataStore.dart';
import '../../../data/services/common_service.dart';
import '../../../utils/common_widgets/style_decoration.dart';
import '../../../../generated/locales.g.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';

class AccountingController extends GetxController {
  TooltipBehavior tooltipBehavior = TooltipBehavior(
    textStyle: TextStyle(
      color: Colors.black,
      fontSize: 12.0.sp,
      fontWeight: FontWeight.bold,
    ),
    enable: true,
    // decimalPlaces: 2,
    tooltipPosition: TooltipPosition.auto,
    // shouldAlwaysShow: false,
    animationDuration: 10,
    // shared: false,
    duration: 2000, //10000
    // canShowMarker: false,
  );

  var element = <String, dynamic>{}.obs;

  RxString selectedMonth = "".obs;
  RxString selectedQuarter = "Jan ${DateTime.now().year.toString()}".obs;
  RxString selectQuarterLabel = "".obs;
  RxString selectedYear = "${DateTime.now().year.toString()}".obs;
  RxString selectedGroup = "monthly".obs;
  RxList<DateTime> dateRange = <DateTime>[].obs;
  RxList months = [
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec",
  ].obs;
  RxList groups = [
    "Weekly",
    "monthly".tr,
    "Quarterly",
    "Yearly",
  ].obs;

  RxDouble totalBudget = 0.0.obs;
  var currentWeekStart =
      DateTime.now().subtract(Duration(days: DateTime.now().weekday - 1)).obs;
  var selectedDate = DateTime.now().obs;

  RxDouble totalBudgetSpent = 0.0.obs;
  RxString selectedWeek = ''.obs;

  List years = List.generate(204, (index) => DateTime.now().year - index);
  RxList monthly = [].obs;
  List quarters = [];
  RxInt selectedTabIndex = 0.obs;
  final RxInt tabIndex = 0.obs;

  RxList<CategoryRow> categories = <CategoryRow>[].obs;
  RxList<CategoryRow> expenseCategories = <CategoryRow>[].obs;
  RxList<CategoryRow> subExpenseCategories = <CategoryRow>[].obs;
  RxList<CategoryRow> incomeCategories = <CategoryRow>[].obs;
  RxList<CategoryRow> subIncomeCategories = <CategoryRow>[].obs;
  RxList<CategoryRow> accountsCategories = <CategoryRow>[].obs;
  RxList<CategoryRow> subAccountsCategories = <CategoryRow>[].obs;
  RxList<CategoryRow> allSubCategories = <CategoryRow>[].obs;
  RxList<CategoryRow> assetCategories = <CategoryRow>[].obs;
  RxList<CategoryRow> liabilitiesCategories = <CategoryRow>[].obs;
  RxList<BudgetRow> budgetExpenses = <BudgetRow>[].obs;
  RxList<ExpenseDataModel> budgetData = <ExpenseDataModel>[].obs;
  TextEditingController emoji = TextEditingController();
  TextEditingController categoryName = TextEditingController();
  RxBool isEmojiVisible = false.obs;
  RxString selectedColour = "".obs;
  var uuid = const Uuid();
  RxString uniqueIdentifier = "".obs;
  RxString selectedCategoryId = "".obs;
  String parentIdentifier = "";
  String parentCateGoryId = "";
  TextEditingController subCategory = TextEditingController();
  RxBool isLoadingCategories = false.obs;
  RxList<Map<String, dynamic>> bankList = <Map<String, dynamic>>[].obs;
  RxBool isLoadingBanks = false.obs;
  static const String OTHER = 'Other';
  final hasUserSelectedYear = false.obs;
  final hasUserSelectedMonth = false.obs;
  final hasUserSelectedQuarter = false.obs;
  RxInt currentYear = DateTime.now().year.obs;
  RxBool isLoading = false.obs;
  RxBool isBankExpanded = true.obs;
  RxBool isCardExpanded = true.obs;
  RxString selectedDateString = "".obs;


  @override
  void onInit() {
    super.onInit();
    getAsyncInit();

    if (!hasUserSelectedMonth.value) {
      final now = DateTime.now();
      final monthName = months[now.month - 1];
      selectedMonth.value = "$monthName ${now.year}";
      selectedDateString.value = selectedMonth.value;
      hasUserSelectedMonth.value = true;
    }
  }

  void updateYear(int year) {
    currentYear.value = year;
    selectedYear.value = year.toString();
  }

  Future<void> loadBankList() async {
    isLoadingBanks.value = true;
    try {
      List<Map<String, dynamic>> banks = await CommonService.getBankList();
      bankList.value = banks;
    } catch (e) {
      bankList.value = [];
    } finally {
      isLoadingBanks.value = false;
    }
  }

  getAsyncInit() async {
    try {
      Future.delayed(Duration.zero, () async {
        generateDropdownItems();

        selectedMonth.value =
            "${months.value[DateTime.now().month - 1]} ${DateTime.now().year}";

        int currentMonth = DateTime.now().month;

        if (currentMonth <= 3) {
          selectedQuarter.value = quarters[0];
        } else if (currentMonth <= 6) {
          selectedQuarter.value = quarters[1];
        } else if (currentMonth <= 9) {
          selectedQuarter.value = quarters[2];
        } else if (currentMonth <= 12) {
          selectedQuarter.value = quarters[3];
        } else {
          selectedQuarter.value = quarters[0];
        }

        await getCategories();
        update(); // This is also safe now
      });
    } catch (e) {
      log("Accounting Controller AysncInit====>$e");
    }
  }

  generateDropdownItems() {
    try {
      for (int year in years) {
        for (int i = 0; i < months.value.length; i++) {
          monthly.add('${months[i]} $year');
        }
      }

      final now = DateTime.now(); // Get the current date and time
      String currentYear = now.year.toString();
      final monthIndex = now
          .month; // Get the current month's index (1 for January, 12 for December)

      // Define months in each quarter
      List monthsInQuarters = [
        "Jan - Mar",
      ];
      selectedQuarter.value = monthsInQuarters[0];

      if (monthIndex > 3 || selectedYear.value.trim() != currentYear) {
        monthsInQuarters.add("Apr - Jun");
      }

      if (monthIndex > 6 || selectedYear.value.trim() != currentYear) {
        monthsInQuarters.add("Jul - Sep");
      }

      if (monthIndex > 9 || selectedYear.value.trim() != currentYear) {
        monthsInQuarters.add("Oct - Dec");
      }

      // Iterate over quarters
      quarters.clear();
      // Iterate over months in the current quarter
      monthsInQuarters.forEach((month) {
        quarters.add('$month $selectedYear');
      });
    } catch (e) {
      log("Exception in DropdownItems===>$e");
    }
  }

  getCategories({bool? quiet}) async {
    try {
      print("🔄 Fetching categories...");

      // Set loading state to true only if we don't have categories yet
      if (categories.isEmpty) {
        isLoadingCategories.value = true;
      }

      try {
        // Call the service and await data
        final data = await CommonService.categories(limit: 500, quiet: quiet);

        // print("📊 Total Categories Fetched: ${data.length}");
        // for (int i = 0; i < data.length; i++) {
        //   print("📌 Category $i: ${data[i].toJson()}");
        // }
        categories.value = data;

        expenseCategories.clear();
        subExpenseCategories.clear();
        incomeCategories.clear();
        subIncomeCategories.clear();
        accountsCategories.clear();
        subAccountsCategories.clear();
        allSubCategories.clear();
        assetCategories.clear();
        liabilitiesCategories.clear();

        for (int i = 0; i < data.length; i++) {
          final category = data[i];

          //print("🔍 Processing category: ${category.name}, Type: ${category.categoryType}, Parent: ${category.parentCategory}");
          bool isAccountCategory =
              (category.categoryType.toString().toLowerCase() != "income" &&
                      category.categoryType.toString().toLowerCase() !=
                          "expense") &&
                  category.parentCategory == null;

          //print("   → Is Account Category: $isAccountCategory");

          if (isAccountCategory) {
            // Check if it's not a transfer category
            if (category.name.toString().toLowerCase() != "transfer") {
              accountsCategories.add(category);
              // print("   ✅ Added to accountsCategories: ${category.name}");
              debugPrint("   ✅ Added to accountsCategories: ${category.name}");
            } else {
              debugPrint("   ❌ Skipped transfer category: ${category.name}");
              // print("   ❌ Skipped transfer category: ${category.name}");
            }
          }

          // Other category filtering logic
          expenseCategories.addIf(
              category.categoryType.toString().toLowerCase() == "expense" &&
                  category.parentCategory == null,
              category);

          subExpenseCategories.addIf(
              category.categoryType.toString().toLowerCase() == "expense" &&
                  category.parentCategory != null,
              category);

          incomeCategories.addIf(
              category.categoryType.toString().toLowerCase() == "income" &&
                  category.parentCategory == null,
              category);

          subIncomeCategories.addIf(
              category.categoryType.toString().toLowerCase() == "income" &&
                  category.parentCategory != null,
              category);

          subAccountsCategories.addIf(
              (category.categoryType.toString().toLowerCase() != "income" &&
                      category.categoryType.toString().toLowerCase() !=
                          "expense") &&
                  category.parentCategory != null,
              category);

          allSubCategories.addIf(category.parentCategory != null, category);

          assetCategories.addIf(
              category.categoryType.toString().toLowerCase() == "asset",
              category);

          liabilitiesCategories.addIf(
              category.categoryType.toString().toLowerCase() == "liability",
              category);
        }

        // print("🎯 Final Results:");
        // print("   - Total categories: ${categories.length}");
        // print("   - Account categories: ${accountsCategories.length}");
        // print("   - Account category names: ${accountsCategories.map((c) => c.name).toList()}");

        // Force refresh all observables
        categories.refresh();

        expenseCategories.refresh();
        subExpenseCategories.refresh();
        incomeCategories.refresh();
        subIncomeCategories.refresh();
        accountsCategories.refresh();
        subAccountsCategories.refresh();
        allSubCategories.refresh();
        assetCategories.refresh();
        liabilitiesCategories.refresh();
      } catch (e) {
        debugPrint("❌ Error fetching categories: $e");
        //   print("❌ Error fetching categories: $e");
      } finally {
        // IMPORTANT: Always set loading to false
        isLoadingCategories.value = false;
        debugPrint(
            "✅ Loading completed, isLoadingCategories: ${isLoadingCategories.value}");
        //print("✅ Loading completed, isLoadingCategories: ${isLoadingCategories.value}");
        update(); // Refresh UI
      }
    } catch (e) {
      log("Exception in Getting Categories=====>$e");
    }
  }

  getBudget({
    bool force = false,
    List<DateTime>? dates,
    String? selectedGroup,
    bool isIncludedPrevious = false,
    required AccountingDashboardController controller,
  }) async {
    try {
      if (force || budgetExpenses.isEmpty || budgetData.isEmpty) {
        budgetExpenses.clear();
        budgetData.clear();
        totalBudget.value = 0.0;
        totalBudgetSpent.value = 0.0;
        isLoading.value = true;
      } else {
        return;
      }

      final data = await CommonService.getBudgets(
        limit: 100,
        startDate: (dates != null && dates.isNotEmpty)
            ? dates[0].toString().split(" ").first
            : null,
        endDate: (dates != null && dates.length > 1)
            ? dates[1].toString().split(" ").first
            : null,
        group: selectedGroup,
      );

      // Local variables
      double tempTotalBudget = 0.0;
      double tempTotalSpent = 0.0;
      double tempTotalMonthlyBudget = 0.0;
      final List<ExpenseDataModel> tempBudgetData = [];

      for (var item in data) {
        final double budgetAmount =
            double.tryParse(item.amount.toString()) ?? 0.0;

        if (item.categoryType == "Expense" && budgetAmount > 0) {
          final expenseDataModel = ExpenseDataModel(
            categoryName: item.name,
            displayName: item.displayName,
            expenseAmount: item.amount ?? 0.0,
            totalExpenseAmount: item.totalExpenseAmount ?? 0.0,
            budgetAmount: budgetAmount,
            expensePercentage: 0.0,
            color: styleAndDecoration.hexToColor(item.color ?? "#000000"),
            date: item.createdAt.toString(),
            identifier: item.identifier.toString(),
            parentCategoryId: item.id,
            budgetId: item.budgetId,
            metadata: item.metadata,
            budgets: item.budgets,
          );
          tempBudgetData.add(expenseDataModel);

          tempTotalSpent += (item.amount ?? 0.0);

          if (controller.expenseReport != null) {
            tempTotalMonthlyBudget += item.totalExpenseAmount;
            /*  (controller.expenseReport[item.identifier] ?? 0) */;
          }
        }

        tempTotalBudget += budgetAmount;
      }

      // Update observables only once
      budgetExpenses.value = data;
      budgetData.value = tempBudgetData;
      totalBudget.value = tempTotalBudget;
      totalBudgetSpent.value = tempTotalSpent;
      controller.totalMonthlyBudget.value = tempTotalMonthlyBudget;
      controller.totalMonthlyBudget.refresh();

      isLoading.value = false;
      update();
    } catch (e) {
      log("Exception in Getting Budget======>$e");
    }
  }

  Future<List<DateTime>> getSelectedGroupWiseDate() async {
    try {
      if (selectedGroup.value.toLowerCase() == "monthly") {
        final startMonth = selectedMonth.value.split(" ").first;
        final startYear = int.parse(selectedMonth.value.split(" ").last);
        dynamic formattedMonth;
        for (int i = 0; i < months.length; i++) {
          if (months[i].toString().toLowerCase() == startMonth.toLowerCase()) {
            formattedMonth = i + 1;
            update();
          }
        }
        DateTime startDate = DateTime(startYear, formattedMonth, 1);
        DateTime endDate = DateTime(startYear, formattedMonth,
            getDaysInMonth(startYear, formattedMonth));
        dateRange.value = [startDate, endDate];
        return [startDate, endDate];
      }
      if (selectedGroup.value.toLowerCase() == "quarterly") {
        final startMonth = selectedQuarter.value.split(" ").first;
        final endMonth = selectedQuarter.value.split("-").last.split(" ")[1];
        final year = int.parse(selectedYear.trim());
        dynamic formattedStartMonth;
        dynamic formattedEndMonth;
        int daysOfMonth = 0;
        for (int i = 0; i < months.length; i++) {
          if (months[i].toString().toLowerCase().substring(0, 3) ==
              startMonth.toLowerCase()) {
            formattedStartMonth = i + 1;
            update();
          }
          if (months[i].toString().toLowerCase().substring(0, 3) ==
              endMonth.toLowerCase()) {
            formattedEndMonth = i + 1;
            daysOfMonth = getDaysInMonth(year, formattedEndMonth);
            update();
          }
        }
        DateTime startDate = DateTime(year, formattedStartMonth, 1);
        DateTime endDate = DateTime(year, formattedEndMonth, daysOfMonth);
        dateRange.value = [startDate, endDate];
        return [startDate, endDate];
      }
      if (selectedGroup.value.toLowerCase() == "yearly") {
        final year = int.parse(selectedYear.value);
        DateTime startDate = DateTime(year, DateTime.january, 01);
        DateTime endDate = DateTime(year, DateTime.december, 31);
        dateRange.value = [startDate, endDate];
        print("DATERANGE VALUE ${dateRange.value}");
        return [startDate, endDate];
      }
      if (selectedGroup.value.toLowerCase() == "weekly") {
        final now = DateTime.now();
        final monday = now.subtract(Duration(days: now.weekday - 1));
        final sunday = monday.add(Duration(days: 6));

        return [monday, sunday];
      } else {
        return [];
      }
    } catch (e) {
      log("Exception in getting GroupWise Date====>$e");
    }
    return [];
  }

  int getDaysInMonth(int year, int month) {
    try {
      if (month == DateTime.february) {
        final bool isLeapYear =
            (year % 4 == 0) && (year % 100 != 0) || (year % 400 == 0);
        return isLeapYear ? 29 : 28;
      }
      List<int> daysInMonth = <int>[
        31,
        -1,
        31,
        30,
        31,
        30,
        31,
        31,
        30,
        31,
        30,
        31,
      ];
      return daysInMonth[month - 1];
    } catch (e) {
      log("Exception in getting days of Month====>$e");
    }
    return 0;
  }

  addCategory(String categoryType) async {
    try {
      await getUUId();
      Map<String, dynamic> data = {
        "data": {
          "categoryType": categoryType,
          "color": selectedColour.value,
          "identifier": uniqueIdentifier.value,
          "name": categoryName.text
        }
      };
      categoryName.clear();

      print("Fsfhifdashjd $data");
      final isSuccess = await CommonService.addCategories(data: data);
      locator<UserTracing>().trace(ScreensTracing.backButton,
          ScreensTracing.backButton, ScreensTracing.backButton);
      Get.back();
      // if (isSuccess) {
      //   Get.back();
      // }}
    } catch (e) {
      log("Exception in adding categories===>$e");
    }
  }

  addSubCategory(String categoryType) async {
    try {
      await getUUId();

      Map<String, dynamic> data = {
        "data": {
          "parentCategory": parentCateGoryId,
          "categoryType": categoryType,
          "identifier": uniqueIdentifier.value,
          "name": subCategory.text,
          "parentCategoryIdentifier": parentIdentifier
        }
      };

      categoryName.clear();
      subCategory.clear();

      Get.back();
      final isSuccess = await CommonService.addCategories(data: data);
      if (isSuccess) {
        locator<UserTracing>().trace(ScreensTracing.backButton,
            ScreensTracing.backButton, ScreensTracing.backButton);
        Get.back();
      }
    } catch (e) {
      log("Exception in adding sub category===>$e");
    }
  }

  deleteCategory(int index, String categoryType) async {
    try {
      if (categoryType.toLowerCase() == "expense") {
        final isSuccess = await CommonService.deleteCategories(
            id: expenseCategories[index].id ?? "");
        if (isSuccess) {
          expenseCategories.removeAt(index);
          expenseCategories.refresh();
        }
      } else {
        final isSuccess = await CommonService.deleteCategories(
            id: incomeCategories[index].rowId ?? "");
        if (isSuccess) {
          incomeCategories.removeAt(index);
          incomeCategories.refresh();
        }
      }
    } catch (e) {
      log("Exception in deleting category====>$e");
    }
  }

  updateCategory(String categoryType) async {
    try {
      Map<String, dynamic> data = {
        "data": {
          "categoryType": categoryType,
          "color": selectedColour.value,
          "name": categoryName.text,
        }
      };

      categoryName.clear();

      final isSuccess = await CommonService.updateCategories(
          data: data, id: selectedCategoryId.value);
      // if (isSuccess) {
      //   Get.back();
      // }}
    } catch (e) {
      log("Exception in updateCategory===>$e");
    }
  }

  getUUId() {
    uniqueIdentifier.value = uuid.v4();
  }
}
