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

class AddIncome extends StatefulWidget {
  dynamic record;
  String? action;
  String? type;
  String? view;

  AddIncome(
      {super.key,
      required this.record,
      required this.action,
      this.type,
      this.view});

  @override
  State<AddIncome> createState() => _AddIncomeState();
}

class _AddIncomeState extends State<AddIncome> {
  final AddEntriesController controller = AddEntriesController.to;

  final accountingController = Get.find<AccountingController>();
  final dashBoardController = Get.find<AccountingDashboardController>();
  SettingsController settingsController = Get.find<SettingsController>();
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
      if (controller.incomeAmountFocusNode.hasFocus) {
        controller.incomeAmountFocusNode.unfocus();
      }
    });

    // Clear remarks when note field loses focus
    controller.incomeNoteFocusNode.addListener(() {
      if (!controller.incomeNoteFocusNode.hasFocus) {
        controller.remarksData.clear();
        controller.lastRemarksQuery = "";
        controller.update();
      }
    });

    // controller.documentUrl.value = "";
    // controller.attachmentModel.value = null;
    // --------------------------

    if (widget.record["calendarDate"] != "" &&
        widget.record["calendarDate"] != null) {
      // setting up calendar date to open add transaction entriy with selected calendar date
      controller.selectedDatetime.value = formatDate(
          widget.record["calendarDate"].toString(), "dd MMM yy (EEE) hh:mm a");

      // clean-up widget.record["calendarDate"], as not needed but needs to verify
      // widget.record["calendarDate"] = null;
      return; // Exit here if only calendarDate is provided (likely for new entries from calendar)
    }

    if (widget.record["transactionDate"] != null &&
        widget.record["transactionDate"] != "") {
      if (widget.action == "duplicate") {
        controller.selectedDatetime.value =
            formatDate(DateTime.now().toString(), "dd MMM yy (EEE) hh:mm a");
      } else {
        controller.selectedDatetime.value = formatDate(
            widget.record["transactionDate"].toString(),
            "dd MMM yy (EEE) hh:mm a");
      }

      CategoryRow? accountCategory = accountingController.categories
          .firstWhereOrNull((ac) =>
              ac.identifier == widget.record['productId']); // <-- use productId

      if (accountCategory != null) {
        String parentCategoryName = "";
        if (accountCategory.parentCategory.toString() != "null") {
          parentCategoryName =
              accountCategory.parentCategory!.displayName.toString() + "/";
        }
        controller.incomeAccounts.text =
            parentCategoryName + (accountCategory.displayName ?? "");
        controller.selectedSubIncomeAccountIdentifier.value =
            accountCategory.identifier ?? "";
      }
      // Add null check for transactionTypeDetail
      if (widget.record['transactionTypeDetail'] != null) {
        controller.incomeCategory.text =
            widget.record['transactionTypeDetail']['name'] ?? '';

        //selectedSubIncomeCategoryIdentifier,selectedIncomeCategoryIdentifier : any one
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
            controller.incomeCategory.text =
                parentCategoryName + (category.displayName ?? "");
          }
          controller.selectedSubIncomeCategoryIdentifier.value =
              widget.record['transactionTypeDetail']['identifier'];
        }
      }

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

      // Add null checks for amount, remark, and description
      controller.incomeAmount.text = (widget.record['amount'] ?? 0).toString();
      controller.incomeNote.text = widget.record['remark'] ?? '';
      controller.incomeDesc.text = widget.record['description'] ?? '';

      // Fixed image handling with proper null safety
      if (widget.record['metadata'] != null) {
        final metadata = widget.record['metadata'];
        if (metadata is Map && metadata['image'] != null) {
          final imageList = metadata['image'];
          if (imageList is List && imageList.isNotEmpty) {
            final imageData = imageList[0];
            if (imageData != null && imageData is Map) {
              // Safely access downloadUrl with null check
              final downloadUrl = imageData["downloadUrl"];
              if (downloadUrl != null) {
                controller.incomeDocumentUrl.value = downloadUrl.toString();

                controller.incomeAttachmentModel.value = AttachmentModel(
                  downloadUrl: imageData["downloadUrl"]?.toString() ?? '',
                  id: imageData["id"]?.toString() ?? '',
                  name: imageData["name"]?.toString() ?? '',
                  privateUrl: imageData["privateUrl"]?.toString() ?? '',
                  publicUrl: imageData["publicUrl"]?.toString() ?? '',
                  isNew: imageData["new"] ?? false,
                  sizeInBytes: imageData["sizeInBytes"] ?? 0,
                );
              }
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
    controller.incomeAmount.clear();
    controller.incomeAccounts.clear();
    controller.incomeCategory.clear();
    controller.incomeNote.clear();
    controller.incomeDesc.clear();
    controller.incomeDocumentUrl.value = "";
    controller.incomeAttachmentModel.value = null;
    controller.source.value = "";
    // Don't clear remarksData here - it's cleared in controller's clearValues() and onClose()
    super.dispose();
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
                          text: "allow".tr,
                          isPrimary: true,
                          onPressed: () {
                            controller.feedMessage();
                            Navigator.pop(dialogContext);
                            Get.focusScope?.unfocus();
                          },
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: _buildDialogButton(
                          text: "dontAllow".tr,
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
    //     controller.documentUrl.value = ""; // Reset on every build for safety
    // controller.attachmentModel.value = null;
    controller.selectedAccountsIndex.value = (-1);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 15.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 20.h,
                  ),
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
                          ? TextStyle(
                              color: AppTheme.getBrightness(),
                              fontSize: 14.0,
                              fontWeight: FontWeight.w400)
                          : TextStyle(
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
                          margin: EdgeInsets.only(right: 10.w),
                          decoration: BoxDecoration(
                              color: Color(0xff0069CA), shape: BoxShape.circle),
                          child: Image.asset(
                            AssetUrl.dateTimePicker,
                            scale: 4,
                            color: Colors.white,
                          )),
                      isActive: true,
                    );
                  }),
                  20.height,
                  Row(
                    children: [
                      Expanded(
                        child: commonWidgets.textField(
                          readOnly: controller.isAmountDisabled.value,
                          controller: controller.incomeAmount,
                          prefixIcon: Container(
                            width: 30.w,
                            padding: EdgeInsets.only(left: 0.w, right: 8.w),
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
                          // suffixIcon: widget.record["transactionDate"] == ""
                          //     ? controller
                          //         .suffixAmountIcon(controller.isMultipleIncome)
                          //     : null,
                          inputFormat: [
                            FilteringTextInputFormatter.allow(RegExp(
                                r'^\d+\.?\d{0,2}')), // Only alphanumeric characters are allowed
                          ],
                          maxLength: 10,
                          showCounter: false,
                          focusNode: controller.incomeAmountFocusNode,
                          keyboardType: const TextInputType.numberWithOptions(
                              signed: false, decimal: true),
                          labelText: "${"amount".tr}*",
                          hintText: "",
                          onTap: () => controller.showCalculator.value = true,
                        ),
                      ),
                      Obx(
                        () => !controller.isMultipleIncome.value
                            ? 0.width
                            : 10.width,
                      ),
                      //Todo Multi income
                      Obx(() {
                        return Visibility(
                          visible: controller.isMultipleIncome.value,
                          child: Expanded(
                            child: commonWidgets.textField(
                              readOnly: controller.isAmountDisabled.value,
                              controller: controller.multiIncomeAmount,
                              prefixIcon:
                                  Obx(() => controller.prefixAmountDropdown()),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      signed: false, decimal: true),
                              labelText: "${"amount".tr}*",
                              hintText: "",
                              onTap: () =>
                                  controller.showCalculator.value = true,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                  Obx(() => controller.selectedIcon.value == Icons.attach_money
                      ? commonWidgets.regularText(
                          text:
                              'Exchange Rate: ${controller.exhangeRate.value},Amount :₹${controller.incomeamount.value}',
                        )
                      : SizedBox()),
                  Obx(
                    () => controller.showCalculator.value
                        ? Calculator(
                            onOk: (res) {
                              if (res!.isNotEmpty) {
                                if (controller.incomeAmountFocusNode.hasFocus) {
                                  controller.incomeAmount.text = res ?? "";
                                } else {
                                  controller.multiIncomeAmount.text = res ?? "";
                                }
                              }
                              controller.showCalculator.value = false;
                            },
                          )
                        : SizedBox(),
                  ),
                  20.height,
                  //using name instead of index
                  Row(
                    children: [
                      Expanded(
                        child: commonWidgets.textField(
                          labelText: "${"account".tr}*",
                          hintText: controller.incomeAccounts.text.isEmpty
                              ? "selectAccount".tr
                              : null,
                          readOnly: true,
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                          hintTextStyle:
                              TextStyle(color: AppTheme.getBrightness()),
                          onTap: widget.action == "edit"
                              ? () {}
                              : () {
                                  controller.showAccountCategoryDialog(
                                      context, controller.selectedAccountsIndex,
                                      (index) {
                                    controller.selectedAccountsIndex.value =
                                        index;
                                    controller.selectedIncomeAccountIdentifier
                                        .value = accountingController
                                            .accountsCategories[index]
                                            .identifier ??
                                        "";
                                    controller.incomeAccounts.text =
                                        accountingController
                                            .accountsCategories[index]
                                            .displayName!;
                                  }, (index) {
                                    controller
                                        .selectedSubIncomeAccountIdentifier
                                        .value = controller
                                            .filteredSubAccountsCategories[
                                                index]
                                            .identifier ??
                                        "";
                                    if (!controller.incomeAccounts.text
                                        .contains("/")) {
                                      controller.incomeAccounts.text +=
                                          "/${controller.filteredSubAccountsCategories[index].displayName!}";
                                    } else {
                                      controller.incomeAccounts
                                          .text = controller.incomeAccounts.text
                                              .split("/")[0] +
                                          "/${controller.filteredSubAccountsCategories[index].displayName!}";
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
                                          controller.incomeAccounts.text);
                                },
                          controller: controller.incomeAccounts,
                          suffixIcon: InkWell(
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
                                      controller.selectedIncomeAccountIdentifier
                                          .value = accountingController
                                              .accountsCategories[index]
                                              .identifier ??
                                          "";
                                      controller.incomeAccounts.text =
                                          accountingController
                                              .accountsCategories[index]
                                              .displayName!;
                                    }, (index) {
                                      controller
                                          .selectedSubIncomeAccountIdentifier
                                          .value = controller
                                              .filteredSubAccountsCategories[
                                                  index]
                                              .identifier ??
                                          "";
                                      if (!controller.incomeAccounts.text
                                          .contains("/")) {
                                        controller.incomeAccounts.text +=
                                            "/${controller.filteredSubAccountsCategories[index].displayName!}";
                                      } else {
                                        controller
                                            .incomeAccounts.text = controller
                                                .incomeAccounts.text
                                                .split("/")[0] +
                                            "/${controller.filteredSubAccountsCategories[index].displayName!}";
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
                                            controller.incomeAccounts.text);
                                  },
                            child: Icon(
                              Icons.arrow_drop_down,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      Obx(
                        () => !controller.isMultipleIncome.value
                            ? 0.width
                            : 10.width,
                      ),
                      Obx(() {
                        return Visibility(
                          visible: controller.isMultipleIncome.value,
                          child: Expanded(
                            child: commonWidgets.textField(
                              labelText: "Account*",
                              hintText:
                                  controller.multiIncomeAccounts.text.isEmpty
                                      ? "Select Account"
                                      : null,
                              readOnly: true,
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              onTap: () {
                                controller.showAccountCategoryDialog(context,
                                    controller.selectedSecondAccountsIndex,
                                    (index) {
                                  controller.selectedSecondAccountsIndex.value =
                                      index;
                                  controller
                                      .selectedSecondIncomeAccountIdentifier
                                      .value = accountingController
                                          .accountsCategories[index]
                                          .identifier ??
                                      "";
                                  controller.multiIncomeAccounts.text =
                                      accountingController
                                          .accountsCategories[index]
                                          .displayName!;
                                }, (index) {
                                  controller
                                      .selectedSubSecondIncomeAccountIdentifier
                                      .value = controller
                                          .filteredSubAccountsCategories[index]
                                          .identifier ??
                                      "";
                                  if (!controller.multiIncomeAccounts.text
                                      .contains("/")) {
                                    controller.multiIncomeAccounts.text +=
                                        "/${controller.filteredSubAccountsCategories[index].displayName!}";
                                  } else {
                                    controller
                                        .multiIncomeAccounts.text = controller
                                            .multiIncomeAccounts.text
                                            .split("/")[0] +
                                        "/${controller.filteredSubAccountsCategories[index].displayName!}";
                                  }
                                  locator<UserTracing>().trace(
                                      ScreensTracing.backButton,
                                      ScreensTracing.backButton,
                                      ScreensTracing.backButton);
                                  Get.back();
                                },
                                    accountingController: accountingController,
                                    alreadySelectdAccount:
                                        controller.multiIncomeAccounts.text);
                              },
                              controller: controller.multiIncomeAccounts,
                              suffixIcon: InkWell(
                                onTap: () {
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
                                    controller.multiIncomeAccounts.text =
                                        accountingController
                                            .accountsCategories[index]
                                            .displayName!;
                                  }, (index) {
                                    controller
                                        .selectedSubSecondIncomeAccountIdentifier
                                        .value = controller
                                            .filteredSubAccountsCategories[
                                                index]
                                            .identifier ??
                                        "";
                                    if (!controller.multiIncomeAccounts.text
                                        .contains("/")) {
                                      controller.multiIncomeAccounts.text +=
                                          "/${controller.filteredSubAccountsCategories[index].displayName!}";
                                    } else {
                                      controller
                                          .multiIncomeAccounts.text = controller
                                              .multiIncomeAccounts.text
                                              .split("/")[0] +
                                          "/${controller.filteredSubAccountsCategories[index].displayName!}";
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
                                          controller.multiIncomeAccounts.text);
                                },
                                child: Icon(
                                  Icons.arrow_drop_down,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                  20.height,
                  commonWidgets.textField(
                    labelText: "${"category".tr}*",
                    hintText: controller.incomeCategory.text.isEmpty
                        ? "selectCategory".tr
                        : null,
                    readOnly: true,
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    hintTextStyle: TextStyle(color: AppTheme.getBrightness()),
                    onTap: () {
                      final tempSetting = box.read(PrefsKey.settings);
                      String subCategory =
                          tempSetting["categorySettings"]["subCategory"];

                      if (subCategory == "on") {
                        controller.showCategoryBottomSheet(
                          context,
                          accountingController.incomeCategories,
                          accountingController.subIncomeCategories,
                          (index) {
                            controller.selectedIncomeCategoryIddex.value =
                                index;
                            controller.selectedIncomeCategoryIdentifier.value =
                                accountingController
                                        .incomeCategories[index].identifier ??
                                    "";
                            controller.incomeCategory.text =
                                accountingController
                                    .incomeCategories[index].displayName!;
                            controller
                                .selectedSubIncomeCategoryIdentifier.value = "";
                          },
                          (sub) {
                            // Changed parameter to 'sub' (CategoryRow) instead of 'index' (int)
                            controller.selectedSubIncomeCategoryIdentifier
                                .value = sub.identifier ?? "";
                            if (!controller.incomeCategory.text.contains("/")) {
                              controller.incomeCategory.text +=
                                  "/${sub.displayName!}";
                            } else {
                              controller.incomeCategory.text =
                                  controller.incomeCategory.text.split("/")[0] +
                                      "/${sub.displayName!}";
                            }
                            locator<UserTracing>().trace(
                                ScreensTracing.backButton,
                                ScreensTracing.backButton,
                                ScreensTracing.backButton);
                            Get.back();
                          },
                          true,
                          alreadySelectedCategory:
                              controller.incomeCategory.text,
                        );
                      } else {
                        controller.showCategoryBottomSheet(
                          context,
                          accountingController.incomeCategories,
                          accountingController.subIncomeCategories,
                          (index) {
                            controller.selectedIncomeCategoryIddex.value =
                                index;
                            controller.selectedIncomeCategoryIdentifier.value =
                                accountingController
                                        .incomeCategories[index].identifier ??
                                    "";
                            controller.incomeCategory.text =
                                accountingController
                                    .incomeCategories[index].displayName!;
                            controller
                                .selectedSubIncomeCategoryIdentifier.value = "";
                            locator<UserTracing>().trace(
                                ScreensTracing.backButton,
                                ScreensTracing.backButton,
                                ScreensTracing.backButton);
                            Get.back();
                          },
                          (sub) {
                            // controller.selectedSubIncomeCategoryIdentifier.value =
                            //     sub.identifier;
                            // if (!controller.incomeCategory.text.contains("/")) {
                            //   controller.incomeCategory.text +=
                            //       "/${sub.name}";
                            // } else {
                            //   controller.incomeCategory.text = controller
                            //           .incomeCategory.text
                            //           .split("/")[0] +
                            //       "/${sub.name}";
                            // }
                            // Get.back();
                          },
                          true,
                          alreadySelectedCategory:
                              controller.incomeCategory.text,
                        );
                      }
                    },
                    controller: controller.incomeCategory,
                    suffixIcon: InkWell(
                      onTap: () {
                        final tempSetting = box.read(PrefsKey.settings);
                        String subCategory =
                            tempSetting["categorySettings"]["subCategory"];

                        if (subCategory == "on") {
                          controller.showCategoryBottomSheet(
                            context,
                            accountingController.incomeCategories,
                            accountingController.subIncomeCategories,
                            (index) {
                              controller.selectedIncomeCategoryIddex.value =
                                  index;
                              controller.selectedIncomeCategoryIdentifier
                                  .value = accountingController
                                      .incomeCategories[index].identifier ??
                                  "";
                              controller.incomeCategory.text =
                                  accountingController
                                      .incomeCategories[index].displayName!;
                              controller.selectedSubIncomeCategoryIdentifier
                                  .value = "";
                            },
                            (sub) {
                              controller.selectedSubIncomeCategoryIdentifier
                                  .value = sub.identifier ?? "";
                              if (!controller.incomeCategory.text
                                  .contains("/")) {
                                controller.incomeCategory.text +=
                                    "/${sub.displayName!}";
                              } else {
                                controller.incomeCategory.text = controller
                                        .incomeCategory.text
                                        .split("/")[0] +
                                    "/${sub.displayName!}";
                              }
                              locator<UserTracing>().trace(
                                  ScreensTracing.backButton,
                                  ScreensTracing.backButton,
                                  ScreensTracing.backButton);
                              Get.back();
                            },
                            true,
                            alreadySelectedCategory:
                                controller.incomeCategory.text,
                          );
                        } else {
                          controller.showCategoryBottomSheet(
                            context,
                            accountingController.incomeCategories,
                            accountingController.subIncomeCategories,
                            (index) {
                              controller.selectedIncomeCategoryIddex.value =
                                  index;
                              controller.selectedIncomeCategoryIdentifier
                                  .value = accountingController
                                      .incomeCategories[index].identifier ??
                                  "";
                              controller.incomeCategory.text =
                                  accountingController
                                      .incomeCategories[index].displayName!;
                              controller.selectedSubIncomeCategoryIdentifier
                                  .value = "";
                              locator<UserTracing>().trace(
                                  ScreensTracing.backButton,
                                  ScreensTracing.backButton,
                                  ScreensTracing.backButton);
                              Get.back();
                            },
                            (sub) {
                              // controller.selectedSubIncomeCategoryIdentifier.value =
                              //     sub.identifier;
                              // if (!controller.incomeCategory.text.contains("/")) {
                              //   controller.incomeCategory.text +=
                              //       "/${sub.name}";
                              // } else {
                              //   controller.incomeCategory.text = controller
                              //           .incomeCategory.text
                              //           .split("/")[0] +
                              //       "/${sub.name}";
                              // }
                              // Get.back();
                            },
                            true,
                            alreadySelectedCategory:
                                controller.incomeCategory.text,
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
                    controller: controller.incomeNote,
                    focusNode: controller.incomeNoteFocusNode,
                    onChanged: (value) {
                      if (controller.isAutoCompleteOn) {
                        if (value.trim().isEmpty || value.length <= 2) {
                          controller.remarksData.clear();
                          controller.lastRemarksQuery = "";
                        } else {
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
                                controller.incomeNote.text =
                                    controller.remarksData[index].remark;
                                controller.remarksData.clear();
                                controller.update();
                              },
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.h),
                                child: Text(
                                  controller.remarksData[index].remark,
                                  style: TextStyle(
                                    color: Colors.black,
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
                            controller.incomeDesc.text.isEmpty
                                ? "description".tr
                                : controller.incomeDesc.text,
                            style: TextStyle(
                                color: colors.white.withOpacity(0.5),
                                fontSize: 12.sp),
                          ),
                        )
                      : commonWidgets.textField(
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
                              ? TextStyle(color: colors.white.withOpacity(0.5))
                              : TextStyle(color: colors.white),
                          controller: controller.incomeDesc,
                          maxLines: controller.incomeDesc.text.isEmpty ? 1 : 4,
                          minLines: 1,
                          onTap: widget.action == "edit"
                              ? null // Disable tap when in edit mode
                              : () async {
                                  if (controller.incomeDesc.text.isEmpty) {
                                    if (Platform.isAndroid) {
                                      Get.focusScope?.unfocus();
                                      await Future.delayed(
                                          Duration(milliseconds: 200));
                                      _showPasteDialog(context);
                                    }
                                  }
                                },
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
                            child: controller.incomeDocumentUrl.value != ""
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          if (!controller
                                              .incomeDocumentUrl.value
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
                                                          .incomeDocumentUrl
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
                                            controller.incomeDocumentUrl.value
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
                                                            .incomeDocumentUrl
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
                                            ConstrainedBox(
                                              constraints: BoxConstraints(
                                                  maxWidth: Get.width * 0.45),
                                              child: Text(
                                                controller.incomeAttachmentModel
                                                                .value !=
                                                            null &&
                                                        (controller
                                                                .incomeAttachmentModel
                                                                .value!
                                                                .name
                                                                ?.isNotEmpty ??
                                                            false)
                                                    ? controller
                                                        .incomeAttachmentModel
                                                        .value!
                                                        .name!
                                                    : commonWidgets
                                                        .fileNameFromUrl(
                                                            controller
                                                                .documentUrl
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
                                          controller.incomeDocumentUrl.value =
                                              "";
                                          controller.incomeAttachmentModel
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
                  opacity: controller.isIncomeSaveEnabled.value ? 1.0 : 0.3,
                  child: commonWidgets.primaryButton(
                    controller.isIncomeSaveEnabled.value,
                    onTap: controller.isIncomeSaveEnabled.value
                        ? () async {
                            if (controller.incomeamount.value <= 0.0) {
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

                            // controller.selectedDatetime.value = formatDate(
                            //     DateTime.now().toString(),
                            //     "dd MMM yy (EEE) hh:mm a");

                            // Show loading state
                            controller.isIncomeSaveEnabled.value =
                                false; // Disable button during save

                            try {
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
                                    controller.incomeNote.text;
                                bool amountChanged = (controller
                                        .incomeAmount.text !=
                                    (widget.record['amount'] ?? 0).toString());
                                bool imageChanged = false;

                                // Handle image comparison safely
                                if (widget.record['metadata'] != null &&
                                    widget.record['metadata']['image'] !=
                                        null &&
                                    (widget.record['metadata']['image'] as List)
                                        .isNotEmpty) {
                                  String? oldImage = widget.record['metadata']
                                          ['image'][0]
                                      .toString();

                                  String? newImage =
                                      controller.incomeDocumentUrl.value.isEmpty
                                          ? null
                                          : controller.incomeDocumentUrl.value;

                                  imageChanged = oldImage != newImage;
                                } else if (controller
                                    .documentUrl.value.isNotEmpty) {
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
                                  if (widget.record['metadata']['flag'] !=
                                      null) {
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
                                    dashBoardController: dashBoardController,
                                  );
                                } else if (noteChanged && amountChanged) {
                                  // both note and amount changed → updateTransaction
                                  success = await controller.updateTransaction(
                                    isCredit: true,
                                    transactionId: widget.record["id"],
                                    controller: transactionsController,
                                    accountingController: accountingController,
                                    dashBoardController: dashBoardController,
                                  );
                                } else {
                                  success = await controller.updateTransaction(
                                    isCredit: true,
                                    transactionId: widget.record["id"],
                                    controller: transactionsController,
                                    accountingController: accountingController,
                                    dashBoardController: dashBoardController,
                                  );
                                }
                              } else {
                                success = await controller.addTransaction(
                                  true,
                                  controller: transactionsController,
                                  accountingController: accountingController,
                                  dashBoardController: dashBoardController,
                                );
                              }
                              if (success) {
                                if (currentUser.userType == "TESTER") {
                                  List<DateTime> dates =
                                      await accountingController
                                          .getSelectedGroupWiseDate();

                                  if (dashBoardController
                                          .selectedTabIndex.value ==
                                      0) {
                                    dashBoardController.isLoading.value = true;

                                    await dashBoardController.getWalletReport(
                                      dates,
                                      accountingController.selectedGroup.value,
                                      force: true,
                                      accountingController:
                                          accountingController,
                                    );

                                    await accountingController.getBudget(
                                        force: true,
                                        dates: dates,
                                        isIncludedPrevious: true,
                                        selectedGroup: accountingController
                                            .selectedGroup.value,
                                        controller: dashBoardController);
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

                                    await dashBoardController
                                        .getExpenseAndIncomeCategoryWise(
                                            force: true,
                                            accountingController:
                                                accountingController);

                                    await dashBoardController
                                        .getParentWiseSubcategory(
                                            force: true,
                                            accountingController:
                                                accountingController);

                                    dashBoardController.isLoading.value = false;
                                  } else if (dashBoardController
                                          .selectedTabIndex.value ==
                                      1) {
                                    transactionsController.isLoading.value =
                                        true;
                                    transactionsController
                                        .categoryLoading.value = true;
                                    Get.back(result: true);
                                    dashBoardController.getWalletReport(
                                      dates,
                                      accountingController.selectedGroup.value,
                                      force: true,
                                      accountingController:
                                          accountingController,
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
                                        controller: dashBoardController);
                                    transactionsController
                                        .categoryAmount.value = 0.0;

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
                                    transactionsController
                                        .categoryAmount.value = total;
                                    transactionsController.categoryAmount
                                        .refresh();

                                    transactionsController.isLoading.value =
                                        false;
                                    transactionsController
                                        .categoryLoading.value = false;
                                    await dashBoardController
                                        .getExpenseAndIncomeCategoryWise(
                                            force: true,
                                            accountingController:
                                                accountingController);

                                    await dashBoardController
                                        .getParentWiseSubcategory(
                                            force: true,
                                            accountingController:
                                                accountingController);
                                  } else if (dashBoardController
                                          .selectedTabIndex.value ==
                                      2) {
                                    dashBoardController.isLoading.value = true;

                                    await dashBoardController.getWalletReport(
                                      dates,
                                      accountingController.selectedGroup.value,
                                      force: true,
                                      accountingController:
                                          accountingController,
                                    );

                                    await accountingController.getBudget(
                                        force: true,
                                        dates: dates,
                                        isIncludedPrevious: true,
                                        selectedGroup: accountingController
                                            .selectedGroup.value,
                                        controller: dashBoardController);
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

                                    await dashBoardController
                                        .getExpenseAndIncomeCategoryWise(
                                            force: true,
                                            accountingController:
                                                accountingController);

                                    await dashBoardController
                                        .getParentWiseSubcategory(
                                            force: true,
                                            accountingController:
                                                accountingController);

                                    dashBoardController.isLoading.value = false;
                                  }

                                  await dashBoardController
                                      .getWalletReportForGraph(dates,
                                          accountingController:
                                              accountingController,
                                          force: true);

                                  transactionsController.categoryAmount
                                      .refresh();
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
                                      transactionsController.isLoading
                                          .refresh();
                                      loadingController.loadCategoryDashboard(
                                          transactionController:
                                              transactionsController,
                                          accountingController:
                                              accountingController,
                                          dashboardController:
                                              dashBoardController);
                                      await dashBoardController.getWalletReport(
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
                                              dashBoardController);
                                      transactionsController.isLoading.value =
                                          false;
                                      transactionsController.isLoading
                                          .refresh();
                                    } else {
                                      transactionsController.isLoading.value =
                                          true;
                                      transactionsController
                                          .suspenseLoading.value = true;

                                      await dashBoardController.getWalletReport(
                                          dates,
                                          accountingController
                                              .selectedGroup.value,
                                          accountingController:
                                              accountingController,
                                          force: true);
                                      loadingController
                                          .loadTransactionDashboard(
                                              transactionController:
                                                  transactionsController,
                                              accountingController:
                                                  accountingController,
                                              dashboardController:
                                                  dashBoardController);
                                      loadingController.loadDashboard(
                                          transactionController:
                                              transactionsController,
                                          accountingController:
                                              accountingController,
                                          dashboardController:
                                              dashBoardController);
                                      transactionsController.isLoading.value =
                                          false;
                                      transactionsController
                                          .suspenseLoading.value = false;
                                    }
                                  } else {
                                    dashBoardController.isLoading.value = true;
                                    await dashBoardController.getWalletReport(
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
                                            dashBoardController);
                                    loadingController.loadTransactionDashboard(
                                        transactionController:
                                            transactionsController,
                                        accountingController:
                                            accountingController,
                                        dashboardController:
                                            dashBoardController);
                                    dashBoardController.isLoading.value = false;
                                  }
                                }
                              }
                            } finally {
                              controller.isIncomeSaveEnabled.value = true;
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
