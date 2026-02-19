import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:skeletons/skeletons.dart';

import '../model/loan_plan_model.dart';
import '../widgets/loan_plan_card.dart';
import '../controllers/loan_controller.dart';

class AllLoans extends StatefulWidget {
  const AllLoans({Key? key}) : super(key: key);

  @override
  State<AllLoans> createState() => _AllLoansState();
}

class _AllLoansState extends State<AllLoans> {
  final LoanController loanController = Get.find<LoanController>();

  @override
  void initState() {
    loanController.getLoanPlan();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => await loanController.getLoanPlan(force: true),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Obx(
          () => loanController.loanPlans.isEmpty
              ? Center(child: Text("No data found !"))
              : ListView.separated(
                  physics: AlwaysScrollableScrollPhysics(),
                  separatorBuilder: (context, index) => SizedBox(height: 10.h),
                  itemCount: loanController.loanPlans.length,
                  itemBuilder: (context, index) {
                    LoanPlanRows loanPlan = loanController.loanPlans[index];

                    // print('loan plan $loanPlanJson}');
                    return loanController.isLoanPlanLoading.value
                        ? Padding(
                            padding:
                                EdgeInsets.only(left: 12.0.w, right: 12.0.w),
                            child: SkeletonAvatar(
                              style: SkeletonAvatarStyle(
                                  borderRadius: BorderRadius.circular(8.r),
                                  width: double.maxFinite,
                                  height: 100.h),
                            ),
                          )
                        : LoanPlanCard(
                            onTap: () =>
                                loanController.clickHandler(index: index),
                            title: loanPlan.planName.toString(),
                            minLendingRange: loanPlan.minLendingAmount?.toInt(),
                            maxLendingRange: loanPlan.maxLendingAmount?.toInt(),
                            mindays: ((loanPlan.minDays ?? 0) ~/ 30).toString(),
                            maxdays: ((loanPlan.maxDays ?? 0) ~/ 30).toString(),

                            interestRate:
                                (loanPlan.interestPerMonth ?? 0).toString(),

                            // interestRate:
                            //     loanPlan.interestPerMonth.toString(),
                            // imageUrl: loanPlan.planName.toString() ==
                            //         "Open Plan"
                            //     ? AssetUrl.investmentImage
                            //     : AssetUrl
                            //         .loanPlanImg // Replace with your default image URL
                          );
                  },
                ),
        ),
      ),
    );
  }
}
