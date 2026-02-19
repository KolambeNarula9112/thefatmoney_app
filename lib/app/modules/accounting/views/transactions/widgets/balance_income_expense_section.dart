import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';

import '../../../controllers/accounting_dash_board_controller.dart';
import '../../../controllers/new_transaction_controller.dart';
import '../../../widgets/loader_utils.dart';
import '../../dashboard/widgets/balance_income_expense_section.dart';

class TransactionBalanceIncomeExpenseSection extends StatefulWidget {
  const TransactionBalanceIncomeExpenseSection({super.key});

  @override
  State<TransactionBalanceIncomeExpenseSection> createState() =>
      _BalanceIncomeExpenseSection();
}

class _BalanceIncomeExpenseSection
    extends State<TransactionBalanceIncomeExpenseSection> {
  final controller = Get.find<NewTransactionController>();
  final dashboardController = Get.find<AccountingDashboardController>();
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return controller.isLoading.value
          ? Visibility(
              visible: controller.selectedTabValue.value == 0,
              child: Padding(
                padding:
                    EdgeInsets.only(top: 20.0.h, left: 15.0.w, right: 15.0.w),
                child: loaderUtils.balanceLoader(),
              ),
            )
          : Visibility(
              visible: controller.selectedTabValue.value == 0,
              child: BalanceIncomeExpenseSection(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.31],
                  colors: [colors.gradientColorr, colors.appbargradientColor],
                ),
              ));
    });
  }
}
