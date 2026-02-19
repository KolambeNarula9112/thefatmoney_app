import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../core/constants/asset_url.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../loan/controllers/loan_controller.dart';
import 'package:thefatmoney/app/routes/app_pages.dart';
import '../../../theme/app_colors.dart';

class FinancialScoreView extends StatefulWidget {
  const FinancialScoreView({super.key});

  @override
  State<FinancialScoreView> createState() => _FinancialScoreViewState();
}

class _FinancialScoreViewState extends State<FinancialScoreView> {
  final LoanController loanController = Get.find<LoanController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loanController.fetchTfmScore();
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(kToolbarHeight),
          child: AppBar(
            backgroundColor: colors.appbar,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: Row(
              children: [
                SizedBox(width: 12.w),
                Text(
                  'Your Financial Score',
                  style: TextStyle(
                    fontSize: 16.0,
                    color: AppTheme.isLightTheme.value
                        ? colors.blueColor
                        : colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Spacer(),
                Container(
                  margin: EdgeInsets.only(right: 0.w),
                  height: 30.h,
                  width: 30.w,
                  decoration: BoxDecoration(
                    color: colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    iconSize: 20,
                    icon: Icon(
                      Icons.close,
                      color: colors.black,
                    ),
                    onPressed: () {
                      Get.offAllNamed(Routes.BOTTOM_BAR,
                          parameters: {"tabIndex": "0"});
                    },
                  ),
                ),
                SizedBox(width: 2.w),
              ],
            ),
            centerTitle: false,
          ),
        ),
        body: Container(
          height: Get.height,
          width: Get.width,
          decoration: AppTheme.updatedTheme,
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 32.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: 25.h),
                        Obx(() {
                          final score =
                              loanController.tfmScoreModel.value?.score;
                          final status =
                              loanController.tfmScoreModel.value?.status;

                          Color scoreColor = Colors.green;
                          if (score != null) {
                            scoreColor = _getScoreLabelColor(score.toDouble());
                          }

                          return Center(
                            child: SvgPicture.asset(
                              AssetUrl.check,
                              width: 56.w,
                              height: 56.h,
                              color: scoreColor,
                              placeholderBuilder: (context) =>
                                  const CircularProgressIndicator(
                                      color: Colors.blue),
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.error),
                            ),
                          );
                        }),
                        SizedBox(height: 16.h),
                        Obx(() {
                          if (loanController.isTfmScoreLoading.value) {
                            return const Center(
                                child: CircularProgressIndicator(
                                    color: Colors.blue));
                          } else if (loanController.tfmScoreError.isNotEmpty) {
                            return Center(
                              child: Text(
                                loanController.tfmScoreError.value,
                                style: TextStyle(
                                    color: Colors.red, fontSize: 14.sp),
                              ),
                            );
                          }

                          final score =
                              loanController.tfmScoreModel.value?.score;
                          final status =
                              loanController.tfmScoreModel.value?.status;

                          Color scoreColor = Colors.green;
                          if (score != null) {
                            scoreColor = _getScoreLabelColor(score.toDouble());
                          }

                          if (score == null) {
                            return const Text(
                              "Score not available",
                              style: TextStyle(color: Colors.white),
                            );
                          }

                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Center(
                                child: RichText(
                                  text: TextSpan(
                                    text: 'Your Financial Score: ',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w400,
                                      fontSize: 16.sp,
                                      color: Colors.white,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: '$score',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: scoreColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 8.h),
                              if (status != null)
                                Text(
                                  status,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 20.sp,
                                    color: scoreColor,
                                  ),
                                ),
                              Divider(
                                color: Colors.white,
                                thickness: 0.2.h,
                                height: 37.0.h,
                              ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "Score Interpretation",
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 13.sp,
                                    height: 1.8,
                                    letterSpacing: -0.015 * 13,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _scoreBullet(
                                      "80-100: Excellent financial profile"),
                                  _scoreBullet(
                                      "60-79: Good financial standing"),
                                  _scoreBullet(
                                      "40-59: Fair financial position"),
                                  _scoreBullet("0-39: Needs improvement"),
                                ],
                              ),
                            ],
                          );
                        }),
                        SizedBox(height: 32.h),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                  child: commonWidgets.primaryButton(
                    true,
                    eventName: "Go to Dashboard",
                    onTap: () {
                      Get.offAllNamed(Routes.BOTTOM_BAR,
                          parameters: {"tabIndex": "0"});
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _scoreBullet(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "• ",
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
              fontSize: 12.sp,
              height: 1.4,
              letterSpacing: -0.015 * 12,
              color: Colors.white,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
                fontSize: 12.sp,
                height: 1.4,
                letterSpacing: -0.015 * 12,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getScoreLabelColor(double score) {
    if (score >= 80) return const Color(0xFF00D09C);
    if (score >= 60) return const Color(0xFF2081FF);
    if (score >= 40) return const Color(0xFFFFDE20);
    return Colors.red;
  }
}
