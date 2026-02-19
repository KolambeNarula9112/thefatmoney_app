import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../core/constants/asset_url.dart';
import '../../../../../theme/app_colors.dart';
import '../../../../../utils/amount_util.dart';
import '../../../../../utils/storage/prefs_key.dart';
import '../../../controllers/accounting_controller.dart';
import '../../../controllers/accounting_dash_board_controller.dart';
import '../../../controllers/stats_controller.dart';

class ExpenseAmountList extends StatefulWidget {
  const ExpenseAmountList({super.key});

  @override
  State<ExpenseAmountList> createState() => _ExpenseAmountList();
}

class _ExpenseAmountList extends State<ExpenseAmountList> {
  final controller = Get.find<AccountingDashboardController>();
  final accountingController = Get.find<AccountingController>();
  final statsController = Get.put(StatsController());

  bool _isAscending = true;
  bool _isExpaned = false;
  List<dynamic> _sortedExpenseData = [];

  _sortExpenseData() {
    setState(() {
      if (_isAscending) {
        _sortedExpenseData.sort((a, b) {
          final expenseAmountA = a.expenseAmount ?? 0;
          final expenseAmountB = b.expenseAmount ?? 0;
          return expenseAmountA.compareTo(expenseAmountB);
        });
      } else {
        _sortedExpenseData.sort((a, b) {
          final expenseAmountA = a.expenseAmount ?? 0;
          final expenseAmountB = b.expenseAmount ?? 0;
          return expenseAmountB.compareTo(expenseAmountA);
        });
      }
      _isAscending = !_isAscending;
    });
  }

  @override
  Widget build(BuildContext context) {
    final setting = box.read(PrefsKey.settings);
    ever(controller.expenseData, (List<dynamic> updatedData) {
      _sortedExpenseData = [];
      _isExpaned = false;
    });
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Obx(
          () {
            if (controller.expenseData.isNotEmpty &&
                _sortedExpenseData.isEmpty) {
              _sortedExpenseData = List.from(controller.expenseData);
            }

            return Visibility(
                visible: controller.expenseData.isNotEmpty &&
                    _sortedExpenseData.isNotEmpty,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${accountingController.selectedGroup.value} Outflow',
                          style: GoogleFonts.poppins(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: colors.white),
                        ),
                        Obx(
                          () => Text(
                            formatAmount(controller.totalExpense.value),
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 12.0.sp,
                                color: colors.redColor),
                          ),
                        )
                      ],
                    ),
                    SizedBox(
                      height: 10.0.h,
                    ),
                    Container(
                      height: 1.0.h,
                      decoration:
                          BoxDecoration(color: Colors.white.withOpacity(0.15)),
                    ),
                    SizedBox(
                      height: 8.0.h,
                    ),
                    ListView.separated(
                      padding: EdgeInsets.zero,
                      separatorBuilder: (context, index) => Container(
                        height: 1.0.h,
                        decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15)),
                      ),
                      reverse:
                          setting['otherSettings']['timeInput'].toLowerCase() ==
                              "desc",
                      itemCount: _sortedExpenseData.length,
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemBuilder: (BuildContext context, int index) {
                        String type = accountingController.categories
                                .firstWhereOrNull(
                                    (value) => // Added null safety
                                        value.identifier ==
                                        _sortedExpenseData[index].id)
                                ?.categoryType
                                ?.toString() ??
                            "Expense"; // Default fallback added
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (setting["categorySettings"]["subCategory"]
                                    .toString()
                                    .toLowerCase() ==
                                "on") {
                              statsController.tabIndex.value = 0;
                              controller.selectedIndex.value = 2;
                              controller.selectedTabIndex.value = 2;
                              statsController.scrollController.jumpTo(0.0);
                            }
                          },
                          child: Padding(
                            padding:
                                EdgeInsets.only(top: 10.0.h, bottom: 10.0.h),
                            child: SizedBox(
                              width: Get.width * 0.82,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _sortedExpenseData[index]
                                            .categoryName
                                            .toString(),
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 12.0.sp,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        "${_sortedExpenseData[index].count.toInt()} ${type == "Expense" ? "Outflow" : "Inflow"}",
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 11.0.sp,
                                          color: Colors.white.withOpacity(0.5),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Spacer(),
                                  Row(
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            formatAmount(
                                                _sortedExpenseData[index]
                                                    .expenseAmount),
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w500,
                                              fontSize: 12.0.sp,
                                              color: type.toLowerCase() ==
                                                      "expense"
                                                  ? colors.redColor
                                                  : colors.greenFont,
                                            ),
                                          ),
                                          Text(
                                            "${((_sortedExpenseData[index].expensePercentage) * 100).toStringAsFixed(2)}%",
                                            style: GoogleFonts.poppins(
                                                fontWeight: FontWeight.w400,
                                                fontSize: 10.0.sp,
                                                color: Colors.white),
                                          ),
                                        ],
                                      ),
                                      SizedBox(width: 5.0.w),
                                      Icon(
                                        Icons.arrow_forward_ios,
                                        size: 12.0.sp,
                                        color: Color(0xFF0069CA),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ));
          },
        ),
      ],
    );
  }
}
