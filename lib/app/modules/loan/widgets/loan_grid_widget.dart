import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../controllers/loan_controller.dart';
import '../../../data/models/users/user_model.dart';
import '../../../core/constants/asset_url.dart';

class LoanGridWidget extends StatefulWidget {
  final bool isDark;
  final UserModel currentUser;

  const LoanGridWidget({
    Key? key,
    required this.isDark,
    required this.currentUser,
  }) : super(key: key);

  @override
  State<LoanGridWidget> createState() => _LoanGridWidgetState();
}

class _LoanGridWidgetState extends State<LoanGridWidget> {
  final LoanController loanController = Get.find<LoanController>();
  bool showAll = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loanController.getLoanPlan();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: widget.isDark ? Colors.transparent : Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'allLoan'.tr,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Obx(() {
            if (loanController.isLoanPlanLoading.value) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(20.r),
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (loanController.loanPlans.isEmpty) {
              return Padding(
                padding: EdgeInsets.all(20.r),
                child: Text(
                  "No loan plans available",
                  style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                ),
              );
            }

            final allPlans = loanController.loanPlans;
            final isMoreThan8 = allPlans.length > 8;
            final visiblePlans = showAll ? allPlans : allPlans.take(8).toList();
            final totalItems =
                isMoreThan8 ? visiblePlans.length + 1 : visiblePlans.length;

            return Container(
              padding: EdgeInsets.all(10.r),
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
                  width: 1.5.w,
                ),
              ),
              child: GridView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: totalItems,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 9,
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (BuildContext context, int index) {
                  if (isMoreThan8 && index == totalItems - 1) {
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          showAll = !showAll;
                        });
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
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
                              ),
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            showAll ? "View Less" : "View All",
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w500,
                              color:
                                  widget.isDark ? Colors.white : Colors.black,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final plan = visiblePlans[index];
                  final imageUrl = plan.icon?.isNotEmpty == true
                      ? plan.icon!.first.publicUrl
                      : null;

                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      loanController.clickHandler(index: index);
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Container(
                          width: 52.w,
                          height: 52.h,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                colors.circlegradient1,
                                colors.circlegradient2
                              ],
                            ),
                          ),
                          padding: EdgeInsets.all(10.r),
                          child: imageUrl != null
                              ? (imageUrl.toLowerCase().endsWith('.svg')
                                  ? SvgPicture.network(
                                      imageUrl,
                                      fit: BoxFit.contain,
                                      placeholderBuilder: (context) => Icon(
                                          Icons.downloading,
                                          color: Colors.white),
                                    )
                                  : Image.network(
                                      imageUrl,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, __, ___) => Icon(
                                          Icons.broken_image,
                                          color: Colors.white),
                                    ))
                              : Icon(Icons.image, color: Colors.white),
                        ),
                        Text(
                          plan.planName ?? '',
                          style: TextStyle(
                            color: widget.isDark ? Colors.white : Colors.black,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          }),
        ],
      ),
    );
  }
}
