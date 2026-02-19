import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';
import 'package:thefatmoney/generated/locales.g.dart';

Widget budgetAlertInfoContent() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Center(
          child: Container(
        width: 60.w,
        height: 5.h,
        decoration: BoxDecoration(
            color: colors.black.withOpacity(0.3),
            borderRadius: BorderRadius.all(Radius.circular(10.r))),
      )),
      SizedBox(
        height: 20.h,
      ),
      Text(
        LocaleKeys.budgetAlertFrequency.tr,
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.w600,
          color: colors.white,
        ),
      ),
      SizedBox(height: 6.h),
      Text(
        LocaleKeys.budgetAlertFrequencyDescription.tr,
        style: TextStyle(
          fontSize: 14.sp,
          color: colors.white,
          fontWeight: FontWeight.w400,
        ),
      ),
      SizedBox(height: 18.h),

      // High Frequency
      _frequencyBox(
        title: LocaleKeys.highFrequency.tr,
        description:
            LocaleKeys.highFrequencyDescription.tr,
      ),
      Divider(
        // height: 24.h,
        color: colors.white.withOpacity(0.1),
        thickness: 1,
      ),

      // Medium Frequency
      _frequencyBox(
        title: LocaleKeys.mediumFrequency.tr,
        description:
            LocaleKeys.mediumFrequencyDescription.tr,
      ),
      Divider(
        // height: 24.h,
        color: colors.white.withOpacity(0.1),
        thickness: 1,
      ),

      // Low Frequency
      _frequencyBox(
        title: LocaleKeys.lowFrequency.tr,
        description:
            LocaleKeys.lowFrequencyDescription.tr,
      ),
    ],
  );
}

Widget _frequencyBox({required String title, required String description}) {
  return Container(
    padding: EdgeInsets.all(6.r),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: colors.white,
          ),
        ),
        SizedBox(height: 6.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "•  ",
              style: TextStyle(
                fontSize: 14.sp,
                color: colors.white,
              ),
            ),
            Expanded(
              child: Text(
                description,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
