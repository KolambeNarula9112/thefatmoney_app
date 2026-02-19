import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nb_utils/nb_utils.dart';

import '../../../../di/di.dart';
import '../../../data/models/users/user_model.dart';
import '../../../data/services/common_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/loan_controller.dart';
import '../model/loan_purpose_model.dart';
import 'applyloan/personal_details_view.dart';
import 'progress_bar.dart';

class LoanRequirementsView extends StatefulWidget {
  final identifier;
  const LoanRequirementsView({Key? key, this.identifier}) : super(key: key);
  @override
  _LoanRequirementsViewState createState() => _LoanRequirementsViewState();
}

class CustomSliderThumb extends RoundSliderThumbShape {
  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final Canvas canvas = context.canvas;

    final double thumbRadius = 8.5;
    final double borderWidth = 5;
    final Color borderColor = AppTheme.isLightTheme.value
        ? colors.blueColor.withOpacity(0.6)
        : colors.buttonGradient2;

    final Paint borderPaint = Paint()
      ..color = borderColor
      ..strokeWidth = borderWidth
      ..style = PaintingStyle.stroke;

    final Paint fillPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, thumbRadius + borderWidth / 2, borderPaint);
    canvas.drawCircle(center, thumbRadius, fillPaint);
  }
}

class _LoanRequirementsViewState extends State<LoanRequirementsView> {
  TextEditingController amountController = TextEditingController();
  final FocusNode _amountFocusNode = FocusNode();
  final LoanController loanController = Get.find<LoanController>();
  final List<double> tenureOptions = [3, 6, 9, 12, 24, 36, 48, 60];
  ValueNotifier<List<LoanPurposeRows>> purposes = ValueNotifier([]);
  final ValueNotifier<bool> isFormValid = ValueNotifier(false);

  int tenureIndex = 0;
  int currentStep = 1;
  final int totalSteps = 5;

  String? selectedPurpose;
  final FocusNode _purposeFocusNode = FocusNode();

  String _getFullTenureLabel(int months) {
    if (months == 12) return "1 Year";
    if (months % 12 == 0) return "${months ~/ 12} Years";
    return "$months Month";
  }

  String _getShortTenureLabel(int months) {
    if (months == 12) return "1Y";
    if (months % 12 == 0) return "${months ~/ 12}Y";
    return "${months}M";
  }

  Widget _buildAmountField() {
    final bool isFocused = _amountFocusNode.hasFocus;
    final bool hasAmount = amountController.text.trim().isNotEmpty;
    final Color borderColor =
        (isFocused || hasAmount) ? Colors.white : Colors.white.withOpacity(0.5);
    // final Color borderColor =
    //     isFocused ? Colors.white : Colors.white.withOpacity(0.5);

    return TextField(
      autofocus: true,
      controller: amountController,
      focusNode: _amountFocusNode,
      decoration: InputDecoration(
        labelText: 'Amount Required',
        labelStyle: TextStyle(
          // fontSize: 12.sp,
          color: Colors.white,
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w400,
        ),
        prefixIcon: Container(
          height: 28.h,
          width: 29.h,
          margin:
              EdgeInsets.only(left: 10.w, right: 10.w, top: 10.h, bottom: 10.h),
          padding: EdgeInsets.all(6.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4.0.r),
            color: Color(0xffECF5FF),
          ),
          child: Icon(Icons.currency_rupee, color: Colors.black, size: 16.sp),
        ),
        // contentPadding:
        //     EdgeInsets.symmetric(vertical: 10.0.h, horizontal: 10.w),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white, width: 1),
        ),
        floatingLabelBehavior: FloatingLabelBehavior.always,
      ),
      keyboardType: TextInputType.number,
      cursorColor: colors.buttonGradient2,
      style: GoogleFonts.poppins(
        // fontSize: 16.sp,
        fontWeight: FontWeight.w400,
        color: Colors.white,
      ),
    );
  }

  Widget _buildTenureSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Tenure',
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                  fontSize: 14.0.sp,
                  color: Colors.white),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.getSecondaryBackground(),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _getFullTenureLabel(tenureOptions[tenureIndex].toInt()),
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    fontSize: 14.0.sp,
                    color: Colors.white),
              ),
            ),
          ],
        ),
        SizedBox(height: 20.h),
        Container(
          margin: EdgeInsets.zero,
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 13,
              thumbShape: CustomSliderThumb(),
              overlayShape: SliderComponentShape.noOverlay,
              inactiveTrackColor: colors.progressBar.withOpacity(0.1),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 2.w),
              child: Slider(
                value: tenureIndex.toDouble(),
                min: 0,
                max: (tenureOptions.length - 1).toDouble(),
                label: _getFullTenureLabel(tenureOptions[tenureIndex].toInt()),
                activeColor: AppTheme.isLightTheme.value
                    ? colors.blueColor
                    : colors.white,
                onChanged: (value) {
                  setState(() {
                    tenureIndex = value.round();
                  });
                },
              ),
            ),
          ),
        ),
        SizedBox(height: 20.h),
        SizedBox(
          width: double.infinity,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.0.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: tenureOptions
                  .map((t) => Text(
                        _getShortTenureLabel(t.toInt()),
                        style: TextStyle(
                            fontSize: 12.sp, fontWeight: FontWeight.w500),
                      ))
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPurposeDropdown() {
    return ValueListenableBuilder<List<LoanPurposeRows>>(
      valueListenable: purposes,
      builder: (context, purposesValue, child) {
        final bool isFocused = _purposeFocusNode.hasFocus;
        final bool hasValue =
            selectedPurpose != null && selectedPurpose!.isNotEmpty;
        final Color borderColor = (isFocused || hasValue)
            ? Colors.white
            : Colors.white.withOpacity(0.5);

        return commonWidgets.commonDropdown<String>(
          value: selectedPurpose,
          focusNode: _purposeFocusNode,
          labelText: 'Purpose',
          hintText: 'Select Purpose',
          hintStyle: TextStyle(
            fontSize: 14.sp,
            color: Colors.white.withOpacity(0.5),
          ),
          isLoading: purposesValue.isEmpty,
          dropdownBackgroundColor: colors.iconContainer,
          items: purposesValue.map((purpose) {
            return DropdownMenuItem<String>(
              value: purpose.id,
              child: Text(
                purpose.name ?? '',
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w400,
                ),
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              selectedPurpose = value;
            });
            validateForm();
          },
          borderColor: borderColor,
        );
      },
    );
  }

  UserModel? getCurrentUser() {
    try {
      String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
      if (currentUserStr.isNotEmpty) {
        dynamic currentUserJson = jsonDecode(currentUserStr);
        return UserModel.fromJson(currentUserJson);
      }
    } catch (e) {
      print("Error getting current user: $e");
    }
    return null;
  }

  Widget _buildContinueButton() {
    return ValueListenableBuilder<bool>(
      valueListenable: isFormValid,
      builder: (context, allFieldsFilled, _) {
        return Opacity(
          opacity: allFieldsFilled ? 1.0 : 0.3,
          child: Container(
            width: double.infinity,
            child: commonWidgets.primaryButton(
              allFieldsFilled,
              eventName: "Continue",
              onTap: allFieldsFilled
                  ? () async {
                      if (amountController.text.trim().isEmpty) {
                        toast('Please enter the loan amount.');
                        return;
                      }

                      if (selectedPurpose == null &&
                          widget.identifier == 'personalLoan') {
                        toast('Please select a loan purpose.');
                        return;
                      }

                      await CommonService.postLoanApplications(data: {
                        "data": {
                          if (widget.identifier == 'personalLoan')
                            "purpose": selectedPurpose,
                          "amount": amountController.text,
                          "period": tenureOptions[tenureIndex].toInt(),
                        }
                      }).then((value) {
                        loanController.loanApplicationDetails.value = value;
                        locator<UserTracing>().trace(
                            "", ScreensTracing.personalDeatilScreen, "Next Button Tapped");
                        Get.to(() => PersonalDetailsView());
                      });
                    }
                  : null,
            ),
          ),
        );
      },
    );
  }

  fetch() async {
    try {
      purposes.value = [];
      await loanController.getLoanPurpose();

      final uniquePurposes = <String, LoanPurposeRows>{};
      for (final purpose in loanController.loanPurposeList) {
        if (purpose.id != null && purpose.id!.isNotEmpty) {
          uniquePurposes[purpose.id!] = purpose;
        }
      }

      purposes.value = uniquePurposes.values.toList();

      if (selectedPurpose != null &&
          !purposes.value
              .any((purpose) => purpose.identifier == selectedPurpose)) {
        setState(() {
          selectedPurpose = null;
        });
      }

      await loanController.getUserDetails();
    } catch (e) {
      print(e);
    }
  }

  @override
  void initState() {
    super.initState();
    selectedPurpose = null;
    fetch();
    amountController.addListener(validateForm);
    amountController.addListener(() {
      setState(() {});
    });
    _amountFocusNode.addListener(() {
      setState(() {});
    });
    _purposeFocusNode.addListener(() {
      setState(() {});
    });
  }

  void validateForm() {
    final hasAmount = amountController.text.trim().isNotEmpty;
    final requiresPurpose = widget.identifier == 'personalLoan';
    final isValid = hasAmount && (!requiresPurpose || selectedPurpose != null);
    isFormValid.value = isValid;
  }

  @override
  void dispose() {
    amountController.dispose();
    isFormValid.dispose();
    _purposeFocusNode.dispose();
    _amountFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: commonWidgets.settingAppbar(title: 'Loan Requirements'),
      body: Stack(
        children: [
          Container(
            height: Get.height * 1.05,
            width: Get.width * 1.05,
            decoration: AppTheme.maindashboardTheme,
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StepProgressIndicator(
                      currentStep: currentStep, totalSteps: totalSteps),
                  SizedBox(height: 25),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: ClampingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildAmountField(),
                          SizedBox(height: 25),
                          _buildTenureSection(),
                          if (widget.identifier == 'personalLoan') ...[
                            SizedBox(height: 25),
                            _buildPurposeDropdown(),
                          ],
                        ],
                      ),
                    ),
                  ),
                  _buildContinueButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
