import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../di/di.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/gradient_text.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/utility_controller.dart';
import 'particularbillTransaction_screen.dart';
import '../../../core/constants/asset_url.dart';
import '../../../utils/storage/prefs_key.dart';
import 'package:skeletons/skeletons.dart';

class AllBills extends StatefulWidget {
  const AllBills({super.key});

  @override
  State<AllBills> createState() => _AllBillsState();
}

class _AllBillsState extends State<AllBills> {
  final TextEditingController controller = TextEditingController();
  final UtilityController utilityController = Get.find<UtilityController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = box.read(PrefsKey.user) ?? "";
      utilityController.getTransactionByID(id: "68321c783cb5f165336de255");
      utilityController.getAllTransactions(
        status: '',
        serviceType: '',
        userId: userId,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(80.0.h),
        child: commonWidgets.utilityProviderAppBar(
          controller: controller,
          hintText: "Search your bills",
        ),
      ),
      body: Stack(
        children: [
          Container(
            height: Get.height,
            width: Get.width,
            decoration: AppTheme.billTheme,
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.0.w),
              child: Obx(() {
                final transactions = utilityController.allTransactions;
                final isLoading = utilityController.isLoadingTransactions.value;
                int shimmerCount = isLoading ? transactions.length : 0;

                if (transactions.isEmpty && !isLoading) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          AssetUrl.nobankaccount,
                          height: 79.h,
                          width: 87.w,
                        ),
                        SizedBox(height: 16.h),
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
                    isLoading
                        ? SkeletonLine(
                            style: SkeletonLineStyle(
                              height: 20.h,
                              width: 100.w,
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                          )
                        : Text(
                            "Your Bills",
                            style: TextStyle(
                              fontSize: 16.0.sp,
                              fontWeight: FontWeight.w500,
                              color: colors.white,
                            ),
                          ),
                    SizedBox(height: 10.0.h),
                    Expanded(
                      child: ListView.separated(
                        padding: EdgeInsets.symmetric(vertical: 7.h),
                        itemCount:
                            isLoading ? shimmerCount : transactions.length,
                        separatorBuilder: (_, __) => SizedBox(height: 7.h),
                        itemBuilder: (context, index) {
                          if (isLoading) {
                            return Container(
                              height: 62.0.h,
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
                                padding: EdgeInsets.symmetric(
                                    horizontal: 11.0.w, vertical: 8.0.h),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    SkeletonAvatar(
                                      style: SkeletonAvatarStyle(
                                        height: 30.0.h,
                                        width: 30.0.w,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    SizedBox(width: 10.0.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          SkeletonLine(
                                            style: SkeletonLineStyle(
                                              height: 14.0.h,
                                              width: 120.0.w,
                                              borderRadius:
                                                  BorderRadius.circular(8.r),
                                            ),
                                          ),
                                          SizedBox(height: 4.h),
                                          SkeletonLine(
                                            style: SkeletonLineStyle(
                                              height: 12.0.h,
                                              width: 100.0.w,
                                              borderRadius:
                                                  BorderRadius.circular(8.r),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 10.0.w),
                                    SizedBox(
                                      width: 60.0.w,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          final transaction = transactions[index];
                          final avatarLetter =
                              (transaction.serviceType != null &&
                                      transaction.serviceType!.isNotEmpty)
                                  ? transaction.serviceType![0].toUpperCase()
                                  : 'B';

                          return GestureDetector(
                            onTap: () {
                              locator<UserTracing>().trace(
                                  "", ScreensTracing.allBillsScreen, "All Button Tapped");
                              Get.to(
                                () => BillDetailScreen(
                                    transactionId: transaction.id ?? ""),
                              );
                            },
                            child: Container(
                              height: 62.0.h,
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
                                padding: EdgeInsets.symmetric(
                                    horizontal: 11.0.w, vertical: 8.0.h),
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
                                          avatarLetter,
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
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            transaction.displayName ??
                                                transaction.serviceType ??
                                                "N/A",
                                            style: GoogleFonts.poppins(
                                              fontSize: 14.0.sp,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          SizedBox(height: 4.h),
                                          Text(
                                            "${transaction.status} on: ${transaction.createdAt.toString().substring(0, 10)}",
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w400,
                                              fontSize: 12.0.sp,
                                              color: transaction.status ==
                                                      "SUCCESS"
                                                  ? Colors.white
                                                  : Colors.red,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 10.0.w),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        GradientText(
                                          transaction.status == "SUCCESS"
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
                                    )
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
        ],
      ),
    );
  }
}
