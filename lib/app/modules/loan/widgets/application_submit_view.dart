import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/asset_url.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../controllers/loan_controller.dart';

class LoanApplicationBannerContent extends StatelessWidget {
  final LoanController loanController = Get.find<LoanController>();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 350.w,
      padding: EdgeInsets.all(16.r),
      decoration: _boxDecoration(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildCloseButton(context),
          _buildSuccessIcon(),
          SizedBox(height: 10.h),
          _buildTitle(),
          SizedBox(height: 10.h),
          _buildMessage(),
          SizedBox(height: 10.h),
          _buildApplicationNumber(),
          SizedBox(height: 10.h),
          _buildLoanDecisionMessage(),
          SizedBox(height: 30.h),
        ],
      ),
    );
  }

  Widget _buildCloseButton(BuildContext context) {
    return Align(
      alignment: Alignment.topRight,
      child: IconButton(
        icon: const Icon(Icons.close, color: Colors.white),
        onPressed: () {
          Navigator.pop(context); // Closes the dialog
          Get.offAllNamed(Routes.BOTTOM_BAR, parameters: {"tabIndex": "1", "loanTabIndex": "1",});
        },
      ),
    );
  }

  Widget _buildSuccessIcon() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 70.w,
          height: 70.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.green.withOpacity(0.1),
            // boxShadow: [
            //   BoxShadow(
            //     color: Colors.black12,
            //     blurRadius: 6,
            //     offset: Offset(0, 2),
            //   ),
            // ],
          ),
        ),
        Image.asset(
          AssetUrl.submitted,
          width: 50.w,
          height: 50.h,
        ),
      ],
    );
  }

  Widget _buildTitle() => Text(
        "Application Submitted",
        style: TextStyle(
          fontSize: 20.sp,
          fontWeight: FontWeight.w500,
          color: colors.gradientColor,
        ),
      );

  Widget _buildMessage() => Text(
        "Your loan application has been successfully submitted.",
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.w400,
          color: Colors.white,
        ),
      );

  Widget _buildApplicationNumber() => Obx(() => Container(
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
        decoration: BoxDecoration(
          color: colors.blueColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          "Application Number: ${loanController.loanApplicationDetails.value?.applicationNumber ?? "N/A"}",
          style: TextStyle(
            color: colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12.sp,
          ),
        ),
      ));

  Widget _buildLoanDecisionMessage() => Text(
        "The TFM will issue a decision on your loan request of ${loanController.loanApplicationDetails.value?.amount} in the next 2 to 3 days. You can also check back here for updates.",
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w400,
          color: Colors.white,
        ),
      );

  BoxDecoration _boxDecoration() => BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colors.ScaffoldGradient1,
            colors.ScaffoldGradient2,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        // boxShadow: [
        //   BoxShadow(
        //     color: Colors.grey.withOpacity(0.3),
        //     spreadRadius: 2,
        //     blurRadius: 5,
        //     offset: const Offset(0, 3),
        //   ),
        // ],
      );
}
