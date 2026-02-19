import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:skeletons/skeletons.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';

import '../../../../di/di.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/utility_controller.dart';
import '../view/all_bills.dart';
import '../view/creditcard/credit_card_view.dart';
import '../view/mobile_recharge/prepaid_postpaid_screen.dart';
import '../view/utilityviews/utility_view.dart';

class BillRecharges extends StatefulWidget {
  final bool isDark;
  final List<Map<String, dynamic>> quickAcess;

  const BillRecharges({
    Key? key,
    required this.isDark,
    required this.quickAcess,
  }) : super(key: key);

  @override
  State<BillRecharges> createState() => _BillRechargesState();
}

class _BillRechargesState extends State<BillRecharges> {
  UtilityController controller = Get.find<UtilityController>();
  bool showAll = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await controller.newServiceTypes();
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Recharge & Bill Payment",
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      locator<UserTracing>().trace("",
                          ScreensTracing.allBillsScreen, "All Button Tapped");
                      Get.to(() => AllBills());
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 5, horizontal: 9.5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.0.r),
                        color: colors.mediumBlue,
                      ),
                      child: Row(
                        children: [
                          Text(
                            "View Bills",
                            style: TextStyle(
                              color: colors.white,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Icon(
                            Icons.keyboard_arrow_right_rounded,
                            color:
                                isDark ? Colors.white : const Color(0xFF0069CA),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colors.linearGradient1,
                    colors.linearGradient2,
                    colors.linearGradient1,
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colors.white.withOpacity(0.2),
                  width: 1.5,
                ),
              ),
              // decoration: AppTheme.loanTheme.copyWith(
              //   borderRadius: BorderRadius.circular(12),
              // border: Border.all(
              //   color: colors.white.withOpacity(0.2),
              //   width: 1.5,
              // ),
              // ),
              child: Padding(
                padding: EdgeInsets.only(top: 18.0.h),
                child: Obx(() {
                  if (controller.isLoadingOperators.value) {
                    return GridView.builder(
                      itemCount: 10,
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 9,
                        mainAxisSpacing: 8,
                        childAspectRatio: 0.85,
                      ),
                      itemBuilder: (context, index) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SkeletonAvatar(
                              style: SkeletonAvatarStyle(
                                shape: BoxShape.circle,
                                width: 52.w,
                                height: 52.w,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Align(
                              alignment: Alignment.center,
                              child: SkeletonLine(
                                style: SkeletonLineStyle(
                                  height: 8.h,
                                  width: 50.w,
                                  borderRadius: BorderRadius.circular(8.r),
                                  alignment: Alignment.center,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  }
                  final activeServices = controller.utilityServiceTypes
                      .where((item) =>
                          item['isActive']?.toString().toLowerCase() == 'true')
                      .toList();

                  if (activeServices.isEmpty) {
                    return Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Center(
                        child: Text(
                          "No services available at the moment.",
                          style:
                              TextStyle(color: Colors.white, fontSize: 14.sp),
                        ),
                      ),
                    );
                  }

                  final displayServices = showAll
                      ? activeServices
                      : activeServices.take(9).toList();

                  return Column(
                    children: [
                      GridView.count(
                        crossAxisCount: 4,
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 9,
                        childAspectRatio: 0.85,
                        children: [
                          ...List.generate(displayServices.length, (index) {
                            final item = displayServices[index];
                            final serviceType = item['serviceName'] ?? '';
                            final displayName = item['displayName'] ?? '';
                            final iconUrl =
                                controller.getIconUrlFor(serviceType);

                            return GestureDetector(
                              onTap: () {
                                controller.servicetype.value = serviceType;

                                if (serviceType == "creditCard") {
                                  controller.getBillers(
                                      serviceType: "creditCard");
                                  locator<UserTracing>().trace(
                                      "",
                                      ScreensTracing.creditCaredProviderScreen,
                                      "Details Button Tapped");
                                  Get.to(() => CreditCardProviders());
                                } else if (serviceType == "prepaidMobile") {
                                  locator<UserTracing>().trace(
                                      "",
                                      ScreensTracing.prepaidMobileScreen,
                                      "Details Button Tapped");
                                  Get.to(() => PrepaidPostpaidScreen(
                                      serviceType: serviceType));
                                } else {
                                  locator<UserTracing>().trace(
                                      "",
                                      ScreensTracing.utilityProviderScreen,
                                      " Button Tapped");
                                  Get.to(() => UtilityProvidersScreen(
                                        serviceType: serviceType,
                                        searchHintText:
                                            "Search by provider name or state",
                                        title: "Your $displayName Providers",
                                      ));
                                }
                              },
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    height: 52.0.h,
                                    width: 52.0.w,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: colors.boxColor.withOpacity(0.3),
                                        width: 1.0.w,
                                      ),
                                      gradient: LinearGradient(
                                        colors: [
                                          colors.circlegradient1,
                                          colors.circlegradient2
                                        ],
                                      ),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(10.0.h),
                                      child: (iconUrl.isNotEmpty)
                                          ? (iconUrl
                                                  .toLowerCase()
                                                  .endsWith('.svg')
                                              ? SvgPicture.network(
                                                  iconUrl,
                                                  width: 40.w,
                                                  height: 40.h,
                                                  placeholderBuilder:
                                                      (context) =>
                                                          const SizedBox(),
                                                )
                                              : Image.network(
                                                  iconUrl,
                                                  width: 40.w,
                                                  height: 40.h,
                                                  fit: BoxFit.contain,
                                                  errorBuilder: (context, error,
                                                          stackTrace) =>
                                                      const SizedBox(),
                                                ))
                                          : const SizedBox(),
                                    ),
                                  ),
                                  SizedBox(height: 4.0.h),
                                  SizedBox(
                                    width: 70.w,
                                    child: Text(
                                      displayName,
                                      style: GoogleFonts.poppins(
                                        fontSize: 10.w,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),

                          // View All Button
                          if (activeServices.length > 12)
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  showAll = !showAll;
                                });
                              },
                              child: Column(
                                children: [
                                  Container(
                                    height: 52.h,
                                    width: 52.h,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [
                                          colors.circlegradient1,
                                          colors.circlegradient2
                                        ],
                                      ),
                                    ),
                                    child: Center(
                                        child: Image.asset(
                                      AssetUrl.viewAllIcon,
                                      scale: 3,
                                    )),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    showAll ? "Show Less" : "View All",
                                    style: GoogleFonts.poppins(
                                      fontSize: 10.w,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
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
