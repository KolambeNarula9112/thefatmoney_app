import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import '../../../../../di/di.dart';
import '../../../../data/models/users/user_model.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/storage/prefs_key.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../controllers/loan_controller.dart';
import '../../model/user_details_model.dart';
import '../progress_bar.dart';
import 'address_details_view.dart';

class PersonalDetailsView extends StatefulWidget {
  @override
  _PersonalDetailsViewState createState() => _PersonalDetailsViewState();
}

class _PersonalDetailsViewState extends State<PersonalDetailsView> {
  final LoanController loanController = Get.find<LoanController>();
  final TextEditingController panController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController fatherNameController = TextEditingController();
  final TextEditingController motherNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final ValueNotifier<bool> isFormValid = ValueNotifier(false);

  String? selectedGender;
  String? selectedMaritalStatus;

  final int currentStep = 2;
  final int totalSteps = 5;

  final List<String> genders = ['Male', 'Female', 'Other'];
  final List<String> maritalStatuses = ['Single', 'Married', 'Divorced'];

  FocusNode motherNameFocusNode = FocusNode();
  FocusNode emailFocusNode = FocusNode();
  FocusNode maritalStatusFocusNode = FocusNode();
  FocusNode genderFocusNode = FocusNode(); // add this line

  Future<void> _selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        dobController.text = "${picked.day}/${picked.month}/${picked.year}";
      });
    }
  }

  void validateForm() {
    final pan = panController.text.trim();
    final dob = dobController.text.trim();
    final fullName = fullNameController.text.trim();
    final father = fatherNameController.text.trim();
    final mother = motherNameController.text.trim();
    final email = emailController.text.trim();

    final bool filled = pan.isNotEmpty &&
        dob.isNotEmpty &&
        fullName.isNotEmpty &&
        selectedGender != null &&
        father.isNotEmpty &&
        mother.isNotEmpty &&
        selectedMaritalStatus != null &&
        email.isNotEmpty;

    isFormValid.value = filled;
  }

  late UserModel currentUser;

  @override
  void initState() {
    super.initState();
    panController.addListener(validateForm);
    dobController.addListener(validateForm);
    fullNameController.addListener(validateForm);
    fatherNameController.addListener(validateForm);
    motherNameController.addListener(validateForm);
    emailController.addListener(validateForm);
    motherNameController.addListener(() {
      setState(() {});
    });
    emailController.addListener(() {
      setState(() {});
    });
    motherNameFocusNode.addListener(() {
      setState(() {});
    });
    emailFocusNode.addListener(() {
      setState(() {});
    });
    String currentUserStr = box.read(PrefsKey.currentUser);
    dynamic currentUserJson = jsonDecode(currentUserStr);
    UserModel currentUser = UserModel.fromJson(currentUserJson);
    panController.text = currentUser.pan ?? '';
    dobController.text = currentUser.dob ?? '';
    fullNameController.text = currentUser.fullName ?? '';
    if (loanController.userDetailsModel.value != null) {
      UserDetailsModel? userDetailsModel =
          loanController.userDetailsModel.value;
      if (userDetailsModel?.personalDetails != null) {
        panController.text =
            userDetailsModel?.personalDetails?.pan.toString() ?? '';
        dobController.text = userDetailsModel?.personalDetails?.dob ?? '';
        fullNameController.text =
            userDetailsModel?.personalDetails?.fullName ?? "";
        selectedGender = userDetailsModel?.personalDetails?.gender;
        fatherNameController.text =
            userDetailsModel?.personalDetails?.fatherName ?? '';
        motherNameController.text =
            userDetailsModel?.personalDetails?.motherName ?? '';
        selectedMaritalStatus =
            userDetailsModel?.personalDetails?.maritalStatus;
        emailController.text = userDetailsModel?.personalDetails?.email ?? '';
      }
    }
    // Initialize any data or state here if needed
  }

  @override
  void dispose() {
    panController.dispose();
    dobController.dispose();
    fullNameController.dispose();
    fatherNameController.dispose();
    motherNameController.dispose();
    emailController.dispose();
    isFormValid.dispose();
    motherNameFocusNode.dispose();
    emailFocusNode.dispose();
    maritalStatusFocusNode.dispose();
    genderFocusNode.dispose(); // add this line
    super.dispose();
  }

  Widget _buildContinueButton() {
    return ValueListenableBuilder<bool>(
      valueListenable: isFormValid,
      builder: (context, isEnabled, _) {
        return Opacity(
          opacity: isEnabled ? 1.0 : 0.3,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: commonWidgets.primaryButton(
              isEnabled,
              eventName: 'Continue',
              onTap: isEnabled
                  ? () async {
                      // Validations
                      if (panController.text.trim().isEmpty ||
                          dobController.text.trim().isEmpty ||
                          fullNameController.text.trim().isEmpty ||
                          selectedGender == null ||
                          fatherNameController.text.trim().isEmpty ||
                          motherNameController.text.trim().isEmpty ||
                          selectedMaritalStatus == null ||
                          emailController.text.trim().isEmpty) {
                        toast("Please fill all the fields.");
                        return;
                      }

                      // PAN format check
                      final panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$');
                      if (!panRegex.hasMatch(panController.text.trim())) {
                        toast("Please enter a valid PAN number.");
                        return;
                      }

                      // Email format check
                      final emailRegex =
                          RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                      if (!emailRegex.hasMatch(emailController.text.trim())) {
                        toast("Please enter a valid email address.");
                        return;
                      }

                      try {
                        final parts = dobController.text.trim().split('/');
                        final dob = DateTime(int.parse(parts[2]),
                            int.parse(parts[1]), int.parse(parts[0]));
                        final age =
                            DateTime.now().difference(dob).inDays ~/ 365;
                        if (age < 18) {
                          toast("You must be at least 18 years old.");
                          return;
                        }
                      } catch (e) {
                        toast("Please enter a valid date of birth.");
                        return;
                      }

                      await loanController.updateUserDetails(data: {
                        "data": {
                          "personalDetails": {
                            "pan": panController.text,
                            "dob": dobController.text,
                            "fullName": fullNameController.text,
                            "gender": selectedGender,
                            "fatherName": fatherNameController.text,
                            "motherName": motherNameController.text,
                            "maritalStatus": selectedMaritalStatus,
                            "emailId": emailController.text,
                          }
                        }
                      }, quiet: true).then((value) async {
                        if (value == true) {
                          locator<UserTracing>().trace("",
                              ScreensTracing.addressDetailScreen, "Next Button Tapped");
                          Get.to(() => AddressDetailsView());
                        }
                      });
                    }
                  : null,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: commonWidgets.settingAppbar(title: 'Personal Details'),
      body: Stack(
        children: [
          Container(
            height: Get.height,
            width: Get.width,
            decoration: AppTheme.maindashboardTheme,
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: <Widget>[
                          StepProgressIndicator(
                              currentStep: currentStep, totalSteps: totalSteps),
                          const SizedBox(height: 25),
                          Opacity(
                            opacity: 0.5,
                            child: commonWidgets.textField(
                              controller: panController,
                              labelText: 'PAN No.',
                              hintText: '',
                              readOnly: panController.text.isNotEmpty,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Opacity(
                            opacity: 0.5,
                            child: commonWidgets.textField(
                              controller: dobController,
                              readOnly: dobController.text.isNotEmpty,
                              labelText: 'Date of Birth',
                              hintText: 'DD/MM/YYYY',
                              keyboardType: TextInputType.datetime,
                              labelStyle: TextStyle(color: Colors.white),
                              hintTextStyle: TextStyle(color: Colors.white),
                              suffixIcon: GestureDetector(
                                onTap: dobController.text.isEmpty
                                    ? () => _selectDate(context)
                                    : null,
                                child: const Icon(Icons.calendar_today_outlined,
                                    color: Colors.white),
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),
                          Opacity(
                            opacity: 0.5,
                            child: commonWidgets.textField(
                              controller: fullNameController,
                              labelText: 'Full Name',
                              hintText: '',
                              readOnly: fullNameController.text.isNotEmpty,
                            ),
                          ),
                          const SizedBox(height: 15),
                          // Use commondropdown for Gender (readonly)
                          AbsorbPointer(
                            absorbing: true,
                            child: Opacity(
                              opacity: 0.5,
                              child: commonWidgets.commonDropdown<String>(
                                value: selectedGender == "M"
                                    ? "Male"
                                    : selectedGender == "F"
                                        ? "Female"
                                        : selectedGender == "O"
                                            ? "Other"
                                            : selectedGender,
                                items: genders
                                    .map((item) => DropdownMenuItem<String>(
                                          value: item,
                                          child: Text(item),
                                        ))
                                    .toList(),
                                onChanged: (_) {},
                                focusNode: genderFocusNode,
                                labelText: 'Gender',
                                hintText: 'Select',
                                borderColor: Colors.white.withOpacity(0.5),
                                dropdownBackgroundColor: colors.iconContainer,
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),
                          Opacity(
                            opacity: 0.5,
                            child: commonWidgets.textField(
                              controller: fatherNameController,
                              labelText: 'Father\'s Name',
                              hintText: '',
                              readOnly: fatherNameController.text.isNotEmpty,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Builder(
                            builder: (context) {
                              final bool isFocused =
                                  motherNameFocusNode.hasFocus;
                              final bool hasValue =
                                  motherNameController.text.trim().isNotEmpty;
                              final Color borderColor = (isFocused || hasValue)
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.5);
                              return TextField(
                                focusNode: motherNameFocusNode,
                                controller: motherNameController,
                                decoration: InputDecoration(
                                  labelText: "Mother's Name",
                                  labelStyle: TextStyle(
                                    // fontSize: 15.sp,
                                    color: Colors.white,
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w400,
                                  ),
                                  hintText: 'Enter Mother\'s Name',
                                  hintStyle: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w400,
                                    color: colors.white.withOpacity(0.5),
                                  ),
                                  // contentPadding: EdgeInsets.symmetric(
                                  //     vertical: 10.h, horizontal: 10.w),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8.r),
                                    borderSide: BorderSide(
                                        color: borderColor, width: 1),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8.r),
                                    borderSide: BorderSide(
                                        color: borderColor, width: 1),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8.r),
                                    borderSide: BorderSide(
                                        color: Colors.white, width: 1),
                                  ),
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                ),
                                keyboardType: TextInputType.text,
                                style: TextStyle(
                                  // fontSize: 16.sp,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.white,
                                ),
                                cursorColor: colors.buttonGradient2,
                              );
                            },
                          ),
                          const SizedBox(height: 15),
                          AbsorbPointer(
                            absorbing: true,
                            child: Opacity(
                              child: commonWidgets.commonDropdown<String>(
                                value: selectedMaritalStatus,
                                dropdownBackgroundColor: colors.iconContainer,
                                items: maritalStatuses
                                    .map((item) => DropdownMenuItem<String>(
                                          value: item,
                                          child: Text(item),
                                        ))
                                    .toList(),
                                onChanged: (value) {
                                  setState(() {
                                    selectedMaritalStatus = value;
                                  });
                                  validateForm();
                                },
                                focusNode: maritalStatusFocusNode,
                                labelText: 'Marital Status',
                                hintText: 'Select',
                                borderColor: Colors.white.withOpacity(1.0),
                              ),
                              opacity: 0.5,
                            ),
                          ),

                          const SizedBox(height: 15),
                          Builder(
                            builder: (context) {
                              final bool isFocused = emailFocusNode.hasFocus;
                              final bool hasValue =
                                  emailController.text.trim().isNotEmpty;
                              final Color borderColor = (isFocused || hasValue)
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.5);
                              return TextField(
                                focusNode: emailFocusNode,
                                controller: emailController,
                                decoration: InputDecoration(
                                  labelText: 'Email ID',
                                  labelStyle: TextStyle(
                                    // fontSize: 12.sp,
                                    color: Colors.white,
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w400,
                                  ),
                                  hintText: 'Enter your email id.',
                                  hintStyle: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w400,
                                    color: colors.white.withOpacity(0.5),
                                  ),
                                  // contentPadding: EdgeInsets.symmetric(
                                  //     vertical: 10.0.h, horizontal: 10.w),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8.r),
                                    borderSide: BorderSide(
                                        color: borderColor, width: 1),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8.r),
                                    borderSide: BorderSide(
                                        color: borderColor, width: 1),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8.r),
                                    borderSide: BorderSide(
                                        color: Colors.white, width: 1),
                                  ),
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                ),
                                keyboardType: TextInputType.text,
                                style: TextStyle(
                                  // fontSize: 16.sp,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.white,
                                ),
                                cursorColor: colors.buttonGradient2,
                              );
                            },
                          ),
                          SizedBox(
                            height: 30.h,
                          )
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

  Widget _buildDropdown(String label, String hint, List<String> items,
      String? selectedItem, ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        dropdownColor: colors.iconContainer,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            fontSize: 18,
            color: Colors.white,
            fontWeight: FontWeight.w400,
          ),
          // filled: true,
          // fillColor: colors.iconContainer.withOpacity(0.3),
          // border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: BorderSide(
              color: Colors.white,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: BorderSide(color: Colors.white),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: BorderSide(color: Colors.white),
          ),
          floatingLabelBehavior: FloatingLabelBehavior.always,
        ),
        value: selectedItem,
        hint: Text(
          hint,
          style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: colors.white.withOpacity(0.5)),
        ),
        items: items
            .map((item) => DropdownMenuItem(
                  value: item,
                  child: Text(item),
                ))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}
