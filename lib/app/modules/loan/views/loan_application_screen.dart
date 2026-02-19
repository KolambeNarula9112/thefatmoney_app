import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:skeletons/skeletons.dart';
import 'package:thefatmoney/app/utils/common_widgets.dart';

import '../../../../di/di.dart';
import '../../../data/models/loan/loan_application_model.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/loan_controller.dart';
import '../widgets/loan_plan_card.dart';
import 'loan_plan_details.dart';

class LoanPlanScreen extends StatefulWidget {
  const LoanPlanScreen({Key? key}) : super(key: key);

  @override
  State<LoanPlanScreen> createState() => _LoanPlanScreenState();
}

class _LoanPlanScreenState extends State<LoanPlanScreen> {
  @override
  Widget build(BuildContext context) {
    final LoanController loanController = Get.find<LoanController>();

    // print("List is ${allLoanController.loanApplicationsList.toString()}");
    //
    // List<LoanApplicationRow> pendingLoans = allLoanController.loanApplicationsList.where((row) => row.status == 'approved').toList();
    return
        // List<LoanApplicationRow> pendingLoans = allLoanController
        //     .loanApplicationsList
        //     .where((row) => row.status == 'approved')
        //     .toList();
        // // print("DAKSH $pendingLoans");
        // if (pendingLoans.isNotEmpty) {
        //   if (pendingLoans[0].status == 'approved') {
        //     WidgetsBinding.instance.addPostFrameCallback((_) {
        //       showDialog(
        //         barrierDismissible: false,
        //         context: context,
        //         builder: (BuildContext context) {
        //           return CustomAlertDialog(
        //             response: pendingLoans[0],
        //             applicationId: pendingLoans[0].applicationNumber.toString(),
        //             title: 'Approval Dialog',
        //             message: 'Your loan has been approved!',
        //             onPressed: () {
        //               Navigator.of(context).pop();
        //               // Navigator.of(context).pop();
        //             },
        //           );
        //         },
        //       );
        //     });
        //   }
        // }

        // String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
        // dynamic currentUserJson = jsonDecode(currentUserStr);
        // UserModel currentUser = UserModel.fromJson(currentUserJson);

        RefreshIndicator(
      onRefresh: () async =>
          await loanController.getLoanApplicationsData(force: true),
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(16.r),
            child: Obx(
              () => Column(
                children: [
                  loanController.loanApplicationsList.isEmpty
                      ? CommonWidgets().noDataWidget(
                          height: Get.size.height * 0.5,
                        )

                      // ? Container(
                      //     height: Get.size.height * 0.5,
                      //     child: Column(
                      //       mainAxisAlignment: MainAxisAlignment.center,
                      //       children: [
                      //         Image.asset(
                      //           "assets/images/no_stats.png",
                      //           height: 97.0.h,
                      //           width: 107.0.w,
                      //         ),
                      //         Text("No data found !",
                      //             style: GoogleFonts.roboto(
                      //                 fontWeight: FontWeight.w500,
                      //                 fontSize: 16.0.sp)),
                      //       ],
                      //     ),
                      // child: Center(
                      //     child: Text(
                      //   "No data found !",
                      //   style: GoogleFonts.poppins(
                      //       fontSize: 14.0.sp,
                      //       fontWeight: FontWeight.w400,
                      //       color: colors.white.withOpacity(0.5)),
                      // )),

                      : ListView.separated(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          separatorBuilder: (context, index) =>
                              SizedBox(height: 10.h),
                          // here u can customize the space.

                          itemCount: loanController.loanApplicationsList.length,
                          itemBuilder: (context, index) {
                            LoanApplicationRow loanPlan =
                                loanController.loanApplicationsList[index];

                            // print('loan plan $loanPlanJson}');
                            return GestureDetector(
                              onTap: () async {
                                // Get.to(() => ChoosePlan(
                                //       loanPlanJson: loanPlanJson,
                                //       planName: loanPlan.purpose?.name,
                                //       // interestRate: loanPlan.interestPerMonth,
                                //       minLendingRange:
                                //           loanPlan.period?.toInt(),
                                //     ));
                                if (loanPlan.status?.toLowerCase() ==
                                    'granted') {
                                  locator<UserTracing>().trace(
                                      "",
                                      ScreensTracing.loanDetailScreen,
                                      "Loan Tile Button Tapped");
                                  Get.to(() => LoanPlanDetailsScreen(
                                      loanApplication: loanPlan));
                                } else if (loanPlan.status?.toLowerCase() ==
                                    'cancelled') {
                                  // For cancelled status, show info alert
                                  await commonWidgets.showAlertbuttonone(
                                    context,
                                    title: 'Application Cancelled',
                                    body:
                                        'You have cancelled this application.',
                                    okButtonText: 'OK',
                                  );
                                } else if (loanPlan.status?.toLowerCase() ==
                                    'draft') {
                                  bool userAction =
                                      await commonWidgets.showAlert(
                                    context,
                                    title: 'Draft Application',
                                    body:
                                        'Your loan application is in draft status. You can cancel this request if you no longer need it.',
                                    cancelButtonText: 'Cancel Request',
                                    okButtonText: 'Continue',
                                  );
                                  if (!userAction) {
                                    // print(
                                    //     "🗑️ UI: User wants to cancel draft application");
                                    bool shouldDelete =
                                        await commonWidgets.showAlert(
                                      context,
                                      title: 'Confirm Deletion',
                                      body:
                                          'Are you sure you want to cancel this loan request? This action cannot be undone.',
                                      cancelButtonText: 'No, Keep Request',
                                      okButtonText: 'Yes, Cancel Request',
                                    );
                                    if (shouldDelete) {
                                      // print(
                                      //     "🗑️ UI: User confirmed deletion for application ID: ${loanPlan.id}");
                                      // print(
                                      //     "🗑️ UI: Application status: ${loanPlan.status}");

                                      // Call delete method from controller
                                      bool isDeleted = await loanController
                                          .deleteLoanApplication(
                                        applicationId: loanPlan.id ?? "",
                                      );

                                      if (isDeleted) {
                                        toast(
                                            "Loan application cancelled successfully");
                                      } else {
                                        toast(
                                            "Failed to cancel loan application. Please try again.");
                                      }
                                    }
                                  }
                                } else {
                                  bool userAction =
                                      await commonWidgets.showAlert(
                                    context,
                                    title: 'Info',
                                    body:
                                        'Your details about loan will only be shown once your application is approved.',
                                    cancelButtonText: 'Cancel Request',
                                    okButtonText: 'OK',
                                  );
                                  if (!userAction) {
                                    print(
                                        "🗑️ UI: User wants to cancel application");
                                    print(
                                        "🗑️ UI: Application status: ${loanPlan.status?.toLowerCase()}");

                                    bool shouldCancel =
                                        await commonWidgets.showAlert(
                                      context,
                                      title: 'Confirm Cancellation',
                                      body:
                                          'Are you sure you want to cancel this loan request? The status will be changed to "cancelled".',
                                      cancelButtonText: 'No, Keep Request',
                                      okButtonText: 'Yes, Cancel Request',
                                    );
                                    if (shouldCancel) {
                                      print(
                                          "🔄 UI: User confirmed cancellation for application ID: ${loanPlan.id}");

                                      bool isUpdated = await loanController
                                          .updateLoanApplicationStatus(
                                        applicationId: loanPlan.id ?? "",
                                        status: "cancelled",
                                      );

                                      if (isUpdated) {
                                        toast(
                                            "Loan application cancelled successfully");
                                      } else {
                                        toast(
                                            "Failed to cancel loan application. Please try again.");
                                      }
                                    }
                                  }
                                }
                              },
                              child: loanController.isLoanPlanLoading.value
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
                                  : LoanPlanCard(
                                      title: loanPlan.purpose?.name.toString(),
                                      minLendingRange: loanPlan.amount?.toInt(),
                                      mindays: loanPlan.period.toString(),
                                      id: loanPlan.applicationNumber.toString(),
                                      interestRate: (loanPlan
                                                  .loanPlan?.interestPerMonth ??
                                              0)
                                          .toString(),
                                      status: loanPlan.status
                                          .toString()
                                          .capitalizeFirst,
                                      // interestRate:
                                      //     loanPlan.interestPerMonth.toString(),
                                      // imageUrl: loanPlan.planName.toString() ==
                                      //         "Open Plan"
                                      //     ? AssetUrl.investmentImage
                                      //     : AssetUrl
                                      //         .loanPlanImg // Replace with your default image URL
                                    ),
                            );
                          },
                        ),
                  SizedBox(height: 50.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
