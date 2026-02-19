import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/attachment/attachment_model.dart';
import '../../../data/models/sms_model/suspense_model.dart';
import '../../../data/models/transaction/calender_model.dart';
import '../../../data/models/transaction/transaction_list_model.dart';
import '../../../data/services/common_service.dart';
import '../../../data/services/transaction_service.dart';
import '../../../data/services/wallet_service.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/amount_util.dart';
import '../../../utils/common_widgets/loader.dart';
import '../../../utils/common_widgets/style_decoration.dart';
import '../../../utils/storage/prefs_key.dart';
import 'accounting_controller.dart';
import 'accounting_dash_board_controller.dart';
import 'add_entries_controller.dart';

class NewTransactionController extends GetxController {
  RxBool isLoading = false.obs;
  RxList<dynamic> transactionReport = [].obs;
  RxList<dynamic> incomeTransactionReport = [].obs;
  RxList<dynamic> expenseTransactionReport = [].obs;

  RxList<dynamic> suspenseReport = [].obs;
  RxList<dynamic> subCategoryReport = [].obs;
  RxList<dynamic> categoryWiseReport = [].obs;

  RxList<dynamic> searchedTransactionReport = [].obs;
  RxMap<String, List<String>> filter = {'categoryIdentifiers': <String>[]}.obs;
  RxString selectedTransactionValue = "".tr.obs;
  RxString tempSelectedTransactionValue = "".tr.obs;

  String timeOrderConfig = "";
  RxInt selectedTabValue = 0.obs;
  Map<String, dynamic> transactionSettingConfig = {};
  bool isShowCalenderFirst = false;
  bool isSubCategoryOff = false;
  List<String> transactions = [
    "income",
    "expense",
  ];
  RxList<SuspenseData> suspenseData = <SuspenseData>[].obs;
  RxList<CalendarEvent> allEventsForCalender = <CalendarEvent>[].obs;
  final RxString lastSyncedMonthYear = ''.obs;
  TextEditingController budgetAmount = TextEditingController();
  RxBool hasBudget = false.obs;
  RxString parentCategoryColor = "".obs;
  TextEditingController category = TextEditingController();
  double selectedCategoryBudget = 0.0;
  double selectedSubCategoryBudget = 0.0;
  RxString selectedDatetime = "".obs;
  RxList<TransactionModel> txns = <TransactionModel>[].obs;
  RxBool isFilterApplied = false.obs;
  RxBool isCashSelected = false.obs;
  RxList<String> categoryIdentifiers = <String>[].obs;
  RxList<String> suspenseIdentifiers = <String>[].obs;
  RxList<String> statsIdentifiers = <String>[].obs;
  RxList<String> summaryIdentifiers = <String>[].obs;

  RxList<String> productIds = <String>[].obs;
  RxString cashIdentifier = "".obs;
  RxString searchText = "".obs;
  RxDouble categoryAmount = 0.0.obs;
  RxBool isPeriodSelected = false.obs;
  RxBool suspenseLoading = false.obs;
  RxBool categoryLoading = false.obs;
  RxList<Map<String, dynamic>> selectedFilters = <Map<String, dynamic>>[].obs;
  RxList<Map<String, dynamic>> tempSelectedFilters =
      <Map<String, dynamic>>[].obs;
  RxBool transactionBookMarked = false.obs;
  RxBool transactionFlagged = false.obs;
  RxBool incomeLoading = false.obs;
  RxBool expenseLoading = false.obs;
  var expandedGroups = <String, bool>{}.obs;
  var incomeExpandedGroups = <String, bool>{}.obs;
  var expenseExpandedGroups = <String, bool>{}.obs;
  var suspenseExpandedGroups = <String, bool>{}.obs;
  var categoryExpandedGroups = <String, bool>{}.obs;
  var groupedTabs = <Map<String, dynamic>>[].obs;
  RxInt tabIndex = 0.obs;
  RxString categoryTxnTypeId = "".obs;
  RxList<DateTime> categoryDates = <DateTime>[].obs;
  RxBool isCategoryTransactionExpanded = true.obs;
  RxBool isBookmarkSelected = false.obs;
  RxBool isFlagSelected = false.obs;
  RxString timeOrder = "".obs;

  getSettingsConfig() {
    try {
      final tempSetting = box.read(PrefsKey.settings);
      if (tempSetting.containsKey("otherSettings")) {
        timeOrderConfig = tempSetting['otherSettings']['timeInput'];
        timeOrder.value = timeOrderConfig;
        transactionSettingConfig = {
          "isAutoComplete":
              tempSetting['otherSettings']['autocomplete'] == "off"
                  ? false
                  : true,
          // "isShowSuspenseButton":
          //     tempSetting['otherSettings']['suspenseButton'] == "off"
          //         ? false
          //         : true,
        };
      }
      if (tempSetting.containsKey("calendarSettings")) {
        if (tempSetting['calendarSettings']['screenStart'] == "Calendar") {
          isShowCalenderFirst = true;
          selectedTabValue.value = 2;
        } else {
          isShowCalenderFirst = false;
          selectedTabValue.value = 0;
        }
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
      log("Exception in settings config transaction controller=====>$e");
    }
  }

  getTransactionReport(dates,
      {required AccountingController accountingController,
      bool isSearchScreen = false,
      bool isStats = false,
      bool force = false}) async {
    try {
      if (force) {
        isLoading.value = true;
        transactionReport.value = [];
      }

      searchedTransactionReport.value = [];
      transactionReport.value = await WalletService.getReport(
          group: accountingController.selectedGroup.value,
          searchText: searchText.value,
          endDate: dates.last.toString().split(" ").first,
          startDate: dates.first.toString().split(" ").first,
          isCredit: selectedTransactionValue.value.toLowerCase() == "income"
              ? true
              : selectedTransactionValue.value.toLowerCase() == "expense"
                  ? false
                  : null,
          transactionType:
              selectedTransactionValue.value.toLowerCase() == "transfer"
                  ? [
                      "TRANSFER",
                      "TRANSFERIN",
                      "TRANSFEROUT",
                    ]
                  : categoryIdentifiers,
          orderBy: timeOrderConfig,
          bookmark: transactionBookMarked.value,
          flag: transactionFlagged.value,
          productId: productIds);
      transactionReport.refresh();
      suspenseReport.refresh();
      searchedTransactionReport.refresh();
      isLoading.value = false;
      update();
    } catch (e) {
      log("Exception in getting transaction report=====$e");
    }
  }

  getIncomeTransactionReport(dates,
      {required AccountingController accountingController,
      bool force = false}) async {
    try {
      if (force) {
        incomeLoading.value = true;
        incomeTransactionReport.value = [];
      }

      incomeTransactionReport.value = await WalletService.getReport(
          group: accountingController.selectedGroup.value,
          searchText: searchText.value,
          endDate: dates.last.toString().split(" ").first,
          startDate: dates.first.toString().split(" ").first,
          isCredit: true,
          transactionType: [],
          orderBy: timeOrderConfig,
          bookmark: false,
          flag: false,
          productId: productIds);
      incomeTransactionReport.refresh();

      incomeLoading.value = false;
      update();
    } catch (e) {
      log("Exception in getting transaction report=====$e");
    }
  }

  getExpenseTransactionReport(dates,
      {required AccountingController accountingController,
      bool force = false}) async {
    try {
      if (force) {
        expenseLoading.value = true;
        expenseTransactionReport.value = [];
      }

      expenseTransactionReport.value = await WalletService.getReport(
          group: accountingController.selectedGroup.value,
          searchText: searchText.value,
          endDate: dates.last.toString().split(" ").first,
          startDate: dates.first.toString().split(" ").first,
          isCredit: false,
          transactionType: [],
          orderBy: timeOrderConfig,
          bookmark: false,
          flag: false,
          productId: productIds);
      expenseTransactionReport.refresh();

      expenseLoading.value = false;
      update();
    } catch (e) {
      log("Exception in getting transaction report=====$e");
    }
  }

  getCategoryWiseTransactionReport(dates,
      {required AccountingController accountingController,
      bool isSearchScreen = false,
      bool isStats = false,
      bool force = false}) async {
    try {
      if (force) {
        categoryLoading.value = true;
        categoryWiseReport.value = [];
      }

      searchedTransactionReport.value = [];
      categoryWiseReport.value = await WalletService.getReport(
          group: accountingController.selectedGroup.value,
          searchText: searchText.value,
          endDate: dates[0].toString().split(" ").first,
          startDate: dates[1].toString().split(" ").first,
          isCredit: null,
          transactionType:
              selectedTransactionValue.value.toLowerCase() == "transfer"
                  ? [
                      "TRANSFER",
                      "TRANSFERIN",
                      "TRANSFEROUT",
                    ]
                  : summaryIdentifiers,
          orderBy: timeOrderConfig,
          bookmark: false,
          flag: false,
          productId: productIds);
      categoryWiseReport.refresh();
      categoryLoading.value = false;

      update();
    } catch (e) {
      log("Exception in getting transaction report=====$e");
    }
  }

  getSubCategoryTransactionReport(dates,
      {required AccountingController accountingController,
      bool isSearchScreen = false,
      bool force = false}) async {
    try {
      if (force) {
        subCategoryReport.value = [];
      }

      searchedTransactionReport.value = [];
      subCategoryReport.value = await WalletService.getReport(
          group: accountingController.selectedGroup.value,
          searchText: searchText.value,
          endDate: dates.last.toString().split(" ").first,
          startDate: dates.first.toString().split(" ").first,
          isCredit: null,
          transactionType:
              selectedTransactionValue.value.toLowerCase() == "transfer"
                  ? [
                      "TRANSFER",
                      "TRANSFERIN",
                      "TRANSFEROUT",
                    ]
                  : statsIdentifiers,
          orderBy: timeOrderConfig,
          bookmark: false,
          flag: false,
          productId: []);
      subCategoryReport.refresh();

      isLoading.value = false;
      update();
    } catch (e) {
      log("Exception in getting transaction report=====$e");
    }
  }

  getSuspenseTransactionReport(dates,
      {required AccountingController accountingController,
      bool force = false}) async {
    try {
      if (force) {
        suspenseLoading.value = true;
        suspenseReport.value = [];
      }

      suspenseIdentifiers.clear();
      final incomeSuspense = accountingController.incomeCategories
          .firstWhereOrNull((acc) {
            final name = acc.name?.toString().trim().toLowerCase() ?? "";
            final displayName = acc.displayName?.toString().trim().toLowerCase() ?? "";
            return name == "suspense" || displayName == "suspense";
          });
      if (incomeSuspense != null && incomeSuspense.identifier != null) {
        suspenseIdentifiers.add(incomeSuspense.identifier.toString());
      } else {
      }
      final expenseSuspense = accountingController.expenseCategories
          .firstWhereOrNull((acc) {
            final name = acc.name?.toString().trim().toLowerCase() ?? "";
            final displayName = acc.displayName?.toString().trim().toLowerCase() ?? "";
            return name == "suspense" || displayName == "suspense";
          });
      if (expenseSuspense != null && expenseSuspense.identifier != null) {
        suspenseIdentifiers.add(expenseSuspense.identifier.toString());
      } else {
      }

      suspenseIdentifiers.refresh();

      suspenseReport.value = await WalletService.getReport(
          group: accountingController.selectedGroup.value,
          searchText: searchText.value,
          endDate: dates.last.toString().split(" ").first,
          startDate: dates.first.toString().split(" ").first,
          isCredit: selectedTransactionValue.value.toLowerCase() == "income"
              ? true
              : selectedTransactionValue.value.toLowerCase() == "expense"
                  ? false
                  : null,
          transactionType:
              selectedTransactionValue.value.toLowerCase() == "transfer"
                  ? [
                      "TRANSFER",
                      "TRANSFERIN",
                      "TRANSFEROUT",
                    ]
                  : suspenseIdentifiers,
          orderBy: timeOrderConfig,
          bookmark: false,
          flag: false,
          productId: productIds);

      List transactionReportList = suspenseReport.value;
      suspenseReport.value = transactionReportList;
      suspenseReport.refresh();
      suspenseLoading.value = false;
      update();
    } catch (e) {
      log("Exception in getting suspense transaction report=====$e");
      suspenseLoading.value = false;
      suspenseReport.value = [];
      suspenseReport.refresh();
    }
  }

  bool isTransactionBookMarked(dynamic transaction) {
    if (transaction is Map &&
        transaction.containsKey("metadata") &&
        transaction["metadata"] is Map) {
      final metadata = transaction["metadata"] as Map;
      return metadata["bookmark"] == true;
    }
    return false;
  }

  bool isTransactionFlagged(dynamic transaction) {
    if (transaction is Map &&
        transaction.containsKey("metadata") &&
        transaction["metadata"] is Map) {
      final metadata = transaction["metadata"] as Map;
      return metadata["flag"] == true;
    }
    return false;
  }

  String getTransactionDocumentUrl(dynamic transaction) {
    try {
      return transaction.containsKey("metadata")
          ? transaction["metadata"] != null
              ? transaction['metadata'].containsKey("image") &&
                      transaction['metadata']['image'] != ""
                  ? transaction['metadata']['image'].length > 0
                      ? transaction['metadata']['image'][0] != null
                          ? transaction['metadata']['image'][0]["downloadUrl"]
                          : ""
                      : ""
                  : ""
              : ""
          : "";
    } catch (e) {
      log("Exception in getting transaction document url===>$e");
    }
    return "";
  }

  String getTransactionDocumentName(dynamic transaction) {
    try {
      return transaction.containsKey("metadata")
          ? transaction["metadata"] != null
              ? transaction['metadata'].containsKey("image") &&
                      transaction['metadata']['image'] != ""
                  ? transaction['metadata']['image'].length > 0
                      ? transaction['metadata']['image'][0] != null
                          ? transaction['metadata']['image'][0]["name"]
                          : ""
                      : ""
                  : ""
              : ""
          : "";
    } catch (e) {
      log("Exception in getting transaction document name=====$e");
    }
    return "";
  }

  Future<bool> updateTransactionMetadataFlag({
    required dynamic metaData,
    required List<DateTime> dates,
    required String id,
    bool flag = false,
    bool bookmark = false,
    required AccountingController accountingController,
    required AddEntriesController addEntriesController,
    String note = "",
    String description = "",
    bool isTransactionCategoryView = false,
    String? transactionView,
  }) async {
    try {
      List<dynamic> imageList = [];
      bool currentBookmark = false, currentFlag = false;
      String source = "";
      String currentNote = "", currentDescription = "";

      // Preserve existing images from metaData
      if (metaData != null && metaData["image"] != null) {
        var metaImage = metaData["image"];

        // Handle -- list
        if (metaImage is List && metaImage.isNotEmpty) {
          imageList = metaImage;
        }
        // Handle --single object
        else if (metaImage is Map && metaImage.isNotEmpty) {
          imageList = [metaImage];
        }
        // Handle -- AttachmentModel
        else if (metaImage is AttachmentModel) {
          imageList = [metaImage.toJson()];
        }
      }

      if (metaData != null) {
        if (metaData["bookmark"] != null) {
          currentBookmark = metaData["bookmark"];
        }
        if (metaData["flag"] != null) {
          currentFlag = metaData["flag"];
        }
        if (metaData["source"] != null) {
          source = metaData["source"];
        }
      }
      note = note.isNotEmpty ? currentNote : note;
      description = description.isNotEmpty ? currentDescription : description;

      var payload = {
        "id": id,
        "data": {
          "metadata": {
            "image": imageList,
            "bookmark": bookmark,
            "flag": flag,
            "source": source
          },
          "remark": note,
          "description": description,
        },
      };

      bool isSuccess = await TransactionService.updateTransactionMetadata(
        payload: payload,
      );
      if (isSuccess) {
        Get.back(result: {"isRefresh": true});
        if (transactionView == "categoryView") {
          try {
            // Fetch the category-wise report
            // await getCategoryWiseTransactionReport(
            //   categoryDates,
            //   accountingController: accountingController,
            //   force: true,
            // );

            updateTransactionReportMetadata(
                lists: categoryWiseReport,
                imageList: imageList,
                id: id,
                bookmark: bookmark,
                flag: flag,
                source: source);

            if (categoryWiseReport.isNotEmpty) {
              final allTxns = <dynamic>[];

              for (final group in categoryWiseReport) {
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
                categoryTxnTypeId.value =
                    txn['transactionTypeIdentifier']?.toString() ?? "";
                if (categoryTxnTypeId.value.isNotEmpty) {
                  (groupedTransactions[categoryTxnTypeId.value] ??= [])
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
                final matchedCategory =
                    accountingController.categories.firstWhereOrNull(
                  (cat) => cat.identifier == type,
                );

                tabs.add({
                  "type": matchedCategory?.displayName ??
                      type, // fallback in case not found
                  "transactions": txns,
                });
              });

              groupedTabs.assignAll(tabs);

              double total = 0.0;
              for (final txn in allTxns) {
                total += double.tryParse(txn['amount'].toString()) ?? 0.0;
              }
              categoryAmount.value = total;
              categoryAmount.refresh();
            }
          } catch (e) {}
        }

        updateTransactionReportMetadata(
            lists: transactionReport,
            imageList: imageList,
            id: id,
            bookmark: bookmark,
            flag: flag,
            source: source);

        updateTransactionReportMetadata(
            lists: expenseTransactionReport,
            imageList: imageList,
            id: id,
            bookmark: bookmark,
            flag: flag,
            source: source);

        updateTransactionReportMetadata(
            lists: incomeTransactionReport,
            imageList: imageList,
            id: id,
            bookmark: bookmark,
            flag: flag,
            source: source);

        updateTransactionReportMetadata(
            lists: suspenseReport,
            imageList: imageList,
            id: id,
            bookmark: bookmark,
            flag: flag,
            source: source);

        return isSuccess;
      } else {
        debugPrint('Something went wrong');
        return false;
      }
    } catch (e) {
      log("Exception in adding trasaction meta flag===>$e");
    }
    return false;
  }

  updateTransactionReportMetadata(
      {required RxList<dynamic> lists,
      required List<dynamic> imageList,
      required String id,
      required bool bookmark,
      required bool flag,
      required String source}) async {
    int outerIndex = -1;
    int innerIndex = -1;

    for (int i = 0; i < lists.length; i++) {
      final dateGroup = lists[i];
      final txns = dateGroup['transactions'] as List;

      final index = txns.indexWhere((txn) => txn['id'] == id);
      if (index != -1) {
        outerIndex = i;
        innerIndex = index;
        break;
      }
    }

    if (outerIndex != -1 && innerIndex != -1) {
      final selectedTxn = Map<String, dynamic>.from(
          lists[outerIndex]['transactions'][innerIndex]);

      selectedTxn['metadata'] = {
        "image": imageList,
        "bookmark": bookmark,
        "flag": flag,
        "source": source,
      };

      final txns =
          List<Map<String, dynamic>>.from(lists[outerIndex]['transactions']);
      txns[innerIndex] = selectedTxn;

      lists[outerIndex] = {
        ...lists[outerIndex],
        "transactions": txns,
      };

      lists.refresh();
    }
  }

  // updateExpenseTransactionReportMetadata(
  //     {required List<dynamic> imageList,
  //     required String id,
  //     required bool bookmark,
  //     required bool flag,
  //     required String source}) async {
  //   int outerIndex = -1;
  //   int innerIndex = -1;

  //   for (int i = 0; i < expenseTransactionReport.length; i++) {
  //     final dateGroup = expenseTransactionReport[i];
  //     final txns = dateGroup['transactions'] as List;

  //     final index = txns.indexWhere((txn) => txn['id'] == id);
  //     if (index != -1) {
  //       outerIndex = i;
  //       innerIndex = index;
  //       break;
  //     }
  //   }

  //   if (outerIndex != -1 && innerIndex != -1) {
  //     final selectedTxn = Map<String, dynamic>.from(
  //         expenseTransactionReport[outerIndex]['transactions'][innerIndex]);

  //     selectedTxn['metadata'] = {
  //       "image": imageList,
  //       "bookmark": bookmark,
  //       "flag": flag,
  //       "source": source,
  //     };

  //     final txns = List<Map<String, dynamic>>.from(
  //         expenseTransactionReport[outerIndex]['transactions']);
  //     txns[innerIndex] = selectedTxn;

  //     expenseTransactionReport[outerIndex] = {
  //       ...expenseTransactionReport[outerIndex],
  //       "transactions": txns,
  //     };

  //     expenseTransactionReport.refresh();
  //   }
  // }

  Future<bool> deleteTransaction({
    required String id,
    required bool isSuspense,
  }) async {
    try {
      bool isSuccess = false;
      Map<String, dynamic> query = {
        "id": id,
        "includeRelated": true,
        "isSuspense": isSuspense,
      };
      final data = await TransactionService.deleteTransaction(
          payload: query, isDeleting: true);
      isSuccess = data;
      update();
      return isSuccess;
    } catch (e) {
      log("Exception in deleting transaction===>$e");
    }
    return false;
  }

  getSuspenseEntries() async {
    try {
      Map<String, dynamic> suspenseQueries = {
        "orderBy": "createdAt_DESC",
        "limit": 100,
      };
      List<SuspenseData> susEntries =
          await TransactionService.getSuspenseEntries(payload: suspenseQueries);
      susEntries = susEntries.where((s) => s.amount != 0).toList();
      suspenseData.value = susEntries;
    } catch (e) {
      log("Exception in getting suspense entries===>$e");
    }
  }

  getWalletReportForCalender(List<DateTime> dates) async {
    try {
      allEventsForCalender.clear();
      List<DateTime> dateRanges = dates;
      final data = await WalletService.getStatistics(
        endDate: dateRanges[1].toString().split(" ").first,
        group: "daily",
        startDate: dateRanges[0].toString().split(" ").first,
        isIncludedPrevious: false,
      );

      for (int i = 0; i < data.length; i++) {
        double expenseAmount = double.parse(
          (data[i]["groupedDebitAmounts"]['Expense'] ?? 0.0).toString(),
        );
        double incomeAmount = double.parse(
          (data[i]["groupedCreditAmounts"]['Income'] ?? 0.0).toString(),
        );
        double transferAmount = double.parse(
          (data[i]["groupedDebitAmounts"]['TRANSFER'] ?? 0.0).toString(),
        );

        if (expenseAmount != 0.0) {
          CalendarEvent calendarEvent = CalendarEvent(
            eventName: formatAmount(expenseAmount),
            eventDate: DateTime.parse(data[i]["date"]),
            eventBackgroundColor: colors.transparent,
            eventTextStyle: styleAndDecoration.inputFieldTextStyle.copyWith(
              fontSize: 8.0,
              fontWeight: FontWeight.w400,
              color: colors.redFont,
            ),
          );
          allEventsForCalender.add(calendarEvent);
        }

        if (incomeAmount != 0.0) {
          CalendarEvent incomeCalendarEvent = CalendarEvent(
            eventName: formatAmount(incomeAmount),
            eventDate: DateTime.parse(data[i]["date"]),
            eventBackgroundColor: colors.transparent,
            eventTextStyle: styleAndDecoration.inputFieldTextStyle.copyWith(
              fontSize: 8.0,
              fontWeight: FontWeight.w400,
              color: colors.greenFont,
            ),
          );
          allEventsForCalender.add(incomeCalendarEvent);
        }

        if (transferAmount != 0.0) {
          CalendarEvent transferCalendarEvent = CalendarEvent(
            eventName: formatAmount(transferAmount),
            eventDate: DateTime.parse(data[i]["date"]),
            eventBackgroundColor: colors.transparent,
            eventTextStyle: styleAndDecoration.inputFieldTextStyle.copyWith(
              fontSize: 8.0,
              fontWeight: FontWeight.w400,
              color: colors.black,
            ),
          );
          allEventsForCalender.add(transferCalendarEvent);
        }
      }
      allEventsForCalender.refresh();
    } catch (e) {
      log("Exception in getting wallet report for calendar====>$e");
    }
  }

  updateBudget(
      {required String budgetId,
      required String alertFrequency,
      required String timeFrame,
      bool isRecurring = false,
      bool isLinked = false,
      required List<DateTime> dates,
      required String selectedGroup,
      required AddEntriesController addEntriesController,
      required AccountingController accountingController,
      required AccountingDashboardController
          accountingDashboardController}) async {
    try {
      var data = {
        "id": budgetId,
        "data": {
          "amount": budgetAmount.text,
          "identifier":
              addEntriesController.selectedSubCategoryIdentifier.value.isEmpty
                  ? addEntriesController.selectedCategoryIdentifier.value
                  : addEntriesController.selectedSubCategoryIdentifier.value,
          "metadata": {"alertFrequency": alertFrequency},
          "timeFrame": timeFrame,
          "isRecurBudget": isRecurring,
          "isLinkedBudget": isLinked,
        },
      };
      bool isSuccess = await CommonService.updateExpenseBudget(
        payLoad: data,
        budgetId: budgetId,
      );
      if (isSuccess) {
        Get.back(result: true);
        await accountingController.getBudget(
            dates: dates,
            selectedGroup: selectedGroup,
            controller: accountingDashboardController);
      }
    } catch (e) {
      log("Exception in updating budget===>$e");
    }
  }

  addMultiBudget({
    required String timeFrame,
    bool isRecurring = false,
    bool isLinked = false,
    required AddEntriesController addEntriesController,
    required AccountingController accountingController,
    required AccountingDashboardController dashboardController,
  }) async {
    try {
      dynamic payload;
      var data = {
        "data": [
          {
            "identifier":
                addEntriesController.selectedSubCategoryIdentifier.value,
            "amount": budgetAmount.text,
            "timeFrame": timeFrame,
            "metadata": {
              "isRecurring": isRecurring,
              "isLinked": isLinked,
              "timeFrame": timeFrame,
            },
          },
          {
            "identifier": addEntriesController.selectedCategoryIdentifier.value,
            "amount": budgetAmount.text,
            "color": "#$parentCategoryColor",
            "timeFrame": timeFrame,
            "metadata": {
              "isRecurring": isRecurring,
              "isLinked": isLinked,
              "timeFrame": timeFrame,
            },
          },
        ],
      };

      bool isSuccess = await CommonService.addMultipleBudget(payLoad: data);
      if (isSuccess) {
        Get.back(result: {"isRefresh": true});
        addEntriesController.selectedSubCategoryIdentifier.value = "";
        addEntriesController.selectedCategoryIdentifier.value = "";
        category.clear();
        budgetAmount.clear();
        await accountingController.getBudget(controller: dashboardController);
      }
    } catch (e) {
      log("Exception adding multiple budget====>$e");
    }
  }

  Future<bool> addBudget(
    String alertFrequency, {
    required String timeFrame,
    bool isRecurring = false,
    bool isLinked = false,
    required List<DateTime> dates,
    required String selectedGroup,
    required AddEntriesController addEntriesController,
    required AccountingController accountingController,
    required AccountingDashboardController dashboardController,
  }) async {
    try {
      customLoader.showLoader();
      dynamic payload;

      if (addEntriesController.selectedSubCategoryIdentifier.value.isEmpty) {
        payload = {
          "data": {
            "amount": budgetAmount.text,
            "color": "#${parentCategoryColor.value}",
            "identifier": addEntriesController.selectedCategoryIdentifier.value,
            "metadata": {"alertFrequency": alertFrequency},
            "timeFrame": timeFrame,
            "isRecurBudget": isRecurring,
            "isLinkedBudget": isLinked,
          },
        };
      } else {
        payload = {
          "data": {
            "amount": budgetAmount.text,
            "identifier":
                addEntriesController.selectedSubCategoryIdentifier.value,
            "metadata": {"alertFrequency": alertFrequency},
            "timeFrame": timeFrame,
            "isRecurBudget": isRecurring,
            "isLinkedBudget": isLinked,
          },
        };
      }

      bool isSuccess = await CommonService.addBudget(payLoad: payload);
      if (isSuccess) {
        addEntriesController.selectedSubCategoryIdentifier.value = "";
        addEntriesController.selectedCategoryIdentifier.value = "";
        category.clear();
        budgetAmount.clear();
        await accountingController.getBudget(
          dates: dates,
          selectedGroup: selectedGroup,
          controller: dashboardController,
        );

        await dashboardController.getWalletReport(dates, selectedGroup,
            accountingController: accountingController, force: true);

        Get.back(result: {"isRefresh": true});
        update();
        customLoader.stopLoader();
        return true;
      } else {
        customLoader.stopLoader();
        return false;
      }
    } catch (e) {
      log("Exception in adding budget====>$e");
    }
    return false;
  }

  fetchBudgetDetails({
    required String budgetId,
    required Function(dynamic) onSuccess,
    required Function() onError,
  }) async {
    try {
      final budgetDetails = await CommonService.getBudgetDetails(
        budgetId: budgetId,
      );

      if (budgetDetails != null) {
        onSuccess(budgetDetails);
      } else {
        onError();
      }
    } catch (e) {}
  }

  Future<bool> deleteBudget(
      {required String budgetId,
      required List<DateTime> dates,
      required String selectedGroup,
      required AddEntriesController addEntriesController,
      required AccountingController accountingController}) async {
    try {
      bool isSuccess = await CommonService.deleteExpenseBudget(
        budgetId: budgetId,
      );

      if (isSuccess) {
        Get.back(result: true);
        addEntriesController.selectedSubCategoryIdentifier.value = "";
        addEntriesController.selectedCategoryIdentifier.value = "";
        category.clear();
        budgetAmount.clear();

        return true;
      } else {
        return false;
      }
    } catch (e) {
      log("Exception in dleteing budget=====$e");
    }
    return false;
  }

  selectDateTime({required BuildContext context}) async {
    try {
      DateTime currentDateTime = selectedDatetime.value.isNotEmpty
          ? DateTime.parse(selectedDatetime.value)
          : DateTime.now();

      final date = await showDatePicker(
        context: context,
        initialDate: currentDateTime,
        firstDate: DateTime(2025),
        lastDate: DateTime(2100),
      );
      if (date == null) {
        Navigator.canPop(context);
        return;
      }

      final now = DateTime.now();
      DateTime finalDatetime = DateTime(
        date.year,
        date.month,
        date.day,
        now.hour,
        now.minute,
        now.second,
      );

      selectedDatetime.value = finalDatetime.toIso8601String();
    } catch (e) {
      log("Exception in selecting Date===>$e");
    }
  }

  getDeletedTransactions(dates,
      {required AccountingController accountingController}) async {
    try {
      var userId = box.read(PrefsKey.user);
      print("user ki iddd==>${userId}");

      List<String> expenseIdentifiers = [];
      List<String> incomeIdentifiers = [];

      accountingController.expenseCategories.forEach((cat) {
        expenseIdentifiers.add(cat.identifier ?? "");
      });
      accountingController.incomeCategories.forEach((cat) {
        incomeIdentifiers.add(cat.identifier ?? "");
      });

      accountingController.subExpenseCategories.forEach((cat) {
        expenseIdentifiers.add(cat.identifier ?? "");
      });
      accountingController.subIncomeCategories.forEach((cat) {
        incomeIdentifiers.add(cat.identifier ?? "");
      });

      List<String> transactionTypes = [
        ...expenseIdentifiers,
        ...incomeIdentifiers,
      ];
      var temp = [];
      transactionTypes.forEach((element) {
        temp.add([element]);
      });

      var filter = {
        'PartnerId': userId,
        'Currency': "INR",
        'isActive': "false",
        // 'suspense': "true",
        // 'Limit': 100,
        'CreatedAtRange': [
          dates.first.toString().split(" ").first,
          dates.last.toString().split(" ").first,
        ],
        'TransactionTypes': temp,
      };
      txns.value = await WalletService.getTransaction(
        filter: filter,
        suspense: "true",
        limit: 100,
      );
      txns.refresh();
    } catch (e) {
      log("Exceptions in getting deleted transactions===>${e}");
    }
  }
}
