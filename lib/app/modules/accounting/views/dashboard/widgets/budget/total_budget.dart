import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../../../di/di.dart';
import '../../../../../../routes/app_pages.dart';
import '../../../../../../theme/app_colors.dart';
import '../../../../../../utils/amount_util.dart';
import '../../../../../../utils/common_widgets.dart';
import '../../../../../../utils/tracing/user_tracing.dart';
import '../../../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../../../controllers/accounting_controller.dart';
import '../../../../controllers/accounting_dash_board_controller.dart';
import '../../../../controllers/new_transaction_controller.dart';
import '../../../../controllers/stats_controller.dart';

class TotalBudget extends StatefulWidget {
  const TotalBudget({super.key});

  @override
  State<TotalBudget> createState() => _TotalBudget();
}

class _TotalBudget extends State<TotalBudget> {
  final accountingController = Get.find<AccountingController>();
  final controller = Get.find<AccountingDashboardController>();
  final NewTransactionController transactionsController =
      Get.find<NewTransactionController>();

  final statsController = Get.find<StatsController>();
  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Obx(
          () => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(
                    () => Text(
                      "${accountingController.selectedGroup.value.tr} ${"monthlyBudget".tr}",
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 14.0.sp,
                          color: Colors.white),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Obx(
                        () => Text(
                          formatAmount(controller.totalMonthlyBudget.value),
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 14.0.sp,
                            color: Colors.red,
                          ),
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: "/",
                              style: TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.w600,
                                color: colors.white.withOpacity(0.5),
                                fontFamily: 'medium',
                              ),
                            ),
                            TextSpan(
                              text: formatAmount(
                                  accountingController.totalBudget.value),
                              style: GoogleFonts.poppins(
                                fontSize: 14.0.sp,
                                fontWeight: FontWeight.w600,
                                color: colors.greenFont,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(
                height: 60.h,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    accountingController.budgetData.isNotEmpty
                        ? Container()
                        : Visibility(
                            visible: controller.isCurrentMonth.value,
                            child: Container(
                              padding: EdgeInsets.zero,
                              height: 28.0.h,
                              width: 98.0.w,
                              decoration: BoxDecoration(
                                color: colors.mediumBlue,
                                borderRadius:
                                    BorderRadius.all(Radius.circular(8.r)),
                              ),
                              child: TextButton(
                                style: ButtonStyle(
                                  shape: WidgetStateProperty.all(
                                    RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(10.0.r),
                                    ),
                                  ),
                                  backgroundColor: WidgetStateProperty.all(
                                      colors.mediumBlue),
                                  padding:
                                      WidgetStateProperty.all(EdgeInsets.zero),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  minimumSize:
                                      WidgetStateProperty.all(Size.zero),
                                ),
                                onPressed: () {
                                  locator<UserTracing>().trace(
                                      "",
                                     ScreensTracing.addBudgetScreen,
                                      "Add Budget Button Tapped");
                                  Get.toNamed(Routes.ADD_BUDGET_VIEW);
                                  // controller.selectedTransactionsTab.value = 1;
                                  // controller.selectedIndex.value = 1;
                                  // controller.selectedTabIndex.value = 1;
                                  // Future.delayed(
                                  //   const Duration(milliseconds: 500),
                                  //   () {
                                  //     transactionsController
                                  //         .selectedTabValue.value = 1;
                                  //   },
                                  // );
                                },
                                child: Text(
                                  "addBudget".tr,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
