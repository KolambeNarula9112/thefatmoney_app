import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/accounting_dash_board_controller.dart';
import 'package:thefatmoney/generated/locales.g.dart';
import '../../../../../di/di.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../controllers/accounting_controller.dart';

class SubAccountGroup extends StatefulWidget {
  const SubAccountGroup({super.key});

  @override
  State<SubAccountGroup> createState() => _SubAccountGroup();
}

class _SubAccountGroup extends State<SubAccountGroup> {
  final accountingController = Get.find<AccountingController>();
  AccountingDashboardController controller =
      Get.find<AccountingDashboardController>();

  @override
  void initState() {
    super.initState();
    _ensureCategoriesLoaded();
  }

  Future<void> _ensureCategoriesLoaded() async {
    // Only fetch if categories are empty and not currently loading
    if (accountingController.accountsCategories.isEmpty &&
        !accountingController.isLoadingCategories.value) {
      print("🔄 Initializing categories from SubAccountGroup");
      await accountingController.getCategories();
    }
  }

  onTabAccount(dynamic selectedCategory) {
    controller.parentIdentifier.value = selectedCategory.identifier ?? "";
    controller.selectedCategoryType.value = selectedCategory.categoryType ?? "";
    controller.parentCategoryId.value = selectedCategory.rowId ?? "";

    // Apply localization safely
    String name = selectedCategory.name ?? "";

    // Try to translate it if it's a known key
    if (name == "Bank") {
      controller.parentAccountCategoryName.text = LocaleKeys.bank.tr;
    } else if (name == "Credit Cards") {
      controller.parentAccountCategoryName.text = LocaleKeys.creditCards.tr;
    } else {
      // fallback: show the raw name (for custom user-added categories)
      controller.parentAccountCategoryName.text = name.tr;
    }

    // Clear dependent fields
    controller.subAccountCategoryController.clear();
    controller.descriptionController.clear();
    controller.reconfirmdescriptionController.clear();
    controller.customBankNameController.clear();
    locator<UserTracing>().trace(ScreensTracing.backButton,
        ScreensTracing.backButton, ScreensTracing.backButton);

    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return commonWidgets.textField(
      labelText: LocaleKeys.group.tr,
      suffixIcon: Icon(
        Icons.keyboard_arrow_down,
      ),
      onTap: () {
        print("📋 Current group value: ${controller.parentAccountCategoryName.text}");
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: colors.transparent,
          builder: (context) => Container(
            padding: EdgeInsets.only(bottom: 10.h),
            decoration: BoxDecoration(
                color: AppTheme.isLightTheme.value
                    ? colors.white
                    : colors.accountingCatcolor),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with title and controls
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      commonWidgets.mediumText(
                        text: LocaleKeys.group.tr,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w400,
                        Color: AppTheme.getBrightness(),
                      ),
                      GestureDetector(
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
                            width: 28.w,
                            height: 28.h,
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
                              size: 16.w,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Grid view for account categories
                Obx(() {
                  //  print("🔍 UI Debug - Loading: ${accountingController.isLoadingCategories.value}, Categories: ${accountingController.accountsCategories.length}");

                  // Show loading state
                  if (accountingController.isLoadingCategories.value) {
                    return Container(
                      height: 200.h,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              color: AppTheme.getBrightness(),
                            ),
                            SizedBox(height: 10.h),
                            commonWidgets.mediumText(
                              text: "Loading categories...",
                              fontSize: 12.sp,
                              Color: AppTheme.getBrightness(),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Show empty state with retry option
                  if (accountingController.accountsCategories.isEmpty) {
                    return Container(
                      height: 200.h,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.category_outlined,
                              size: 40.w,
                              color: AppTheme.getBrightness().withOpacity(0.5),
                            ),
                            SizedBox(height: 10.h),
                            commonWidgets.mediumText(
                              text: "No account categories available",
                              fontSize: 14.sp,
                              Color: AppTheme.getBrightness(),
                            ),
                            SizedBox(height: 5.h),
                            commonWidgets.mediumText(
                              text:
                                  "Total: ${accountingController.categories.length} categories found",
                              fontSize: 10.sp,
                              Color: AppTheme.getBrightness().withOpacity(0.7),
                            ),
                            SizedBox(height: 15.h),
                            ElevatedButton(
                              onPressed: () async {
                                print("🔄 Manual refresh triggered");
                                await accountingController.getCategories();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    AppTheme.getBrightness().withOpacity(0.1),
                                foregroundColor: AppTheme.getBrightness(),
                                elevation: 0,
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16.w, vertical: 8.h),
                              ),
                              child: Text(
                                "Refresh Categories",
                                style: TextStyle(fontSize: 12.sp),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Build the grid view with categories
                  // Filter out "Cash" category by name
                  final accountCategories = accountingController
                      .accountsCategories
                      .where((cat) => cat.name?.toLowerCase() != 'cash')
                      .toList();

                  // print(
                  //     "🎯 Rendering ${accountCategories.length} account categories");

                  return ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.7,
                    ),
                    child: GridView.builder(
                      shrinkWrap: true,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 3,
                        crossAxisSpacing: 1.w,
                        mainAxisSpacing: 1.h,
                      ),
                      padding: EdgeInsets.zero,
                      itemCount: accountCategories.length,
                      physics: accountCategories.length > 9
                          ? BouncingScrollPhysics()
                          : NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        final account = accountCategories[index];

                        return InkWell(
                          onTap: () => onTabAccount(account),
                          borderRadius: BorderRadius.circular(8.r),
                          child: Container(
                            decoration: BoxDecoration(
                              color: colors.containeraccColor,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8.w),
                                child: commonWidgets.mediumText(
                                  text: account.displayName ?? 'Unknown',
                                  Color: Colors.white,
                                  OverFlow: TextOverflow.ellipsis,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w600,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
      controller: controller.parentAccountCategoryName,
      readOnly: true,
    );
  }
}
