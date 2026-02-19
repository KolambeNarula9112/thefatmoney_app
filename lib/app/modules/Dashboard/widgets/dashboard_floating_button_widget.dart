import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';

import '../../../../di/di.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../subscription/controllers/subscription_controller.dart';
import '../controller/main_dashboard_controller.dart';

class DashboardFloatingAction extends StatefulWidget {
  const DashboardFloatingAction({super.key});

  @override
  State<DashboardFloatingAction> createState() =>
      _DashboardFloatingActionState();
}

class _DashboardFloatingActionState extends State<DashboardFloatingAction> {
  final MainDashBoardController mainController =
      Get.find<MainDashBoardController>();
  final SubscriptionController subscriptionController =
      Get.find<SubscriptionController>();
  void clickHandler() {
    locator<UserTracing>()
        .trace("", ScreensTracing.utilitiesScreen, "Utilities Button Tapped");
    Get.toNamed(Routes.UTILITIES);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Obx(
          () => Positioned(
            bottom: subscriptionController
                        .userSubscriptionPlanModel.value?.status !=
                    "active"
                ? 140.h
                : 80.h,
            right: 10.w,
            child: GestureDetector(
              onTap: clickHandler,
              child: ValueListenableBuilder<bool>(
                valueListenable: mainController.isScrolling,
                builder: (context, isScrollingValue, child) {
                  return AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30.r),
                        gradient: LinearGradient(
                          colors: [
                            colors.white,
                            colors.utilityPlusIcon,
                          ],
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            transitionBuilder: (child, animation) =>
                                SizeTransition(
                              sizeFactor: animation,
                              axis: Axis.horizontal,
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            ),
                            child: isScrollingValue
                                ? const SizedBox(
                                    key: ValueKey('empty'), width: 0)
                                : Center(
                                    child: Padding(
                                      key: const ValueKey('scrolling'),
                                      padding: EdgeInsets.only(
                                          right: 4.w, left: 6.w),
                                      child: Text(
                                        "utilities".tr,
                                        style: TextStyle(
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w400,
                                          color: colors.black,
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                          Container(
                            height: 40.h,
                            width: 40.w,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                    colors: [
                                      colors.circlegradient1,
                                      colors.circlegradient2,
                                    ],
                                    begin: Alignment.topRight,
                                    end: Alignment.bottomLeft),
                                boxShadow: [
                                  BoxShadow(
                                    color: colors.circlegradient2,
                                    offset: Offset(0, 2),
                                    blurRadius: 5.r,
                                    spreadRadius: 1.r,
                                  ),
                                ],
                                border: Border.all(
                                    width: 1.sp,
                                    color: colors.circlegradient2
                                        .withOpacity(0.3))),
                            child: Center(
                              child: Image.asset(
                                AssetUrl.utility_Icon,
                                height: 28.h,
                                width: 28.w,
                              ),
                              // child: Icon(
                              //   Icons.electric_bolt_outlined,
                              //   color: Colors.white,
                              //   size: 25.r,
                              // ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
