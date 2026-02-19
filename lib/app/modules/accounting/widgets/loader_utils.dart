import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:skeletons/skeletons.dart';

import '../../../core/constants/asset_url.dart';
import '../../../theme/app_colors.dart';

LoaderUtils loaderUtils = LoaderUtils();

class LoaderUtils {
  Widget subCategoryLoader() {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.only(left: 19.0.w, right: 19.0.w, top: 20.0.h),
          child: SkeletonAvatar(
            style: SkeletonAvatarStyle(
              borderRadius: BorderRadius.circular(8.r),
              width: double.maxFinite,
              height: 50.h,
            ),
          ),
        ),
        20.height,
        Padding(
          padding: EdgeInsets.only(left: 22.0.w, right: 22.0.w),
          child: SkeletonAvatar(
            style: SkeletonAvatarStyle(
              borderRadius: BorderRadius.circular(8.r),
              width: double.maxFinite,
              height: 200.h,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Padding(
                  padding: EdgeInsets.only(left: 12.0.w, right: 12.0.w),
                  child: Row(
                    children: List.generate(5, (index) {
                      return Container(
                        margin: EdgeInsets.symmetric(
                            horizontal: 6.w, vertical: 10.h),
                        child: SkeletonAvatar(
                          style: SkeletonAvatarStyle(
                            width: 80.w,
                            height: 32.h,
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: 6, // number of shimmer items
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: EdgeInsets.only(
                          left: 12.0.w, right: 12.0.w, top: 8.0.h),
                      child: Container(
                        padding: EdgeInsets.all(12.r),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left-side circle (category icon placeholder)
                            SkeletonAvatar(
                              style: SkeletonAvatarStyle(
                                width: 40.w,
                                height: 40.w,
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                            ),
                            SizedBox(width: 12.w),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SkeletonAvatar(
                                    style: SkeletonAvatarStyle(
                                      width: double.infinity,
                                      height: 12.h,
                                      borderRadius: BorderRadius.circular(4.r),
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  SkeletonAvatar(
                                    style: SkeletonAvatarStyle(
                                      width: 120.w,
                                      height: 12.h,
                                      borderRadius: BorderRadius.circular(4.r),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(width: 12.w),
                            SkeletonAvatar(
                              style: SkeletonAvatarStyle(
                                width: 50.w,
                                height: 16.h,
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget parentCategoryLoader() {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: const Color(0xffECF5FF26).withOpacity(0.15),
          width: 1.0.w,
        ),
        color: colors
            .transactionCard, // Replace with colors.transactionCard if needed
      ),
      child: Column(
        children: [
          // 🔹 Top row skeleton (group name + amount + toggle icons)
          Row(
            children: [
              // Group name skeleton
              SkeletonAvatar(
                style: SkeletonAvatarStyle(
                  width: 100.w,
                  height: 14.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),

              Spacer(),

              // Graph icon skeleton
              SkeletonAvatar(
                style: SkeletonAvatarStyle(
                  width: 24.w,
                  height: 24.h,
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              SizedBox(width: 4.w),

              // List icon skeleton
              SkeletonAvatar(
                style: SkeletonAvatarStyle(
                  width: 24.w,
                  height: 24.h,
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
            ],
          ),

          SizedBox(height: 4.h),
          Align(
            alignment: Alignment.centerLeft,
            child: SkeletonAvatar(
              style: SkeletonAvatarStyle(
                width: 60.w,
                height: 14.h,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ),

          SizedBox(height: 16.h),

          SkeletonAvatar(
            style: SkeletonAvatarStyle(
              width: double.infinity,
              height: 200.h,
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),

          SizedBox(height: 12.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(3, (index) {
              return SkeletonAvatar(
                style: SkeletonAvatarStyle(
                  width: 60.w,
                  height: 12.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget parentCategoryListLoader() {
    return Container(
      decoration: BoxDecoration(
        color: colors.transactionCard, // replace with
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
        ),
      ),
      padding: EdgeInsets.only(left: 20.w, right: 8.w, top: 16.h),
      child: Column(
        children: [
          // 🔹 Top row skeleton: group + amount + add button + toggle icons
          Row(
            children: [
              // Group + Amount
              SkeletonAvatar(
                style: SkeletonAvatarStyle(
                  width: 130.w,
                  height: 16.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              Spacer(),

              // Graph icon
              SkeletonAvatar(
                style: SkeletonAvatarStyle(
                  width: 24.w,
                  height: 24.h,
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              SizedBox(width: 4.w),

              // List icon
              SkeletonAvatar(
                style: SkeletonAvatarStyle(
                  width: 24.w,
                  height: 24.h,
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),

              SizedBox(width: 4.w),
            ],
          ),

          SizedBox(height: 4.h),
          Align(
            alignment: Alignment.centerLeft,
            child: SkeletonAvatar(
              style: SkeletonAvatarStyle(
                width: 80.w,
                height: 16.h,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ),

          SizedBox(height: 12.h),

          // 🔹 List skeleton for expense items
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 6, // number of shimmer items
            separatorBuilder: (context, index) => Divider(
              color: Colors.white.withOpacity(0.15),
              thickness: 1,
              height: 16.h,
            ),
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 5.h),
                child: Row(
                  children: [
                    SizedBox(
                      width: Get.width * 0.78,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Left side: category name + outflow count
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SkeletonAvatar(
                                style: SkeletonAvatarStyle(
                                  width: 120.w,
                                  height: 14.h,
                                  borderRadius: BorderRadius.circular(4.r),
                                ),
                              ),
                              SizedBox(height: 6.h),
                              SkeletonAvatar(
                                style: SkeletonAvatarStyle(
                                  width: 80.w,
                                  height: 12.h,
                                  borderRadius: BorderRadius.circular(4.r),
                                ),
                              ),
                            ],
                          ),

                          // Right side: amount + percentage + arrow
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              SkeletonAvatar(
                                style: SkeletonAvatarStyle(
                                  width: 60.w,
                                  height: 14.h,
                                  borderRadius: BorderRadius.circular(4.r),
                                ),
                              ),
                              SizedBox(height: 6.h),
                              SkeletonAvatar(
                                style: SkeletonAvatarStyle(
                                  width: 30.w,
                                  height: 12.h,
                                  borderRadius: BorderRadius.circular(4.r),
                                ),
                              ),
                              SizedBox(height: 6.h),
                              SkeletonAvatar(
                                style: SkeletonAvatarStyle(
                                  width: 12.w,
                                  height: 12.h,
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget balanceLoader() {
    return _balanceContainerSkeleton(count: 2);
  }

  Widget _balanceContainerSkeleton({required int count}) {
    return Container(
      padding: EdgeInsets.all(10.r),
      decoration: BoxDecoration(
        color: colors.transactionCard, // replace with your background color
        border: Border.all(
          color: Colors.white.withOpacity(0.15),
          width: 1.w,
        ),
        borderRadius: BorderRadius.circular(9.r),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(count, (index) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 🔹 Placeholder for param text
                SkeletonAvatar(
                  style: SkeletonAvatarStyle(
                    width: 50.w,
                    height: 12.h,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(height: 5.h),
                // 🔹 Placeholder for amount text
                SkeletonAvatar(
                  style: SkeletonAvatarStyle(
                    width: 60.w,
                    height: 14.h,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(height: 5.h),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget budgetLoader() {
    return ListView.separated(
      itemCount: 5, // number of skeleton items
      separatorBuilder: (_, __) => SizedBox(height: 10.h),
      itemBuilder: (_, __) => Container(
        height: 95.h,
        padding: EdgeInsets.all(8.r),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(9.r),
          color: colors.transactionCard, // placeholder card background
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 Top row for category and icons
            Row(
              children: [
                SkeletonAvatar(
                  style: SkeletonAvatarStyle(
                    width: 100.w,
                    height: 14.h,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                Spacer(),
                SkeletonAvatar(
                  style: SkeletonAvatarStyle(
                    width: 24.w,
                    height: 24.h,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                SizedBox(width: 5.w),
                SkeletonAvatar(
                  style: SkeletonAvatarStyle(
                    width: 24.w,
                    height: 24.h,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),

            // 🔹 Row for expense / totalBudget
            Row(
              children: [
                SkeletonAvatar(
                  style: SkeletonAvatarStyle(
                    width: 60.w,
                    height: 12.h,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(width: 5.w),
                SkeletonAvatar(
                  style: SkeletonAvatarStyle(
                    width: 40.w,
                    height: 12.h,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),

            // 🔹 Skeleton for linear percent indicator
            SkeletonAvatar(
              style: SkeletonAvatarStyle(
                width: double.infinity,
                height: 10.h,
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget transactionLoader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.r),
          color: colors.transactionCard, // placeholder background
        ),
        padding: EdgeInsets.all(12.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 Top row: subcategory + amount
            Row(
              children: [
                SkeletonAvatar(
                  style: SkeletonAvatarStyle(
                    width: 120.w,
                    height: 12.h,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                Spacer(),
                SkeletonAvatar(
                  style: SkeletonAvatarStyle(
                    width: 60.w,
                    height: 12.h,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ],
            ),
            3.height,

            // 🔹 Category parent name
            SkeletonAvatar(
              style: SkeletonAvatarStyle(
                width: 100.w,
                height: 10.h,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
            2.height,

            // 🔹 Product name
            SkeletonAvatar(
              style: SkeletonAvatarStyle(
                width: 140.w,
                height: 12.h,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
            3.height,

            // 🔹 Description
            SkeletonAvatar(
              style: SkeletonAvatarStyle(
                width: double.infinity,
                height: 10.h,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
            3.height,

            // 🔹 Bottom row: date + source
            Row(
              children: [
                SkeletonAvatar(
                  style: SkeletonAvatarStyle(
                    width: 80.w,
                    height: 10.h,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                Spacer(),
                SkeletonAvatar(
                  style: SkeletonAvatarStyle(
                    width: 14.w,
                    height: 14.w,
                    borderRadius: BorderRadius.circular(7.r),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget monthlySummaryLoader() {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(AssetUrl.dashboard),
          fit: BoxFit.cover,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(left: 8.0.w, right: 8.0.w, top: 10.h),
        child: ListView(
          padding: EdgeInsets.only(top: 10.0.h, bottom: 40),
          children: [
            // Inflow / Outflow card skeleton
            Container(
              margin: EdgeInsets.all(5.r),
              height: 85.0.h,
              width: double.infinity,
              padding:
                  EdgeInsets.symmetric(horizontal: 25.0.w, vertical: 10.0.h),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.1),
                    Colors.white.withOpacity(0.05)
                  ],
                ),
                borderRadius: BorderRadius.circular(9.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SkeletonAvatar(
                        style: SkeletonAvatarStyle(
                          width: 60.w,
                          height: 12.h,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                      SizedBox(height: 6.h),
                      SkeletonAvatar(
                        style: SkeletonAvatarStyle(
                          width: 80.w,
                          height: 16.h,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                      SizedBox(height: 6.h),
                      SkeletonAvatar(
                        style: SkeletonAvatarStyle(
                          width: 50.w,
                          height: 12.h,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SkeletonAvatar(
                        style: SkeletonAvatarStyle(
                          width: 60.w,
                          height: 12.h,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                      SizedBox(height: 6.h),
                      SkeletonAvatar(
                        style: SkeletonAvatarStyle(
                          width: 80.w,
                          height: 16.h,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                      SizedBox(height: 6.h),
                      SkeletonAvatar(
                        style: SkeletonAvatarStyle(
                          width: 50.w,
                          height: 12.h,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 20.0.h),

            // Categories header
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SkeletonAvatar(
                    style: SkeletonAvatarStyle(
                      width: 80.w,
                      height: 14.h,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                  SkeletonAvatar(
                    style: SkeletonAvatarStyle(
                      width: 60.w,
                      height: 14.h,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 15.0.h),

            // Category items skeleton
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10.0.r),
                border: Border.all(
                  color: Colors.white.withOpacity(0.20),
                  width: 1.0.w,
                ),
              ),
              child: Column(
                children: List.generate(5, (index) {
                  return Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0.h),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Category text + count
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SkeletonAvatar(
                                  style: SkeletonAvatarStyle(
                                    width: 100.w,
                                    height: 12.h,
                                    borderRadius: BorderRadius.circular(4.r),
                                  ),
                                ),
                                SizedBox(height: 6.h),
                                SkeletonAvatar(
                                  style: SkeletonAvatarStyle(
                                    width: 60.w,
                                    height: 10.h,
                                    borderRadius: BorderRadius.circular(4.r),
                                  ),
                                ),
                              ],
                            ),
                            // Amount + arrow
                            Row(
                              children: [
                                SkeletonAvatar(
                                  style: SkeletonAvatarStyle(
                                    width: 60.w,
                                    height: 12.h,
                                    borderRadius: BorderRadius.circular(4.r),
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                SkeletonAvatar(
                                  style: SkeletonAvatarStyle(
                                    width: 12.w,
                                    height: 12.w,
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (index != 4)
                        Divider(
                          color: Colors.white.withOpacity(0.15),
                          thickness: 1,
                          height: 16.0.h,
                        ),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
