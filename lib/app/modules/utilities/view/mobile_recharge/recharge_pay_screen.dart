import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../di/di.dart';
import '../../../../data/models/utilities/mobile_operator_detail_model.dart';
import '../../../../data/models/utilities/mobile_plan_model.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import 'plan_details.dart';
import 'prepaid_postpaid_screen.dart';
import 'package:skeletons/skeletons.dart';

class RechargePayScreen extends StatefulWidget {
  final MobileOperatorDetail? operatorDetail;
  final PlanDescription plan;
  final String mobileNo;
  final String conatctName;
  final String operatorCode;
  final dynamic selectedCircle;
  Color generateColorFromString(String input) {
    final hash = input.codeUnits
        .fold(0, (prev, char) => (prev * 31 + char) & 0x7FFFFFFF);
    final hue = (hash % 360).toDouble();
    return HSLColor.fromAHSL(1.0, hue, 0.75, 0.88).toColor();
  }

  Color darkenColor(Color color, [double amount = 0.3]) {
    final hsl = HSLColor.fromColor(color);
    final darkened =
        hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return darkened.toColor();
  }

  const RechargePayScreen({
    super.key,
    required this.plan,
    this.operatorDetail,
    required this.operatorCode,
    required this.mobileNo,
    required this.conatctName,
    this.selectedCircle,
  });

  @override
  State<RechargePayScreen> createState() => _RechargePayScreenState();
}

class _RechargePayScreenState extends State<RechargePayScreen> {
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(62.0.h),
        child: commonWidgets.simpleAppBar(title: "Pay"),
      ),
      body: Stack(
        children: [
          Container(
            height: Get.height,
            width: Get.width,
            decoration: AppTheme.updatedTheme,
          ),
          SafeArea(
            child: Padding(
              padding:
                  EdgeInsets.only(left: 12.0.w, right: 12.0.w, top: 20.0.h),
              child: isLoading
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            SkeletonAvatar(
                              style: SkeletonAvatarStyle(
                                width: 43.0.w,
                                height: 43.0.h,
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: 10.0.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SkeletonLine(
                                    style: SkeletonLineStyle(
                                      height: 14.0.h,
                                      width: 120.0.w,
                                      borderRadius:
                                          BorderRadius.circular(8.0.r),
                                    ),
                                  ),
                                  SizedBox(height: 4.0.h),
                                  SkeletonLine(
                                    style: SkeletonLineStyle(
                                      height: 14.0.h,
                                      width: 80.0.w,
                                      borderRadius:
                                          BorderRadius.circular(8.0.r),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 29.0.h),
                        SkeletonLine(
                          style: SkeletonLineStyle(
                            height: 1.0.h,
                            width: 336.0.w,
                            borderRadius: BorderRadius.circular(2.0.r),
                          ),
                        ),
                        SizedBox(height: 11.0.h),
                        SkeletonAvatar(
                          style: SkeletonAvatarStyle(
                            height: 110.0.h,
                            width: 336.0.w,
                            borderRadius: BorderRadius.circular(10.0.r),
                          ),
                        ),
                        SizedBox(height: 34.0.h),
                        SkeletonAvatar(
                          style: SkeletonAvatarStyle(
                            height: 50.0.h,
                            width: double.infinity,
                            borderRadius: BorderRadius.circular(12.0.r),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 43.0.w,
                              height: 43.0.h,
                              decoration: BoxDecoration(
                                color: widget.operatorDetail?.operatorCode !=
                                        null
                                    ? widget.generateColorFromString(
                                        widget.operatorDetail!.operatorCode!)
                                    : Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  widget.operatorCode.isNotEmpty
                                      ? widget.operatorCode[0].toUpperCase()
                                      : '',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 20.0.sp,
                                    color: widget.darkenColor(
                                        widget.generateColorFromString(
                                            widget.operatorCode ?? "")),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 10.0.w),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      widget.conatctName,
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 14.0.sp,
                                      ),
                                    ),
                                    SizedBox(width: 2.0.w),
                                    Text(
                                      widget.mobileNo,
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14.0.sp,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Text(
                                      "${widget.operatorCode}${widget.selectedCircle != null ? ' / ${widget.selectedCircle!.circleName}' : ''}",
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14.0.sp,
                                      ),
                                    ),
                                    SizedBox(width: 4.0.w),
                                    GestureDetector(
                                      onTap: () {
                                        Get.off(() => PrepaidPostpaidScreen(
                                            serviceType: 'prepaidMobile'));
                                      },
                                      child: Text(
                                        "Change",
                                        style: GoogleFonts.poppins(
                                          fontSize: 14.0.sp,
                                          fontWeight: FontWeight.w400,
                                          color: Color(0xff2885FF),
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ],
                            )
                          ],
                        ),
                        SizedBox(height: 29.0.h),
                        Container(
                          height: 1.0.h,
                          width: 336.0.w,
                          color: Colors.white.withOpacity(0.15),
                        ),
                        SizedBox(height: 11.0.h),
                        Container(
                          width: 336.0.w,
                          padding: EdgeInsets.symmetric(vertical: 10.0.h),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10.0.r),
                            border: Border.all(
                              width: 1.0.w,
                              color: Color(0xffECF5FF26).withOpacity(0.15),
                            ),
                            gradient: LinearGradient(
                              colors: [
                                Color(0xff15265C),
                                Color(0xff1E3683),
                                Color(0xff15265C),
                              ],
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12.0.w),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Rs ${widget.plan.rechargeAmount}",
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 20.0.sp,
                                      ),
                                    ),
                                    SizedBox(
                                      width: 80,
                                      child: Text(
                                        "Validity ${widget.plan.rechargeValidity}",
                                        maxLines: 2,
                                        style: GoogleFonts.poppins(
                                          fontSize: 14.0.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    // SizedBox(
                                    //   width: 40,
                                    //   // child: Text(
                                    //   //   "Data 5 GB",
                                    //   //   maxLines: 2,
                                    //   //   style: GoogleFonts.poppins(
                                    //   //     fontSize: 14.0.sp,
                                    //   //     fontWeight: FontWeight.w500,
                                    //   //   ),
                                    //   // ),
                                    // ),
                                    GestureDetector(
                                      onTap: () {
                                        locator<UserTracing>().trace(
                                            ScreensTracing.backButton,
                                            ScreensTracing.backButton,
                                            ScreensTracing.backButton);
                                        Get.back();
                                      },
                                      child: Text(
                                        "Change Plan",
                                        style: GoogleFonts.poppins(
                                          fontSize: 14.0.sp,
                                          fontWeight: FontWeight.w400,
                                          color: Color(0xff2885FF),
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                                SizedBox(height: 10.0.h),
                                Container(
                                  height: 1.0.h,
                                  width: 336.0.w,
                                  color: Colors.white.withOpacity(0.15),
                                ),
                                SizedBox(height: 10.0.h),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    SizedBox(
                                      width: 259.0.w,
                                      child: Text(
                                        widget.plan.rechargeShortDesc ?? "",
                                        maxLines: 2,
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w400,
                                          fontSize: 12.0.sp,
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        showModalBottomSheet(
                                          context: context,
                                          isScrollControlled: true,
                                          backgroundColor: Colors.transparent,
                                          builder: (context) => Padding(
                                            padding: EdgeInsets.only(
                                                bottom: MediaQuery.of(context)
                                                    .viewInsets
                                                    .bottom),
                                            child: PlanDetailScreen(
                                              operatorDetail:
                                                  widget.operatorDetail,
                                              plan: widget.plan,
                                              mobileNo: widget.mobileNo,
                                              contactName: widget.conatctName,
                                              operatorCode: widget.operatorCode,
                                              serviceType: "prepaidMobile",
                                            ),
                                          ),
                                        );
                                      },
                                      child: Text(
                                        "Details",
                                        style: GoogleFonts.poppins(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w400,
                                          color: Color(0xff2885FF),
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 34.0.h),
                        Container(
                          width: double.infinity,
                          height: 50,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [colors.blueColor, colors.lightBlueColor],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (context) => Padding(
                                    padding: EdgeInsets.only(
                                        bottom: MediaQuery.of(context)
                                            .viewInsets
                                            .bottom),
                                    child: PlanDetailScreen(
                                      operatorDetail: widget.operatorDetail,
                                      plan: widget.plan,
                                      mobileNo: widget.mobileNo,
                                      contactName: widget.conatctName,
                                      operatorCode: widget.operatorCode,
                                      serviceType: "prepaidMobile",
                                    ),
                                  ),
                                );
                              },
                              child: Center(
                                child: Text(
                                  "Proceed To Pay",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
