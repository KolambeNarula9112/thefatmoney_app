import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/asset_url.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../controllers/loan_controller.dart';
import 'digio_kyc.dart';

class KycScreen extends StatelessWidget {
  const KycScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LoanController loanController = Get.find<LoanController>();
    // KYC not done yet, so showing "Start Verification" button
    const bool isKycDone = true;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: commonWidgets.settingAppbar(title: 'KYC Verification'),
      body: Container(
        height: Get.height,
        width: Get.width,
        decoration: AppTheme.maindashboardTheme,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 20.h),
          child: Column(
            children: [
              const SizedBox(height: kToolbarHeight + 20),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      AssetUrl.kyc,
                      height: 162.h,
                      width: 163.w,
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      isKycDone
                          ? 'KYC Verification'
                          : 'KYC Verification Pending',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 20.sp,
                        color: isKycDone ? Colors.white : Color(0xffD99A26),
                      ),
                    ),
                    SizedBox(height: 15.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      child: Text(
                        isKycDone
                            ? "To ensure the security of your account and comply with regulatory requirements we need to verify your identity. KYC confirmation is done by Digio, using PAN card, Aadhaar card, and Video verification."
                            : "Please wait for approval",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              commonWidgets.primaryButton(
                true,
                eventName: isKycDone ? "Start Verification" : "Continue",
                onTap: isKycDone
                    ? () async {
                        print("Start Verification tapped");
                        try {
                          final kycData = await loanController.digioKyc();
                          if (kycData.containsKey("documentId") &&
                              kycData.containsKey("identifier")) {
                            await Digio.startDigioKyc(
                              documentId: kycData["documentId"],
                              identifier: kycData["identifier"],
                              accessToken: kycData["accessToken"]["id"],
                            );
                          } else {
                            print("Invalid KYC data received");
                            // Get.snackbar(
                            //   "Error",
                            //   "Could not initiate KYC verification. Please try again."
                            // );
                          }
                        } catch (e) {
                          print("Error initiating KYC: $e");
                          // Get.snackbar(
                          //   "Error",
                          //   "Could not initiate KYC verification. Please try again."
                          // );
                        }
                      }
                    : null,
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }
}
