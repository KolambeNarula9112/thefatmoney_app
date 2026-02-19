import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_utils/get_utils.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/amount_util.dart';

class LoanSummaryCard extends StatelessWidget {
  final double totalLoan;
  final double paidAmount;
  final double balanceAmount;

  const LoanSummaryCard({
    Key? key,
    required this.totalLoan,
    required this.paidAmount,
    required this.balanceAmount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
      child: GestureDetector(
        onTap: () {
          // Handle the onTap action
        },
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(10.r),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              Color(0xff15265C),
              Color(0xff1E3683),
              Color(0xff15265C),
            ]),
            border: Border.all(
              color: Color(0xffECF5FF).withOpacity(0.15),
              width: 1.w,
            ),
            borderRadius: BorderRadius.circular(9.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildLoanColumn("totalLoan", totalLoan,
                  color: isDark ? Colors.white : Colors.black),
              _buildLoanColumn("paid", paidAmount,
                  color: const Color(0xFF0FBA00)),
              _buildLoanColumn("balance", balanceAmount,
                  color: const Color(0xFFFF2121)),
            ],
          ),
        ),
      ),
    );
  }

  // A helper method to build each column
  Column _buildLoanColumn(String title, double value, {Color? color}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          title.tr,
          style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700),
        ),
        SizedBox(
          height: 5.h,
        ),
        Text(
          formatAmount(value),
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: color ?? Colors.black,
          ),
        ),
      ],
    );
  }
}
