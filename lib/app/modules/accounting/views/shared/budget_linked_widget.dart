import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';
import 'package:thefatmoney/generated/locales.g.dart';

Widget recurAndLinkedBudgetInfoContent() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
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
        LocaleKeys.recurBudgetTitle.tr,
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.w700,
          color: colors.white.withOpacity(0.8),
        ),
      ),
      SizedBox(height: 6.h),
      Text(
        LocaleKeys.recurBudgetDescription.tr,
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w400,
          color: colors.white,
        ),
      ),
       SizedBox(height: 12.h),
     
      // Divider(
      //   height: 24.h,
      //   color: colors.white.withOpacity(0.1),
      //   thickness: 1,
      // ),
      // Text(
      //   "Linked Budget (or Budget Linking)",
      //   style: TextStyle(
      //     fontSize: 16.sp,
      //     fontWeight: FontWeight.w700,
      //     color: colors.white.withOpacity(0.8),
      //   ),
      // ),
      // SizedBox(height: 6.h),
      // Text(
      //   "This typically means the budget is associated with a defined time frame, such as monthly, quarterly, or yearly.",
      //   style: TextStyle(
      //     fontSize: 14.sp,
      //     fontWeight: FontWeight.w400,
      //     color: colors.white,
      //   ),
      // ),
    ],
  );
}
