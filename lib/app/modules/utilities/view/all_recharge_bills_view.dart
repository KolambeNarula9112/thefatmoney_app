import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../di/di.dart';
import '../../../core/constants/asset_url.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/gradient_text.dart';
import '../../../data/models/utilities/recent_transaction_model.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/utility_controller.dart';
import 'particularbillTransaction_screen.dart';
import 'package:skeletons/skeletons.dart';

class AllRechargeBillsScreen extends StatelessWidget {
  final UtilityController utilityController = Get.find<UtilityController>();
  final TextEditingController searchController = TextEditingController();
  Color generateColorFromString(String input) {
    final hash = input.codeUnits
        .fold(0, (prev, char) => (prev * 31 + char) & 0x7FFFFFFF);
    final hue = (hash % 360).toDouble();
    return HSLColor.fromAHSL(1.0, hue, 0.45, 0.88).toColor();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(80.0.h),
          child: commonWidgets.utilityProviderAppBar(
            controller: searchController,
            hintText: "Search your recent bills",
          ),
        ),
        body: Stack(
          children: [
            Container(
              height: Get.height,
              width: Get.width,
              color: Color(0xFF0E0837),
            ),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.0.w),
                child: Obx(() {
                  final transactions = utilityController.recentTransactions;
                  final isLoading =
                      utilityController.isLoadingTransactions.value;
                  if (isLoading) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 10.0.h),
                        SkeletonLine(
                          style: SkeletonLineStyle(
                            height: 20.0.h,
                            width: 120.0.w,
                            borderRadius: BorderRadius.circular(8.0.r),
                          ),
                        ),
                        SizedBox(height: 10.0.h),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 25.h),
                            child: ListView.builder(
                              itemCount: 8,
                              itemBuilder: (context, index) {
                                return Padding(
                                  padding: EdgeInsets.only(
                                      top: 7.0.h, bottom: 7.0.h),
                                  child: SkeletonAvatar(
                                    style: SkeletonAvatarStyle(
                                      height: 56.0.h,
                                      width: double.infinity,
                                      borderRadius:
                                          BorderRadius.circular(8.0.r),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  if (transactions.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            AssetUrl.nobankaccount,
                            height: 79.h,
                            width: 87.w,
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            "No Recent Bills",
                            style: GoogleFonts.poppins(
                              fontSize: 16.0.sp,
                              fontWeight: FontWeight.w400,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 10.0.h),
                      Text(
                        "Your Bills",
                        style: GoogleFonts.poppins(
                          fontSize: 16.0.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 25.h),
                          child: ListView.builder(
                            itemCount: transactions.length,
                            itemBuilder: (BuildContext context, int index) {
                              final transaction = transactions[index];
                              final request =
                                  RequestObj.fromJson(transaction.requestObj);
                              final operatorCode =
                                  request.operatorCode ?? "N/A";
                              final consumerNumber =
                                  request.rechargeFor.mobileNo ?? "N/A";
                              final amount = request.rechargePlan.rechargeAmount
                                      ?.toString() ??
                                  "N/A";
                              final status = transaction.status ?? "FAILURE";
                              final date = transaction.createdAt != null
                                  ? transaction.createdAt
                                      .toString()
                                      .substring(0, 10)
                                  : "N/A";

                              return Padding(
                                padding:
                                    EdgeInsets.only(top: 7.0.h, bottom: 7.0.h),
                                child: GestureDetector(
                                  onTap: () {
                                    locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.allRechargeBillsScreen,
                                        "Get Bill Deatils Button Tapped");
                                    Get.to(
                                      BillDetailScreen(
                                        transactionId: transaction.id ?? "",
                                      ),
                                    );
                                  },
                                  child: Container(
                                    height: 56.0.h,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      borderRadius:
                                          BorderRadius.circular(8.0.r),
                                      border: Border.all(
                                        width: 1.0.w,
                                        color:
                                            Color(0xffECF5FF).withOpacity(0.20),
                                      ),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 11.0.w),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            height: 30.0.h,
                                            width: 30.0.w,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: generateColorFromString(
                                                  operatorCode),
                                            ),
                                            child: Center(
                                              child: Text(
                                                operatorCode.isNotEmpty
                                                    ? operatorCode[0]
                                                    : "T",
                                                style: GoogleFonts.poppins(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 16.0.sp,
                                                  color: Color(0xff92709E),
                                                ),
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 10.0.w),
                                          Expanded(
                                            child: Padding(
                                              padding: EdgeInsets.only(
                                                  top: 7.0.h, bottom: 7.0.h),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    "$operatorCode - $consumerNumber",
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 14.0.sp,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: Colors.white,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  Text(
                                                    "₹$amount • ${status == "SUCCESS" ? "Paid" : "Failed"} on $date",
                                                    style: GoogleFonts.poppins(
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      fontSize: 12.0.sp,
                                                      color: status == "SUCCESS"
                                                          ? Colors.white
                                                          : Colors.red,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 10.0.w),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              GradientText(
                                                status == "SUCCESS"
                                                    ? "View Details"
                                                    : "Retry",
                                                colors: [
                                                  Color(0xff20FFFD),
                                                  Color(0xff0098E8),
                                                ],
                                                style: GoogleFonts.poppins(
                                                  fontWeight: FontWeight.w400,
                                                  fontSize: 12.0.sp,
                                                ),
                                              ),
                                              SizedBox(width: 7.0.w),
                                              Container(
                                                height: 18.0.h,
                                                width: 18.0.w,
                                                decoration: AppTheme.billTheme,
                                                child: Icon(
                                                  Icons.arrow_forward_ios,
                                                  size: 8.0.h,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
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
