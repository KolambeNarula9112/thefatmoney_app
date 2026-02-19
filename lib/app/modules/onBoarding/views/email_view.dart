// Screen 2: Email Verification
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';
import '../../../core/constants/asset_url.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/constant/padding_side.dart';
import '../../auth/controllers/login_controller.dart';

class EmailVerificationScreen extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;
  final bool? back;

  const EmailVerificationScreen(
      {super.key,
      required this.onNext,
      required this.onBack,
      this.back = true});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final LoginController loginController = Get.find<LoginController>();

  @override
  void initState() {
    super.initState();

    // Ensure keyboard is hidden on entering this screen
    Future.delayed(Duration.zero, () {
      FocusScope.of(context).unfocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Container(
          decoration: AppTheme.getBackgroundDecoration(),
          child: Padding(
            padding: EdgeInsets.only(
              left: Get.width * commonSize.paddingWidth,
              right: Get.width * commonSize.paddingWidth,
              top: Get.height * commonSize.paddingHeight,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Back button and time
                if (widget.back! != false)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      commonWidgets.basicAppBar(onTap: widget.onBack),
                      TextButton(
                        onPressed: widget.onNext,
                        child: Text(
                          "Skip",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 24),
                // Header text
                Text(
                  "Verify your email",
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                3.verticalSpace,
                Text(
                  "Let's login through your google account",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w400,
                    fontSize: 14.sp,
                  ),
                ),
                25.verticalSpace,
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.r),
                          color: Color(0xFFD9D9D9).withOpacity(0.15),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 10.h,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12.r),
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFF20FFFD),
                                      Color(0xFF0098E8)
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    3.horizontalSpace,
                    // Progress text
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        "2/3",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                  ],
                ),
                15.verticalSpace,
                Divider(
                  color: colors.white.withOpacity(0.2),
                ),
                20.verticalSpace,
                // Google login button
                // Add space before the button
                Container(
                  width: double.infinity,
                  height: 50.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: TextButton(
                    onPressed: () async {
                      bool isSuccess = await loginController
                          .onRegisterWithGoogleTap(context);
                      if (isSuccess) {
                        widget.onNext();
                      }
                    },
                    style: TextButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(1000),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          AssetUrl.google,
                          width: 20.w,
                          height: 20.h,
                        ),
                        8.horizontalSpace,
                        Text(
                          "Continue with Google",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
