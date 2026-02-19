import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:skeletons/skeletons.dart';
import 'package:thefatmoney/app/utils/common_widgets.dart';

import '../controllers/loan_controller.dart';
import 'loan_plan_details.dart';

class UpcomingInstallmentView extends StatefulWidget {
  const UpcomingInstallmentView({super.key});

  @override
  State<UpcomingInstallmentView> createState() =>
      _UpcomingInstallmentViewState();
}

class _UpcomingInstallmentViewState extends State<UpcomingInstallmentView> {
  final LoanController loanController = Get.find<LoanController>();

  @override
  void initState() {
    loanController.fetchUpcomingLoan();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async =>
          await loanController.fetchUpcomingLoan(force: true),
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Obx(
                () => Container(
                  height: Get.height * 0.5,
                  // Set a fixed height for ListView

                  child: loanController.upcomingInstallmentList.isEmpty
                  ?CommonWidgets().noDataWidget(height: Get.size.height * 0.5)
                      // ? Container(
                      //     height: Get.size.height * 0.5,
                      //     child: Center(
                      //       child: Column(
                      //         mainAxisAlignment: MainAxisAlignment.center,
                      //         // crossAxisAlignment: CrossAxisAlignment.center,
                      //         children: [
                      //           Image.asset(
                      //             "assets/images/no_stats.png",
                      //             height: 97.0.h,
                      //             width: 107.0.w,
                      //           ),
                      //           Text("No data found !",
                      //               style: GoogleFonts.roboto(
                      //                   fontWeight: FontWeight.w500,
                      //                   fontSize: 16.0.sp)),
                      //         ],
                      //       ),
                      //     ),
                      //   )
                      : ListView.separated(
                          physics: NeverScrollableScrollPhysics(),
                          separatorBuilder: (context, index) =>
                              SizedBox(height: 10.h),
                          // here u can customize the space.

                          itemCount:
                              loanController.upcomingInstallmentList.length,
                          itemBuilder: (context, index) {
                            final data =
                                loanController.upcomingInstallmentList[index];

                            DateTime dueDate = DateFormat('yyyy-MM-dd')
                                .parse(data!.dueDate.toString());

                            DateTime paidDate = DateFormat('yyyy-MM-dd')
                                .parse(data.dueDate.toString());

                            String formattedDateinMonths =
                                DateFormat('dd MMM, yyyy').format(dueDate);
                            // print('loan plan $loanPlanJson}');
                            return loanController
                                    .isUpcomingInstallmentLoading.value
                                ? Padding(
                                    padding: EdgeInsets.only(
                                        left: 12.0.w, right: 12.0.w),
                                    child: SkeletonAvatar(
                                      style: SkeletonAvatarStyle(
                                          borderRadius:
                                              BorderRadius.circular(8.r),
                                          width: double.maxFinite,
                                          height: 100.h),
                                    ),
                                  )
                                : LoanPlanContainer(
                                    date: formattedDateinMonths,
                                    amount: data.emiAmount.toString(),
                                    paidDate: formattedDateinMonths,
                                    paymentType: "Standard (STD)",
                                    status: data.paymentStatus.toString(),
                                  );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
