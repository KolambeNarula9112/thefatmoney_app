import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../core/constants/asset_url.dart';
import '../../../../../theme/app_colors.dart';
import '../../../../../utils/amount_util.dart';
import '../../../../../utils/common_widgets.dart';
import '../../../../../utils/storage/prefs_key.dart';
import '../../../controllers/accounting_controller.dart';
import '../../../controllers/accounting_dash_board_controller.dart';
import '../../../controllers/stats_controller.dart';

class IncomeAmountList extends StatefulWidget {
  const IncomeAmountList({super.key});

  @override
  State<IncomeAmountList> createState() => _IncomeAmountList();
}

class _IncomeAmountList extends State<IncomeAmountList> {
  final controller = Get.find<AccountingDashboardController>();
  final accountingController = Get.find<AccountingController>();
  final statsController = Get.put(StatsController());

  bool _isAscending = true;
  bool _isExpaned = false;
  List<dynamic> _sortedIncomeData = [];

  _sortExpenseData() {
    setState(() {
      if (_isAscending) {
        _sortedIncomeData.sort((a, b) {
          final incomeAmountA = a.expenseAmount ?? 0;
          final incomeAmountB = b.expenseAmount ?? 0;
          return incomeAmountA.compareTo(incomeAmountB);
        });
      } else {
        _sortedIncomeData.sort((a, b) {
          final incomeAmountA = a.expenseAmount ?? 0;
          final incomeAmountB = b.expenseAmount ?? 0;
          return incomeAmountB.compareTo(incomeAmountA);
        });
      }
      _isAscending = !_isAscending;
    });
  }

  @override
  Widget build(BuildContext context) {
    final setting = box.read(PrefsKey.settings);
    ever(controller.incomeData, (List<dynamic> updatedData) {
      _sortedIncomeData = [];
      _isExpaned = false;
    });
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Obx(
          () {
            if (controller.incomeData.isNotEmpty && _sortedIncomeData.isEmpty) {
              _sortedIncomeData = List.from(controller.incomeData);
            }

            return Visibility(
                visible: controller.incomeData.isNotEmpty,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${accountingController.selectedGroup.value} Inflow',
                          style: GoogleFonts.poppins(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: colors.white),
                        ),
                        Obx(
                          () => Text(
                            formatAmount(controller.totalIncome.value),
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 12.0.sp,
                                color: colors.greenFont),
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
                      itemCount: _sortedIncomeData.length,
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemBuilder: (BuildContext context, int index) {
                        String type = accountingController.categories
                            .firstWhere((value) =>
                                value.identifier == _sortedIncomeData[index].id)
                            .categoryType
                            .toString();
                        print(
                            "djdjdjdjdjdjdjd${(_sortedIncomeData[index].expensePercentage) * 100}");
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (setting["categorySettings"]["subCategory"]
                                    .toString()
                                    .toLowerCase() ==
                                "on") {
                              print("list tap hori hai==>111");
                              statsController.tabIndex.value = 1;
                              controller.selectedIndex.value = 2;
                              controller.selectedTabIndex.value = 2;
                            }
                          },
                          child: Padding(
                            padding:
                                EdgeInsets.only(top: 10.0.h, bottom: 10.0.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: Get.width * 0.82,
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                _sortedIncomeData[index]
                                                    .categoryName
                                                    .toString(),
                                                style: GoogleFonts.poppins(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 12.0.sp,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            Text(
  "${(_sortedIncomeData[index].count ?? 0).toInt()} ${type == "Expense" ? "Outflow" : "Inflow"}",
  style: GoogleFonts.poppins(
    fontWeight: FontWeight.w500,
    fontSize: 11.0.sp,
    color: Colors.white.withOpacity(0.5),
  ),
)

                                            ],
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
                                                    _sortedIncomeData[index]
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
                                                "${((_sortedIncomeData[index].expensePercentage) * 100).toStringAsFixed(2)}%",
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
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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
