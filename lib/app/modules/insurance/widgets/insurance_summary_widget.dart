import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';

class InsuranceSummaryWidget extends StatelessWidget {
  final double insuredValue;
  final int insuranceCount;
  final String nextRenewalDate;

  const InsuranceSummaryWidget({
    Key? key,
    required this.insuredValue,
    required this.insuranceCount,
    required this.nextRenewalDate,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
      child: GestureDetector(
        onTap: () {},
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(10.r),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xff15265C),
                Color(0xff1E3683),
                Color(0xff15265C),
              ],
            ),
            border: Border.all(
              color: Color(0xffECF5FF).withOpacity(0.15),
              width: 1.w,
            ),
            borderRadius: BorderRadius.circular(9.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoColumn(
                  "insuredValue", "₹${_formatNumber(insuredValue)}",
                  color: isDark ? colors.white : Colors.black),
              _buildInfoColumn("noInsurance", insuranceCount.toString(),
                  color: colors.white),
              _buildInfoColumn("renewalDue", "-", color: colors.white),
            ],
          ),
        ),
      ),
    );
  }

  Column _buildInfoColumn(String title, String value, {Color? color}) {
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
          value,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: color ?? Colors.black,
          ),
        ),
      ],
    );
  }

  String _formatNumber(double number) {
    return number.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');
  }
}
