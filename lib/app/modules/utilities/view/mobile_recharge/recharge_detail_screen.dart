import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import '../../../../../di/di.dart';
import '../../../../data/models/utilities/circle_code_model.dart';
import '../../../../data/models/utilities/mobile_operator_detail_model.dart';
import '../../../../data/models/utilities/mobile_plan_model.dart';
import '../../../../data/models/utilities/operator_model.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../controllers/utility_controller.dart';
import 'recharge_plan_screen.dart';
import 'package:skeletons/skeletons.dart';

class RechargeDetailScreen extends StatefulWidget {
  final MobileOperatorDetail? operatorDetail;
  final String? mobileNo;
  final String? contactName;
  final Circle? selectedCircle;

  const RechargeDetailScreen({
    super.key,
    required this.operatorDetail,
    this.mobileNo,
    this.contactName,
    this.selectedCircle,
  });

  @override
  State<RechargeDetailScreen> createState() => _RechargeDetailScreenState();
}

class _RechargeDetailScreenState extends State<RechargeDetailScreen> {
  final TextEditingController numberController = TextEditingController();
  final TextEditingController operatorController = TextEditingController();
  final TextEditingController circleController = TextEditingController();
  final UtilityController controller = Get.find<UtilityController>();

  OperatorData? selectedOperator;
  Circle? selectedCircle;

  bool isLoading = true;
  bool isLoadingPlans = false;
  String? mobileNumberError;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    numberController.text = widget.mobileNo ?? "";
    operatorController.text = widget.operatorDetail?.operatorCode ?? "";
    circleController.text = widget.operatorDetail?.circleCode ?? "";
    numberController.addListener(_validateMobileNumber);

    _loadData();
  }

  void _validateMobileNumber() {
    String number = numberController.text.replaceAll(RegExp(r'\D'), '');
    if (number.startsWith('91') && number.length == 12) {
      number = number.substring(2);
    }

    _debounceTimer?.cancel();

    setState(() {
      if (number.isEmpty) {
        mobileNumberError = null;
      } else if (number.length < 10) {
        mobileNumberError = "Mobile number must be 10 digits";
      } else if (number.length > 10) {
        mobileNumberError = "Mobile number cannot exceed 10 digits";
      } else if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(number)) {
        mobileNumberError = "Enter a valid Indian mobile number";
      } else {
        mobileNumberError = null;
      }
    });
    if (mobileNumberError != null) {
      _debounceTimer = Timer(const Duration(milliseconds: 1500), () {
        if (mounted && mobileNumberError != null) {
          commonWidgets.showCustomToast(
            context,
            message: mobileNumberError!,
            icon: Icon(Icons.error_outline, color: colors.white),
            iconBackgroundColor: Colors.red,
            backgroundColor: colors.utilityToastColor,
            duration: const Duration(seconds: 3),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    numberController.removeListener(_validateMobileNumber);
    numberController.dispose();
    operatorController.dispose();
    circleController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    await Future.wait<void>([
      controller.getOperators(serviceType: "prepaidMobile"),
      controller.getCircles(),
    ]);
    final code = widget.operatorDetail?.operatorCode;
    if (code != null && code.isNotEmpty) {
      selectedOperator = controller.operators.firstWhereOrNull(
        (op) => op.operatorCode == code,
      );
    }

    final circleCode = widget.operatorDetail?.circleCode;
    if (circleCode != null && circleCode.isNotEmpty) {
      selectedCircle = controller.circles.firstWhereOrNull(
        (circle) => (circle?.circleCode ?? "") == circleCode,
      );
    }
    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(62.0.h),
        child: commonWidgets.rechargeDetailAppBar(
          mobileNo: widget.mobileNo?.replaceAll(' ', ''),
          contactName: widget.contactName,
          operatorCode: widget.operatorDetail?.operatorCode ?? "",
        ),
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
                  EdgeInsets.symmetric(horizontal: 12.0.w, vertical: 20.0.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  isLoading
                      ? SkeletonAvatar(
                          style: SkeletonAvatarStyle(
                            height: 20.0.h,
                            width: 120.0.w,
                            borderRadius: BorderRadius.circular(4.0.r),
                          ),
                        )
                      : Text(
                          "Enter details",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w500,
                            fontSize: 16.0.sp,
                          ),
                        ),
                  SizedBox(height: 14.0.h),
                  isLoading
                      ? SkeletonAvatar(
                          style: SkeletonAvatarStyle(
                            height: 56.0.h,
                            width: double.infinity,
                            borderRadius: BorderRadius.circular(8.0.r),
                          ),
                        )
                      : TextFormField(
                          cursorColor: colors.buttonGradient2,
                          controller: numberController,
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration:
                              _inputDecoration("Mobile no.", "Enter Mobile No.")
                                  .copyWith(
                            counterText: "",
                          ),
                        ),
                  SizedBox(height: 25.0.h),
                  isLoading
                      ? SkeletonAvatar(
                          style: SkeletonAvatarStyle(
                            height: 56.0.h,
                            width: double.infinity,
                            borderRadius: BorderRadius.circular(8.0.r),
                          ),
                        )
                      : DropdownButtonFormField<OperatorData>(
                          isDense: true,
                          value: selectedOperator,
                          itemHeight: 48.0,
                          items: controller.operators.map((operator) {
                            return DropdownMenuItem<OperatorData>(
                              value: operator,
                              child: Padding(
                                padding: EdgeInsets.zero,
                                child: Text(
                                  operator.operatorName ?? '',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 13.0.sp,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (OperatorData? value) {
                            setState(() {
                              selectedOperator = value;
                              operatorController.text =
                                  value?.operatorCode ?? '';
                            });
                          },
                          dropdownColor: colors.iconContainer,
                          iconEnabledColor: Colors.white,
                          decoration:
                              _inputDecoration("Operator", "Select Operator"),
                          style: _dropdownTextStyle(),
                        ),
                  SizedBox(height: 25.0.h),
                  isLoading
                      ? SkeletonAvatar(
                          style: SkeletonAvatarStyle(
                            height: 56.0.h,
                            width: double.infinity,
                            borderRadius: BorderRadius.circular(8.0.r),
                          ),
                        )
                      : DropdownButtonFormField<Circle>(
                          value: selectedCircle,
                          isDense: true,
                          itemHeight: 48.0,
                          items: controller.circles.map((circle) {
                            return DropdownMenuItem<Circle>(
                              value: circle,
                              child: Padding(
                                padding: EdgeInsets.zero,
                                child: Text(
                                  circle.circleName,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 13.0.sp,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (Circle? value) {
                            setState(() {
                              selectedCircle = value;
                              circleController.text = value?.circleCode ?? '';
                            });
                          },
                          dropdownColor: colors.iconContainer,
                          iconEnabledColor: Colors.white,
                          decoration:
                              _inputDecoration("Circle", "Select Circle"),
                          style: _dropdownTextStyle(),
                        ),
                  SizedBox(height: 25.0.h),
                  isLoading
                      ? SkeletonAvatar(
                          style: SkeletonAvatarStyle(
                            height: 50.0.h,
                            width: double.infinity,
                            borderRadius: BorderRadius.circular(12.0.r),
                          ),
                        )
                      : _seePlansButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String label, String hint) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.poppins(
        fontSize: 12.0.sp,
        fontWeight: FontWeight.w400,
        color: Colors.white,
      ),
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
        fontWeight: FontWeight.w400,
        fontSize: 14.0.sp,
        color: Colors.white.withOpacity(0.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0.r),
        borderSide: BorderSide(color: Colors.white, width: 1.0.w),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0.r),
        borderSide: BorderSide(color: Colors.white, width: 1.0.w),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0.r),
        borderSide: BorderSide(color: Colors.white, width: 1.0.w),
      ),
    );
  }

  TextStyle _dropdownTextStyle() {
    return GoogleFonts.poppins(
      color: Colors.white,
      fontSize: 14.0.sp,
      fontWeight: FontWeight.w400,
    );
  }

  Widget _seePlansButton() {
    String cleanedNumber = numberController.text.replaceAll(RegExp(r'\D'), '');
    if (cleanedNumber.startsWith('91') && cleanedNumber.length == 12) {
      cleanedNumber = cleanedNumber.substring(2);
    }

    bool isValidForm = mobileNumberError == null &&
        cleanedNumber.length == 10 &&
        selectedOperator != null &&
        selectedCircle != null;
    bool isButtonEnabled = isValidForm && !isLoadingPlans;

    return Align(
      alignment: Alignment.bottomCenter,
      child: Opacity(
        opacity: isButtonEnabled ? 1.0 : 0.3,
        child: Container(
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
              onTap: isButtonEnabled
                  ? () async {
                      setState(() {
                        isLoadingPlans = true;
                      });

                      try {
                        String cleanedNumber =
                            numberController.text.replaceAll(RegExp(r'\D'), '');

                        if (cleanedNumber.startsWith('91') &&
                            cleanedNumber.length == 12) {
                          cleanedNumber = cleanedNumber
                              .substring(2); // Remove the '91' prefix
                        }

                        if (cleanedNumber.length != 10) {
                          commonWidgets.showCustomToast(
                            context,
                            message:
                                "Please enter a valid 10-digit mobile number",
                            icon:
                                Icon(Icons.error_outline, color: colors.white),
                            iconBackgroundColor: Colors.red,
                            backgroundColor: colors.utilityToastColor,
                            duration: const Duration(seconds: 4),
                          );
                          return;
                        }

                        if (selectedOperator == null) {
                          commonWidgets.showCustomToast(
                            context,
                            message: "Please select an operator",
                            icon:
                                Icon(Icons.error_outline, color: colors.white),
                            iconBackgroundColor: Colors.red,
                            backgroundColor: colors.utilityToastColor,
                            duration: const Duration(seconds: 4),
                          );
                          return;
                        }

                        if (selectedCircle == null) {
                          commonWidgets.showCustomToast(
                            context,
                            message: "Please select a circle",
                            icon:
                                Icon(Icons.error_outline, color: colors.white),
                            iconBackgroundColor: Colors.red,
                            backgroundColor: colors.utilityToastColor,
                            duration: const Duration(seconds: 4),
                          );
                          return;
                        }

                        List<PlanDescription> plans =
                            await controller.getMobilePlanDetail(
                          mobileNo: cleanedNumber,
                          operator: operatorController.text,
                          circle: circleController.text,
                          dataType: "ALL",
                        );
                        locator<UserTracing>().trace(
                            "",
                            ScreensTracing.rechargePlanScreen,
                            "View Plan Button Tapped");

                        Get.to(() => RechargePlanScreen(
                              operatorDetail: widget.operatorDetail,
                              plans: plans,
                              mobileNo: cleanedNumber,
                              contactName: widget.contactName,
                              operatorCode: operatorController.text,
                              selectedCircle: selectedCircle,
                            ));
                      } catch (e) {
                        commonWidgets.showCustomToast(
                          context,
                          message: "Failed to load plans. Please try again.",
                          icon: Icon(Icons.error_outline, color: colors.white),
                          iconBackgroundColor: Colors.red,
                          backgroundColor: colors.utilityToastColor,
                          duration: const Duration(seconds: 4),
                        );
                      } finally {
                        if (mounted) {
                          setState(() {
                            isLoadingPlans = false;
                          });
                        }
                      }
                    }
                  : null,
              child: Center(
                child: isLoadingPlans
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        "See Your Plans",
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
