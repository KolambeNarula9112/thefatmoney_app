import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:thefatmoney/app/utils/common_widgets.dart';
import 'package:thefatmoney/generated/locales.g.dart';

import '../../../../../di/di.dart';
import '../../../../theme/app_colors.dart';
import '../../../../utils/amount_util.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../controllers/accounting_controller.dart';
import '../../controllers/accounting_dash_board_controller.dart';
import '../../controllers/new_transaction_controller.dart';
import '../../widgets/loader_utils.dart';
import 'category_transaction_report_view.dart';
import 'package:intl/intl.dart';

class TransactionCategoryView extends StatefulWidget {
  final String? startDate;
  const TransactionCategoryView({super.key, this.startDate});

  @override
  State<TransactionCategoryView> createState() =>
      _TransactionCategoryViewState();
}

class _TransactionCategoryViewState extends State<TransactionCategoryView> {
  final controller = Get.find<AccountingController>();
  final dashboardController = Get.find<AccountingDashboardController>();
  final transactionController = Get.find<NewTransactionController>();
  List<DateTime> dates = [];

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadData();
    });

    super.initState();
  }

  loadData() async {
    transactionController.categoryDates.clear();
    transactionController.isLoading.value = true;

    String dateStr = widget.startDate ?? DateTime.now().toString();

    DateTime date = DateTime.parse(dateStr);

    DateTime startOfMonth = DateTime(date.year, date.month, 1);
    String formatted = DateFormat('yyyy-MM-dd').format(startOfMonth);
    DateTime endDate = DateTime.parse(formatted);

    dates = [date, endDate];
    transactionController.categoryDates.value = [date, endDate];
    // transactionController.categoryDates.refresh();

    await dashboardController.getMonthlyWalletReport(
        transactionController.categoryDates, "monthly",
        force: true, accountingController: controller);
    transactionController.isLoading.value = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: commonWidgets.customAppBarWithBack(
        title: () {
          final date =
              DateTime.parse(widget.startDate ?? DateTime.now().toString());
          final monthNames = [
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
          return "${monthNames[date.month - 1]} ${LocaleKeys.summarySuffix.tr}";
        }(),
        onBackTap: () async {
          locator<UserTracing>().trace(ScreensTracing.backButton,
              ScreensTracing.backButton, ScreensTracing.backButton);
          Get.back();
        },
      ),
      body: Obx(
        () => transactionController.isLoading.value
            ? loaderUtils.monthlySummaryLoader()
            : Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(AssetUrl.dashboard),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Padding(
                  padding:
                      EdgeInsets.only(left: 16.0.w, right: 16.0.w, top: 16.h),
                  child: Column(
                    children: [
                      Container(
                        margin: EdgeInsets.all(5.r),
                        height: 85.0.h,
                        width: double.infinity,
                        padding: EdgeInsets.only(
                            left: 25.0.w, right: 25.0.w, top: 10.0.h),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              colors.gradientBgColor1,
                              colors.gradientBgColor2
                            ],
                          ),
                          borderRadius: BorderRadius.circular(9.r),
                        ),
                        child: Center(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                children: [
                                  Text(
                                    LocaleKeys.totalInflow.tr,
                                    style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 12.0.sp),
                                  ),
                                  5.height,
                                  Obx(
                                    () => Text(
                                      formatAmount(dashboardController
                                          .monthlyTotalIncome.value),
                                      style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w400,
                                          fontSize: 14.0.sp,
                                          color: colors.greenFont),
                                    ),
                                  ),
                                  SizedBox(height: 2.0.h),
                                  Obx(() => Text(
                                        "${dashboardController.monthlyInflowCount.value.toInt()} ${LocaleKeys.inflow.tr}",
                                        style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w400,
                                            fontSize: 11.0.sp,
                                            color: Colors.white),
                                      )),
                                  5.height,
                                ],
                              ),
                              Column(
                                children: [
                                  Text(
                                    LocaleKeys.totalOutflow.tr,
                                    style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 12.0.sp),
                                  ),
                                  5.height,
                                  Obx(
                                    () => Text(
                                      formatAmount(dashboardController
                                          .monthlyTotalExpense.value),
                                      style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w400,
                                          fontSize: 14.0.sp,
                                          color: colors.redFont),
                                    ),
                                  ),
                                  SizedBox(height: 2.0.h),
                                  Obx(() => Text(
                                        "${dashboardController.monthlyOutflowCount.value.toInt()} ${LocaleKeys.outflow.tr}",
                                        style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w400,
                                            fontSize: 11.0.sp,
                                            color: Colors.white),
                                      )),
                                  5.height,
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 20.0.h),
                      Obx(() {
                        final nonZeroItems = dashboardController
                            .monthlyCategoryData
                            .where((item) =>
                                item.expenseAmount.toString() != '0' &&
                                item.expenseAmount != 0)
                            .toList();

                        if (nonZeroItems.isEmpty) {
                          return SizedBox.shrink();
                        }

                        return Padding(
                          padding: EdgeInsets.only(left: 8.0.w, right: 22.0.w),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                LocaleKeys.categories.tr,
                                style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.0.sp,
                                    color: Colors.white),
                              ),
                              Text(
                                LocaleKeys.amount.tr,
                                style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.0.sp,
                                    color: Colors.white),
                              ),
                            ],
                          ),
                        );
                      }),
                      Obx(() {
                        final nonZeroItems = dashboardController
                            .monthlyCategoryData
                            .where((item) =>
                                item.expenseAmount.toString() != '0' &&
                                item.expenseAmount != 0)
                            .toList();

                        return nonZeroItems.isEmpty
                            ? SizedBox.shrink()
                            : SizedBox(height: 15.0.h);
                      }),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.only(
                              left: 4.0.w, right: 4.0.w, bottom: 20.0.h),
                          child: Obx(() {
                            final nonZeroItems = dashboardController
                                .monthlyCategoryData
                                .where((item) =>
                                    item.expenseAmount.toString() != '0' &&
                                    item.expenseAmount != 0)
                                .toList();

                            if (nonZeroItems.isEmpty) {
                              return Center(
                                child: Text(
                                  LocaleKeys.noCategoriesFound.tr,
                                  style: GoogleFonts.poppins(
                                      color: Colors.white70),
                                ),
                              );
                            }

                            return Container(
                              padding: EdgeInsets.symmetric(
                                  vertical: 12.h, horizontal: 12.w),
                              decoration: BoxDecoration(
                                color: colors.transactionCard,
                                borderRadius: BorderRadius.circular(10.0.r),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.20),
                                  width: 1.0.w,
                                ),
                              ),
                              child: ListView.separated(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: nonZeroItems.length,
                                separatorBuilder: (_, __) => Divider(
                                  color: Colors.white.withOpacity(0.15),
                                  thickness: 1,
                                  height: 16.0.h,
                                ),
                                itemBuilder: (context, index) {
                                  final item = nonZeroItems[index];
                                  String type = controller.categories
                                      .firstWhere((value) =>
                                          value.identifier == item.id)
                                      .categoryType
                                      .toString();

                                  return GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () {
                                      locator<UserTracing>().trace(
                                          "",
                                          ScreensTracing
                                              .categoryTransactionReportScreen,
                                          "Transaction Category Tapped");
                                      Get.to(() =>
                                          CategoryTransactionReportView(
                                            CategoryName:
                                                item.displayName.toString(),
                                            expenseAmount: item.expenseAmount,
                                            categoryType: type,
                                            identifier: item.id ?? "",
                                            dates: dates,
                                          ));
                                    },
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                item.displayName.toString(),
                                                style: GoogleFonts.poppins(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 12.0.sp,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              formatAmount(item.expenseAmount),
                                              style: GoogleFonts.poppins(
                                                fontWeight: FontWeight.w500,
                                                fontSize: 12.0.sp,
                                                color: type.toLowerCase() ==
                                                        "expense"
                                                    ? colors.redColor
                                                    : colors.greenFont,
                                              ),
                                            ),
                                            SizedBox(width: 5.0.w),
                                            Icon(
                                              Icons.arrow_forward_ios,
                                              size: 12.0.sp,
                                              color: Color(0xFF0069CA),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 2.0.h),
                                        Text(
                                          "${item.count.toInt()} ${type == "Expense" ? "expense".tr : "income".tr}",
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 11.0.sp,
                                            color:
                                                Colors.white.withOpacity(0.5),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
