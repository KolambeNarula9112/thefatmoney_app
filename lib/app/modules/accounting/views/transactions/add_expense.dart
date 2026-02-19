import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nb_utils/nb_utils.dart';

import '../../../../../di/di.dart';
import '../../../../core/constants/asset_url.dart';
import '../../../../data/models/attachment/attachment_model.dart';
import '../../../../data/models/users/user_model.dart';
import '../../../../data/models/wallet/categories_model.dart';
import '../../../../data/services/transaction_service.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/common_widgets/calculator.dart';
import '../../../../utils/date_utils.dart';
import '../../../../utils/storage/prefs_key.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../../Settings/controllers/settings_controller.dart';
import '../../../new_acc_dashboard/controller/acc_bottom_bar_controller.dart';
import '../../controllers/accounting_controller.dart';
import '../../controllers/accounting_dash_board_controller.dart';
import '../../controllers/add_entries_controller.dart';
import '../../controllers/loading_controller.dart';
import '../../controllers/new_transaction_controller.dart';
import '../../controllers/stats_controller.dart';

class AddExpense extends StatefulWidget {
  dynamic record;
  String? action;
  String? type;
  String? view;

  AddExpense(
      {super.key,
      required this.record,
      required this.action,
      this.type,
      this.view});

  @override
  State<AddExpense> createState() => _AddExpenseState();
}

class _AddExpenseState extends State<AddExpense> {
  final AddEntriesController controller = AddEntriesController.to;
  final accountingController = Get.find<AccountingController>();
  SettingsController settingsController = Get.find<SettingsController>();
  final dashboardController = Get.find<AccountingDashboardController>();
  final statsController = Get.find<StatsController>();
  final addEntriesController = Get.find<AddEntriesController>();
  final bottomController = Get.find<AccBottomBarController>();
  final loadingController = Get.find<LoadingController>();

  NewTransactionController transactionsController =
      Get.find<NewTransactionController>();

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    controller.getSettingsConfig();

    _scrollController.addListener(() {
      if (controller.expenseAmountFocusNode.hasFocus) {
        controller.expenseAmountFocusNode.unfocus();
      }
    });

    // Clear remarks when note field loses focus
    controller.expenseNoteFocusNode.addListener(() {
      if (!controller.expenseNoteFocusNode.hasFocus) {
        controller.remarksData.clear();
        controller.lastRemarksQuery = "";
        controller.update();
      }
    });

    // controller.documentUrl.value = "";
    // controller.attachmentModel.value = null;
    // // --------------------------
    bool isNewEntry = widget.record["calendarDate"] != "" &&
        widget.record["calendarDate"] != null &&
        widget.record["transactionDate"] == "";

    if (isNewEntry) {
      controller.expenseDocumentUrl.value = "";
      controller.expenseAttachmentModel.value = null;
      controller.expenseDocumentUrl.refresh();
      controller.expenseAttachmentModel.refresh();
    }
    if (widget.record["calendarDate"] != "" &&
        widget.record["calendarDate"] != null) {
      // setting up calendar date to open add transaction entriy with selected calendar date
      controller.selectedDatetime.value = formatDate(
          widget.record["calendarDate"].toString(), "dd MMM yy (EEE) hh:mm a");

      // clean-up widget.record["calendarDate"], as not needed but needs to verify
      // widget.record["calendarDate"] = null;
      return; // Exit here if only calendarDate is provided (likely for new entries from calendar)
    }

    if (widget.record["transactionDate"] != "") {
      if (widget.action == "duplicate") {
        controller.selectedDatetime.value =
            formatDate(DateTime.now().toString(), "dd MMM yy (EEE) hh:mm a");
      } else {
        controller.selectedDatetime.value = formatDate(
            widget.record["transactionDate"].toString(),
            "dd MMM yy (EEE) hh:mm a");
      }

      // productId: The unique identifier of the category (used for backend/database reference)
      // productName: The display name of the category (category name shown to users and in reports)
      CategoryRow? accountCategory = accountingController.categories
          .firstWhereOrNull((ac) =>
              ac.identifier == widget.record['productId']); // <-- use productId

      if (accountCategory != null) {
        String parentCategoryName = "";
        if (accountCategory.parentCategory.toString() != "null") {
          parentCategoryName =
              accountCategory.parentCategory!.displayName.toString() + "/";
        }
        controller.expenseAccounts.text =
            parentCategoryName + (accountCategory.displayName ?? "");
        //selectedAccountIdentifier,selectedSubAccountIdentifier : any one
        controller.selectedSubAccountIdentifier.value =
            accountCategory.identifier ?? "";
        // controller.secondExpenseAccounts.text = accountCategory.displayName; //multi disabled when duplicating
      }

      controller.expenseCategory.text =
          widget.record['transactionTypeDetail']['name'];
      //selectedSubCategoryIdentifier,selectedCategoryIdentifier : any one
      if (widget.record['transactionTypeDetail']['identifier'] != null) {
        CategoryRow? category = accountingController.categories
            .firstWhereOrNull((ac) =>
                ac.identifier ==
                widget.record['transactionTypeDetail']['identifier']);
        if (category != null) {
          String parentCategoryName = "";
          if (category.parentCategory.toString() != "null") {
            parentCategoryName =
                category.parentCategory!.displayName.toString() + "/";
          }
          controller.expenseCategory.text =
              parentCategoryName + (category.displayName ?? "");
        }
        controller.selectedSubCategoryIdentifier.value =
            widget.record['transactionTypeDetail']['identifier'];
      }
      controller.expenseAmount.text = widget.record['amount'].toString();
      // controller.secondExpenseAmount.text = widget.record['amount'].toString();  //multi disabled when duplicating
      controller.expenseNote.text = widget.record['remark'];
      controller.expenseDesc.text = widget.record['description'];

      if (widget.record['metadata'] != null &&
          widget.record['metadata']['source'] != null) {
        // controller.isAmountDisabled.value = true;
        // controller.isAmountDisabled.refresh();
        if (widget.action == "duplicate") {
          controller.source.value = "";
        } else {
          controller.source.value = widget.record['metadata']['source'];
        }
      }

      //image not required (same on web)
      if (widget.record['metadata'] != null &&
          widget.record['metadata']['image'] != null) {
        if (widget.record['metadata']['image'].isNotEmpty) {
          var imageData = widget.record['metadata']['image'][0];
          if (imageData != null) {
            controller.expenseDocumentUrl.value =
                imageData["downloadUrl"] ?? "";
            controller.expenseAttachmentModel.value = AttachmentModel(
              downloadUrl: imageData["downloadUrl"] ?? "",
              id: imageData["id"] ?? "",
              name: imageData["name"] ?? "",
              privateUrl: imageData["privateUrl"] ?? "",
              publicUrl: imageData["publicUrl"] ?? "",
              isNew: imageData["new"] ?? false,
              sizeInBytes: imageData["sizeInBytes"] ?? 0,
            );
          }
        }
      }

      if (widget.action.toString() == "edit") {
        if (widget.record["metadata"] != null) {
          if (widget.record["metadata"].containsKey("isMultiTransaction")) {
            controller.showSecondTextField.value =
                widget.record['metadata']['isMultiTransaction'];
            controller.expenseAmount.text =
                widget.record['metadata']["amount"].toString();
            controller.secondExpenseAmount.text =
                widget.record['metadata']["amount2"].toString();

            CategoryRow? accountCategory = accountingController.categories
                .firstWhereOrNull((ac) =>
                    ac.identifier ==
                    widget.record['metadata']['account2Identifier']);

            if (accountCategory != null) {
              String parentCategoryName = "";
              if (accountCategory.parentCategory.toString() != "null") {
                parentCategoryName =
                    accountCategory.parentCategory!.displayName.toString() +
                        "/";
              }
              controller.secondExpenseAccounts.text =
                  parentCategoryName + (accountCategory.displayName ?? "");
              controller.selectedSubSecondAccountIdentifier.value =
                  accountCategory.identifier ?? "";
            }
          }
        }
      }
    } else {
      // Automatically select the date and time

      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.SelectDateTime(context: context);
      });
    }
    // getClipBoardText();
  }

  getClipBoardText() async {
    String text = await controller.getClipboardText();
    if (text.isNotEmpty) {
      if (Platform.isAndroid) {
        _showPasteDialog(context);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    controller.expenseAmount.clear();
    controller.secondExpenseAmount.clear();
    controller.expenseAccounts.clear();
    controller.secondExpenseAccounts.clear();
    controller.expenseCategory.clear();
    controller.expenseNote.clear();
    controller.expenseDesc.clear();
    controller.expenseDocumentUrl.value = "";
    controller.expenseAttachmentModel.value = null;
    controller.source.value = "";
    // Don't clear remarksData here - it's cleared in controller's clearValues() and onClose()
    super.dispose();
  }

  String toTitleCase(String text) {
    if (text.isEmpty) return text;
    return text.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  void _showPasteDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return WillPopScope(
          onWillPop: () async {
            // try {
            //   await Clipboard.setData(const ClipboardData(text: ''));
            // } catch (e) {
            //   debugPrint('Error clearing clipboard on back press: $e');
            // }
            return true;
          },
          child: Dialog(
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
                  Text(
                    'pasteText'.tr,
                    style: TextStyle(
                      fontSize: 12.0.sp,
                      color: colors.white,
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20.h),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDialogButton(
                          text: 'allow'.tr,
                          isPrimary: true,
                          onPressed: () {
                            controller.feedMessage();
                            setState(() {});
                            Navigator.pop(dialogContext);
                            Get.focusScope?.unfocus();
                          },
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: _buildDialogButton(
                          text: 'dontAllow'.tr,
                          isPrimary: false,
                          onPressed: () async {
                            Navigator.pop(dialogContext);

                            // try {
                            //   await Clipboard.setData(
                            //       const ClipboardData(text: ''));
                            // } catch (e) {
                            //   debugPrint('Error clearing clipboard: $e');
                            // }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDialogButton({
    required String text,
    required bool isPrimary,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      onLongPress: onPressed,
      child: Container(
        height: 40.h,
        decoration: BoxDecoration(
          color: isPrimary ? colors.blueColor : Colors.transparent,
          border: isPrimary ? null : Border.all(color: Colors.white),
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String currentUserStr = box.read(PrefsKey.currentUser);
    dynamic currentUserJson = jsonDecode(currentUserStr);
    UserModel currentUser = UserModel.fromJson(currentUserJson);
    //        controller.documentUrl.value = ""; // Reset on every build for safety
    // controller.attachmentModel.value = null;
    // debugPrint("HELLOO ${settingsController.isSubCategoryOff.value}");
    controller.selectedAccountsIndex.value = (-1);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20.h),
                  Obx(() {
                    return commonWidgets.textField(
                      onTap: widget.action.toString() != "edit"
                          ? () {
                              controller.selectDateTime(context: context);
                            }
                          : () {},
                      labelText: "${"dateAndTime".tr}*",
                      hintText: controller.selectedDatetime.value,
                      hintTextStyle: widget.action.toString() != "edit"
                          ? GoogleFonts.poppins(
                              fontSize: 14.0, fontWeight: FontWeight.w400)
                          : GoogleFonts.poppins(
                              color: colors.lightBorder,
                              fontSize: 14.0,
                              fontWeight: FontWeight.w400),
                      controller: TextEditingController(
                          text: controller.selectedDatetime.value),
                      // keyboardType: TextInputType.emailAddress,
                      readOnly: true,
                      suffixIcon: Container(
                          height: 32.h,
                          width: 32.w,
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                              color: Color(0xff0069CA), shape: BoxShape.circle),
                          child: Image.asset(
                            AssetUrl.dateTimePicker,
                            color: Colors.white,
                            scale: 3.5,
                          )),
                      isActive: true,
                    );
                  }),
                  20.height,
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Obx(
                              () => commonWidgets.textField(
                                readOnly: widget.record['transactionTypeDetail']
                                            ['name'] ==
                                        'Suspense'
                                    ? false
                                    : controller.isAmountDisabled.value,
                                prefixIcon: Container(
                                  width: 30.w,
                                  padding:
                                      EdgeInsets.only(left: 0.w, right: 8.w),
                                  alignment: Alignment.centerLeft,
                                  child: controller.prefixAmountDropdown(),
                                ),
                                decoration: InputDecoration(
                                  contentPadding: EdgeInsets.symmetric(
                                      vertical: 16.h, horizontal: 8.w),
                                  prefixIconConstraints: BoxConstraints(
                                    minWidth: 30.w,
                                    maxWidth: 35.w,
                                  ),
                                ),
                                controller: controller.expenseAmount,
                                focusNode: controller.expenseAmountFocusNode,
                                //                 suffixIcon: widget.record["transactionDate"] == ""
                                // ? !controller.showSecondTextField.value
                                //     ? SizedBox.shrink(
                                //         child: controller.suffixAmountIcon(
                                //           controller.showSecondTextField,
                                //         ),
                                //       )
                                //     : null
                                // : null,
                                maxLength: 10,
                                showCounter: false,
                                inputFormat: [
                                  FilteringTextInputFormatter.allow(RegExp(
                                      r'^\d+\.?\d{0,2}')), // Only alphanumeric characters are allowed
                                ],
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        signed: false, decimal: true),
                                labelText: controller.showSecondTextField.value
                                    ? "amount1*".tr
                                    : "${"amount".tr}*",
                                hintText: "",
                                onTap: () =>
                                    controller.showCalculator.value = true,
                              ),
                            ),
                            Obx(() => controller.selectedIcon.value ==
                                    Icons.attach_money
                                ? commonWidgets.regularText(
                                    text:
                                        'Exchange Rate: ${controller.exhangeRate.value},Amount :₹${controller.expenseamount.value}')
                                : SizedBox()),
                          ],
                        ),
                      ),
                      Obx(
                        () => !controller.showSecondTextField.value
                            ? 0.width
                            : 10.width,
                      ),
                      //Todo Implement multiple
                      Obx(() {
                        return Visibility(
                          visible: controller.showSecondTextField.value,
                          child: Expanded(
                            child: Column(
                              children: [
                                commonWidgets.textField(
                                  readOnly: controller.isAmountDisabled.value,
                                  prefixIcon: Obx(
                                      () => controller.prefixAmountDropdown()),
                                  controller: controller.secondExpenseAmount,
                                  // suffixIcon: controller.showSecondTextField.value &&
                                  //         widget.action.toString() != "edit"
                                  //     ? controller.suffixAmountIcon(
                                  //         controller.showSecondTextField)
                                  //     : null,
                                  inputFormat: [
                                    FilteringTextInputFormatter.allow(RegExp(
                                        '[a-zA-Z0-9.]')), // Only alphanumeric characters are allowed
                                  ],
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          signed: false, decimal: true),
                                  labelText: "Amount2*",
                                  hintText: "",
                                  onTap: () =>
                                      controller.showCalculator.value = true,
                                ),
                                Obx(() => controller.selectedIcon.value ==
                                        Icons.attach_money
                                    ? commonWidgets.regularText(
                                        text:
                                            'Exchange Rate: ${controller.exhangeRate.value},Amount :₹${controller.secondexpenseamount.value}')
                                    : SizedBox()),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                  Obx(
                    () => controller.showCalculator.value
                        ? Calculator(
                            onOk: (res) {
                              if (res!.isNotEmpty) {
                                controller.expenseAmount.text = res;
                              }

                              controller.showCalculator.value = false;
                            },
                          )
                        : SizedBox(),
                  ),
                  20.height,
                  Row(
                    children: [
                      Expanded(
                        child: Obx(
                          () => commonWidgets.textField(
                            labelText: controller.showSecondTextField.value
                                ? "account1*".tr
                                : "${"account".tr}*",
                            hintText: controller.expenseAccounts.text.isEmpty
                                ? "selectAccount".tr
                                : null, // Only show hint when empty
                            readOnly: true,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            hintTextStyle:
                                TextStyle(color: AppTheme.getBrightness()),
                            onTap: widget.action == "edit"
                                ? () {}
                                : () {
                                    controller.showCalculator.value = false;
                                    controller.showAccountCategoryDialog(
                                      context,
                                      controller.selectedAccountsIndex,
                                      (index) {
                                        controller.selectedAccountsIndex.value =
                                            index;
                                        controller.selectedAccountIdentifier
                                            .value = accountingController
                                                .accountsCategories[index]
                                                .identifier ??
                                            "";
                                        controller.expenseAccounts.text =
                                            accountingController
                                                    .accountsCategories[index]
                                                    .displayName ??
                                                "";
                                      },
                                      (index) {
                                        controller.selectedSubAccountIdentifier
                                            .value = controller
                                                .filteredSubAccountsCategories[
                                                    index]
                                                .identifier ??
                                            "";

                                        controller.selectedSubAccountIdentifier
                                            .value = controller
                                                .filteredSubAccountsCategories[
                                                    index]
                                                .identifier ??
                                            "";

                                        final rawSubAccountName = controller
                                                .filteredSubAccountsCategories[
                                                    index]
                                                .displayName ??
                                            "";

                                        final formattedSubName = commonWidgets
                                            .formatSubAccountNameWithoutMask(
                                                rawSubAccountName);

                                        if (!controller.expenseAccounts.text
                                            .contains("/")) {
                                          controller.expenseAccounts.text +=
                                              "/$formattedSubName";
                                        } else {
                                          controller.expenseAccounts.text =
                                              controller.expenseAccounts.text
                                                      .split("/")[0] +
                                                  "/$formattedSubName";
                                        }
                                        locator<UserTracing>().trace(
                                            ScreensTracing.backButton,
                                            ScreensTracing.backButton,
                                            ScreensTracing.backButton);

                                        Get.back();
                                      },
                                      accountingController:
                                          accountingController,
                                      alreadySelectdAccount:
                                          controller.expenseAccounts.text,
                                    );
                                  },
                            controller: controller.expenseAccounts,
                            suffixIcon: InkWell(
                              onTap: widget.action == "edit"
                                  ? () {}
                                  : () {
                                      controller.showAccountCategoryDialog(
                                          context,
                                          controller.selectedAccountsIndex,
                                          (index) {
                                        controller.selectedAccountsIndex.value =
                                            index;
                                        controller.selectedAccountIdentifier
                                            .value = accountingController
                                                .accountsCategories[index]
                                                .identifier ??
                                            "";

                                        controller.expenseAccounts.text =
                                            accountingController
                                                    .accountsCategories[index]
                                                    .displayName ??
                                                "";
                                      }, (index) {
                                        controller.selectedSubAccountIdentifier
                                            .value = controller
                                                .filteredSubAccountsCategories[
                                                    index]
                                                .identifier ??
                                            "";

                                        if (!controller.expenseAccounts.text
                                            .contains("/")) {
                                          controller.expenseAccounts.text +=
                                              "/${controller.filteredSubAccountsCategories[index].displayName}";
                                        } else {
                                          controller
                                              .expenseAccounts.text = controller
                                                  .expenseAccounts.text
                                                  .split("/")[0] +
                                              "/${controller.filteredSubAccountsCategories[index].displayName}";
                                        }
                                        locator<UserTracing>().trace(
                                            ScreensTracing.backButton,
                                            ScreensTracing.backButton,
                                            ScreensTracing.backButton);

                                        Get.back();
                                      },
                                          accountingController:
                                              accountingController,
                                          alreadySelectdAccount:
                                              controller.expenseAccounts.text);
                                    },
                              child: Icon(
                                Icons.arrow_drop_down,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Obx(
                        () => !controller.showSecondTextField.value
                            ? 0.width
                            : 10.width,
                      ),
                      Obx(
                        () => Visibility(
                          visible: controller.showSecondTextField.value,
                          child: Expanded(
                            child: commonWidgets.textField(
                              labelText: "Account2*",
                              hintText:
                                  controller.secondExpenseAccounts.text.isEmpty
                                      ? "Select Account"
                                      : null,
                              readOnly: true,
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              hintTextStyle:
                                  TextStyle(color: AppTheme.getBrightness()),
                              onTap: () {
                                controller.showCalculator.value = false;

                                controller.showAccountCategoryDialog(context,
                                    controller.selectedSecondAccountsIndex,
                                    (index) {
                                  controller.selectedSecondAccountsIndex.value =
                                      index;
                                  controller.selectedSecondAccountIdentifier
                                      .value = accountingController
                                          .accountsCategories[index]
                                          .identifier ??
                                      "";
                                  controller.secondExpenseAccounts.text =
                                      accountingController
                                              .accountsCategories[index]
                                              .displayName ??
                                          "";
                                }, (index) {
                                  controller.selectedSubSecondAccountIdentifier
                                      .value = controller
                                          .filteredSubAccountsCategories[index]
                                          .identifier ??
                                      "";
                                  if (!controller.secondExpenseAccounts.text
                                      .contains("/")) {
                                    controller.secondExpenseAccounts.text +=
                                        "/${controller.filteredSubAccountsCategories[index].displayName}";
                                  } else {
                                    controller
                                        .secondExpenseAccounts.text = controller
                                            .secondExpenseAccounts.text
                                            .split("/")[0] +
                                        "/${controller.filteredSubAccountsCategories[index].displayName}";
                                  }
                                  locator<UserTracing>().trace(
                                      ScreensTracing.backButton,
                                      ScreensTracing.backButton,
                                      ScreensTracing.backButton);
                                  Get.back();
                                },
                                    accountingController: accountingController,
                                    alreadySelectdAccount:
                                        controller.secondExpenseAccounts.text);
                              },
                              controller: controller.secondExpenseAccounts,
                              suffixIcon: InkWell(
                                onTap: () {
                                  controller.showCalculator.value = false;
                                  controller.showAccountCategoryDialog(context,
                                      controller.selectedSecondAccountsIndex,
                                      (index) {
                                    controller.selectedSecondAccountsIndex
                                        .value = index;
                                    controller.selectedSecondAccountIdentifier
                                        .value = accountingController
                                            .accountsCategories[index]
                                            .identifier ??
                                        "";
                                    controller.secondExpenseAccounts.text =
                                        accountingController
                                                .accountsCategories[index]
                                                .displayName ??
                                            "";
                                  }, (index) {
                                    controller
                                        .selectedSubSecondAccountIdentifier
                                        .value = controller
                                            .filteredSubAccountsCategories[
                                                index]
                                            .identifier ??
                                        "";
                                    if (!controller.secondExpenseAccounts.text
                                        .contains("/")) {
                                      controller.secondExpenseAccounts.text +=
                                          "/${controller.filteredSubAccountsCategories[index].displayName}";
                                    } else {
                                      controller.secondExpenseAccounts
                                          .text = controller
                                              .secondExpenseAccounts.text
                                              .split("/")[0] +
                                          "/${controller.filteredSubAccountsCategories[index].displayName}";
                                    }
                                    locator<UserTracing>().trace(
                                        ScreensTracing.backButton,
                                        ScreensTracing.backButton,
                                        ScreensTracing.backButton);
                                    Get.back();
                                  },
                                      accountingController:
                                          accountingController,
                                      alreadySelectdAccount: controller
                                          .secondExpenseAccounts.text);
                                },
                                child: Icon(Icons.arrow_drop_down,
                                    color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  //using name instead of index
                  20.height,
                  commonWidgets.textField(
                    labelText: "${"category".tr}*",
                    hintText: controller.expenseCategory.text.isEmpty
                        ? "selectCategory".tr
                        : null, // Hint only when empty
                    readOnly: true,
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    hintTextStyle: TextStyle(color: AppTheme.getBrightness()),
                    onTap: () {
                      // controller.showCategoriesDialog(
                      //     context,
                      //     accountingController.expenseCategories,
                      //     accountingController.subExpenseCategories, (index) {
                      //   controller.selectedCategoryIndex.value = index;
                      //   controller.selectedCategoryIdentifier.value =
                      //       accountingController.expenseCategories[index].identifier;
                      //   controller.expenseCategory.text =
                      //       accountingController.expenseCategories[index].name;

                      //   controller.selectedSubCategoryIdentifier.value = "";
                      // }, (index) {
                      //   controller.selectedSubCategoryIdentifier.value =
                      //       controller.filteredSubCategories[index].identifier;
                      //   if (!controller.expenseCategory.text.contains("/")) {
                      //     controller.expenseCategory.text +=
                      //         "/${controller.filteredSubCategories[index].name}";
                      //   } else {
                      //     controller.expenseCategory.text =
                      //         controller.expenseCategory.text.split("/")[0] +
                      //             "/${controller.filteredSubCategories[index].name}";
                      //   }
                      //   Get.back();
                      // }, false);

                      final tempSetting = box.read(PrefsKey.settings);
                      String subCategory =
                          tempSetting["categorySettings"]["subCategory"];

                      if (subCategory == "on") {
                        controller.showCategoryBottomSheet(
                          context,
                          accountingController.expenseCategories,
                          accountingController.subExpenseCategories,
                          (index) {
                            controller.selectedCategoryIndex.value = index;
                            controller.selectedCategoryIdentifier.value =
                                accountingController
                                        .expenseCategories[index].identifier ??
                                    "";

                            controller.expenseCategory.text = toTitleCase(
                                accountingController
                                        .expenseCategories[index].displayName ??
                                    "");
                            controller.selectedSubCategoryIdentifier.value = "";
                          },
                          (sub) {
                            controller.selectedSubCategoryIdentifier.value =
                                sub.identifier ?? "";
                            if (!controller.expenseCategory.text
                                .contains("/")) {
                              controller.expenseCategory.text +=
                                  "/${toTitleCase(sub.displayName ?? "")}";
                            } else {
                              controller.expenseCategory.text = controller
                                      .expenseCategory.text
                                      .split("/")[0] +
                                  "/${sub.displayName}";
                            }
                            locator<UserTracing>().trace(
                                ScreensTracing.backButton,
                                ScreensTracing.backButton,
                                ScreensTracing.backButton);
                            Get.back();
                          },
                          false,
                          alreadySelectedCategory:
                              controller.expenseCategory.text,
                        );
                      } else {
                        controller.showCategoryBottomSheet(
                          context,
                          accountingController.expenseCategories,
                          accountingController.subExpenseCategories,
                          (index) {
                            controller.selectedCategoryIndex.value = index;
                            controller.selectedCategoryIdentifier.value =
                                accountingController
                                        .expenseCategories[index].identifier ??
                                    "";
                            controller.expenseCategory.text =
                                accountingController
                                        .expenseCategories[index].displayName ??
                                    "";

                            controller.selectedSubCategoryIdentifier.value = "";
                            locator<UserTracing>().trace(
                                ScreensTracing.backButton,
                                ScreensTracing.backButton,
                                ScreensTracing.backButton);
                            Get.back();
                          },
                          (index) {
                            // controller.selectedSubCategoryIdentifier.value =
                            //     controller.filteredSubCategories[index].identifier;
                            // if (!controller.expenseCategory.text.contains("/")) {
                            //   controller.expenseCategory.text +=
                            //       "/${controller.filteredSubCategories[index].name}";
                            // } else {
                            //   controller.expenseCategory.text = controller
                            //           .expenseCategory.text
                            //           .split("/")[0] +
                            //       "/${controller.filteredSubCategories[index].name}";
                            // }
                            // Get.back();
                          },
                          false,
                          alreadySelectedCategory:
                              controller.expenseCategory.text,
                        );
                      }
                    },
                    controller: controller.expenseCategory,
                    suffixIcon: InkWell(
                      onTap: () {
                        final tempSetting = box.read(PrefsKey.settings);
                        String subCategory =
                            tempSetting["categorySettings"]["subCategory"];

                        if (subCategory == "on") {
                          controller.showCategoryBottomSheet(
                            context,
                            accountingController.expenseCategories,
                            accountingController.subExpenseCategories,
                            (index) {
                              controller.selectedCategoryIndex.value = index;
                              controller.selectedCategoryIdentifier.value =
                                  accountingController.expenseCategories[index]
                                          .identifier ??
                                      "";
                              controller.expenseCategory.text = toTitleCase(
                                  accountingController.expenseCategories[index]
                                          .displayName ??
                                      "");
                              controller.selectedSubCategoryIdentifier.value =
                                  "";
                            },
                            (sub) {
                              controller.selectedSubCategoryIdentifier.value =
                                  sub.identifier ?? "";
                              if (!controller.expenseCategory.text
                                  .contains("/")) {
                                controller.expenseCategory.text +=
                                    "/${toTitleCase(sub.displayName ?? "")}";
                              } else {
                                controller.expenseCategory.text = controller
                                        .expenseCategory.text
                                        .split("/")[0] +
                                    "/${sub.displayName}";
                              }
                              locator<UserTracing>().trace(
                                  ScreensTracing.backButton,
                                  ScreensTracing.backButton,
                                  ScreensTracing.backButton);
                              Get.back();
                            },
                            false,
                            alreadySelectedCategory:
                                controller.expenseCategory.text,
                          );
                        } else {
                          controller.showCategoryBottomSheet(
                            context,
                            accountingController.expenseCategories,
                            accountingController.subExpenseCategories,
                            (index) {
                              controller.selectedCategoryIndex.value = index;
                              controller.selectedCategoryIdentifier.value =
                                  accountingController.expenseCategories[index]
                                          .identifier ??
                                      "";
                              controller.expenseCategory.text =
                                  accountingController.expenseCategories[index]
                                          .displayName ??
                                      "";

                              controller.selectedSubCategoryIdentifier.value =
                                  "";
                              locator<UserTracing>().trace(
                                  ScreensTracing.backButton,
                                  ScreensTracing.backButton,
                                  ScreensTracing.backButton);
                              Get.back();
                            },
                            (index) {
                              // controller.selectedSubCategoryIdentifier.value =
                              //     controller.filteredSubCategories[index].identifier;
                              // if (!controller.expenseCategory.text.contains("/")) {
                              //   controller.expenseCategory.text +=
                              //       "/${controller.filteredSubCategories[index].name}";
                              // } else {
                              //   controller.expenseCategory.text = controller
                              //           .expenseCategory.text
                              //           .split("/")[0] +
                              //       "/${controller.filteredSubCategories[index].name}";
                              // }
                              // Get.back();
                            },
                            false,
                            alreadySelectedCategory:
                                controller.expenseCategory.text,
                          );
                        }
                      },
                      child: Icon(
                        Icons.arrow_drop_down,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  20.height,
                  commonWidgets.textField(
                    labelText: "note".tr,
                    controller: controller.expenseNote,
                    focusNode: controller.expenseNoteFocusNode,
                    onChanged: (value) {
                      if (controller.isAutoCompleteOn) {
                        if (value.trim().isEmpty || value.length < 4) {
                          controller.remarksData.clear();
                          controller.lastRemarksQuery = "";
                        } else if (value.length % 4 == 0) {
                          controller.getRemarksList(value);
                        }
                      } else {
                        debugPrint("❌ AutoComplete is OFF");
                      }
                    },
                  ),
                  5.height,
                  Obx(() {
                    return Visibility(
                      visible: controller.remarksData.isNotEmpty,
                      child: Container(
                        constraints: BoxConstraints(
                          maxHeight: Get.height * 0.15,
                        ),
                        width: Get.width,
                        decoration: BoxDecoration(
                          color: colors.lightBlueShade,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 5.h),
                        child: ListView.separated(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount: controller.remarksData.length,
                          separatorBuilder: (context, index) => Divider(
                            color: colors.darkGreyFont,
                            height: 1,
                            thickness: 0.5,
                          ),
                          itemBuilder: (context, index) {
                            return InkWell(
                              onTap: () {
                                controller.expenseNote.text =
                                    controller.remarksData[index].remark;
                                controller.remarksData.clear();
                                controller.update();
                              },
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.h),
                                child: Text(
                                  controller.remarksData[index].remark,
                                  style: TextStyle(
                                    color: colors.black,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  }),
                  20.height,
                  widget.action == "edit"
                      ? Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                              horizontal: 12.w, vertical: 16.h),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(
                              width: 1,
                              color: AppTheme.isLightTheme.value
                                  ? colors.lightBorder.withOpacity(0.6)
                                  : colors.white.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            controller.expenseDesc.text.isEmpty
                                ? "description".tr
                                : controller.expenseDesc.text,
                            style: TextStyle(
                                color: colors.white.withOpacity(0.5),
                                fontSize: 12.sp),
                          ),
                        )
                      : Obx(
                          () => commonWidgets.textField(
                            labelText: "description".tr,
                            labelStyle:
                                TextStyle(color: colors.white.withOpacity(0.5)),
                            decoration: InputDecoration(
                              disabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                                borderSide: BorderSide(
                                  width: 1,
                                  color: AppTheme.isLightTheme.value
                                      ? colors.lightBorder.withOpacity(0.6)
                                      : colors.white.withOpacity(0.3),
                                ),
                              ),
                              floatingLabelBehavior: widget.action == "edit"
                                  ? FloatingLabelBehavior.never
                                  : FloatingLabelBehavior.auto,
                            ),
                            readOnly: widget.action == "edit",
                            isEditMode: widget.action == "edit",
                            enabled: widget.action != "edit",
                            hintTextStyle: TextStyle(
                              color: AppTheme.isLightTheme.value
                                  ? colors.lightBorder
                                  : colors.white.withOpacity(0.5),
                            ),
                            style: widget.action == "edit"
                                ? TextStyle(
                                    color: colors.white.withOpacity(0.5))
                                : TextStyle(color: colors.white),
                            controller: controller.expenseDesc,
                            maxLines:
                                controller.expenseDesc.text.isEmpty ? 1 : 4,
                            minLines: 1,
                            onTap: widget.action == "edit"
                                ? null // Disable tap when in edit mode
                                : () async {
                                    if (controller.expenseDesc.text.isEmpty) {
                                      if (Platform.isAndroid) {
                                        Get.focusScope?.unfocus();
                                        await Future.delayed(
                                            Duration(milliseconds: 200));
                                        _showPasteDialog(context);
                                      }
                                    }
                                  },
                          ),
                        ),

                  20.height,
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Obx(
                      () => Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Document/Upload section
                          Expanded(
                            child: controller.expenseDocumentUrl.value != ""
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          if (!controller
                                              .expenseDocumentUrl.value
                                              .toString()
                                              .endsWith("pdf")) {
                                            showInDialog(
                                              context,
                                              backgroundColor: Colors.black,
                                              contentPadding: EdgeInsets.zero,
                                              builder: (context) {
                                                return Container(
                                                  width: Get.width,
                                                  height: Get.height * 0.8,
                                                  color: Colors.black,
                                                  child: Center(
                                                    child: Image.network(
                                                      controller
                                                          .expenseDocumentUrl
                                                          .value,
                                                      fit: BoxFit.contain,
                                                    ),
                                                  ),
                                                );
                                              },
                                            );
                                          }
                                        },
                                        child: Row(
                                          children: [
                                            controller.expenseDocumentUrl.value
                                                    .toString()
                                                    .endsWith("pdf")
                                                ? Container(
                                                    height: 36.h,
                                                    width: 36.w,
                                                    alignment: Alignment.center,
                                                    child: Icon(
                                                        Icons.picture_as_pdf,
                                                        size: 28.r),
                                                  )
                                                : SizedBox(
                                                    height: 36.h,
                                                    width: 36.w,
                                                    child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              4),
                                                      child: Image.network(
                                                        controller
                                                            .expenseDocumentUrl
                                                            .value,
                                                        fit: BoxFit.cover,
                                                        errorBuilder:
                                                            (c, e, s) => Icon(
                                                          Icons.broken_image,
                                                          size: 20.r,
                                                        ),
                                                      ),
                                                    ),
                                                  ),

                                            SizedBox(width: 8.w),

                                            // File name
                                            ConstrainedBox(
                                              constraints: BoxConstraints(
                                                  maxWidth: Get.width * 0.45),
                                              child: Text(
                                                controller.expenseAttachmentModel
                                                                .value !=
                                                            null &&
                                                        (controller
                                                                .expenseAttachmentModel
                                                                .value!
                                                                .name
                                                                ?.isNotEmpty ??
                                                            false)
                                                    ? controller
                                                        .expenseAttachmentModel
                                                        .value!
                                                        .name!
                                                    : commonWidgets
                                                        .fileNameFromUrl(controller
                                                            .expenseDocumentUrl
                                                            .value),
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12.sp,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: 6.w),
                                      InkWell(
                                        onTap: () {
                                          controller.expenseDocumentUrl.value =
                                              "";
                                          controller.expenseAttachmentModel
                                              .value = null;
                                        },
                                        child: Icon(
                                          Icons.close,
                                          color: AppTheme.getBrightness(),
                                          size: 20.r,
                                        ),
                                      ),
                                    ],
                                  )
                                : GestureDetector(
                                    onTap: () {
                                      controller.showOptions(context);
                                    },
                                    child: Row(
                                      children: [
                                        Container(
                                          height: 36.0.h,
                                          width: 36.0.w,
                                          decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Color(0xff0069CA)),
                                          child: Transform.flip(
                                            flipY: true,
                                            child: Transform.rotate(
                                              angle: 120,
                                              child: Icon(
                                                Icons.attachment_outlined,
                                                color: colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: EdgeInsets.only(left: 10.w),
                                          child: Text(
                                            "uploadDocument".tr,
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w400,
                                              fontSize: 12.0.sp,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                          ),

                          // Always show SMS copy button on the right
                          // GestureDetector(
                          //   onTap: () {
                          //     _showPasteDialog(context);
                          //   },
                          //   onLongPress: () {
                          //     debugPrint('Long press detected - dialog not shown');
                          //   },
                          //   child: Container(
                          //     height: 36.0.h,
                          //     width: 36.0.w,
                          //     decoration: BoxDecoration(
                          //       color: colors.blueColor,
                          //       shape: BoxShape.circle,
                          //     ),
                          //     child: Center(
                          //       child: Image.asset(
                          //         AssetUrl.copyicon,
                          //         height: 20,
                          //         width: 20,
                          //       ),
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                  ),
                  30.height,
                ],
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(12.0, 10.0, 12.0, 12.0),
            color: Colors.transparent,
            child: Obx(() => Opacity(
                  opacity: controller.isExpenseSaveEnabled.value ? 1.0 : 0.3,
                  child: commonWidgets.primaryButton(
                    controller.isExpenseSaveEnabled.value,
                    onTap: controller.isExpenseSaveEnabled.value
                        ? () async {
                            if (controller.expenseamount.value <= 0.0) {
                              commonWidgets.showCustomToast(
                                context,
                                message: "Please add amount more than zero.",
                                icon: Icon(Icons.info, color: colors.white),
                                iconBackgroundColor: colors.blueColor,
                                backgroundColor: colors.utilityToastColor,
                                duration: const Duration(seconds: 4),
                              );
                              return;
                            }

                            if (widget.action == "restore") {
                              await TransactionService
                                  .updateTransactionMetadata(payload: {
                                "data": {
                                  "metadata": {
                                    "suspense": false,
                                  },
                                },
                                "id": widget.record["id"],
                              });
                            }
                            bool success = false;

                            if (widget.action.toString() == "edit") {
                              bool noteChanged = widget.record['remark'] !=
                                  controller.expenseNote.text;
                              bool amountChanged = (controller
                                      .expenseAmount.text !=
                                  (widget.record['amount'] ?? 0).toString());
                              bool imageChanged = false;

                              if (widget.record['metadata']?['image'] != null &&
                                  widget.record['metadata']['image'] is List &&
                                  (widget.record['metadata']['image'] as List)
                                      .isNotEmpty) {
                                var oldImage = widget.record['metadata']
                                        ['image'][0]
                                    .toString();

                                var newImage =
                                    controller.expenseDocumentUrl.value.isEmpty
                                        ? null
                                        : controller.expenseDocumentUrl.value;

                                imageChanged = oldImage != newImage;
                              } else if (controller
                                  .expenseDocumentUrl.value.isNotEmpty) {
                                imageChanged = true;
                              } else {
                                imageChanged = false;
                              }

                              if (widget.record['metadata'] != null) {
                                if (widget.record['metadata']['bookmark'] !=
                                    null) {
                                  controller.currentBookmark.value =
                                      widget.record['metadata']['bookmark'];
                                  controller.currentBookmark.refresh();
                                }
                                if (widget.record['metadata']['flag'] != null) {
                                  controller.currentFlag.value =
                                      widget.record['metadata']['flag'];
                                  controller.currentFlag.refresh();
                                }
                              }

                              if (widget.record['transactionTypeDetail']
                                      ['name'] ==
                                  'Suspense') {
                                success = await controller.updateTransaction(
                                  isCredit: false,
                                  transactionId: widget.record["id"],
                                  controller: transactionsController,
                                  accountingController: accountingController,
                                  dashBoardController: dashboardController,
                                );
                              } else if (noteChanged && amountChanged) {
                                success = await controller.updateTransaction(
                                  isCredit: false,
                                  transactionId: widget.record["id"],
                                  controller: transactionsController,
                                  accountingController: accountingController,
                                  dashBoardController: dashboardController,
                                );
                              } else {
                                success = await controller.updateTransaction(
                                  isCredit: false,
                                  transactionId: widget.record["id"],
                                  controller: transactionsController,
                                  accountingController: accountingController,
                                  dashBoardController: dashboardController,
                                );
                              }
                            } else {
                              success = await controller.addTransaction(
                                false,
                                controller: transactionsController,
                                accountingController: accountingController,
                                dashBoardController: dashboardController,
                              );
                            }

                            if (success) {
                              if (currentUser.userType == "TESTER") {
                                List<DateTime> dates =
                                    await accountingController
                                        .getSelectedGroupWiseDate();

                                if (dashboardController
                                        .selectedTabIndex.value ==
                                    0) {
                                  dashboardController.isLoading.value = true;

                                  await dashboardController.getWalletReport(
                                    dates,
                                    accountingController.selectedGroup.value,
                                    force: true,
                                    accountingController: accountingController,
                                  );

                                  await accountingController.getBudget(
                                      force: true,
                                      dates: dates,
                                      isIncludedPrevious: true,
                                      selectedGroup: accountingController
                                          .selectedGroup.value,
                                      controller: dashboardController);
                                  await transactionsController
                                      .getTransactionReport(dates,
                                          accountingController:
                                              accountingController,
                                          force: true);
                                  await transactionsController
                                      .getIncomeTransactionReport(dates,
                                          accountingController:
                                              accountingController,
                                          force: true);

                                  await transactionsController
                                      .getExpenseTransactionReport(dates,
                                          accountingController:
                                              accountingController,
                                          force: true);

                                  await dashboardController
                                      .getExpenseAndIncomeCategoryWise(
                                          force: true,
                                          accountingController:
                                              accountingController);

                                  await dashboardController
                                      .getParentWiseSubcategory(
                                          force: true,
                                          accountingController:
                                              accountingController);

                                  dashboardController.isLoading.value = false;
                                } else if (dashboardController
                                        .selectedTabIndex.value ==
                                    1) {
                                  transactionsController.isLoading.value = true;
                                  transactionsController.categoryLoading.value =
                                      true;
                                  Get.back(result: true);
                                  dashboardController.getWalletReport(
                                    dates,
                                    accountingController.selectedGroup.value,
                                    force: true,
                                    accountingController: accountingController,
                                  );
                                  await transactionsController
                                      .getTransactionReport(dates,
                                          accountingController:
                                              accountingController,
                                          force: true);
                                  await transactionsController
                                      .getIncomeTransactionReport(dates,
                                          accountingController:
                                              accountingController,
                                          force: true);

                                  await transactionsController
                                      .getExpenseTransactionReport(dates,
                                          accountingController:
                                              accountingController,
                                          force: true);
                                  await transactionsController
                                      .getSuspenseTransactionReport(dates,
                                          accountingController:
                                              accountingController,
                                          force: true);

                                  await transactionsController
                                      .getCategoryWiseTransactionReport(dates,
                                          accountingController:
                                              accountingController,
                                          force: true);
                                  await accountingController.getBudget(
                                      force: true,
                                      dates: dates,
                                      isIncludedPrevious: true,
                                      selectedGroup: accountingController
                                          .selectedGroup.value,
                                      controller: dashboardController);
                                  transactionsController.categoryAmount.value =
                                      0.0;

                                  double total = 0.0;
                                  for (var group in transactionsController
                                      .categoryWiseReport) {
                                    List transactions = group['transactions'];
                                    for (var tx in transactions) {
                                      total += double.tryParse(
                                              tx['amount'].toString()) ??
                                          0.0;
                                    }
                                  }
                                  transactionsController.categoryAmount.value =
                                      total;
                                  transactionsController.categoryAmount
                                      .refresh();

                                  transactionsController.isLoading.value =
                                      false;
                                  transactionsController.categoryLoading.value =
                                      false;
                                  await dashboardController
                                      .getExpenseAndIncomeCategoryWise(
                                          force: true,
                                          accountingController:
                                              accountingController);

                                  await dashboardController
                                      .getParentWiseSubcategory(
                                          force: true,
                                          accountingController:
                                              accountingController);
                                } else if (dashboardController
                                        .selectedTabIndex.value ==
                                    2) {
                                  dashboardController.isLoading.value = true;

                                  await dashboardController.getWalletReport(
                                    dates,
                                    accountingController.selectedGroup.value,
                                    force: true,
                                    accountingController: accountingController,
                                  );

                                  await accountingController.getBudget(
                                      force: true,
                                      dates: dates,
                                      isIncludedPrevious: true,
                                      selectedGroup: accountingController
                                          .selectedGroup.value,
                                      controller: dashboardController);
                                  await transactionsController
                                      .getTransactionReport(dates,
                                          accountingController:
                                              accountingController,
                                          force: true);
                                  await transactionsController
                                      .getIncomeTransactionReport(dates,
                                          accountingController:
                                              accountingController,
                                          force: true);

                                  await transactionsController
                                      .getExpenseTransactionReport(dates,
                                          accountingController:
                                              accountingController,
                                          force: true);

                                  await dashboardController
                                      .getExpenseAndIncomeCategoryWise(
                                          force: true,
                                          accountingController:
                                              accountingController);

                                  await dashboardController
                                      .getParentWiseSubcategory(
                                          force: true,
                                          accountingController:
                                              accountingController);

                                  dashboardController.isLoading.value = false;
                                }

                                await dashboardController
                                    .getWalletReportForGraph(dates,
                                        accountingController:
                                            accountingController,
                                        force: true);

                                transactionsController.categoryAmount.refresh();
                              } else {
                                List<DateTime> dates =
                                    await accountingController
                                        .getSelectedGroupWiseDate();

                                if (bottomController.selectedIndex == 0) {
                                  locator<UserTracing>().trace(
                                      ScreensTracing.backButton,
                                      ScreensTracing.backButton,
                                      ScreensTracing.backButton);
                                  Get.back();

                                  if (widget.view == "categoryView") {
                                    transactionsController.isLoading.value =
                                        true;
                                    transactionsController.isLoading.refresh();
                                    loadingController.loadCategoryDashboard(
                                        transactionController:
                                            transactionsController,
                                        accountingController:
                                            accountingController,
                                        dashboardController:
                                            dashboardController);
                                    await dashboardController.getWalletReport(
                                        dates,
                                        accountingController
                                            .selectedGroup.value,
                                        accountingController:
                                            accountingController,
                                        force: true);
                                    loadingController.loadDashboard(
                                        transactionController:
                                            transactionsController,
                                        accountingController:
                                            accountingController,
                                        dashboardController:
                                            dashboardController);
                                    transactionsController.isLoading.value =
                                        false;
                                    transactionsController.isLoading.refresh();
                                  } else {
                                    transactionsController.isLoading.value =
                                        true;
                                    transactionsController
                                        .suspenseLoading.value = true;
                                    await loadingController
                                        .loadTransactionDashboard(
                                            transactionController:
                                                transactionsController,
                                            accountingController:
                                                accountingController,
                                            dashboardController:
                                                dashboardController);

                                    await dashboardController.getWalletReport(
                                        dates,
                                        accountingController
                                            .selectedGroup.value,
                                        accountingController:
                                            accountingController,
                                        force: true);

                                    await loadingController.loadDashboard(
                                        transactionController:
                                            transactionsController,
                                        accountingController:
                                            accountingController,
                                        dashboardController:
                                            dashboardController);
                                    transactionsController.isLoading.value =
                                        false;
                                    transactionsController
                                        .suspenseLoading.value = false;
                                  }
                                } else {
                                  dashboardController.isLoading.value = true;
                                  await dashboardController.getWalletReport(
                                      dates,
                                      accountingController.selectedGroup.value,
                                      accountingController:
                                          accountingController,
                                      force: true);
                                  loadingController.loadDashboard(
                                      transactionController:
                                          transactionsController,
                                      accountingController:
                                          accountingController,
                                      dashboardController: dashboardController);
                                  loadingController.loadTransactionDashboard(
                                      transactionController:
                                          transactionsController,
                                      accountingController:
                                          accountingController,
                                      dashboardController: dashboardController);
                                  dashboardController.isLoading.value = false;
                                }
                              }
                            }
                          }
                        : () {},
                    eventName: "save".tr,
                  ),
                )),
          ),
        ),
      ],
    );
  }
}
