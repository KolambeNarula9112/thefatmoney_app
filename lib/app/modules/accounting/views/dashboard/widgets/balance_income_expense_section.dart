import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../utils/common_widgets.dart';
import '../../../controllers/accounting_dash_board_controller.dart';

class BalanceIncomeExpenseSection extends StatefulWidget {
  final Gradient? gradient;

  final Color? backgroundColor;

  const BalanceIncomeExpenseSection({
    super.key,
    this.gradient,
    this.backgroundColor,
  });

  @override
  State<BalanceIncomeExpenseSection> createState() =>
      _BalanceIncomeExpenseSection();
}

class _BalanceIncomeExpenseSection extends State<BalanceIncomeExpenseSection> {
  final controller = Get.find<AccountingDashboardController>();
  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 15.w, right: 15.w, top: 16.h),
          child: Obx(
            () => commonWidgets.balanceWidget(
              param: ["income".tr, "expense".tr],
              amount: [
                controller.totalIncome.value,
                controller.totalExpense.value,
              ],
              percentage: controller.percentage.isEmpty
                  ? [0.00, 0.00, 0.00]
                  : controller.percentage,
              gradient: widget.gradient,
              backgroundColor: widget.backgroundColor,
            ),
          ),
        ),
      ],
    );
  }
}
