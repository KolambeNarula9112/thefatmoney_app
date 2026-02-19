import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gradient_borders/gradient_borders.dart';

import '../../../../di/di.dart';
import '../../../core/constants/asset_url.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../subscription/controllers/subscription_controller.dart';

class SubscriptionView extends StatefulWidget {
  const SubscriptionView({super.key});

  @override
  State<SubscriptionView> createState() => _SubscriptionViewState();
}

class _SubscriptionViewState extends State<SubscriptionView> {
  ValueNotifier<bool> isYearly = ValueNotifier(false);
  ValueNotifier<int> selectedPlan =
      ValueNotifier(0); // 0: Basic, 1: Pro, 2: Premium
  final SubscriptionController subscriptionController =
      Get.find<SubscriptionController>();

  @override
  void initState() {
    () async {
      await subscriptionController.getSubscriptionPlans();
      selectedPlan.value = subscriptionController.subscriptionPlans
          .indexWhere((element) => element.isMostPopular == true);
    }();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: commonWidgets.customAppBarWithBack(
        title: "Subscription Plan",
        onBackTap: () {
          locator<UserTracing>().trace(ScreensTracing.backButton,
              ScreensTracing.backButton, ScreensTracing.backButton);
          Get.back();
        },
      ),
      body: Container(
        decoration: AppTheme.maindashboardTheme,
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: ValueListenableBuilder(
            valueListenable: selectedPlan,
            builder: (context, selectedPlanValue, child) => Column(
              children: [
                SizedBox(
                  height: 10.h,
                ),
                Text(
                  "Choose Your Plan",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: colors.white,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  "Choose the perfect plan for your\nfinancial journey",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    color: colors.white,
                  ),
                ),
                SizedBox(height: 24.h),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: colors.blueColor.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(26.r),
                  ),
                  child: ValueListenableBuilder(
                    valueListenable: isYearly,
                    builder: (context, isYearlyValue, child) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildToggleButton("Monthly", !isYearlyValue, () {
                          isYearly.value = false;
                        }),
                        _buildToggleButton("Yearly", isYearlyValue, () {
                          isYearly.value = true;
                        }, showSave: true),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 24.h),
                Expanded(
                  child: ValueListenableBuilder(
                    valueListenable: isYearly,
                    builder: (context, isYearlyValue, child) => Obx(
                      () {
                        return ListView.builder(
                          shrinkWrap: true,
                          itemCount:
                              subscriptionController.subscriptionPlans.length,
                          itemBuilder: (context, index) {
                            final plan =
                                subscriptionController.subscriptionPlans[index];
                            return Obx(
                              () => _buildPlanCard(
                                  isCurrentPlan: subscriptionController
                                          .userSubscriptionPlanModel
                                          .value
                                          ?.planIdentifier ==
                                      plan.identifier,
                                  isPopular: plan.isMostPopular ?? false,
                                  title: (plan.name ?? "").capitalize ?? "",
                                  subtitle: plan.description ?? "",
                                  price: (isYearlyValue
                                          ? plan.prices![1].finalAmount ?? 0
                                          : plan.prices![0].finalAmount ?? 0)
                                      .toString(),
                                  period: isYearlyValue ? "year" : "month",
                                  features: (plan.features ?? [])
                                      .map((e) => e.value ?? "")
                                      .toList(),
                                  isSelected: selectedPlanValue == index,
                                  isFree: plan.prices![0].finalAmount == 0,
                                  onTap: () async {
                                    selectedPlan.value = index;
                                  },
                                  onSubmit: () async {
                                    selectedPlan.value = index;
                                    if (subscriptionController
                                            .userSubscriptionPlanModel
                                            .value
                                            ?.planIdentifier ==
                                        plan.identifier) {
                                      await subscriptionController
                                          .cancelSubscription();
                                    } else {
                                      await subscriptionController
                                          .createSubscription(
                                        amount: (isYearlyValue
                                            ? plan.prices![1].finalAmount ?? 0
                                            : plan.prices![0].finalAmount ?? 0),
                                        planId: (isYearlyValue
                                            ? plan.prices![1].planId ?? ""
                                            : plan.prices![0].planId ?? ""),
                                        billingCycle: (isYearlyValue
                                            ? plan.prices![1].billingCycle ?? ""
                                            : plan.prices![0].billingCycle ??
                                                ""),
                                        subscriptionPlanId: plan.id ?? "",
                                      );
                                    }
                                  }),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildToggleButton(String text, bool isSelected, VoidCallback onTap,
      {bool showSave = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected ? colors.buttonGradient2 : Colors.transparent,
          borderRadius: BorderRadius.circular(32.r),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildPlanCard({
    required String title,
    required String subtitle,
    required String price,
    required String period,
    required List<String> features,
    required bool isSelected,
    required bool isCurrentPlan,
    required VoidCallback onTap,
    bool isFree = false,
    bool isPopular = false,
    required VoidCallback onSubmit,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20.w),
            margin: EdgeInsets.only(top: isPopular ? 12.h : 0, bottom: 16.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              border: isSelected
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
                      color: colors.white.withOpacity(0.5),
                      width: 2.w,
                    ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Image.asset(
                      title == "Basic"
                          ? AssetUrl.basicIcon
                          : title == "Pro"
                              ? AssetUrl.starProIcon
                              : AssetUrl.premiumIcon,
                      height: 30.h,
                      width: 30.w,
                      // color: colors.white,
                      // size: 24.sp,
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w700,
                        color: colors.white,
                      ),
                    ),
                    if (isFree) ...{
                      SizedBox(width: 10.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 20.w, vertical: 5.h),
                        decoration: BoxDecoration(
                          color: colors.blueColor,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          "Free",
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            color: colors.white,
                          ),
                        ),
                      ),
                    },
                    Spacer(),
                    CustomRadioButton(
                      isSelected: isSelected,
                      onTap: onTap,
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: colors.white,
                  ),
                ),
                SizedBox(height: 16.h),
                Row(
                  children: [
                    Text(
                      "₹ $price",
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w600,
                        color: colors.white,
                      ),
                    ),
                    Text(
                      "/$period",
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w500,
                        color: colors.white,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
                ...features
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
                                  feature,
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
                SizedBox(height: 20.h),
                Opacity(
                  opacity: isSelected ? 1.0 : 0.5,
                  child: commonWidgets.primaryButton(
                    false, // isLoading
                    eventName: isSelected
                        ? isCurrentPlan
                            ? "Cancel Plan"
                            : "Selected"
                        : isFree
                            ? "Get Started Free"
                            : isCurrentPlan
                                ? "Current Plan"
                                : "Choose Plan",
                    onTap: onSubmit,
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
                    height: 50.h,
                  ),
                ),
              ],
            ),
          ),
          // Most Popular Badge positioned at the top
          if (isPopular)
            Positioned(
              top: 0,
              left: 20.w,
              right: 20.w,
              child: Center(
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        colors.blueColor,
                        colors.purplePopucard,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purple.withOpacity(0.3),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    "Most Popular",
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class CustomRadioButton extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;

  const CustomRadioButton({
    super.key,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 18.h,
        width: 18.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isSelected ? colors.white : Colors.transparent,
          border: Border.all(
            color:
                isSelected ? colors.mediumBlue : colors.white.withOpacity(0.3),
            width: 1.w,
          ),
        ),
        child: Center(
          child: Container(
            width: 10.w,
            height: 10.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? colors.mediumBlue : Colors.transparent,
            ),
          ),
        ),
      ),
    );
  }
}
