import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/accounting_dash_board_controller.dart';
import 'package:uuid/uuid.dart';

import '../../../../di/di.dart';
import '../../../../generated/locales.g.dart';
import '../../../core/constants/tenant_id.dart';
import '../../../core/network/api_service.dart';
import '../../../data/models/attachment/attachment_credentials_model.dart';
import '../../../data/models/attachment/attachment_model.dart';
import '../../../data/models/users/user_model.dart';
import '../../../data/models/wallet/categories_model.dart';
import '../../../data/models/wallet/remarksModel.dart';
import '../../../data/services/googleCloudStorageApi.dart';
import '../../../data/services/transaction_service.dart';
import '../../../data/services/wallet_service.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/common_widgets/loader.dart';
import '../../../utils/constant/variables.dart';
import '../../../utils/date_utils.dart';
import '../../../utils/storage/prefs_key.dart';

import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import 'accounting_controller.dart';
import 'new_transaction_controller.dart';

class AddEntriesController extends GetxController
    with GetTickerProviderStateMixin {
  static AddEntriesController get to => Get.find();
  late TabController tabController;
  RxInt selectedIndex = 0.obs;
  RxBool showSecondTextField = false.obs;
  RxBool showCalculator = false.obs;
  RxString selectedItem = "Option 1".obs;
  Rx<IconData> selectedIcon = Icons.currency_rupee.obs;
  TextEditingController expenseAccounts = TextEditingController();
  TextEditingController expenseCategory = TextEditingController();
  TextEditingController expenseAmount = TextEditingController();
  TextEditingController secondExpenseAmount = TextEditingController();
  TextEditingController multiIncomeAmount = TextEditingController();
  TextEditingController expenseNote = TextEditingController();
  TextEditingController expenseDesc = TextEditingController();
  TextEditingController incomeAccounts = TextEditingController();
  TextEditingController incomeCategory = TextEditingController();
  TextEditingController incomeAmount = TextEditingController();
  TextEditingController incomeNote = TextEditingController();
  TextEditingController incomeDesc = TextEditingController();
  TextEditingController secondExpenseAccounts = TextEditingController();
  TextEditingController multiIncomeAccounts = TextEditingController();
  FocusNode expenseAmountFocusNode = FocusNode();
  FocusNode incomeAmountFocusNode = FocusNode();
  FocusNode expenseNoteFocusNode = FocusNode();
  FocusNode incomeNoteFocusNode = FocusNode();
  final accountingController = Get.find<AccountingController>();

  RxDouble expenseamount = 0.0.obs;
  RxDouble secondexpenseamount = 0.0.obs;
  RxDouble incomeamount = 0.0.obs;

  RxBool incomeBookMark = false.obs;
  RxBool expenseBookMark = false.obs;
  RxBool transferBookMark = false.obs;
  RxBool isMultipleIncome = false.obs;
  RxBool showFeesField = false.obs;
  RxString source = "".obs;
  final count = 0.obs;
  List<dynamic> dropdownItems = [
    'one',
    'two',
    'three',
  ];
  RxInt selectedAccountsIndex = (-1).obs;
  RxInt selectedSecondAccountsIndex = (-1).obs;
  RxInt selectedIncomeAccountIndex = (-1).obs;
  RxInt selectedCategoryIndex = (-1).obs;
  RxDouble exhangeRate = 0.0.obs;
  RxBool isExpenseSaveEnabled = false.obs;
  RxBool isIncomeSaveEnabled = false.obs;
  RxBool isTransferSaveEnabled = false.obs;
  RxString transactionTypeIdentifier = "".obs;

  dynamic initIndex = 0;

  String? currentUserStr;
  final isImageUploaded = false.obs;
  final isImageUploading = false.obs;
  RxBool isAmountDisabled = false.obs;
  RxBool currentBookmark = false.obs;
  RxBool currentFlag = false.obs;

  @override
  void onInit() {
    tabController =
        TabController(length: 2, vsync: this, initialIndex: initIndex);
    // Precache background image to prevent flicker
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.context != null) {
        precacheImage(
          const AssetImage('assets/images/compressed_main_dashboard_bg.png'),
          Get.context!,
        );
      }
    });
    currentUserStr = box.read(PrefsKey.currentUser);
    if (currentUserStr != null && currentUserStr!.isNotEmpty) {
      try {
        dynamic currentUserJson = jsonDecode(currentUserStr ?? "");
        UserModel currentUser = UserModel.fromJson(currentUserJson);
        exhangeRate.value = currentUser.exchangeRates?.uSDINR ?? 0;
      } catch (e) {
        // Handle JSON decode error
        print('Error decoding user data: $e');
        exhangeRate.value = 0;
      }
    } else {
      // Handle case when currentUser is null or empty
      print('No current user data found');
      exhangeRate.value = 0;
    }
    transferAmount.addListener(updateAmount);
    feesAmount.addListener(updateAmount);
    asyncInit();
    super.onInit();
    expenseAccounts.addListener(updateExpenseButtonState);
    expenseCategory.addListener(updateExpenseButtonState);
    expenseAmount.addListener(updateExpenseButtonState); //updates amount too
    secondExpenseAmount
        .addListener(updateExpenseButtonState); //updates amount too
    secondExpenseAccounts.addListener(updateExpenseButtonState);
    ever(showSecondTextField, (bool value) => updateExpenseButtonState());

    incomeAccounts.addListener(updateIncomeButtonState);
    incomeCategory.addListener(updateIncomeButtonState);
    incomeAmount.addListener(updateIncomeButtonState); //updates amount too
    multiIncomeAmount.addListener(updateIncomeButtonState);
    multiIncomeAccounts.addListener(updateIncomeButtonState);
    ever(isMultipleIncome, (bool value) => updateIncomeButtonState());

    fromAccount.addListener(updateTransferButtonState);
    toAccount.addListener(updateTransferButtonState);
    transferAmount.addListener(updateTransferButtonState);
    loadExistingData();
  }

  void loadExistingData() {
    // Clear both expense and income document data
    expenseDocumentUrl.value = '';
    expenseAttachmentModel.value = null;
    incomeDocumentUrl.value = '';
    incomeAttachmentModel.value = null;
  }

  void updateExpenseButtonState() {
    try {
      // If an image is uploading, disable the save button until upload finishes.
      if (isImageUploading.value) {
        isExpenseSaveEnabled.value = false;
        return;
      }
      if (selectedDatetime.value.isNotEmpty &&
          expenseAccounts.text.isNotEmpty &&
          expenseCategory.text.isNotEmpty &&
          expenseAmount.text.isNotEmpty) {
        if (showSecondTextField.value) {
          if (secondExpenseAccounts.text.isNotEmpty &&
              secondExpenseAmount.text.isNotEmpty) {
            isExpenseSaveEnabled.value = true;
          } else {
            isExpenseSaveEnabled.value = false;
          }
        } else {
          isExpenseSaveEnabled.value = true;
        }
      } else {
        isExpenseSaveEnabled.value = false;
      }

      if (selectedIcon.value == Icons.attach_money) {
        expenseamount.value =
            (double.tryParse(expenseAmount.text) ?? 0) * exhangeRate.value;
        secondexpenseamount.value =
            (double.tryParse(secondExpenseAmount.text) ?? 0) *
                exhangeRate.value;
      } else {
        expenseamount.value = double.tryParse(expenseAmount.text) ?? 0;
        secondexpenseamount.value =
            double.tryParse(secondExpenseAmount.text) ?? 0;
      }
    } catch (e) {
      log("Exception in updating expense button state===>$e");
    }
  }

  void updateIncomeButtonState() {
    try {
      // If an image is uploading, disable the save button until upload finishes.
      if (isImageUploading.value) {
        isIncomeSaveEnabled.value = false;
        return;
      }
      if (selectedDatetime.value.isNotEmpty &&
          incomeAccounts.text.isNotEmpty &&
          incomeCategory.text.isNotEmpty &&
          incomeAmount.text.isNotEmpty) {
        if (isMultipleIncome.value) {
          if (multiIncomeAccounts.text.isNotEmpty &&
              multiIncomeAmount.text.isNotEmpty) {
            isIncomeSaveEnabled.value = true;
          } else {
            isIncomeSaveEnabled.value = false;
          }
        } else {
          isIncomeSaveEnabled.value = true;
        }
      } else {
        isIncomeSaveEnabled.value = false;
      }

      if (selectedIcon.value == Icons.attach_money) {
        incomeamount.value =
            (double.tryParse(incomeAmount.text) ?? 0) * exhangeRate.value;
      } else {
        incomeamount.value = double.tryParse(incomeAmount.text) ?? 0;
      }
    } catch (e) {
      log("Exception in updating income button===>$e");
    }
  }

  void updateTransferButtonState() {
    try {
      if (selectedDatetime.value.isNotEmpty &&
          fromAccount.text.isNotEmpty &&
          toAccount.text.isNotEmpty &&
          transferAmount.text.isNotEmpty) {
        isTransferSaveEnabled.value = true;
      } else {
        isTransferSaveEnabled.value = false;
      }
    } catch (e) {
      log("Exception in updating transfer button state===>$e");
    }
  }

  void updateAmount() {
    try {
      if (selectedIcon.value == Icons.attach_money) {
        transferamount.value =
            (double.tryParse(transferAmount.text) ?? 0) * exhangeRate.value;
        feesamount.value =
            (double.tryParse(feesAmount.text) ?? 0) * exhangeRate.value;
        incomeamount.value =
            (double.tryParse(incomeAmount.text) ?? 0) * exhangeRate.value;
      } else {
        transferamount.value = double.tryParse(transferAmount.text) ?? 0;
        feesamount.value = double.tryParse(feesAmount.text) ?? 0;
        incomeamount.value = double.tryParse(incomeAmount.text) ?? 0;
      }
    } catch (e) {
      log("Exception in updating amount===>$e");
    }
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    remarksData.clear();
    lastRemarksQuery = "";
    super.onClose();
  }

  asyncInit() {
    if (currentUserStr == "" && (currentUserStr ?? "").isNotEmpty)
      getSettingsConfig();
  }

  bool isSubCategoryOff = false;
  bool isAutoCompleteOn = false;

  getSettingsConfig() {
    final tempSetting = box.read(PrefsKey.settings);
    if (tempSetting.containsKey("categorySettings")) {
      if (tempSetting['categorySettings']['subCategory']
              .toString()
              .toLowerCase() ==
          "off") {
        isSubCategoryOff = true;
      } else {
        isSubCategoryOff = false;
      }
    }

    if (tempSetting.containsKey("otherSettings")) {
      if (tempSetting['otherSettings']['autocomplete']
              .toString()
              .toLowerCase() ==
          "on") {
        isAutoCompleteOn = true;
      }
    }
  }

  RxString selectedDatetime = "".obs;
  RxList<RemarksRow> remarksData = <RemarksRow>[].obs;
  String lastRemarksQuery = "";

  getRemarksList(String notes) async {
    // Store the current query
    lastRemarksQuery = notes;

    List<RemarksRow> list =
        await WalletService.getRemarks(remarks: notes, quiet: true);

    // Only update if this is still the latest query
    if (lastRemarksQuery != notes) {
      return;
    }

    final seen = <String>{};
    final uniqueList = list
        .where((e) => e.remark.trim().isNotEmpty && seen.add(e.remark.trim()))
        .toList();

    // Sort by createdAt
    uniqueList.sort((a, b) {
      if (a.createdAt == null && b.createdAt == null) return 0;
      if (a.createdAt == null) return 1;
      if (b.createdAt == null) return -1;
      return b.createdAt!.compareTo(a.createdAt!);
    });

    remarksData.value = uniqueList;
    // log("📝 Remarks List (sorted by createdAt):");
    // for (var i = 0; i < remarksData.length; i++) {
    //   log("  [$i] Remark: '${remarksData[i].remark}' | CreatedAt: ${remarksData[i].createdAt}");
    // }
  }

  void SelectDateTime({required BuildContext context}) async {
    try {
      // Get the current date and time
      DateTime now = DateTime.now();

      // Simulate picking the current date and time
      DateTime finalDatetime =
          DateTime(now.year, now.month, now.day, now.hour, now.minute);

      // Format the date and time
      selectedDatetime.value =
          DateFormat("dd MMM yy (EEE) hh:mm a").format(finalDatetime);

      print("Selected datetime: ${selectedDatetime.value}");

      // Optionally: Update the TextEditingController if it's being used somewhere else
      // Update the controller text to reflect the change (if necessary)
      // textEditingController.text = selectedDatetime.value;}
    } catch (e) {
      log("Exception in slecting date time===>$e");
    }
  }

  selectDateTime({required BuildContext context}) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: colors.blueColor,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: colors.blueColor),
            ),
          ),
          child: child!,
        );
      },
    );

    DateTime time = DateTime.now();

    if (date != null) {
      DateTime finalDatetime =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
      selectedDatetime.value =
          DateFormat("dd MMM yy (EEE) hh:mm a").format(finalDatetime);
    }
  }

  // Method to add new item to the dropdown
  void addDropdownItem(String newItem) {
    dropdownItems.add(newItem);
  }

  void toggleField(RxBool showField) {
    showField.value = !showField.value;
  }

  void updateSelectedIndex(int index) {
    selectedIndex.value = index;
  }

  String getTitle(int selectedIndex) {
    switch (selectedIndex) {
      case 0:
        return 'expense';
      case 1:
        return 'income';
      case 2:
        return 'Transfer';
      default:
        return '';
    }
  }

  void changeSelectedItem(String newValue) {
    selectedItem.value = newValue;
  }

  RxList<CategoryRow> filteredSubAccountsCategories = <CategoryRow>[].obs;
  RxList<CategoryRow> filteredSubCategories = <CategoryRow>[].obs;

  RxString parentCategory = "".obs;

  RxString selectedCategoryIdentifier = "".obs;
  RxString selectedIncomeCategoryIdentifier = "".obs;
  RxString selectedAccountIdentifier = "".obs;
  RxString selectedIncomeAccountIdentifier = "".obs;
  RxString selectedCurrencyType = "INR".obs;
  RxString selectedIncomeCurrencyType = "INR".obs;
  RxString selectedFromAccountIdentifier = "".obs;
  RxString selectedSubFromAccountIdentifier = "".obs;
  RxString selectedToAccountIdentifier = "".obs;
  RxBool isSubFromAccountThirdParty = false.obs;
  RxBool isSubToAccountThirdParty = false.obs;
  RxString selectedSubToAccountIdentifier = "".obs;
  RxString selectedSubCategoryIdentifier = "".obs;
  RxString selectedSubIncomeCategoryIdentifier = "".obs;
  RxInt selectedIncomeCategoryIddex = (-1).obs;
  RxInt selectedFromAccountIndex = 0.obs;
  RxInt selectedToAccountIndex = 0.obs;
  RxString selectedSubAccountIdentifier = "".obs;
  RxString selectedSecondAccountIdentifier = "".obs;
  RxString selectedSubSecondAccountIdentifier = "".obs;
  RxString selectedSecondIncomeAccountIdentifier = "".obs;
  RxString selectedSubSecondIncomeAccountIdentifier = "".obs;
  RxString selectedSubIncomeAccountIdentifier = "".obs;

  // Separate storage for Expense (Outflow) and Income (Inflow) images
  RxString expenseDocumentUrl = "".obs;
  var expenseAttachmentModel = Rxn<AttachmentModel>();

  RxString incomeDocumentUrl = "".obs;
  var incomeAttachmentModel = Rxn<AttachmentModel>();

  RxString get documentUrl =>
      selectedIndex.value == 0 ? expenseDocumentUrl : incomeDocumentUrl;
  set documentUrl(RxString value) {
    if (selectedIndex.value == 0) {
      expenseDocumentUrl.value = value.value;
    } else {
      incomeDocumentUrl.value = value.value;
    }
  }

  Rxn<AttachmentModel> get attachmentModel =>
      selectedIndex.value == 0 ? expenseAttachmentModel : incomeAttachmentModel;
  set attachmentModel(Rxn<AttachmentModel> value) {
    if (selectedIndex.value == 0) {
      expenseAttachmentModel.value = value.value;
    } else {
      incomeAttachmentModel.value = value.value;
    }
  }

  addImageToMetadata(Map<String, dynamic> data, dynamic attachmentModel) {
    if (attachmentModel == null) return data;

    // Ensure the transactions list is not null or empty
    if (data["data"]?["transactions"] is List) {
      var transactions = data["data"]["transactions"] as List;

      // Iterate through each transaction and add the image
      for (var transaction in transactions) {
        if (transaction?["metadata"] != null) {
          if (transaction?["metadata"] is Map) {
            transaction["metadata"] = {
              ...transaction["metadata"],
              "image": [attachmentModel.toJson()],
            };
          }
        }
      }
    }

    return data;
  }

  String formatSubAccountDisplayText(CategoryRow sub) {
    return sub.name ?? "";
  }

  void showAccountCategoryDialog(BuildContext context, RxInt selectedIndex,
      Function(int) onCategoryTap, Function(int) onSubCategoryTap,
      {bool showThirdParty = false,
      required AccountingController accountingController,
      String? alreadySelectdAccount}) {
    // final RxInt expandedCategoryIndex = (-1).obs;
    // final RxString headerText = 'Accounts'.obs;
    final RxInt expandedCategoryIndex = (-1).obs;
    final RxString headerText = 'Accounts'.obs;

    final selectedCategoryName = (alreadySelectdAccount ?? "").split("/").first;

    int selectedAccountIndex = accountingController.accountsCategories
        .where((cat) => showThirdParty || !(cat.thirdParty ?? false))
        .toList()
        .indexWhere((category) => category.name == selectedCategoryName);
    if (alreadySelectdAccount!.contains("/")) {
      expandedCategoryIndex.value = selectedAccountIndex;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final itemHeight = 50.0.h;
        final categories = accountingController.accountsCategories
            .where((cat) => showThirdParty || !(cat.thirdParty ?? false))
            .toList();

        final visibleCount = categories.length > 6 ? 6 : categories.length;
        final sheetHeight = itemHeight * visibleCount + 60.h;

        return Container(
          height: sheetHeight,
          decoration: BoxDecoration(
            color: AppTheme.isLightTheme.value
                ? colors.white
                : colors.accountingCatcolor,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Padding(
                padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 2.w),
                child: Obx(() => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(left: 10.w),
                          child: Text(
                            "accounts".tr,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w400,
                              fontSize: 15.0.sp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () async {
                                locator<UserTracing>().trace(
                                    "",
                                    ScreensTracing.addAccountScreen,
                                    "Add Button Tapped");
                                Get.toNamed(
                                  Routes.ADD_ACCOUNT_VIEW,
                                  preventDuplicates: false,
                                )?.then((result) async {
                                  if (result != null) {
                                    await accountingController.getCategories(
                                        quiet: true);
                                  }
                                });
                              },
                              child: Row(
                                children: [
                                  Container(
                                    width: 18.w,
                                    height: 18.h,
                                    decoration: BoxDecoration(
                                      color:
                                          Color(0xff6750A4).withOpacity(0.08),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.add,
                                      color: Color(0xff0069CA),
                                      size: 12.0.sp,
                                    ),
                                  ),
                                  SizedBox(width: 5.w),
                                  Text(
                                    "addSubAccounts".tr,
                                    style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 12.0.sp,
                                        color: Color(0xff0069CA)),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 15),
                            Padding(
                              padding: EdgeInsets.only(right: 8.w),
                              child: GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onTap: () {
                                  locator<UserTracing>().trace(
                                      ScreensTracing.backButton,
                                      ScreensTracing.backButton,
                                      ScreensTracing.backButton);
                                  Get.back();
                                },
                                child: Padding(
                                  padding: EdgeInsets.all(8.0.r),
                                  child: Container(
                                    width: 22.w,
                                    height: 22.h,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: colors.white,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.close,
                                      color: AppTheme.getBrightness(),
                                      size: 12.sp,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    )),
              ),

              Expanded(
                child: Obx(() {
                  final categories = accountingController.accountsCategories
                      .where(
                          (cat) => showThirdParty || !(cat.thirdParty ?? false))
                      .toList();

                  return Row(
                    children: [
                      // Accounts list
                      Expanded(
                        flex: 1,
                        child: Container(
                          color: colors.containeraccColor,
                          child: Column(
                            children: [
                              Divider(
                                height: 1,
                                thickness: 1.5.w,
                                color: Colors.black,
                              ),
                              Expanded(
                                child: ListView.separated(
                                  itemCount: categories.length,
                                  separatorBuilder: (_, __) => Divider(
                                    height: 1,
                                    thickness: 1.5.w,
                                    color: Colors.black,
                                  ),
                                  itemBuilder: (context, idx) {
                                    final category = categories[idx];
                                    final catName =
                                        (category.displayName ?? '').trim();
                                    final normalizedCat = (category.name ?? '').trim().toLowerCase();

                                    final hasSubcategories =
                                        accountingController
                                            .subAccountsCategories
                                            .any((s) =>
                                                (s.parentCategory?.name ?? '')
                                                    .trim()
                                                    .toLowerCase() ==
                                                normalizedCat);

                                    final isBankOrCreditCard = normalizedCat
                                            .contains('bank') ||
                                        normalizedCat.contains('credit card') ||
                                        normalizedCat.contains('creditcard');

                                    return Obx(() {
                                      final isExpanded =
                                          expandedCategoryIndex.value ==
                                                  accountingController
                                                      .accountsCategories
                                                      .indexOf(category) ||
                                              selectedAccountIndex == idx;

                                      return InkWell(
                                        onTap: () {
                                          selectedAccountIndex = idx;

                                          if (isBankOrCreditCard &&
                                              !hasSubcategories) {
                                            _showNoSubaccountDialog(
                                                context, category);
                                            return;
                                          }

                                          if (!hasSubcategories) {
                                            final originalIndex =
                                                accountingController
                                                    .accountsCategories
                                                    .indexOf(category);
                                            onCategoryTap(originalIndex);
                                            locator<UserTracing>().trace(
                                                ScreensTracing.backButton,
                                                ScreensTracing.backButton,
                                                ScreensTracing.backButton);
                                            Get.back();
                                          } else {
                                            final originalIndex =
                                                accountingController
                                                    .accountsCategories
                                                    .indexOf(category);
                                            if (expandedCategoryIndex.value ==
                                                originalIndex) {
                                              expandedCategoryIndex.value = -1;
                                              headerText.value = 'Accounts';
                                            } else {
                                              expandedCategoryIndex.value =
                                                  originalIndex;
                                              headerText.value = 'Sub Accounts';
                                            }
                                          }
                                        },
                                        child: Container(
                                          color: isExpanded
                                              ? colors.accoutingdropdownColor
                                              : colors.containeraccColor,
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 12.w, vertical: 14.h),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        toTitleCase(catName),
                                                        style:
                                                            GoogleFonts.poppins(
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          fontSize: 13.0.sp,
                                                          color: Colors.white,
                                                        ),
                                                        softWrap: true,
                                                        maxLines: 2,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              if (hasSubcategories)
                                                Icon(
                                                  isExpanded
                                                      ? Icons
                                                          .keyboard_arrow_left
                                                      : Icons
                                                          .keyboard_arrow_right,
                                                  size: 18.sp,
                                                  color: Colors.white,
                                                ),
                                            ],
                                          ),
                                        ),
                                      );
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      Container(
                        width: 1.0.w,
                        color: Colors.black,
                      ),

                      // Sub-accounts list
                      Expanded(
                        flex: 1,
                        child: Container(
                          color: colors.black,
                          child: Column(
                            children: [
                              Divider(
                                height: 1,
                                thickness: 1.5.w,
                                color: Colors.black,
                              ),
                              Expanded(
                                child: Obx(() {
                                  final selIndex = expandedCategoryIndex.value;
                                  if (selIndex < 0 ||
                                      selIndex >=
                                          accountingController
                                              .accountsCategories.length) {
                                    return Center(
                                      child: RichText(
                                        textAlign: TextAlign.center,
                                        text: TextSpan(
                                            text: selectedAccountIndex == -1
                                                ? 'noAccountSelected'.tr
                                                : "selectedAccount".tr,
                                            style: GoogleFonts.poppins(
                                              fontSize: 12.0.sp,
                                              color: colors.white,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            children: [
                                              if (selectedAccountIndex != -1 &&
                                                  !alreadySelectdAccount
                                                      .contains("/"))
                                                TextSpan(
                                                  text:
                                                      '\n${accountingController.accountsCategories.where((cat) => showThirdParty || !(cat.thirdParty ?? false)).toList()[selectedAccountIndex].displayName}',
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 12.0.sp,
                                                    color: colors
                                                        .accoutingdropdownColor,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              TextSpan(
                                                text:
                                                    '\n ${"pleaseSelectFromLeft".tr}',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12.0.sp,
                                                  color: colors.white
                                                      .withValues(alpha: 0.5),
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ]),
                                      ),
                                    );
                                  }

                                  final selectedCategory = accountingController
                                      .accountsCategories[selIndex];
                                  final normalizedSelected =
                                      (selectedCategory.name ?? '')
                                          .trim()
                                          .toLowerCase();

                                  final subs = accountingController
                                      .subAccountsCategories
                                      .where((s) =>
                                          (s.parentCategory?.name ?? '')
                                              .trim()
                                              .toLowerCase() ==
                                          normalizedSelected)
                                      .toList();

                                  return ListView.separated(
                                    itemCount: subs.length,
                                    separatorBuilder: (_, __) => Divider(
                                      height: 1,
                                      thickness: 1.5.w,
                                      color: Colors.black,
                                    ),
                                    itemBuilder: (context, sIdx) {
                                      final sub = subs[sIdx];
                                      final subName = (sub.displayName ?? '').trim();

                                      return InkWell(
                                        onTap: () {
                                          final originalIndex =
                                              accountingController
                                                  .accountsCategories
                                                  .indexOf(selectedCategory);
                                          onCategoryTap(originalIndex);
                                          filteredSubAccountsCategories.value =
                                              accountingController
                                                  .subAccountsCategories
                                                  .where((s) =>
                                                      (s.parentCategory?.name ??
                                                              '')
                                                          .trim()
                                                          .toLowerCase() ==
                                                      normalizedSelected)
                                                  .toList();
                                          onSubCategoryTap(sIdx);
                                        },
                                        child: Container(
                                          width: double.infinity,
                                          // color: colors.blueColor,
                                          color: alreadySelectdAccount
                                                  .toLowerCase()
                                                  .contains(
                                                      subName.toLowerCase())
                                              ? colors.accoutingdropdownColor
                                              : colors.containeraccColor,
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 12.w, vertical: 15.h),
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            toTitleCase(subName),
                                            maxLines: 2,
                                            softWrap: true,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w400,
                                              fontSize: 12.0.sp,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                }),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }

// Helper method to show dialog when no subaccounts exist
  void _showNoSubaccountDialog(BuildContext context, dynamic category) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          child: Container(
            width: 280.w,
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20.0),
              gradient: LinearGradient(
                colors: [Color(0xff2C51AD), Color(0xFF0E0837)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.info_outline,
                  color: Colors.white,
                  size: 40.sp,
                ),
                SizedBox(height: 15.h),
                Text(
                  LocaleKeys.noAccountFound.tr.replaceAll('{account}', category.displayName ?? category.name ?? ''),
                  style: GoogleFonts.poppins(
                    fontSize: 16.0.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 10.h),
                Text(
                  LocaleKeys.needToAddAtLeastOne.tr.replaceAll('{account}', category.displayName ?? category.name ?? ''),
                  style: GoogleFonts.poppins(
                    fontSize: 12.0.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20.h),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          textStyle: TextStyle(
                              fontSize: 12.sp, fontWeight: FontWeight.w400),
                          backgroundColor: colors.blueColor,
                          foregroundColor: colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          locator<UserTracing>().trace(
                              "",
                              ScreensTracing.addAccountScreen,
                              "Add Button Tapped");
                          Get.toNamed(Routes.ADD_ACCOUNT_VIEW, arguments: {
                            'parentCategory': category.name,
                            'parentCategoryId': category.id,
                            'parentIdentifier': category.identifier,
                            'categoryType': category.categoryType,
                          });
                        },
                        child: Text(LocaleKeys.addNow.tr),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          textStyle: TextStyle(
                              fontSize: 12.sp, fontWeight: FontWeight.w400),
                          side: BorderSide(color: Colors.white),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text(LocaleKeys.cancel.tr),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<bool> addTransaction(bool isCredit,
      {required NewTransactionController controller,
      required AccountingController accountingController,
      required AccountingDashboardController dashBoardController}) async {
    customLoader.showLoader();
    // if (isMultipleIncome.value || showSecondTextField.value) {
    if (showSecondTextField.value && isCredit == false) {
      //multi txns only for expense
      addMultipleTransaction(isCredit: isCredit);
    } else {
      bool isAdded = await addTransactionEntry(
          isCredit: isCredit,
          controller: controller,
          accountingController: accountingController,
          dashBoardController: dashBoardController);
      customLoader.stopLoader();
      return isAdded;
    }
    return false;
  }

  Future<bool> deleteTransaction(
      {required String id,
      required bool isSuspense,
      required bool isDeleting}) async {
    bool isSuccess = false;
    Map<String, dynamic> query = {
      "id": id,
      "includeRelated": true,
      "isSuspense": isSuspense,
    };
    final data = await TransactionService.deleteTransaction(
        payload: query, isDeleting: isDeleting);
    isSuccess = data;
    update();
    return isSuccess;
  }

  Future<bool> updateTransaction(
      {required bool isCredit,
      required String transactionId,
      required NewTransactionController controller,
      required AccountingController accountingController,
      required AccountingDashboardController dashBoardController}) async {
    try {
      customLoader.showLoader();
      final isDeleted = await deleteTransaction(
          id: transactionId, isSuspense: false, isDeleting: false);
      if (isDeleted) {
        await addTransaction(isCredit,
            controller: controller,
            accountingController: accountingController,
            dashBoardController: dashBoardController);
        customLoader.stopLoader();
        return true;
      }
      customLoader.stopLoader();
      return false;
    } catch (e) {
      customLoader.stopLoader();
      customLoader.showError(error: e.toString());
      return false;
    }
  }

  Future<bool> addTransactionEntry({
    required bool isCredit,
    required NewTransactionController controller,
    required AccountingController accountingController,
    required AccountingDashboardController dashBoardController,
  }) async {
    var userId = box.read(PrefsKey.user);
    dynamic data;

    if (isCredit == true) {
      String productId = "";
      String productName = "";

      if (selectedSubIncomeAccountIdentifier.value.isNotEmpty) {
        productId = selectedSubIncomeAccountIdentifier.value;
      } else if (selectedIncomeAccountIdentifier.value.isNotEmpty) {
        productId = selectedIncomeAccountIdentifier.value;
      } else {
        if (selectedAccountsIndex.value >= 0 &&
            selectedAccountsIndex.value <
                accountingController.accountsCategories.length) {
          productId = accountingController
                  .accountsCategories[selectedAccountsIndex.value].identifier ??
              "";
        }
      }

      final categoryRow = accountingController.categories.firstWhereOrNull(
        (cat) => cat.identifier == productId,
      );
      productName = categoryRow?.name ?? "";

      data = {
        "data": {
          "transactions": [
            {
              "amount": incomeamount.value,
              "productName": productName, //display name of the category
              "productId": productId, //identifier of the category
              "remark": incomeNote.text?.trim() ?? "",
              "transactionType":
                  selectedSubIncomeCategoryIdentifier.value.isNotEmpty
                      ? selectedSubIncomeCategoryIdentifier.value
                      : selectedIncomeCategoryIdentifier.value,
              "currency": selectedCurrencyType.value,
              "metadata": {
                "bookmark": currentBookmark.value,
                "flag": currentFlag.value,
                "source": source.value
              },
              "virtualValue": 0,
              "transactionDate": convertToIsoString(selectedDatetime.value),
              "isCredit": isCredit,
              "reference": "ABC",
              "description": incomeDesc.text,
              "payerId": "4b4c2dfb-f4df-4956-a055-89787e74cd4a",
              "payeeId": userId,
              "currentBalanceFor": userId
            },
            {
              "amount": incomeamount.value,
              "transactionType":
                  selectedSubIncomeAccountIdentifier.value.isNotEmpty
                      ? selectedSubIncomeAccountIdentifier.value
                      : selectedIncomeAccountIdentifier.value,
              "currency": selectedCurrencyType.value,
              "virtualValue": 0,
              "transactionDate": convertToIsoString(selectedDatetime.value),
              "isCredit": isCredit,
              "metadata": {
                "bookmark": currentBookmark.value,
                "flag": currentFlag.value,
                "source": source.value
              },
              "reference": "ABC",
              "payerId": "4b4c2dfb-f4df-4956-a055-89787e74cd4a",
              "payeeId": userId,
              "currentBalanceFor": userId
            }
          ],
          "areRelatedTransactions": true
        }
      };
    } else {
      String productId = "";
      String productName = "";

      if (selectedSubAccountIdentifier.value.isNotEmpty) {
        productId = selectedSubAccountIdentifier.value;
      } else if (selectedAccountIdentifier.value.isNotEmpty) {
        productId = selectedAccountIdentifier.value;
      } else if (selectedAccountsIndex.value >= 0 &&
          selectedAccountsIndex.value <
              accountingController.accountsCategories.length) {
        productId = accountingController
                .accountsCategories[selectedAccountsIndex.value].identifier ??
            "";
      }

      final categoryRow = accountingController.categories.firstWhereOrNull(
        (cat) => cat.identifier == productId,
      );
      productName = categoryRow?.name ?? "";

      data = {
        "data": {
          "transactions": [
            {
              "amount": expenseamount.value,
              "productName": productName, //display name of the category
              "productId": productId, //identifier of the category
              "fromWallet": selectedSubAccountIdentifier.value.isNotEmpty
                  ? selectedSubAccountIdentifier.value
                  : selectedAccountIdentifier.value,
              "remark": expenseNote.text?.trim() ?? "",
              "transactionType": selectedSubCategoryIdentifier.value.isNotEmpty
                  ? selectedSubCategoryIdentifier.value
                  : selectedCategoryIdentifier.value,
              "currency": selectedCurrencyType.value,
              "virtualValue": 0,
              "transactionDate": convertToIsoString(selectedDatetime.value),
              "metadata": {
                "bookmark": currentBookmark.value,
                "flag": currentFlag.value,
                "source": source.value
              },
              "isCredit": isCredit,
              "reference": "ABC",
              "description": expenseDesc.text,
              "payerId": userId,
              "payeeId": "4b4c2dfb-f4df-4956-a055-89787e74cd4a",
              "currentBalanceFor": userId
            },
            {
              "amount": expenseamount.value,
              "fromWallet": selectedSubAccountIdentifier.value.isNotEmpty
                  ? selectedSubAccountIdentifier.value
                  : selectedAccountIdentifier.value,
              "transactionType": selectedSubAccountIdentifier.value.isNotEmpty
                  ? selectedSubAccountIdentifier.value
                  : selectedAccountIdentifier.value,
              "currency": selectedCurrencyType.value,
              "virtualValue": 0,
              "transactionDate": convertToIsoString(selectedDatetime.value),
              "isCredit": isCredit,
              "metadata": {
                "bookmark": currentBookmark.value,
                "flag": currentFlag.value,
                "source": source.value
              },
              "reference": "ABC",
              "payerId": userId,
              "payeeId": "4b4c2dfb-f4df-4956-a055-89787e74cd4a",
              "currentBalanceFor": userId
            }
          ],
          "areRelatedTransactions": true
        }
      };
    }

    data = addImageToMetadata(data, attachmentModel);
    print("isSuccessAddTransaction $data");

    bool isSuccess = await TransactionService.addTransaction(payload: data);
    print("isSuccessAdd $isSuccess");

    if (isSuccess) {
      Get.back(result: true);
      clearValues();

      return true;
    } else {
      debugPrint('Something went wrong');
      return false;
    }
  }

  clearValues() {
    expenseAmount.clear();
    secondExpenseAmount.clear();
    expenseAccounts.clear();
    secondExpenseAccounts.clear();
    expenseCategory.clear();
    expenseNote.clear();
    expenseDesc.clear();

    isMultipleIncome.value = false;
    incomeAmount.clear();
    incomeAccounts.clear();
    incomeCategory.clear();
    incomeNote.clear();
    incomeDesc.clear();

    selectedSubIncomeAccountIdentifier.value = "";
    selectedIncomeCategoryIdentifier.value = "";
    selectedSubAccountIdentifier.value = "";
    selectedCategoryIdentifier.value = "";

    // Clear both expense and income document/attachment data
    expenseDocumentUrl.value = "";
    expenseAttachmentModel.value = null;
    incomeDocumentUrl.value = "";
    incomeAttachmentModel.value = null;
    isImageUploaded.value = false;
    // flag reset
    isImageUploading.value = false;

    // Clear remarks data
    remarksData.clear();
    lastRemarksQuery = "";
  }

  addMultipleTransaction({required bool isCredit}) async {
    var userId = box.read(PrefsKey.user);
    dynamic data;
    final cat1 = accountingController.categories.firstWhereOrNull(
      (cat) => cat.identifier == selectedSubIncomeAccountIdentifier.value,
    );
    final cat2 = accountingController.categories.firstWhereOrNull(
      (cat) => cat.identifier == selectedSubSecondIncomeAccountIdentifier.value,
    );
    if (isCredit) {
      //TODO: if in future multi income transaction added (this payload is wrong, metadata not proper)
      data = {
        "data": {
          "transactions": [
            {
              "amount": incomeamount.value,
              "productName": cat1?.name ?? "", //display name of the category
              "productId": selectedSubIncomeAccountIdentifier
                  .value, //identifier of the category
              "remark": incomeNote.text?.trim() ?? "",
              "transactionType":
                  selectedSubIncomeCategoryIdentifier.value.isNotEmpty
                      ? selectedSubIncomeCategoryIdentifier.value
                      : selectedIncomeCategoryIdentifier.value,
              "currency": selectedCurrencyType.value,
              "metadata": {"bookmark": incomeBookMark.value},
              "virtualValue": 0,
              "transactionDate": convertToIsoString(selectedDatetime.value),
              "isCredit": isCredit,
              "reference": "ABC",
              "description": incomeDesc.text,
              "payerId": "4b4c2dfb-f4df-4956-a055-89787e74cd4a",
              "payeeId": userId,
              "currentBalanceFor": userId
            },
            {
              "amount": incomeamount.value,
              "transactionType": selectedSubIncomeAccountIdentifier.value,
              "currency": selectedCurrencyType.value,
              "virtualValue": 0,
              "transactionDate": convertToIsoString(selectedDatetime.value),
              "isCredit": isCredit,
              "metadata": {"bookmark": incomeBookMark.value},
              "reference": "ABC",
              "payerId": "4b4c2dfb-f4df-4956-a055-89787e74cd4a",
              "payeeId": userId,
              "currentBalanceFor": userId
            },
            {
              "amount": incomeamount.value,
              "productName": cat1?.name ?? "", //display name of the category
              "productId": selectedSubSecondIncomeAccountIdentifier
                  .value, //identifier of the category
              "remark": incomeNote.text?.trim() ?? "",
              "transactionType":
                  selectedSubIncomeCategoryIdentifier.value.isNotEmpty
                      ? selectedSubIncomeCategoryIdentifier.value
                      : selectedIncomeCategoryIdentifier.value,
              "currency": selectedCurrencyType.value,
              "virtualValue": 0,
              "transactionDate": convertToIsoString(selectedDatetime.value),
              "isCredit": isCredit,
              "metadata": {"bookmark": incomeBookMark.value},
              "reference": "ABC",
              "description": incomeDesc.text,
              "payerId": "4b4c2dfb-f4df-4956-a055-89787e74cd4a",
              "payeeId": userId,
              "currentBalanceFor": userId
            },
            {
              "amount": incomeamount.value,
              "transactionType": selectedSubSecondIncomeAccountIdentifier.value,
              "currency": selectedCurrencyType.value,
              "virtualValue": 0,
              "transactionDate": convertToIsoString(selectedDatetime.value),
              "isCredit": isCredit,
              "metadata": {"bookmark": incomeBookMark.value},
              "reference": "ABC",
              "description": incomeDesc.text,
              "payerId": "4b4c2dfb-f4df-4956-a055-89787e74cd4a",
              "payeeId": userId,
              "currentBalanceFor": userId
            },
          ],
          "areRelatedTransactions": true
        }
      };
      data = addImageToMetadata(data, attachmentModel);
      // if(attachmentModel!=null){
      //   var imageData = attachmentModel!.toJson();
      //   data["data"]["transactions"][0]["metadata"]["image"] =  [imageData];
      //   data["data"]["transactions"][1]["metadata"]["image"] =  [imageData];
      //   data["data"]["transactions"][2]["metadata"]["image"] =  [imageData];
      //   data["data"]["transactions"][3]["metadata"]["image"] =  [imageData];
      // }
    } else {
      data = {
        "data": {
          "transactions": [
            {
              "amount": expenseamount.value,
              "productName": cat1?.name ?? "", //display name of the category
              "productId": selectedSubAccountIdentifier
                  .value, //identifier of the category
              "fromWallet": selectedSubAccountIdentifier.value,
              "remark": expenseNote.text?.trim() ?? "",
              "transactionType": selectedSubCategoryIdentifier.value.isNotEmpty
                  ? selectedSubCategoryIdentifier.value
                  : selectedCategoryIdentifier.value,
              "currency": selectedCurrencyType.value,
              "virtualValue": 0,
              "transactionDate": convertToIsoString(selectedDatetime.value),
              "metadata": {
                "isMultiTransaction": true,
                "amount": expenseamount.value,
                "amount2": secondexpenseamount.value,
                "account2Identifier": selectedSubAccountIdentifier.value,
                "bookmark": expenseBookMark.value,
                "source": source.value
              },
              "isCredit": isCredit,
              "reference": "ABC",
              "description": expenseDesc.text,
              "payerId": userId,
              "payeeId": "4b4c2dfb-f4df-4956-a055-89787e74cd4a",
              "currentBalanceFor": userId
            },
            {
              "amount": secondexpenseamount.value,
              "productName": cat1?.name ?? "", // display name of the category
              "productId": selectedSubSecondAccountIdentifier
                  .value, //  identifier of the category
              "remark": expenseNote.text?.trim() ?? "",
              "fromWallet": selectedSubSecondAccountIdentifier.value,
              "transactionType": selectedSubCategoryIdentifier.value.isNotEmpty
                  ? selectedSubCategoryIdentifier.value
                  : selectedCategoryIdentifier.value,
              "currency": selectedCurrencyType.value,
              "virtualValue": 0,
              "transactionDate": convertToIsoString(selectedDatetime.value),
              "isCredit": isCredit,
              "metadata": {
                "isMultiTransaction": true,
                "amount": secondexpenseamount.value,
                "amount2": expenseamount.value,
                "account2Identifier": selectedSubSecondAccountIdentifier.value,
                "bookmark": expenseBookMark.value,
                "source": source.value
              },
              "reference": "ABC",
              "description": expenseDesc.text,
              "payerId": userId,
              "payeeId": "4b4c2dfb-f4df-4956-a055-89787e74cd4a",
              "currentBalanceFor": userId
            },
            {
              "amount": expenseamount.value,
              "fromWallet": selectedSubAccountIdentifier.value,
              "transactionType": selectedSubAccountIdentifier.value,
              "currency": selectedCurrencyType.value,
              "virtualValue": 0,
              "transactionDate": convertToIsoString(selectedDatetime.value),
              "isCredit": isCredit,
              "metadata": {
                "bookmark": expenseBookMark.value,
                "source": source.value
              },
              "reference": "ABC",
              "payerId": userId,
              "payeeId": "4b4c2dfb-f4df-4956-a055-89787e74cd4a",
              "currentBalanceFor": userId
            },
            {
              "amount": secondexpenseamount.value,
              "fromWallet": selectedSubSecondAccountIdentifier.value,
              "transactionType": selectedSubSecondAccountIdentifier.value,
              "currency": selectedCurrencyType.value,
              "virtualValue": 0,
              "transactionDate": convertToIsoString(selectedDatetime.value),
              "isCredit": isCredit,
              "metadata": {
                "bookmark": expenseBookMark.value,
                "source": source.value
              },
              "reference": "ABC",
              "payerId": userId,
              "payeeId": "4b4c2dfb-f4df-4956-a055-89787e74cd4a",
              "currentBalanceFor": userId
            },
          ],
          "areRelatedTransactions": true
        }
      };
      data = addImageToMetadata(data, attachmentModel);
      // if(attachmentModel!=null){
      //   var imageData = attachmentModel!.toJson();
      //   data["data"]["transactions"][0]["metadata"]["image"] =  [imageData];
      //   data["data"]["transactions"][1]["metadata"]["image"] =  [imageData];
      //   data["data"]["transactions"][2]["metadata"]["image"] =  [imageData];
      //   data["data"]["transactions"][3]["metadata"]["image"] =  [imageData];
      // }
    }

    // print("fdfhvdhjfhs $data");
    bool isSuccess =
        await TransactionService.addMultipleTransaction(payload: data);
    if (isSuccess) {
      Get.back(result: {"isRefresh": true});
      clearValues();
    } else {
      debugPrint('Something went wrong');
    }
  }

  TextEditingController transferAmount = TextEditingController();
  TextEditingController feesAmount = TextEditingController();
  TextEditingController fromAccount = TextEditingController();
  TextEditingController toAccount = TextEditingController();
  TextEditingController transDesc = TextEditingController();
  TextEditingController transNotes = TextEditingController();
  RxDouble transferamount = 0.0.obs;
  RxDouble feesamount = 0.0.obs;

  addTransferEntries() async {
    // for transfer module
    var userId = box.read(PrefsKey.user);
    print("fkjsfvgdfvb $userId");

    dynamic data = {
      "data": {
        "transactions": [
          {
            "amount": transferamount.value + feesamount.value,
            "productName": selectedSubFromAccountIdentifier.value,
            "fromWallet": selectedSubFromAccountIdentifier.value,
            "onBehalfOfId": userId,
            "remark": transNotes.text?.trim() ?? "",
            "transactionType":
                isSubFromAccountThirdParty.value ? "TRANSFEROUT" : "TRANSFER",
            "currency": selectedCurrencyType.value,
            "virtualValue": 0,
            "transactionDate": convertToIsoString(selectedDatetime.value),
            "isCredit": false,
            "metadata": {
              "isTransfer": true,
              "account2Identifier": selectedSubToAccountIdentifier.value,
              "bookmark": transferBookMark.value
            },
            "reference": "ABC",
            "description": transDesc.text,
            "payerId": userId,
            "payeeId": tenant.value,
            "currentBalanceFor": userId
          },
          {
            "amount": transferamount.value + feesamount.value,
            "productName": selectedSubToAccountIdentifier.value,
            "fromWallet": selectedSubToAccountIdentifier.value,
            "remark": transNotes.text?.trim() ?? "",
            "transactionType":
                isSubToAccountThirdParty.value ? "TRANSFERIN" : "TRANSFER",
            "currency": selectedCurrencyType.value,
            "virtualValue": 0,
            "transactionDate": convertToIsoString(selectedDatetime.value),
            "isCredit": true,
            "metadata": {
              "isTransfer": true,
              "account2Identifier": selectedSubToAccountIdentifier.value,
              "bookmark": transferBookMark.value
            },
            "reference": "ABC",
            "description": transDesc.text,
            "payerId": tenant.value,
            "payeeId": userId,
            "onBehalfOfId": userId,
            "currentBalanceFor": userId
          },
          {
            "amount": transferamount.value + feesamount.value,
            "fromWallet": selectedSubFromAccountIdentifier.value,
            "onBehalfOfId": userId,
            "transactionType": selectedSubFromAccountIdentifier.value,
            //pass from account category identifier
            "currency": selectedCurrencyType.value,
            "virtualValue": 0,
            "transactionDate": convertToIsoString(selectedDatetime.value),
            "isCredit": false,
            "metadata": {
              "isTransfer": true,
              "account2Identifier": selectedSubToAccountIdentifier.value,
              "transactionTypeIdentifier":
                  selectedSubFromAccountIdentifier.value,
              "bookmark": transferBookMark.value
            }, //on web transactionTypeIdentifier passed as empty string
            "reference": "ABC",
            "payerId": userId,
            "payeeId": tenant.value,
            "currentBalanceFor": userId
          },
          {
            "amount": transferamount.value + feesamount.value,
            "fromWallet": selectedSubToAccountIdentifier.value,
            "transactionType": selectedSubToAccountIdentifier.value,
            //pass to account category identifier
            "currency": selectedCurrencyType.value,
            "virtualValue": 0,
            "transactionDate": convertToIsoString(selectedDatetime.value),
            "isCredit": true,
            "metadata": {
              "isTransfer": true,
              "account2Identifier": selectedSubToAccountIdentifier.value,
              "transactionTypeIdentifier": selectedSubToAccountIdentifier.value,
              "bookmark": transferBookMark.value
            }, //on web transactionTypeIdentifier passed as empty string
            "reference": "ABC",
            "payerId": tenant.value,
            "payeeId": userId,
            "onBehalfOfId": userId,
            "currentBalanceFor": userId
          },
        ],
        "areRelatedTransactions": true
      }
    };
    data = addImageToMetadata(data, attachmentModel);
    // if(attachmentModel!=null){
    //   var imageData = attachmentModel!.toJson();
    //   data["data"]["transactions"][0]["metadata"]["image"] =  [imageData];
    //   data["data"]["transactions"][1]["metadata"]["image"] =  [imageData];
    //   data["data"]["transactions"][2]["metadata"]["image"] =  [imageData];
    //   data["data"]["transactions"][3]["metadata"]["image"] =  [imageData];
    // }

    print("hjsftgkyjjf $data");
    transferAmount.clear();
    feesAmount.clear();
    fromAccount.clear();
    toAccount.clear();
    transNotes.clear();
    transDesc.clear();
    bool isSuccess = await TransactionService.addTransaction(payload: data);
    print("dfjhrfsjhfd $isSuccess");
    if (isSuccess) {
      Get.back(result: {"isRefresh": true});
    } else {
      debugPrint('Something went wrong');
    }
  }

  final picker = ImagePicker();
  late File image;
  Future getDocument(ImageSource source, BuildContext context) async {
    const int maxFileSize = 10485760; // exactly 10 MB = 10 * 1024 * 1024

    // Check and request camera permission for camera source
    if (source == ImageSource.camera) {
      PermissionStatus cameraStatus = await Permission.camera.status;

      // If permission is permanently denied
      if (cameraStatus.isPermanentlyDenied) {
        commonWidgets.showPermissionDialog(context, 'Camera');
        return;
      }

      // If denied (first time), request permission
      if (cameraStatus.isDenied) {
        cameraStatus = await Permission.camera.request();
        if (!cameraStatus.isGranted) {
          return;
        }
      }

      if (!cameraStatus.isGranted) {
        return;
      }
    }

    if (source == ImageSource.gallery) {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'jpg',
          'pdf',
          'png',
          'jpeg',
          'webp',
          'heif',
          'heic',
          'avif'
        ],
      );

      if (result != null) {
        File file = File(result.files.single.path ?? "");

        // ✅ File size check
        int sizeInBytes = await file.length();
        if (sizeInBytes > maxFileSize) {
          commonWidgets.showCustomToast(
            Get.context!,
            message: "File too large. Maximum file size is 10 MB",
            icon: Icon(Icons.error_outline, color: colors.white),
            iconBackgroundColor: colors.redColor,
            backgroundColor: colors.errorMessageColor,
            duration: const Duration(seconds: 4),
          );
          return;
        }

        uploadAvatar(file, context);
      }
    } else {
      final pickedFile = await picker.pickImage(source: source);
      if (pickedFile != null) {
        File image = File(pickedFile.path);

        // ✅ File size check
        int sizeInBytes = await image.length();
        if (sizeInBytes > maxFileSize) {
          commonWidgets.showCustomToast(
            Get.context!,
            message: "File too large. Maximum file size is 10 MB",
            icon: Icon(Icons.error_outline, color: colors.white),
            iconBackgroundColor: colors.redColor,
            backgroundColor: colors.errorMessageColor,
            duration: const Duration(seconds: 4),
          );
          return;
        }

        uploadAvatar(image, context);
      }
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

  uploadAvatar(File _image, BuildContext context) async {
    // mark upload start
    try {
      isImageUploading.value = true;
      updateExpenseButtonState();
      updateIncomeButtonState();
    } catch (_) {}
    var uuid = Uuid();
    String fileId = uuid.v4();
    List<String> parts = _image.path.split(".");
    String fileExtension = parts[parts.length - 1];
    String ogFileName =
        parts[parts.length - 2].split("/").last + "." + fileExtension;
    String fileName = "$fileId.$fileExtension";

    AttachmentCredentialsModel? attachCreds = await getSecureStorageToken(
      storageId: "transactionsAttachment",
      fileName: fileName,
    );

    try {
      if (attachCreds.uploadCredentials!.fields!.key != null) {
        String json = await rootBundle.loadString('assets/credentials.json');
        GoogleCloudStorageApi storageApi = GoogleCloudStorageApi(json);
        var fileBytes = _image.readAsBytesSync();
        var storageResponse = await storageApi.save(
            attachCreds.uploadCredentials!.fields!.key ?? "", fileBytes);

        // Fix: Use .value to assign to Rxn<AttachmentModel>
        attachmentModel.value = AttachmentModel(
          downloadUrl: attachCreds.downloadUrl,
          id: fileId,
          name: ogFileName,
          privateUrl: attachCreds.privateUrl,
          publicUrl: attachCreds.uploadCredentials!.publicUrl,
          isNew: true,
          sizeInBytes: fileBytes.length,
        );

        debugPrint(storageResponse.name);
        documentUrl.value = attachCreds.downloadUrl.toString();

        // Optional: Set the image uploaded flag to true
        isImageUploaded.value = true;
      }
    } catch (e) {
      customLoader.showError(error: e.toString());
    } finally {
      try {
        isImageUploading.value = false;
        updateExpenseButtonState();
        updateIncomeButtonState();
      } catch (_) {}
    }
  }

  Future<String> getClipboardText() async {
    ClipboardData? data = await Clipboard.getData('text/plain');
    if (data != null && data.text != null) {
      print('Clipboard text: ${data.text}');
      return data.text.toString();
    } else {
      print('Clipboard is empty or not text');
      return "";
    }
  }

  Future<void> feedMessage() async {
    Map<String, dynamic> data =
        await TransactionService.fetchMessagesFromClipBoard() ?? {};

    if (data.containsKey("message") &&
        data["message"] != null &&
        data["message"] is Map) {
      final message = data["message"];

      String clipboardText = await getClipboardText();
      expenseDesc.text = clipboardText;
      incomeDesc.text = clipboardText;

      if (message.containsKey("category") && message["category"] != null) {
        if (message["subcategory"] != null && message["subcategory"] != "") {
          expenseCategory.text =
              "${message["category"]}/${message["subcategory"]}";
          incomeCategory.text =
              "${message["category"]}/${message["subcategory"]}";
        } else {
          expenseCategory.text = "${message["category"]}";
          incomeCategory.text = "${message["category"]}";
        }
      }

      if (message.containsKey("amount") && message["amount"] != null) {
        expenseAmount.text = message["amount"].toString();
        incomeAmount.text = message["amount"].toString();
      }

      // if (message.containsKey("date") && message["date"] != null) {
      //   selectedDatetime.value = message["date"];
      // }

      if (message.containsKey("bankName") && message["bankName"] != null) {
        expenseAccounts.text = message["bankName"];
        incomeAccounts.text = message["bankName"];
      }
    }

    update();
  }

  String toTitleCase(String text) {
    if (text.isEmpty) return text;
    return text.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  void showCategoryBottomSheet(
    BuildContext context,
    RxList<CategoryRow> categories,
    RxList<CategoryRow> subcategories,
    Function(int) onCategoryTap,
    Function(CategoryRow) onSubCategoryTap,
    bool isIncomeCategories, {
    bool? showSubCategories = true,
    String? alreadySelectedCategory,
  }) {
    final RxInt expandedCategoryIndex = (-1).obs;
    final RxString headerText = 'Category'.obs;

    final selectedCategoryName =
        (alreadySelectedCategory ?? "").split("/").first;

    int selectedCategoryIndex = categories
        .indexWhere((category) => category.displayName == selectedCategoryName);
    if (alreadySelectedCategory!.contains("/")) {
      expandedCategoryIndex.value = selectedCategoryIndex;
    }
    log("0-=0-=0-asasfdasdfjghSAKDLgfhaskgfdakdsgfhdfhadsf =0-=0-=-0=.${alreadySelectedCategory!.contains("/")}  ${alreadySelectedCategory}");
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final itemHeight = 50.0.h; // adjust if needed
        final filteredCategories = categories
            .where((cat) =>
                !(cat.displayName?.toLowerCase().contains('suspense') ?? false))
            .toList();

        final visibleCount =
            filteredCategories.length > 6 ? 6 : filteredCategories.length;
        final sheetHeight = itemHeight * visibleCount + 60.h;

        return Container(
          height: sheetHeight,
          decoration: BoxDecoration(
            color: AppTheme.isLightTheme.value
                ? colors.white
                : colors.accountingCatcolor,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Padding(
                padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 2.w),
                child: Obx(() => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(left: 10.w),
                          child: Text(
                            "category".tr,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w400,
                              fontSize: 15.0.sp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(right: 8.w),
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onTap: () {
                              locator<UserTracing>().trace(
                                  ScreensTracing.backButton,
                                  ScreensTracing.backButton,
                                  ScreensTracing.backButton);
                              Get.back();
                            },
                            child: Padding(
                              padding: EdgeInsets.all(8.0.r),
                              child: Container(
                                width: 22.w,
                                height: 22.h,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: colors.white,
                                    width: 1.5,
                                  ),
                                ),
                                child: Icon(
                                  Icons.close,
                                  color: AppTheme.getBrightness(),
                                  size: 12.sp,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    )),
              ),

              // Body
              Expanded(
                child: Obx(() {
                  final filteredCategories = categories
                      .where((cat) => !(cat.displayName
                              ?.toLowerCase()
                              .contains('suspense') ??
                          false))
                      .toList();

                  return Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: Container(
                          color: colors.containeraccColor,
                          child: Column(
                            children: [
                              Divider(
                                height: 1,
                                thickness: 1.5.w,
                                color: Colors.black,
                              ),
                              Expanded(
                                child: ListView.separated(
                                  itemCount: filteredCategories.length,
                                  separatorBuilder: (_, __) => Divider(
                                    height: 1,
                                    thickness: 1.5.w,
                                    color: Colors.black,
                                  ),
                                  itemBuilder: (context, idx) {
                                    final category = filteredCategories[idx];
                                    final catName =
                                        (category.displayName ?? '').trim();
                                    final normalizedCat = catName.toLowerCase();

                                    final hasSubs = subcategories.any((s) =>
                                        (s.parentCategory?.displayName ?? '')
                                            .trim()
                                            .toLowerCase() ==
                                        normalizedCat);

                                    return Obx(() {
                                      final isExpanded = expandedCategoryIndex
                                                  .value ==
                                              categories.indexOf(category) ||
                                          selectedCategoryIndex == idx;
                                      return InkWell(
                                        onTap: () {
                                          selectedCategoryIndex = idx;
                                          if (!hasSubs ||
                                              showSubCategories != true) {
                                            final originalIndex =
                                                categories.indexOf(category);
                                            onCategoryTap(originalIndex);
                                            locator<UserTracing>().trace(
                                                ScreensTracing.backButton,
                                                ScreensTracing.backButton,
                                                ScreensTracing.backButton);
                                            Get.back();
                                          } else {
                                            final originalIndex =
                                                categories.indexOf(category);
                                            if (expandedCategoryIndex.value ==
                                                originalIndex) {
                                              expandedCategoryIndex.value = -1;
                                              headerText.value = 'Category';
                                            } else {
                                              expandedCategoryIndex.value =
                                                  originalIndex;
                                              headerText.value = 'Sub Category';
                                            }
                                          }
                                        },
                                        child: Container(
                                          color: isExpanded
                                              ? colors.accoutingdropdownColor
                                              : colors.containeraccColor,
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 12.w, vertical: 14.h),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        toTitleCase(catName),
                                                        style:
                                                            GoogleFonts.poppins(
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          fontSize: 13.0.sp,
                                                          color: Colors.white,
                                                        ),
                                                        softWrap: true,
                                                        maxLines: 2,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              if (hasSubs &&
                                                  showSubCategories == true)
                                                Icon(
                                                  isExpanded
                                                      ? Icons
                                                          .keyboard_arrow_left
                                                      : Icons
                                                          .keyboard_arrow_right,
                                                  size: 18.sp,
                                                  color: Colors.white,
                                                ),
                                            ],
                                          ),
                                        ),
                                      );
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      Container(
                        width: 1.0.w,
                        color: Colors.black,
                      ),

                      // Subcategories list
                      Expanded(
                        flex: 1,
                        child: Container(
                          color: colors.black,
                          child: Column(
                            children: [
                              Divider(
                                height: 1,
                                thickness: 1.5.w,
                                color: Colors.black,
                              ),
                              Expanded(
                                child: Obx(() {
                                  final selIndex = expandedCategoryIndex.value;
                                  if (selIndex < 0 ||
                                      selIndex >= categories.length) {
                                    return Center(
                                      child: RichText(
                                        textAlign: TextAlign.center,
                                        text: TextSpan(
                                            text: /* showSubCategories != true && */
                                                selectedCategoryIndex == -1
                                                    ? 'noCategoryText'.tr
                                                    : "Selected Category",
                                            style: GoogleFonts.poppins(
                                              fontSize: 12.0.sp,
                                              color: colors.white,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            children: [
                                              if (selectedCategoryIndex != -1 &&
                                                  selectedCategoryIndex <
                                                      filteredCategories
                                                          .length &&
                                                  !alreadySelectedCategory
                                                      .contains("/"))
                                                TextSpan(
                                                  text:
                                                      '\n${filteredCategories[selectedCategoryIndex].displayName}',
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 12.0.sp,
                                                    color: colors
                                                        .accoutingdropdownColor,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              TextSpan(
                                                text:
                                                    '\n${"selectFromLeft".tr}',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12.0.sp,
                                                  color: colors.white
                                                      .withValues(alpha: 0.5),
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ]),
                                      ),
                                    );
                                  }

                                  final selectedCategory = categories[selIndex];
                                  final normalizedSelected =
                                      (selectedCategory.displayName ?? '')
                                          .trim()
                                          .toLowerCase();

                                  final subs = subcategories
                                      .where((s) =>
                                          (s.parentCategory?.displayName ?? '')
                                              .trim()
                                              .toLowerCase() ==
                                          normalizedSelected)
                                      .toList();

                                  return ListView.separated(
                                    itemCount: subs.length,
                                    separatorBuilder: (_, __) => Divider(
                                      height: 1,
                                      thickness: 1.5.w,
                                      color: Colors.black,
                                    ),
                                    itemBuilder: (context, sIdx) {
                                      final sub = subs[sIdx];
                                      final subName =
                                          (sub.displayName ?? '').trim();
                                      final isSelected = alreadySelectedCategory
                                          .toLowerCase()
                                          .endsWith(
                                              "/${subName.toLowerCase()}");

                                      return InkWell(
                                        onTap: () {
                                          final originalIndex = categories
                                              .indexOf(selectedCategory);
                                          onCategoryTap(originalIndex);
                                          filteredSubCategories.value =
                                              subcategories
                                                  .where((s) =>
                                                      (s.parentCategory
                                                                  ?.displayName ??
                                                              '')
                                                          .trim()
                                                          .toLowerCase() ==
                                                      normalizedSelected)
                                                  .toList();
                                          onSubCategoryTap(sub);
                                        },
                                        child: Container(
                                          width: double.infinity,
                                          color: isSelected
                                              ? colors.accoutingdropdownColor
                                              : colors.containeraccColor,
                                          // color: colors.blueColor,
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 12.w, vertical: 15.h),
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            toTitleCase(subName),
                                            maxLines: 2,
                                            softWrap: true,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w400,
                                              fontSize: 12.0.sp,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                }),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }

  //dropdown

  showCategoriesDialog(
      BuildContext context,
      RxList<CategoryRow> categories,
      RxList<CategoryRow> subcategories,
      Function(int) onCategoryTap,
      Function(int) onSubCategoryTap,
      bool isIncomeCategories) {
    // if(accountingController.accountsCategories.isEmpty){
    //   accountingController.getCategories(quiet: true);
    // }
    showDialog(
      useSafeArea: true,
      barrierDismissible: true,
      context: context,
      builder: (context) {
        return AlertDialog(
          insetPadding: EdgeInsets.only(right: 12, left: 12),
          backgroundColor: AppTheme.isLightTheme.value
              ? colors.white
              : colors.ScaffoldGradient1,
          contentPadding: EdgeInsets.zero,
          content: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppTheme.isLightTheme.value
                  ? colors.white
                  : colors.ScaffoldGradient1,
            ),
            height: Get.height * 0.6,
            width: double.maxFinite,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(
                  () => categories.isNotEmpty
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Container(
                                height: Get.height * 0.5,
                                child: ListView.builder(
                                  itemCount: categories.length,
                                  shrinkWrap: true,
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                    return InkWell(
                                      onTap: () {
                                        onCategoryTap(index);
                                        //filter sub categories
                                        filteredSubCategories.clear();
                                        filteredSubCategories.value =
                                            subcategories
                                                .where((sac) =>
                                                    sac.parentCategory
                                                        ?.displayName
                                                        .toString() ==
                                                    categories[index]
                                                        .displayName
                                                        .toString())
                                                .toList();

                                        if (filteredSubCategories.length == 0) {
                                          locator<UserTracing>().trace(
                                              ScreensTracing.backButton,
                                              ScreensTracing.backButton,
                                              ScreensTracing.backButton);
                                          Get.back();
                                        }
                                      },
                                      child: Obx(() {
                                        return Container(
                                          height: 35,
                                          // width: Get.width * 0.55,
                                          color: selectedCategoryIndex.value ==
                                                  index
                                              ? AppTheme.getSecondaryBackground(
                                                  lightThemecolor: colors
                                                      .lightGreyContainerColor)
                                              : colors.transparent,
                                          child: Row(
                                            children: [
                                              SizedBox(
                                                width: Get.width * 0.34,
                                                child: commonWidgets.mediumText(
                                                    text: categories[index]
                                                        .displayName,
                                                    Color: AppTheme.getBrightness(
                                                        lightThemecolor: colors
                                                            .darkGreyFont),
                                                    OverFlow:
                                                        TextOverflow.ellipsis,
                                                    fontSize: 15.0,
                                                    fontWeight:
                                                        FontWeight.w400),
                                              ),
                                              2.width,
                                              Visibility(
                                                visible: subcategories
                                                        .where((sac) =>
                                                            sac.parentCategory
                                                                ?.displayName
                                                                .toString() ==
                                                            categories[index]
                                                                .displayName
                                                                .toString())
                                                        .toList()
                                                        .length >
                                                    0,
                                                child: Icon(
                                                  Icons.arrow_forward_ios,
                                                  color: AppTheme.getBrightness(
                                                      lightThemecolor:
                                                          colors.darkGreyIcon),
                                                  size: 15,
                                                ),
                                              )
                                            ],
                                          ),
                                        );
                                      }),
                                    );
                                  },
                                ),
                              ),
                            ),
                            20.width,
                            Obx(
                              () => selectedCategoryIndex.value != -1 ||
                                      selectedIncomeCategoryIddex != -1
                                  ? Expanded(
                                      child: Obx(() {
                                        return filteredSubCategories.length > 0
                                            ? ListView.builder(
                                                itemCount: filteredSubCategories
                                                    .length,
                                                shrinkWrap: true,
                                                itemBuilder:
                                                    (BuildContext context,
                                                        int index) {
                                                  return InkWell(
                                                    onTap: () {
                                                      onSubCategoryTap(index);

                                                      // subCategoryIdentifier.value =
                                                      //     categoryWiseList[index]
                                                      //         .identifier;
                                                      // if (!textEditingController.text
                                                      //     .contains("/")) {
                                                      //   textEditingController.text +=
                                                      //       "/${controller.filteredSubCategories[index].name}";
                                                      // }
                                                      // Get.back();
                                                    },
                                                    child: SizedBox(
                                                      height: 35,
                                                      // width: Get.width * 0.4,
                                                      child: Center(
                                                        child: Row(
                                                          children: [
                                                            SizedBox(
                                                              width: Get.width *
                                                                  0.39,
                                                              child: commonWidgets
                                                                  .mediumText(
                                                                text: filteredSubCategories[
                                                                        index]
                                                                    .displayName,
                                                                Color: AppTheme
                                                                    .getBrightness(
                                                                        lightThemecolor:
                                                                            colors.darkGreyFont),
                                                                fontSize: 16.0,
                                                                OverFlow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                },
                                              )
                                            : SizedBox(
                                                height: 35,
                                                // width: Get.width * 0.4,
                                                /*          child: Center(
                                                  child: Row(
                                                    children: [
                                                      commonWidgets.mediumText(
                                                        text: "No sub category",
                                                        Color:
                                                            colors.darkGreyFont,
                                                        fontSize: 16.0,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                    ],
                                                  ),
                                                ),*/
                                              );
                                      }),
                                    )
                                  : SizedBox(
                                      height: 35,
                                      // width: Get.width * 0.4,
                                      // child: Center(
                                      //   child: Row(
                                      //     children: [
                                      //       commonWidgets.mediumText(
                                      //         text: "Select a category",
                                      //         Color: colors.darkGreyFont,
                                      //         fontSize: 16.0,
                                      //         fontWeight: FontWeight.w400,
                                      //       ),
                                      //     ],
                                      //   ),
                                      // ),
                                    ),
                            ),
                          ],
                        )
                      : Container(
                          height: Get.height * 0.5,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: colors.blueColor,
                            ),
                          ),
                        ),
                ),
                Spacer(),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        // Get.to(() => AddSubCategoryView(
                        //       categoryType:
                        //           isIncomeCategories ? 'Income' : 'Expense',
                        //     ));
                      },
                      child: !isSubCategoryOff
                          ? Container(
                              padding: EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundColor: const Color(0xff6750A4)
                                        .withOpacity(0.08),
                                    child: Icon(
                                      Icons.add,
                                      color: colors.blueColor,
                                    ),
                                  ),
                                  5.width,
                                  commonWidgets.mediumText(
                                      text: "Sub Category",
                                      fontWeight: FontWeight.w400,
                                      fontSize: 14.0,
                                      Color: colors.blueColor),
                                ],
                              ),
                            )
                          : SizedBox(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future showOptions(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [colors.ScaffoldGradient1, colors.ScaffoldGradient2],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag indicator
            Container(
              width: 35.w,
              height: 3.h,
              decoration: BoxDecoration(
                color: colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 12.h),
            // Gallery option
            _buildBottomSheetOption(
              context: context,
              icon: Icons.photo_library_outlined,
              title: 'gallery'.tr,
              onTap: () {
                Navigator.of(context).pop();
                getDocument(ImageSource.gallery, context);
              },
            ),
            Divider(color: Colors.white.withOpacity(0.15), height: 1),
            // Camera option
            _buildBottomSheetOption(
              context: context,
              icon: Icons.camera_alt_outlined,
              title: 'camera'.tr,
              onTap: () {
                Navigator.of(context).pop();
                getDocument(ImageSource.camera, context);
              },
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSheetOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
        child: Row(
          children: [
            Icon(
              icon,
              color: colors.white,
              size: 22.r,
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: colors.white,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  prefixAmountDropdown() => Container(
        padding: EdgeInsets.all(8.r),
        margin: EdgeInsets.only(left: 5.w, top: 10.h, bottom: 10.h, right: 0.w),
        child: Text(
          "₹",
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w400,
            color: colors.white,
          ),
        ),
      );

  // prefixAmountDropdown() => PopupMenuButton<String>(
  //       offset: Offset(10.0, 45),
  //       color: Color(0xff0069CA),
  //       icon: Container(
  //         padding: EdgeInsets.all(4),
  //         decoration: BoxDecoration(
  //           color: Colors.white,
  //           borderRadius: BorderRadius.circular(4.0.r),
  //         ),
  //         child: Icon(
  //           selectedIcon.value,
  //           color: colors.black,
  //         ),
  //       ),
  //       itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
  //         PopupMenuItem(
  //           value: "₹",
  //           child: commonWidgets.mediumText(text: "₹ Rupees"),
  //           onTap: () {
  //             selectedIcon.value = Icons.currency_rupee;
  //           },
  //         ),
  //         PopupMenuItem(
  //           value: "\$",
  //           child: commonWidgets.mediumText(text: "\$ Dollor(US)"),
  //           onTap: () {
  //             selectedIcon.value = Icons.attach_money;
  //           },
  //         ),
  //       ],
  //     );

  // suffixAmountIcon(RxBool showField) => InkWell(
  //       onTap: () {
  //         toggleField(showField);
  //       },
  //       child: Container(
  //         height: showField.value ? 24.0.h : .0.h,
  //         width: showField.value ? 24.0.w : 2.0.w,
  //         margin: EdgeInsets.only(right: 10.w),
  //         decoration: BoxDecoration(
  //           color: const Color(0xff0069CA),
  //           shape: BoxShape.circle,
  //         ),
  //         child: Icon(
  //           showField.value ? Icons.remove : Icons.add,
  //           color: Colors.white,
  //           size: 20.sp,
  //         ),
  //       ),
  //     );
}
