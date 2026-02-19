import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';
import '../../../../di/di.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../loan/controllers/loan_controller.dart';
import 'financial_score_view.dart';
import '../../../utils/storage/prefs_key.dart';

class CalculateTFMScore extends StatefulWidget {
  CalculateTFMScore({super.key});

  @override
  State<CalculateTFMScore> createState() => _CalculateTFMScoreState();
}

class _CalculateTFMScoreState extends State<CalculateTFMScore> {
  final LoanController controller = Get.find<LoanController>();

  String? selectedTier;
  String? selectedResidenceType;
  String? selectedOccupationType;
  DateTime? selectedDob;
  int? calculatedAge;

  final cibilController = TextEditingController();
  final incomeController = TextEditingController();
  final aqbController = TextEditingController();
  final dobController = TextEditingController();

  final FocusNode cibilFocus = FocusNode();
  final FocusNode incomeFocus = FocusNode();
  final FocusNode aqbFocus = FocusNode();

  double _getOpacity({
    required FocusNode focusNode,
    required TextEditingController controller,
  }) {
    return focusNode.hasFocus || controller.text.isNotEmpty ? 1.0 : 0.8;
  }

  @override
  void initState() {
    super.initState();
    cibilController.addListener(() => setState(() {}));
    incomeController.addListener(() => setState(() {}));
    aqbController.addListener(() => setState(() {}));
    cibilFocus.addListener(() => setState(() {}));
    incomeFocus.addListener(() => setState(() {}));
    aqbFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    cibilFocus.dispose();
    incomeFocus.dispose();
    aqbFocus.dispose();
    dobController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: colors.blueColor,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: colors.blueColor),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedDob = picked;
        calculatedAge = _calculateAge(picked);
        dobController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  int _calculateAge(DateTime dob) {
    final today = DateTime.now();
    int age = today.year - dob.year;
    if (today.month < dob.month ||
        (today.month == dob.month && today.day < dob.day)) {
      age--;
    }
    return age;
  }

  bool get _allFieldsFilled {
    return calculatedAge != null &&
        selectedTier != null &&
        selectedResidenceType != null &&
        selectedOccupationType != null &&
        cibilController.text.isNotEmpty &&
        incomeController.text.isNotEmpty &&
        aqbController.text.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: commonWidgets.settingAppbar(title: 'Calculate Your TFM Score'),
      body: Container(
        height: Get.height,
        width: Get.width,
        decoration: AppTheme.updatedTheme,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 32.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 90.h),

                    /// DOB
                    Opacity(
                      opacity: selectedDob == null && dobController.text.isEmpty
                          ? 0.8
                          : 1.0,
                      child: commonWidgets.textField(
                        controller: dobController,
                        labelText: 'Date of Birth',
                        hintText: 'DD/MM/YYYY',
                        keyboardType: TextInputType.number,
                        inputFormat: [DateInputFormatter()],
                        labelStyle: TextStyle(color: Colors.white),
                        hintTextStyle: TextStyle(color: Colors.white),
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                        onChanged: (val) {
                          try {
                            final parsed =
                                DateFormat('dd/MM/yyyy').parseStrict(val);
                            final today = DateTime.now();
                            final todayDate =
                                DateTime(today.year, today.month, today.day);
                            final parsedDate =
                                DateTime(parsed.year, parsed.month, parsed.day);

                            if (parsedDate.isAfter(todayDate)) {
                              setState(() {
                                selectedDob = null;
                                calculatedAge = null;
                              });
                              Get.snackbar(
                                "Invalid Date",
                                "Date of birth cannot be in the future",
                                backgroundColor: Colors.red.withOpacity(0.7),
                                colorText: Colors.white,
                                duration: Duration(seconds: 2),
                              );
                              return;
                            }
                            setState(() {
                              selectedDob = parsed;
                              calculatedAge = _calculateAge(parsed);
                            });
                          } catch (e) {
                            setState(() {
                              selectedDob = null;
                              calculatedAge = null;
                            });
                          }
                        },
                        suffixIcon: GestureDetector(
                          onTap: () => _selectDate(context),
                          child: Icon(
                            Icons.calendar_today_outlined,
                            color: (selectedDob == null &&
                                    dobController.text.isEmpty)
                                ? Colors.white.withOpacity(0.5)
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 15.h),

                    /// Tier Dropdown
                    DropdownButtonFormField<String>(
                      value: selectedTier,
                      isExpanded: true,
                      hint: Text(
                        'Select location tier',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'Tier 1',
                          child: Text(
                            'Tier 1',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'Tier 2',
                          child: Text(
                            'Tier 2',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedTier = value;
                        });
                      },
                      decoration: InputDecoration(
                        labelText: 'Location Tier City',
                        labelStyle: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w400,
                        ),
                        hintText: 'Select location tier',
                        hintStyle: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontWeight: FontWeight.w400,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: BorderSide(
                            color: selectedTier != null
                                ? Colors.white
                                : Colors.white.withOpacity(0.5),
                            width: 1.0,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide:
                              BorderSide(color: Colors.white, width: 1.0),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: BorderSide(
                            color: selectedTier != null
                                ? Colors.white
                                : Colors.white.withOpacity(0.5),
                            width: 1.0,
                          ),
                        ),
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                        filled: true,
                        fillColor: Colors.transparent,
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 12.0, vertical: 16.0),
                      ),
                      dropdownColor: Colors.blue,
                      iconEnabledColor: selectedTier != null
                          ? Colors.white
                          : Colors.white.withOpacity(0.3),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.0,
                      ),
                    ),
                    SizedBox(height: 15.h),

                    /// CIBIL Field
                    Opacity(
                      opacity: _getOpacity(
                          focusNode: cibilFocus, controller: cibilController),
                      child: Focus(
                        focusNode: cibilFocus,
                        child: commonWidgets.textField(
                          controller: cibilController,
                          labelText: 'CIBIL Score',
                          hintText: 'Enter your CIBIL score',
                          keyboardType: TextInputType.number,
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                        ),
                      ),
                    ),
                    SizedBox(height: 15.h),
                    Text(
                      "Secure CIBIL Score Fetch",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                        fontSize: 12.sp,
                        height: 19 / 16,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      "Your data is protected with bank-level encryption. We'll fetch your latest CIBIL score from authorized bureaus.",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                        fontSize: 12.sp,
                        height: 16 / 12,
                        color: Colors.white.withOpacity(0.5),
                      ),
                    ),
                    SizedBox(height: 15.h),

                    /// Residence Type Dropdown
                    DropdownButtonFormField<String>(
                      value: selectedResidenceType,
                      isExpanded: true,
                      hint: Text(
                        'Select residence type',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'Owned',
                          child: Text(
                            'Owned',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'Rented >= 2 years',
                          child: Text(
                            'Rented >= 2 years',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'Rented < 2 years',
                          child: Text(
                            'Rented < 2 years',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedResidenceType = value;
                        });
                      },
                      decoration: InputDecoration(
                        labelText: 'Residence Type',
                        labelStyle: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w400,
                        ),
                        hintText: 'Select residence type',
                        hintStyle: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontWeight: FontWeight.w400,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: BorderSide(
                            color: selectedResidenceType != null
                                ? Colors.white
                                : Colors.white.withOpacity(0.5),
                            width: 1.0,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide:
                              BorderSide(color: Colors.white, width: 1.0),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: BorderSide(
                            color: selectedResidenceType != null
                                ? Colors.white
                                : Colors.white.withOpacity(0.5),
                            width: 1.0,
                          ),
                        ),
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                        filled: true,
                        fillColor: Colors.transparent,
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 12.0, vertical: 16.0),
                      ),
                      dropdownColor: Colors.blue,
                      iconEnabledColor: selectedResidenceType != null
                          ? Colors.white
                          : Colors.white.withOpacity(0.3),
                      style: TextStyle(
                        color: selectedResidenceType != null
                            ? Colors.white
                            : Colors.white.withOpacity(0.3),
                        fontSize: 14.0,
                      ),
                    ),
                    SizedBox(height: 15.h),

                    /// Income Field
                    Opacity(
                      opacity: _getOpacity(
                          focusNode: incomeFocus, controller: incomeController),
                      child: Focus(
                        focusNode: incomeFocus,
                        child: commonWidgets.textField(
                          controller: incomeController,
                          labelText: 'Monthly Salary Income',
                          hintText: 'Enter monthly salary income',
                          keyboardType: TextInputType.number,
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                        ),
                      ),
                    ),
                    SizedBox(height: 15.h),

                    /// AQB Field
                    Opacity(
                      opacity: _getOpacity(
                          focusNode: aqbFocus, controller: aqbController),
                      child: Focus(
                        focusNode: aqbFocus,
                        child: commonWidgets.textField(
                          controller: aqbController,
                          labelText: 'Avg. Quarterly Balance',
                          hintText: 'Enter avg. quarterly balance',
                          keyboardType: TextInputType.number,
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                        ),
                      ),
                    ),
                    SizedBox(height: 15.h),

                    /// Occupation Dropdown
                    DropdownButtonFormField<String>(
                      value: selectedOccupationType,
                      isExpanded: true,
                      hint: Text(
                        'Select occupation type',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'Salaried',
                          child: Text(
                            'Salaried',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'Self occupied',
                          child: Text(
                            'Self occupied',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedOccupationType = value;
                        });
                      },
                      decoration: InputDecoration(
                        labelText: 'Occupation type',
                        labelStyle: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w400,
                        ),
                        hintText: 'Select occupation type',
                        hintStyle: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontWeight: FontWeight.w400,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: BorderSide(
                            color: selectedOccupationType != null
                                ? Colors.white
                                : Colors.white.withOpacity(0.5),
                            width: 1.0,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide:
                              BorderSide(color: Colors.white, width: 1.0),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: BorderSide(
                            color: selectedOccupationType != null
                                ? Colors.white
                                : Colors.white.withOpacity(0.5),
                            width: 1.0,
                          ),
                        ),
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                        filled: true,
                        fillColor: Colors.transparent,
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 12.0, vertical: 16.0),
                      ),
                      dropdownColor: Colors.blue,
                      iconEnabledColor: selectedOccupationType != null
                          ? Colors.white
                          : Colors.white.withOpacity(0.3),
                      style: TextStyle(
                        color: selectedOccupationType != null
                            ? Colors.white
                            : Colors.white.withOpacity(0.3),
                        fontSize: 14.0,
                      ),
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              child: _buildContinueButton(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContinueButton() {
    return Obx(() {
      final isEnabled = _allFieldsFilled && !controller.isTfmScoreLoading.value;
      return Opacity(
        opacity: isEnabled ? 1.0 : 0.7,
        child: commonWidgets.primaryButton(
          isEnabled,
          eventName: controller.isTfmScoreLoading.value ? 'Submit' : 'Submit',
          onTap: isEnabled
              ? () async {
                  String? userId;
                  if (controller.userDetailsModel.value?.user != null) {
                    final user = controller.userDetailsModel.value!.user;
                    final parsed = user is String ? jsonDecode(user) : user;
                    userId = parsed['_id'];
                  } else if (box.read(PrefsKey.currentUser) != null) {
                    final fallbackUser = box.read(PrefsKey.currentUser);
                    final parsed = fallbackUser is String
                        ? jsonDecode(fallbackUser)
                        : fallbackUser;
                    userId = parsed['_id'];
                  }

                  final requestData = {
                    "userId": userId,
                    "Age": calculatedAge,
                    "Location": selectedTier,
                    "CIBIL Score": int.tryParse(cibilController.text) ?? 700,
                    "Residence Type": selectedResidenceType,
                    "Monthly Salary/ Income":
                        int.tryParse(incomeController.text) ?? 0,
                    "AQB (Average Quarterly Balance)":
                        int.tryParse(aqbController.text) ?? 0,
                    "Occupation Type": selectedOccupationType,
                  };

                  final success = await controller.postTfmScore(requestData);

                  if (success) {
                    locator<UserTracing>().trace(
                        "", ScreensTracing.financialScoreScreen, "Continue Button Tapped");
                    Get.to(() => FinancialScoreView());
                  } else {
                    Get.snackbar(
                      "TFM Score Error",
                      controller.tfmScoreError.value,
                      backgroundColor: Colors.red.withOpacity(0.7),
                      colorText: Colors.white,
                    );
                  }
                }
              : null,
        ),
      );
    });
  }
}

class DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text.replaceAll('/', '');
    if (text.length > 8) text = text.substring(0, 8);

    var buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      if ((i == 1 || i == 3) && i != text.length - 1) {
        buffer.write('/');
      }
    }
    return TextEditingValue(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: buffer.length),
    );
  }
}
