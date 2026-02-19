import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../di/di.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/gradient_text.dart';
import '../../../core/constants/asset_url.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/utility_controller.dart';
import 'particularbillTransaction_screen.dart';

class AllUtilityBills extends StatelessWidget {
  final UtilityController utilityController = Get.find<UtilityController>();
  final TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(80.0.h),
        child: commonWidgets.utilityProviderAppBar(
          controller: searchController,
          hintText: "Search your recent bills",
        ),
      ),
      body: Container(
        color: const Color(0xFF0E0837),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.0.w),
            child: Obx(() {
              final transactions = utilityController.recentTransactions;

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
                  SizedBox(height: 25.0.h),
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
                    child: ListView.separated(
                      padding: EdgeInsets.only(top: 7.h, bottom: 25.h),
                      itemCount: transactions.length,
                      separatorBuilder: (_, __) => SizedBox(height: 7.h),
                      itemBuilder: (BuildContext context, int index) {
                        final transaction = transactions[index];
                        final operatorCode =
                            transaction.requestObj?['operatorCode'] ?? "N/A";
                        final consumerNumber = transaction
                                .requestObj?['consumerNumber']
                                ?.toString() ??
                            "N/A";
                        final amount =
                            transaction.requestObj?['amount']?.toString() ??
                                "N/A";
                        final status = transaction.status ?? "FAILURE";
                        final date = transaction.createdAt != null
                            ? transaction.createdAt.toString().substring(0, 10)
                            : "N/A";

                        return GestureDetector(
                          onTap: () {
                            locator<UserTracing>().trace("",
                                ScreensTracing.billDetailScreen, "Deatail Button Tapped");
                            Get.to(
                              () => BillDetailScreen(
                                  transactionId: transaction.id ?? ""),
                            );
                          },
                          child: Container(
                            height: 56.0.h,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8.0.r),
                              border: Border.all(
                                width: 1.0.w,
                                color:
                                    const Color(0xffECF5FF).withOpacity(0.20),
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 11.0.w),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    height: 30.0.h,
                                    width: 30.0.w,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xffF7E0FF),
                                    ),
                                    child: Center(
                                      child: Text(
                                        operatorCode.isNotEmpty
                                            ? operatorCode[0]
                                            : "T",
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 16.0.sp,
                                          color: const Color(0xff92709E),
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
                                              fontWeight: FontWeight.w500,
                                              color: Colors.white,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            "₹$amount • ${status == "SUCCESS" ? "Paid" : "Failed"} on $date",
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w400,
                                              fontSize: 12.0.sp,
                                              color: status == "SUCCESS"
                                                  ? Colors.white
                                                  : Colors.red,
                                            ),
                                            overflow: TextOverflow.ellipsis,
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
                                        colors: const [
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
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: LinearGradient(
                                            colors: [
                                              Color(0xff20FFFD),
                                              Color(0xff0098E8),
                                            ],
                                          ),
                                        ),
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
                        );
                      },
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}
