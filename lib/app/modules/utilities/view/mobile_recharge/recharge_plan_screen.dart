import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../di/di.dart';
import '../../../../data/models/utilities/mobile_operator_detail_model.dart';
import '../../../../data/models/utilities/mobile_plan_model.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import 'prepaid_postpaid_screen.dart';
import 'recharge_pay_screen.dart';
import 'plan_details.dart';
import '../../controllers/utility_controller.dart';
import '../../../../data/models/utilities/recent_transaction_model.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:skeletons/skeletons.dart';

class RechargePlanScreen extends StatefulWidget {
  final MobileOperatorDetail? operatorDetail;
  String? contactName;
  String? mobileNo;
  String? operatorCode;
  List<PlanDescription>? plans;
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

  RechargePlanScreen({
    super.key,
    this.plans,
    this.operatorDetail,
    this.mobileNo,
    this.operatorCode,
    this.contactName,
    this.selectedCircle,
  });

  @override
  State<RechargePlanScreen> createState() => _RechargePlanScreenState();
}

class _RechargePlanScreenState extends State<RechargePlanScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final utilityController = Get.find<UtilityController>();
      utilityController.getRecentTransactions(
        serviceType: 'prepaidMobile',
        operatorCode: widget.operatorCode ?? "",
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = widget.plans == null || widget.plans!.isEmpty;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(62.0.h),
        child: commonWidgets.simpleAppBar(title: "Select Your Plan"),
      ),
      body: Stack(
        children: [
          Container(
            height: Get.height,
            width: Get.width,
            decoration: AppTheme.updatedTheme,
          ),
          SafeArea(
            child: SingleChildScrollView(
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
                                  width: 43.w,
                                  height: 43.h,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 12.w),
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
                                    SizedBox(height: 4.h),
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
                          SizedBox(height: 16.0.h),
                          SkeletonLine(
                            style: SkeletonLineStyle(
                              height: 1.0.h,
                              width: 336.0.w,
                              borderRadius: BorderRadius.circular(2.0.r),
                            ),
                          ),
                          SizedBox(height: 15.0.h),
                          SkeletonLine(
                            style: SkeletonLineStyle(
                              height: 20.0.h,
                              width: 160.0.w,
                              borderRadius: BorderRadius.circular(8.0.r),
                            ),
                          ),
                          SizedBox(height: 15.0.h),
                          Row(
                            children: List.generate(
                                2,
                                (index) => Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 6.w),
                                        child: SkeletonAvatar(
                                          style: SkeletonAvatarStyle(
                                            height: 150.0.h,
                                            width: double.infinity,
                                            borderRadius:
                                                BorderRadius.circular(12.0.r),
                                          ),
                                        ),
                                      ),
                                    )),
                          ),
                          SizedBox(height: 25.0.h),
                          SkeletonLine(
                            style: SkeletonLineStyle(
                              height: 16.0.h,
                              width: 120.0.w,
                              borderRadius: BorderRadius.circular(8.0.r),
                            ),
                          ),
                          SizedBox(height: 15.0.h),
                          Column(
                            children: List.generate(
                                3,
                                (index) => Padding(
                                      padding: EdgeInsets.only(top: 18.0.h),
                                      child: SkeletonAvatar(
                                        style: SkeletonAvatarStyle(
                                          height: 90.0.h,
                                          width: double.infinity,
                                          borderRadius:
                                              BorderRadius.circular(10.0.r),
                                        ),
                                      ),
                                    )),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 43.w,
                                height: 43.h,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: widget.operatorDetail?.operatorCode !=
                                          null
                                      ? widget.generateColorFromString(
                                          widget.operatorDetail!.operatorCode!)
                                      : Colors.white.withOpacity(0.2),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  (widget.operatorDetail?.operatorCode
                                              ?.isNotEmpty ??
                                          false)
                                      ? widget.operatorDetail!.operatorCode![0]
                                          .toUpperCase()
                                      : 'O',
                                  style: GoogleFonts.poppins(
                                    fontSize: 18.0.sp,
                                    fontWeight: FontWeight.w600,
                                    color: widget.darkenColor(
                                        widget.generateColorFromString(
                                            widget.operatorCode ?? "")),
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          widget.contactName ?? "Name",
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w400,
                                            fontSize: 14.0.sp,
                                          ),
                                        ),
                                        SizedBox(width: 5.0.w),
                                        Text(
                                          widget.mobileNo ?? "9876543210",
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14.0.sp,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 4.h),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            "${widget.operatorCode ?? 'Operator'}"
                                            "${widget.selectedCircle != null ? ' / ${widget.selectedCircle!.circleName}' : ''}",
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w500,
                                              fontSize: 14.0.sp,
                                            ),
                                            softWrap: true,
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            locator<UserTracing>().trace(
                                                ScreensTracing.backButton,
                                                ScreensTracing.backButton,
                                                ScreensTracing.backButton);
                                            Get.back();
                                          },
                                          child: Text(
                                            "Change",
                                            style: GoogleFonts.poppins(
                                              fontSize: 14.0.sp,
                                              fontWeight: FontWeight.w400,
                                              color: Color(0xff2885FF),
                                              decoration:
                                                  TextDecoration.underline,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16.0.h),
                          Container(
                            height: 1.0.h,
                            width: 336.0.w,
                            color: Colors.white.withOpacity(0.15),
                          ),
                          SizedBox(height: 15.0.h),
                          Obx(() {
                            final transactions = Get.find<UtilityController>()
                                .recentTransactions;
                            final firstTwo = transactions.take(2).toList();

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 12.h),
                                Text(
                                  "Suggested Plans",
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16.0.sp,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 15.h),
                                if (firstTwo.isEmpty)
                                  Column(
                                    children: [
                                      Center(
                                        child: Image.asset(
                                          AssetUrl.nobankaccount,
                                          height: 79.h,
                                          width: 87.w,
                                        ),
                                      ),
                                      SizedBox(height: 2.0.h),
                                      Text(
                                        "No recharge found!",
                                        style: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontSize: 10.0.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  )
                                else
                                  Row(
                                    children: firstTwo.map((txn) {
                                      final plan = RechargePlan.fromJson(
                                          txn.requestObj['rechargePlan']);

                                      return Expanded(
                                        child: Container(
                                          width: 336.w,
                                          height: 150.h,
                                          margin: EdgeInsets.symmetric(
                                              horizontal: 6.w),
                                          padding: EdgeInsets.all(12.w),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(12.r),
                                            border: Border.all(
                                                color: Colors.white
                                                    .withOpacity(0.15)),
                                            gradient: LinearGradient(
                                              colors: [
                                                Color(0xFF9BC6FF),
                                                Color(0xFFFFFEFF),
                                              ],
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "₹ ${plan.rechargeAmount}",
                                                style: GoogleFonts.poppins(
                                                  fontSize: 24.sp,
                                                  fontWeight: FontWeight.w500,
                                                  height: 1.43,
                                                  color: Colors.black,
                                                ),
                                              ),
                                              SizedBox(height: 8.h),
                                              Text(
                                                "Validity Plan",
                                                style: GoogleFonts.poppins(
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w500,
                                                  height: 1.43,
                                                  color: Colors.black,
                                                ),
                                              ),
                                              SizedBox(height: 4.h),
                                              Text(
                                                plan.rechargeShortDesc,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12.sp,
                                                  color: Colors.black,
                                                ),
                                              ),
                                              SizedBox(height: 12.h),
                                              Align(
                                                alignment: Alignment.centerLeft,
                                                child: GestureDetector(
                                                  onTap: () {
                                                    showModalBottomSheet(
                                                      context: context,
                                                      isScrollControlled: true,
                                                      backgroundColor:
                                                          Colors.transparent,
                                                      builder: (context) =>
                                                          Padding(
                                                        padding:
                                                            EdgeInsets.only(
                                                          bottom: MediaQuery.of(
                                                                  context)
                                                              .viewInsets
                                                              .bottom,
                                                        ),
                                                        child: PlanDetailScreen(
                                                          operatorDetail: widget
                                                              .operatorDetail,
                                                          plan: PlanDescription(
                                                            rechargeAmount: plan
                                                                .rechargeAmount,
                                                            rechargeShortDesc: plan
                                                                .rechargeShortDesc,
                                                            rechargeLongDesc: plan
                                                                .rechargeLongDesc,
                                                            rechargeValidity: plan
                                                                .rechargeValidity,
                                                          ),
                                                          mobileNo:
                                                              widget.mobileNo ??
                                                                  "",
                                                          contactName: widget
                                                                  .contactName ??
                                                              "",
                                                          operatorCode: widget
                                                                  .operatorCode ??
                                                              "",
                                                          serviceType:
                                                              "prepaidMobile",
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                  child: Text(
                                                    "Details",
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 14.sp,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      color: Color(0xff2885FF),
                                                      decoration: TextDecoration
                                                          .underline,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                              ],
                            );
                          }),
                          SizedBox(height: 25.h),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              width: double.infinity,
                              height: 1,
                              color: Colors.white24,
                            ),
                          ),
                          SizedBox(height: 25.0.h),
                          Text(
                            "All Plans for you",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                              fontSize: 16.0.sp,
                            ),
                          ),
                          SizedBox(height: 15.0.h),
                          ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            itemCount: widget.plans?.length ?? 0,
                            shrinkWrap: true,
                            itemBuilder: (BuildContext context, int index) {
                              return GestureDetector(
                                onTap: () {
                                  locator<UserTracing>().trace(
                                      "",
                                      ScreensTracing.payScreen,
                                      "Pay Button Tapped");
                                  Get.to(() => RechargePayScreen(
                                        operatorDetail: widget.operatorDetail,
                                        plan: widget.plans![index],
                                        conatctName: widget.contactName ?? "",
                                        mobileNo: widget.mobileNo ?? "",
                                        operatorCode: widget.operatorCode ?? "",
                                        selectedCircle: widget.selectedCircle,
                                      ));
                                },
                                child: Padding(
                                  padding: EdgeInsets.only(top: 18.0.h),
                                  child: Container(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 15.0.h),
                                    width: 336.0.w,
                                    decoration: BoxDecoration(
                                      borderRadius:
                                          BorderRadius.circular(10.0.r),
                                      border: Border.all(
                                        width: 1.0.w,
                                        color: Color(0xffECF5FF26)
                                            .withOpacity(0.15),
                                      ),
                                      gradient: LinearGradient(colors: [
                                        Color(0xff15265C),
                                        Color(0xff1E3683),
                                        Color(0xff15265C),
                                      ]),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 12.0.w),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                "Rs ${widget.plans![index].rechargeAmount}",
                                                style: GoogleFonts.poppins(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 20.0.sp,
                                                ),
                                              ),
                                              SizedBox(
                                                width: 80,
                                                child: Text(
                                                  "Validity ${widget.plans![index].rechargeValidity}",
                                                  maxLines: 3,
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 14.0.sp,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(
                                                width: 40,
                                                // child: Text(
                                                //   "Data 5 GB",
                                                //   maxLines: 2,
                                                //   style: GoogleFonts.poppins(
                                                //     fontSize: 14.0.sp,
                                                //     fontWeight: FontWeight.w500,
                                                //   ),
                                                // ),
                                              ),
                                              Icon(
                                                Icons.arrow_forward_ios,
                                                color: Colors.white,
                                                size: 12.0.sp,
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10.0.h),
                                          Container(
                                            height: 1.0.h,
                                            width: 336.0.w,
                                            color:
                                                Colors.white.withOpacity(0.15),
                                          ),
                                          SizedBox(height: 10.0.h),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  widget.plans![index]
                                                          .rechargeLongDesc ??
                                                      "",
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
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
                                                    backgroundColor:
                                                        Colors.transparent,
                                                    builder: (context) =>
                                                        Padding(
                                                      padding: EdgeInsets.only(
                                                          bottom: MediaQuery.of(
                                                                  context)
                                                              .viewInsets
                                                              .bottom),
                                                      child: PlanDetailScreen(
                                                        operatorDetail: widget
                                                            .operatorDetail,
                                                        plan: widget
                                                            .plans![index],
                                                        mobileNo:
                                                            widget.mobileNo ??
                                                                "",
                                                        contactName: widget
                                                                .contactName ??
                                                            "",
                                                        operatorCode: widget
                                                                .operatorCode ??
                                                            "",
                                                        serviceType:
                                                            "prepaidMobile",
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
                                                    decoration: TextDecoration
                                                        .underline,
                                                  ),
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
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
