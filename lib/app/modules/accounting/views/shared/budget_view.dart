import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/add_entries_controller.dart';
import 'package:thefatmoney/generated/locales.g.dart';

import '../../../../../di/di.dart';
import '../../../../core/constants/asset_url.dart';
import '../../../../routes/app_pages.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/common_widgets/common_extension.dart';
import '../../../../utils/constant/padding_side.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../controllers/accounting_controller.dart';
import '../../controllers/new_transaction_controller.dart';

class BudgetView extends StatefulWidget {
  const BudgetView({super.key});

  @override
  State<BudgetView> createState() => _BudgetViewState();
}

class _BudgetViewState extends State<BudgetView> {
  final controller = Get.find<NewTransactionController>();
  final accountingController = Get.find<AccountingController>();
  final addEntriesController = Get.find<AddEntriesController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor:
          AppTheme.isLightTheme.value ? colors.white : colors.ScaffoldGradient2,
      appBar: AppBar(
        backgroundColor: colors.appbar,
        // shadowColor: colors.transparent,
        leading: Padding(
          padding: EdgeInsets.only(left: 16.w),
          child: Container(
            height: 30.h,
            width: 30.w,
            decoration: BoxDecoration(
              color: colors.white,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              iconSize: 20,
              icon: Icon(
                Icons.arrow_back,
                color: colors.black,
              ),
              onPressed: () {
                locator<UserTracing>().trace(ScreensTracing.backButton,
                    ScreensTracing.backButton, ScreensTracing.backButton);
                Get.back();
              },
            ),
          ),
        ),
        actions: [
          InkWell(
              onTap: () {
                locator<UserTracing>().trace("", ScreensTracing.addBudgetScreen,
                    "Add Budget Button Tapped");
                Get.toNamed(Routes.ADD_BUDGET_VIEW);
              },
              child: Padding(
                padding: EdgeInsets.only(right: 16.w),
                child: Image.asset(
                  AssetUrl.addBudget,
                  height: 28.h,
                  width: 28.w,
                ),
              )),
        ],
        title: commonWidgets.mediumText(
          text: "Budget Setting",
          fontSize: 14.0,
          Color: AppTheme.getBrightness(lightThemecolor: colors.blueColor),
          fontWeight: FontWeight.w500,
        ),
        centerTitle: false,
      ),
      body: Stack(
        children: [
          Container(
            height: Get.height,
            width: Get.width,
            decoration: AppTheme.maindashboardTheme,
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: Get.width * commonSize.paddingWidth),
              child: SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                child: Obx(
                  () => Column(
                    children: [
                      30.height,
                      accountingController.budgetExpenses.isEmpty
                          ? Container(
                              height: Get.height - 200,
                              child: Center(
                                child: commonWidgets.mediumText(
                                  text: "No Data",
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            )
                          : ListView.builder(
                              itemCount:
                                  accountingController.budgetExpenses.length,
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemBuilder: (BuildContext context, int index) {
                                return _buildBudgetCard(index);
                              },
                            ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard(int index) {
    return Visibility(
      visible: accountingController.budgetExpenses[index].amount != null,
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: colors.bottomBar.withOpacity(0.6),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: colors.white.withOpacity(0.2),
            width: 1.w,
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        accountingController.budgetExpenses[index].name ?? "",
                        style: TextStyle(
                          color: colors.white,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      6.height,
                      Text(
                        "₹ ${accountingController.budgetExpenses[index].amount}",
                        style: TextStyle(
                          color: colors.white,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    InkWell(
                      onTap: () {
                        locator<UserTracing>().trace(
                            "",
                            ScreensTracing.editBudgetScreen,
                            "Edit Budget Button Tapped");
                        Get.toNamed(
                          Routes.ADD_BUDGET_VIEW,
                          parameters: {
                            'record': accountingController.budgetExpenses[index]
                                .toJson()
                                .toString()
                          },
                        );
                      },
                      child: Container(
                        child: Image.asset(
                          AssetUrl.notesIcon,
                          color: colors.buttonGradient2,
                          height: 20.h,
                          width: 20.w,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 5.w,
                    ),
                    InkWell(
                      onTap: () async {
                        bool isPop = await commonWidgets.showAlert(
                          context,
                          title: LocaleKeys.deleteBudget.tr,
                          body: LocaleKeys.doYouWantToDeleteBudget.tr,
                        );

                        if (isPop) {
                          final budgetController =
                              Get.find<NewTransactionController>();
                          final selectedDates = await accountingController
                              .getSelectedGroupWiseDate();
                          budgetController.deleteBudget(
                            budgetId: accountingController
                                .budgetExpenses[index].budgetId
                                .toString(),
                            dates: selectedDates,
                            selectedGroup:
                                accountingController.selectedGroup.value,
                            accountingController: accountingController,
                            addEntriesController: addEntriesController,
                          );
                        }
                      },
                      child: Container(
                        // padding: EdgeInsets.all(8.w),
                        child: Image.asset(
                          AssetUrl.bin,
                          height: 20.h,
                          color: colors.buttonGradient2,
                          width: 20.w,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Sub-categories (if any)
            if (!controller.isSubCategoryOff &&
                (accountingController.budgetExpenses[index].children ?? [])
                    .isNotEmpty) ...[
              16.height,
              _buildSubCategories(index),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSubCategories(int index) {
    return ListView.separated(
      physics: NeverScrollableScrollPhysics(),
      itemCount:
          accountingController.budgetExpenses[index].children?.length ?? 0,
      shrinkWrap: true,
      separatorBuilder: (context, index) => 8.height,
      itemBuilder: (BuildContext context, int i) {
        bool isLast = i ==
            (accountingController.budgetExpenses[index].children?.length ?? 0) -
                1;

        return Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: Color(0xFF1E40AF), // Slightly lighter blue for sub-items
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: Color(0xFF3B82F6).withOpacity(0.2),
              width: 1.w,
            ),
          ),
          child: Row(
            children: [
              // Left side - Sub-category name and amount
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isLast
                          ? accountingController.budgetExpenses[index]
                                  .children![i].identifier ??
                              ""
                          : accountingController
                                  .budgetExpenses[index].children![i].name ??
                              "",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    4.height,
                    Text(
                      "₹ ${accountingController.budgetExpenses[index].amount ?? 0.0}",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              // Right side - Action buttons for sub-categories
              if (!isLast)
                Row(
                  children: [
                    InkWell(
                      onTap: () {
                        locator<UserTracing>().trace(
                            "",
                            ScreensTracing.editBudgetScreen,
                            "Edit Budget Button Tapped");
                        Get.toNamed(
                          Routes.ADD_BUDGET_VIEW,
                          parameters: {
                            'record': accountingController
                                .budgetExpenses[index].children![i]
                                .toJson()
                                .toString()
                          },
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.all(6.w),
                        child: Icon(
                          Icons.edit_outlined,
                          color: Color(0xFF60A5FA),
                          size: 16.w,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () async {
                        bool isPop = await commonWidgets.showAlert(
                          context,
                          title: LocaleKeys.deleteBudget.tr,
                          body: LocaleKeys.doYouWantToDeleteBudget.tr,
                        );

                        if (isPop) {
                          final budgetController =
                              Get.find<NewTransactionController>();
                          final selectedDates = await accountingController
                              .getSelectedGroupWiseDate();
                          budgetController.deleteBudget(
                            budgetId: accountingController
                                .budgetExpenses[index].budgetId
                                .toString(),
                            dates: selectedDates,
                            selectedGroup:
                                accountingController.selectedGroup.value,
                            accountingController: accountingController,
                            addEntriesController: addEntriesController,
                          );
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.all(6.w),
                        child: Icon(
                          Icons.delete_outline,
                          color: Color(0xFF60A5FA),
                          size: 16.w,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}
