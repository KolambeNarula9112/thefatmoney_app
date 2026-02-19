import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gradient_borders/gradient_borders.dart';

import '../../../../di/di.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/subscription_controller.dart';
import 'subscription_view.dart';

class SubscriptionBottomSheet extends StatefulWidget {
  const SubscriptionBottomSheet({super.key});

  @override
  State<SubscriptionBottomSheet> createState() =>
      _SubscriptionBottomSheetState();
}

class _SubscriptionBottomSheetState extends State<SubscriptionBottomSheet> {
  final SubscriptionController subscriptionController =
      Get.find<SubscriptionController>();
  List features = [
    "Everything in Basic",
    "Advanced analytics & insights",
    "Investment tracking",
    "Goal setting & monitoring",
    "Custom categories & tags",
    "Bank-level security",
    "Priority support",
    "Export to Excel/CSV",
  ];
  ValueNotifier<int> selectedPlan = ValueNotifier(1);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
      height: Get.height * 0.6,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2C51AD), Color(0xFF0E0837)],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16.r),
          topRight: Radius.circular(16.r),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Text(
                "Our Subscription Plans",
                style: TextStyle(
                  color: colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () {
                    locator<UserTracing>().trace(ScreensTracing.backButton,
                        ScreensTracing.backButton, ScreensTracing.backButton);
                    Get.back();
                  },
                  child: Container(
                    height: 22.h,
                    width: 22.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.white,
                    ),
                    child: Center(
                      child: Icon(
                        Icons.close,
                        color: colors.black,
                        size: 19.sp,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: selectedPlan,
              builder: (context, selectedPlanValue, child) => ListView.builder(
                shrinkWrap: true,
                itemCount: subscriptionController.subscriptionPlans.length,
                itemBuilder: (context, index) {
                  final plan = subscriptionController.subscriptionPlans[index];
                  return Column(
                    children: [
                      GestureDetector(
                        onTap: () {
                          selectedPlan.value = index;
                        },
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              vertical: 16.h, horizontal: 13.w),
                          margin: EdgeInsets.only(bottom: 12.h),
                          decoration: BoxDecoration(
                            border: index == selectedPlanValue
                                ? GradientBoxBorder(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        colors.greenFont,
                                        colors.blueColor,
                                      ],
                                    ),
                                    width: 3.w,
                                  )
                                : Border.all(
                                    color: colors.white.withOpacity(0.1),
                                  ),
                            color: index == selectedPlanValue
                                ? Colors.transparent
                                : Color(0xFF1B286A),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Row(
                            children: [
                              Text(
                                plan.name ?? "",
                                style: TextStyle(
                                  color: colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                " \$${plan.prices?[selectedPlanValue].finalAmount ?? ""}",
                                style: TextStyle(
                                  color: colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                " annually",
                                style: TextStyle(
                                  color: colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Container(
                                margin: EdgeInsets.only(left: 8.w),
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16.w, vertical: 4.h),
                                decoration: BoxDecoration(
                                  color: colors.mediumBlue,
                                  borderRadius: BorderRadius.circular(50.r),
                                ),
                                child: Text(
                                  "Free",
                                  style: TextStyle(
                                    color: colors.white,
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Spacer(),
                              CustomRadioButton(
                                isSelected: selectedPlanValue == index,
                                onTap: () {},
                              ),
                            ],
                          ),
                        ),
                      ),
                      Visibility(
                        visible: selectedPlanValue == index,
                        child: Column(
                          children: [
                            ...(plan.features ?? [])
                                .map((feature) => Padding(
                                      padding: EdgeInsets.only(bottom: 8.h),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.check,
                                            color: colors.greenFont,
                                            size: 20.sp,
                                          ),
                                          SizedBox(width: 12.w),
                                          Expanded(
                                            child: Text(
                                              feature.value ?? "",
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w500,
                                                color: colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ))
                                .toList(),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          Divider(),
          commonWidgets.primaryButton(
            false, // isLoading
            eventName: "Upgrade Now",
            onTap: () {},
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: LinearGradient(
                colors: [
                  colors.buttonGradient1,
                  colors.buttonGradient2,
                ],
              ),
            ),
            width: double.infinity,
            height: 38.h,
          ),
          SizedBox(height: 12.h),
          commonWidgets.primaryButton(
            false, // isLoading
            eventName: "See all plans in details",
            onTap: () {
              locator<UserTracing>().trace(ScreensTracing.backButton,
                  ScreensTracing.backButton, ScreensTracing.backButton);
              Get.back();
              locator<UserTracing>().trace(
                  "",
                  ScreensTracing.subscriptionScreen,
                  "View Subscription Button Tapped");
              Get.toNamed(Routes.SUBSCRIPTION_VIEW);
            },
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: Color(0xFF2885FF),
                )),
            width: double.infinity,
            height: 38.h,
          ),
        ],
      ),
    );
  }
}
