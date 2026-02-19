import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/accounting_controller.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/accounting_dash_board_controller.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/add_entries_controller.dart';
import 'package:thefatmoney/app/modules/accounting/views/shared/budget_alert_frequency_widget.dart';
import 'package:thefatmoney/app/modules/accounting/views/shared/budget_linked_Widget.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';
import 'package:thefatmoney/app/theme/app_theme.dart';
import 'package:thefatmoney/generated/locales.g.dart';
import 'package:skeletons/skeletons.dart';
import '../../../../../di/di.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../controllers/new_transaction_controller.dart';

class AddBudgetView extends StatefulWidget {
  const AddBudgetView({super.key});

  @override
  State<AddBudgetView> createState() => _AddBudgetViewState();
}

class _AddBudgetViewState extends State<AddBudgetView> {
  bool isSaveEnabled = false;
  AddEntriesController controller = Get.find<AddEntriesController>();
  final accountingController = Get.find<AccountingController>();
  NewTransactionController transactionsController =
      Get.find<NewTransactionController>();
  dynamic record = Get.parameters['record'] != null
      ? jsonDecode(Get.parameters['record'] ?? "{}")
      : null;
  String? err = null;
  String alertFrequency = "low";
  bool isRecurBudget = true;
  // bool isLinkedBudget = false;
  String timeFrame = "monthly";
  bool isLoadingBudgetDetails = false;
  final dashboardController = Get.find<AccountingDashboardController>();

  @override
  void dispose() {
    super.dispose();
    transactionsController.budgetAmount.removeListener(handleSaveButton);
    controller.expenseCategory.removeListener(handleSaveButton);
    transactionsController.budgetAmount.clear();
    controller.expenseCategory.clear();
  }

  @override
  void initState() {
    // if (record == null) {
    //   accountingController.getCategories();
    // }
    super.initState();
    controller.expenseCategory.addListener(handleSaveButton);
    transactionsController.budgetAmount.addListener(handleSaveButton);
    // initializeRecordData();
    // initializeBudgetData();
    initializeData().then((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  bool isInitializing = true; // flag to block UI until data is ready

  Future<void> initializeRecordData() async {
    if (record == null) return;

    String categoryName = record["displayName"].toString();
    dynamic parentCategory = record["parentCategory"];

    // ---------------- Prefill metadata ----------------
    if (record.containsKey("metadata") && record["metadata"] != null) {
      final meta = record["metadata"];
      if (meta is Map) {
        if (meta["alertFrequency"] != null) {
          alertFrequency = meta["alertFrequency"].toString().toLowerCase();
        }
        if (meta["timeFrame"] != null) {
          timeFrame = meta["timeFrame"].toString();
        }
        if (meta["isRecurring"] != null) {
          isRecurBudget = meta["isRecurring"] == true ||
              meta["isRecurring"].toString().toLowerCase() == 'true';
        } else if (meta["isRecurBudget"] != null) {
          isRecurBudget = meta["isRecurBudget"] == true ||
              meta["isRecurBudget"].toString().toLowerCase() == 'true';
        }
      }
    }

    // ---------------- Category / Subcategory setup ----------------
    if (parentCategory != null &&
        parentCategory.toString().isNotEmpty &&
        parentCategory != "null") {
      try {
        var parent = accountingController.budgetExpenses.firstWhere(
          (element) => element.id.toString() == parentCategory.toString(),
        );

        controller.expenseCategory.text = parent.displayName!;
        controller.selectedCategoryIdentifier.value = parent.identifier ?? "";
        controller.selectedSubCategoryIdentifier.value =
            record["identifier"] ?? "";
      } catch (_) {
        if (categoryName.contains('/')) {
          controller.expenseCategory.text = categoryName.split('/').first;
        } else {
          controller.expenseCategory.text = categoryName;
        }
        controller.selectedCategoryIdentifier.value = "";
        controller.selectedSubCategoryIdentifier.value =
            record["identifier"] ?? "";
      }
    } else {
      if (categoryName.contains('/')) {
        controller.expenseCategory.text = categoryName.split('/').first;
      } else {
        controller.expenseCategory.text = categoryName;
      }
      controller.selectedCategoryIdentifier.value = record["identifier"] ?? "";
      controller.selectedSubCategoryIdentifier.value = "";
    }

    // ---------------- Amount ----------------
    transactionsController.budgetAmount.text = record["amount"].toString();
  }

  Future<void> initializeBudgetData() async {
    if (record == null || record["budgetId"] == null) return;

    final completer = Completer<void>();

    await transactionsController.fetchBudgetDetails(
      budgetId: record["budgetId"].toString(),
      onSuccess: (budgetDetails) {
        if (budgetDetails != null) {
          if (budgetDetails["isRecurBudget"] != null) {
            isRecurBudget = budgetDetails["isRecurBudget"] == true ||
                budgetDetails["isRecurBudget"].toString().toLowerCase() ==
                    'true';
          }

          if (budgetDetails.containsKey("metadata") &&
              budgetDetails["metadata"] != null) {
            var metadata = budgetDetails["metadata"];
            if (metadata["alertFrequency"] != null) {
              alertFrequency =
                  metadata["alertFrequency"].toString().toLowerCase();
            }
          }

          if (budgetDetails["timeFrame"] != null) {
            timeFrame = budgetDetails["timeFrame"].toString();
          }
        }
        completer.complete();
      },
      onError: () {
        completer.complete();
      },
    );

    return completer.future;
  }

  /// Call this before showing the UI
  Future<void> initializeData() async {
    await initializeRecordData();
    await initializeBudgetData();
    isInitializing = false; // mark done
  }

  Widget buildTimeFrameSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        commonWidgets.mediumText(text: LocaleKeys.timeFrame.tr),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(LocaleKeys.monthly.tr),
          leading: Radio<String>(
            value: "monthly",
            groupValue: timeFrame,
            onChanged: (value) {
              setState(() {
                timeFrame = value!;
              });
            },
          ),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(LocaleKeys.quarterly.tr),
          leading: Radio<String>(
            value: "quarterly",
            groupValue: timeFrame,
            onChanged: (value) {
              setState(() {
                timeFrame = value!;
              });
            },
          ),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(LocaleKeys.yearly.tr),
          leading: Radio<String>(
            value: "yearly",
            groupValue: timeFrame,
            onChanged: (value) {
              setState(() {
                timeFrame = value!;
              });
            },
          ),
        ),
      ],
    );
  }

  void handleSaveButton() {
    final isValidCategory = controller.expenseCategory.text.isNotEmpty;
    final isValidAmount = transactionsController.budgetAmount.text.isNotEmpty;
    final isValidAlert = alertFrequency.isNotEmpty;

    bool valid = isValidCategory && isValidAmount && isValidAlert;
    err = null;

    if (mounted) setState(() => isSaveEnabled = valid && err == null);
  }

  Widget buildAlertFrequencySelector() {
    List<Map<String, String>> options = [
      {"label": LocaleKeys.lowFrequency.tr, "value": "low"},
      {"label": LocaleKeys.mediumFrequency.tr, "value": "medium"},
      {"label": LocaleKeys.highFrequency.tr, "value": "high"},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: options.map((option) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 7.h),
          child: InkWell(
            borderRadius: BorderRadius.circular(6.r),
            onTap: () {
              setState(() {
                alertFrequency = option["value"]!;
              });
            },
            child: Row(
              children: [
                Radio<String>(
                  value: option["value"]!,
                  groupValue: alertFrequency,
                  activeColor: colors.blueColor,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity(horizontal: -4, vertical: -4),
                  onChanged: (value) {
                    setState(() {
                      alertFrequency = value!;
                    });
                  },
                ),
                SizedBox(width: 8.w),
                Text(
                  option["label"]!,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: colors.white,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget buildStyledCheckbox({
    required bool value,
    required String label,
    required Function(bool?) onChanged,
    required Color borderColor,
    required Color checkColor,
    required Color activeColor,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(6.r),
      onTap: () => onChanged(!value),
      child: Padding(
        padding: EdgeInsets.only(right: 10.0.w),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(
                  width: 4.0.w,
                ),
                InkWell(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: colors.transparent,
                      isScrollControlled: true,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(16.r),
                        ),
                      ),
                      builder: (context) {
                        return Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                colors.ScaffoldGradient1,
                                colors.ScaffoldGradient2,
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(16.r),
                            ),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 15.h,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              recurAndLinkedBudgetInfoContent(),
                            ],
                          ),
                        );
                      },
                    );
                  },
                  child: Icon(
                    Icons.info_outline,
                    color: Colors.white,
                    size: 20.r,
                  ),
                ),
              ],
            ),
            Transform.scale(
              scale: 0.8,
              child: Switch(
                  value: value,
                  activeColor: colors.white,
                  inactiveThumbColor: colors.white,
                  inactiveTrackColor: colors.white.withOpacity(0.15),
                  activeTrackColor: colors.buttonGradient2,
                  trackOutlineColor:
                      WidgetStateProperty.all(Colors.transparent),
                  onChanged: onChanged),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor:
          AppTheme.isLightTheme.value ? colors.white : colors.appbar,
      appBar: commonWidgets.simpleAppBar(
          title: record != null
              ? LocaleKeys.editBudget.tr
              : LocaleKeys.addBudget.tr),
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Stack(
          children: [
            Container(
              height: Get.height,
              width: Get.width,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(AssetUrl.compressedDashboard),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: isInitializing
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 30.height,

                            15.height,
                            IgnorePointer(
                              ignoring: record != null,
                              child: commonWidgets.textField(
                                labelText: "${LocaleKeys.category.tr}*",
                                hintText: LocaleKeys.selectCategory.tr,
                                labelStyle: record != null
                                    ? TextStyle(
                                        color: colors.white.withOpacity(0.5))
                                    : TextStyle(color: colors.white),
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
                                ),
                                readOnly: true,
                                hintTextStyle: record == null
                                    ? TextStyle(
                                        color: AppTheme.isLightTheme.value
                                            ? colors.hintTextColor
                                            : colors.white.withOpacity(0.5),
                                      )
                                    : TextStyle(
                                        color: AppTheme.isLightTheme.value
                                            ? colors.lightBorder
                                            : colors.white.withOpacity(0.5),
                                      ),
                                style: record != null
                                    ? TextStyle(
                                        color: colors.white.withOpacity(0.5))
                                    : TextStyle(color: colors.white),
                                onTap: record == null
                                    ? () {
                                        FocusScope.of(context).unfocus();
                                        controller.showCategoryBottomSheet(
                                          alreadySelectedCategory:
                                              controller.expenseCategory.text,
                                          showSubCategories: false,
                                          context,
                                          accountingController
                                              .expenseCategories,
                                          accountingController
                                              .subExpenseCategories,
                                          (index) {
                                            controller.selectedCategoryIndex
                                                .value = index;
                                            controller
                                                .selectedCategoryIdentifier
                                                .value = accountingController
                                                    .expenseCategories[index]
                                                    .identifier ??
                                                "";
                                            controller.expenseCategory.text =
                                                accountingController
                                                    .expenseCategories[index]
                                                    .displayName!;
                                            controller
                                                .selectedSubCategoryIdentifier
                                                .value = "";
                                          },
                                          (sub) {
                                            controller
                                                .selectedSubCategoryIdentifier
                                                .value = sub.identifier ?? "";
                                            if (!controller.expenseCategory.text
                                                .contains(
                                              "/",
                                            )) {
                                              controller.expenseCategory.text +=
                                                  "/${sub.displayName!}";
                                            } else {
                                              controller.expenseCategory.text =
                                                  controller
                                                          .expenseCategory.text
                                                          .split(
                                                        "/",
                                                      )[0] +
                                                      "/${sub.displayName!}";
                                            }
                                            locator<UserTracing>().trace(
                                                ScreensTracing.backButton,
                                                ScreensTracing.backButton,
                                                ScreensTracing.backButton);
                                            Get.back();
                                          },
                                          false,
                                        );
                                      }
                                    : null,
                                controller: controller.expenseCategory,
                                suffixIcon: InkWell(
                                  onTap: record == null
                                      ? () {
                                          FocusScope.of(context).unfocus();
                                          controller.showCategoryBottomSheet(
                                            alreadySelectedCategory:
                                                controller.expenseCategory.text,
                                            showSubCategories: false,
                                            context,
                                            accountingController
                                                .expenseCategories,
                                            accountingController
                                                .subExpenseCategories,
                                            (index) {
                                              controller.selectedCategoryIndex
                                                  .value = index;
                                              controller
                                                  .selectedCategoryIdentifier
                                                  .value = accountingController
                                                      .expenseCategories[index]
                                                      .identifier ??
                                                  "";
                                              controller.expenseCategory.text =
                                                  accountingController
                                                      .expenseCategories[index]
                                                      .displayName!;
                                              controller
                                                  .selectedSubCategoryIdentifier
                                                  .value = "";
                                            },
                                            (sub) {
                                              controller
                                                  .selectedSubCategoryIdentifier
                                                  .value = sub.identifier ?? "";
                                              if (!controller
                                                  .expenseCategory.text
                                                  .contains(
                                                "/",
                                              )) {
                                                controller
                                                        .expenseCategory.text +=
                                                    "/${sub.displayName!}";
                                              } else {
                                                controller.expenseCategory
                                                    .text = controller
                                                        .expenseCategory.text
                                                        .split(
                                                      "/",
                                                    )[0] +
                                                    "/${sub.displayName!}";
                                              }
                                              locator<UserTracing>().trace(
                                                  ScreensTracing.backButton,
                                                  ScreensTracing.backButton,
                                                  ScreensTracing.backButton);
                                              Get.back();
                                            },
                                            false,
                                          );
                                        }
                                      : null,
                                  child: Icon(
                                    Icons.arrow_drop_down,
                                    color: record != null
                                        ? (AppTheme.isLightTheme.value
                                            ? colors.lightBorder
                                            : colors.white.withOpacity(0.5))
                                        : Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            20.height,
                            commonWidgets.textField(
                              controller: transactionsController.budgetAmount,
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
                              inputFormat: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(
                                      r'^\d+'), // Only digits allowed (no decimals)
                                ),
                              ],
                              maxLength: 10,
                              showCounter: false,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                signed: false,
                                decimal: true,
                              ),
                              labelText: LocaleKeys.amount.tr,
                              hintText: "",
                            ),
                            20.height,
                            Row(
                              children: [
                                commonWidgets.mediumText(
                                  text: LocaleKeys.budgetAlertFrequency.tr,
                                  fontSize: 14.sp,
                                ),
                                SizedBox(width: 7.w),
                                InkWell(
                                  onTap: () {
                                    showModalBottomSheet(
                                      context: context,
                                      backgroundColor: colors.transparent,
                                      isScrollControlled: true,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(16.r),
                                        ),
                                      ),
                                      builder: (context) {
                                        return Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                colors.ScaffoldGradient1,
                                                colors.ScaffoldGradient2,
                                              ],
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                            ),
                                            borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(16.r),
                                            ),
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 20.w,
                                            vertical: 15.h,
                                          ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              budgetAlertInfoContent()
                                            ],
                                          ),
                                        );
                                      },
                                    );
                                  },
                                  child: Icon(
                                    Icons.info_outline,
                                    color: Colors.white,
                                    size: 20.r,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 15.h),
                            buildAlertFrequencySelector(),
                            // SizedBox(height: 15.h),
                            err != null
                                ? commonWidgets.regularText(
                                    Color: colors.redFont,
                                    text: err,
                                  )
                                : SizedBox(),
                            15.height,

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Row(
                                  children: [
                                    commonWidgets.mediumText(
                                      text: LocaleKeys.enableRecurring.tr,
                                      fontSize: 14.sp,
                                    ),
                                    SizedBox(width: 8.w),
                                    InkWell(
                                      onTap: () {
                                        showModalBottomSheet(
                                          context: context,
                                          backgroundColor: colors.transparent,
                                          isScrollControlled: true,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(16.r),
                                            ),
                                          ),
                                          builder: (context) {
                                            return Container(
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  colors: [
                                                    colors.ScaffoldGradient1,
                                                    colors.ScaffoldGradient2,
                                                  ],
                                                  begin: Alignment.topCenter,
                                                  end: Alignment.bottomCenter,
                                                ),
                                                borderRadius:
                                                    BorderRadius.vertical(
                                                  top: Radius.circular(16.r),
                                                ),
                                              ),
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 20.w,
                                                vertical: 15.h,
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  recurAndLinkedBudgetInfoContent(),
                                                ],
                                              ),
                                            );
                                          },
                                        );
                                      },
                                      child: Icon(
                                        Icons.info_outline,
                                        color: Colors.white,
                                        size: 20.r,
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                  ],
                                ),
                                isLoadingBudgetDetails
                                    ? SizedBox(
                                        width: 48.w,
                                        height: 24.h,
                                        child: SkeletonAvatar(
                                          style: SkeletonAvatarStyle(
                                            width: double.infinity,
                                            height: 24.h,
                                            borderRadius:
                                                BorderRadius.circular(6.r),
                                          ),
                                        ),
                                      )
                                    : Transform.scale(
                                        scale: 0.7,
                                        child: Switch(
                                          value: isRecurBudget,
                                          activeThumbColor: colors.white,
                                          inactiveThumbColor: colors.white,
                                          inactiveTrackColor:
                                              colors.white.withOpacity(0.15),
                                          activeTrackColor:
                                              colors.buttonGradient2,
                                          trackOutlineColor:
                                              WidgetStateProperty.all(
                                                  Colors.transparent),
                                          onChanged: (val) {
                                            setState(() {
                                              isRecurBudget = val;
                                            });
                                          },
                                        ),
                                      ),
                              ],
                            ),
                            20.height,
                            Opacity(
                              opacity: isSaveEnabled && !isLoadingBudgetDetails
                                  ? 1.0
                                  : 0.3,
                              child: commonWidgets.primaryButton(
                                controller.expenseCategory.text.isNotEmpty &&
                                    transactionsController
                                        .budgetAmount.text.isNotEmpty &&
                                    err == null,
                                onTap: isSaveEnabled && !isLoadingBudgetDetails
                                    ? () async {
                                        final selectedDates =
                                            await accountingController
                                                .getSelectedGroupWiseDate();
                                        if (record != null) {
                                          if (double.parse(
                                                transactionsController
                                                    .budgetAmount.text,
                                              ) <=
                                              0.0) {
                                            toast(LocaleKeys
                                                .budgetShouldNotBeZero.tr);
                                          } else {
                                            transactionsController.updateBudget(
                                                budgetId: record["budgetId"]
                                                    .toString(),
                                                alertFrequency: alertFrequency,
                                                timeFrame: timeFrame,
                                                isRecurring: isRecurBudget,
                                                // isLinked: isLinkedBudget,
                                                dates: selectedDates,
                                                selectedGroup:
                                                    accountingController
                                                        .selectedGroup.value,
                                                accountingController:
                                                    accountingController,
                                                addEntriesController:
                                                    controller,
                                                accountingDashboardController:
                                                    dashboardController);
                                          }
                                        } else {
                                          if (!transactionsController
                                                  .hasBudget.value &&
                                              controller
                                                  .selectedSubCategoryIdentifier
                                                  .value
                                                  .isNotEmpty) {
                                            transactionsController
                                                .addMultiBudget(
                                                    timeFrame: timeFrame,
                                                    isRecurring: isRecurBudget,
                                                    // isLinked: isLinkedBudget,
                                                    accountingController:
                                                        accountingController,
                                                    addEntriesController:
                                                        controller,
                                                    dashboardController:
                                                        dashboardController);
                                          } else {
                                            if (controller
                                                .selectedSubCategoryIdentifier
                                                .value
                                                .isNotEmpty) {
                                              double enteredAmount =
                                                  double.parse(
                                                transactionsController
                                                    .budgetAmount.text,
                                              );
                                              if (enteredAmount >
                                                  transactionsController
                                                      .selectedCategoryBudget) {
                                                toast(
                                                  LocaleKeys
                                                      .insufficientFundForCategory
                                                      .tr,
                                                );
                                              }
                                              if (enteredAmount <= 0.0) {
                                                toast(LocaleKeys
                                                    .budgetShouldNotBeZero.tr);
                                              } else {
                                                bool isSucess =
                                                    await transactionsController.addBudget(
                                                        alertFrequency,
                                                        timeFrame: timeFrame,
                                                        isRecurring:
                                                            isRecurBudget,
                                                        // isLinked: isLinkedBudget,
                                                        dates: selectedDates,
                                                        selectedGroup:
                                                            accountingController
                                                                .selectedGroup
                                                                .value,
                                                        accountingController:
                                                            accountingController,
                                                        addEntriesController:
                                                            controller,
                                                        dashboardController:
                                                            dashboardController);
                                                if (isSucess) {
                                                  List<DateTime> dates =
                                                      await accountingController
                                                          .getSelectedGroupWiseDate();
                                                  accountingController.getBudget(
                                                      force: true,
                                                      dates: dates,
                                                      isIncludedPrevious: true,
                                                      selectedGroup:
                                                          accountingController
                                                              .selectedGroup
                                                              .value,
                                                      controller:
                                                          dashboardController);
                                                }
                                              }
                                            } else {
                                              if (double.parse(
                                                    transactionsController
                                                        .budgetAmount.text,
                                                  ) <
                                                  1.0) {
                                                toast(
                                                  LocaleKeys
                                                      .budgetShouldBeEqualOrMore
                                                      .tr,
                                                );
                                              } else {
                                                bool isSucess =
                                                    await transactionsController.addBudget(
                                                        alertFrequency,
                                                        timeFrame: timeFrame,
                                                        isRecurring:
                                                            isRecurBudget,
                                                        // isLinked: isLinkedBudget,
                                                        dates: selectedDates,
                                                        selectedGroup:
                                                            accountingController
                                                                .selectedGroup
                                                                .value,
                                                        accountingController:
                                                            accountingController,
                                                        addEntriesController:
                                                            controller,
                                                        dashboardController:
                                                            dashboardController);
                                                if (isSucess) {
                                                  List<DateTime> dates =
                                                      await accountingController
                                                          .getSelectedGroupWiseDate();
                                                  accountingController.getBudget(
                                                      force: true,
                                                      dates: dates,
                                                      isIncludedPrevious: true,
                                                      selectedGroup:
                                                          accountingController
                                                              .selectedGroup
                                                              .value,
                                                      controller:
                                                          dashboardController);
                                                }
                                              }
                                            }
                                          }
                                        }
                                      }
                                    : () {},
                                eventName: record != null
                                    ? LocaleKeys.update.tr
                                    : LocaleKeys.save.tr,
                              ),
                            ),
                            15.height,
                            Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: Text(
                                () {
                                  final localizedMonths = [
                                    LocaleKeys.jan.tr,
                                    LocaleKeys.feb.tr,
                                    LocaleKeys.mar.tr,
                                    LocaleKeys.apr.tr,
                                    LocaleKeys.may.tr,
                                    LocaleKeys.jun.tr,
                                    LocaleKeys.jul.tr,
                                    LocaleKeys.aug.tr,
                                    LocaleKeys.sep.tr,
                                    LocaleKeys.oct.tr,
                                    LocaleKeys.nov.tr,
                                    LocaleKeys.dec.tr,
                                  ];
                                  final monthName =
                                      localizedMonths[DateTime.now().month - 1];
                                  return record != null
                                      ? "*${LocaleKeys.thisWillEditYourMonthBudget.tr} $monthName ${LocaleKeys.monthBudgetEdit.tr}"
                                      : "*${LocaleKeys.thisWillAddYourMonthBudget.tr} $monthName ${LocaleKeys.monthBudgetAdd.tr}";
                                }(),
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 12.0.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
