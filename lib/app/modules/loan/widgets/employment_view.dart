import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../di/di.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/loan_controller.dart';
import '../model/user_details_model.dart';
import 'applyloan/document_view.dart';
import 'progress_bar.dart';

class EmploymentController extends GetxController {
  var employmentType = 'Self Employed'.obs;
  var companyType = ''.obs;
  var jobProfile = ''.obs;
  var firmType = ''.obs;
  final TextEditingController companyNameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController monthlySalaryController = TextEditingController();
  final TextEditingController workEmailController = TextEditingController();
  final TextEditingController yearsOfExperienceController =
      TextEditingController();
  final TextEditingController dateOfIncorporationController =
      TextEditingController();
  final TextEditingController incomeITRController = TextEditingController();
}

class EmploymentView extends StatefulWidget {
  @override
  State<EmploymentView> createState() => _EmploymentViewState();
}

class _EmploymentViewState extends State<EmploymentView> {
  final EmploymentController controller = Get.put(EmploymentController());
  final LoanController loanController = Get.find<LoanController>();

  final int currentStep = 4;

  final int totalSteps = 5;

  final FocusNode companyTypeFocusNode = FocusNode();
  final FocusNode jobProfileFocusNode = FocusNode();
  final FocusNode firmTypeFocusNode = FocusNode();
  final FocusNode employmentTypeFocusNode = FocusNode();
  final FocusNode firmNameFocusNode = FocusNode();
  final FocusNode incomeITRFocusNode = FocusNode();
  final FocusNode emailFocusNode = FocusNode();
  final FocusNode companyNameFocusNode = FocusNode();
  final FocusNode addressFocusNode = FocusNode();
  final FocusNode salaryFocusNode = FocusNode();
  final FocusNode yearsOfExperienceFocusNode = FocusNode();

  @override
  void initState() {
    // Add listeners to controllers to update UI when text changes
    controller.companyNameController.addListener(() {
      setState(() {});
    });
    controller.addressController.addListener(() {
      setState(() {});
    });
    controller.monthlySalaryController.addListener(() {
      setState(() {});
    });
    controller.workEmailController.addListener(() {
      setState(() {});
    });
    controller.yearsOfExperienceController.addListener(() {
      setState(() {});
    });
    controller.dateOfIncorporationController.addListener(() {
      setState(() {});
    });
    controller.incomeITRController.addListener(() {
      setState(() {});
    });

    yearsOfExperienceFocusNode.addListener(() {
      setState(() {});
    });
    super.initState();
    if (loanController.userDetailsModel.value != null) {
      UserDetailsModel? userDetailsModel =
          loanController.userDetailsModel.value;
      if (userDetailsModel?.employmentDetails != null) {
        EmploymentDetails? employmentDetails =
            userDetailsModel?.employmentDetails;
        controller.employmentType.value =
            employmentDetails?.employmentType ?? '';
        controller.companyNameController.text =
            employmentDetails?.companyName ?? "";
        controller.addressController.text = employmentDetails?.address ?? "";
        controller.companyType.value = employmentDetails?.companyType ?? '';
        controller.jobProfile.value = employmentDetails?.jobProfile ?? "";
        controller.monthlySalaryController.text =
            employmentDetails?.monthlySalary ?? "";
        controller.workEmailController.text =
            employmentDetails?.workEmailId ?? "";
        controller.yearsOfExperienceController.text =
            employmentDetails?.yearsOfExperience ?? "";
        controller.firmType.value = employmentDetails?.firmType ?? '';
        controller.dateOfIncorporationController.text =
            employmentDetails?.dateOfIncorporation ?? "";
        controller.incomeITRController.text =
            employmentDetails?.incomeAsPerITR ?? "";
      }
      firmNameFocusNode.addListener(() {
        setState(() {});
      });

      incomeITRFocusNode.addListener(() {
        setState(() {});
      });

      companyNameFocusNode.addListener(() {
        setState(() {});
      });

      addressFocusNode.addListener(() {
        setState(() {});
      });

      salaryFocusNode.addListener(() {
        setState(() {});
      });
    }
  }

  @override
  void dispose() {
    // Remove listeners and dispose controllers/focus nodes
    controller.companyNameController.removeListener(() {});
    controller.addressController.removeListener(() {});
    controller.monthlySalaryController.removeListener(() {});
    controller.workEmailController.removeListener(() {});
    controller.yearsOfExperienceController.removeListener(() {});
    controller.dateOfIncorporationController.removeListener(() {});
    controller.incomeITRController.removeListener(() {});

    firmNameFocusNode.dispose();
    salaryFocusNode.dispose();
    addressFocusNode.dispose();
    companyNameFocusNode.dispose();
    incomeITRFocusNode.dispose();
    companyTypeFocusNode.dispose();
    jobProfileFocusNode.dispose();
    firmTypeFocusNode.dispose();
    yearsOfExperienceFocusNode.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        controller.dateOfIncorporationController.text =
            "${picked.day}/${picked.month}/${picked.year}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: commonWidgets.settingAppbar(title: 'Employment'),
      body: Stack(
        children: [
          Container(
              height: Get.height,
              width: Get.width,
              decoration: AppTheme.maindashboardTheme),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StepProgressIndicator(
                              currentStep: currentStep, totalSteps: totalSteps),
                          const SizedBox(height: 25),
                          _buildEmploymentTypeDropdown(),
                          const SizedBox(height: 15),
                          Obx(() =>
                              controller.employmentType.value == "Salaried"
                                  ? _buildEmploymentForm()
                                  : _buildSelfEmployedForm()),
                          const SizedBox(height: 15),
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

  Widget _buildEmploymentTypeDropdown() {
    final employmentTypes = ['Salaried', 'Self-Employed'];

    return Obx(() {
      // Determine if the field is active (focused or has value)
      bool isActive = employmentTypeFocusNode.hasFocus ||
          controller.employmentType.value.isNotEmpty;
      double borderOpacity = isActive ? 1.0 : 0.5;

      return commonWidgets.commonDropdown<String>(
        value: controller.employmentType.value.isEmpty
            ? null
            : controller.employmentType.value,
        focusNode: employmentTypeFocusNode,
        labelText: 'Employment Type',
        hintText: 'Select Employment Type',
        hintStyle: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w400),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        dropdownBackgroundColor: colors.iconContainer,
        borderColor: Colors.white.withOpacity(borderOpacity),
        items: employmentTypes.map((type) {
          return DropdownMenuItem<String>(
            value: type,
            child: Text(
              type,
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          );
        }).toList(),
        onChanged: (val) {
          controller.employmentType.value = val ?? '';
        },
      );
    });
  }

  Widget _buildCompanyTypeDropdown() {
    final companyTypes = ['Private', 'Government', 'Startup'];

    return Obx(() {
      return commonWidgets.commonDropdown<String>(
        value: controller.companyType.value.isEmpty
            ? null
            : controller.companyType.value,
        focusNode: companyTypeFocusNode,
        labelText: 'Company Type',
        borderColor: Colors.white,
        hintText: 'Select Company Type',
        floatingLabelBehavior: FloatingLabelBehavior.always,
        hintStyle: TextStyle(
          fontSize: 14.sp,
          color: Colors.white.withOpacity(0.5),
        ),
        dropdownBackgroundColor: colors.iconContainer,
        items: companyTypes.map((type) {
          return DropdownMenuItem<String>(
            value: type,
            child: Text(
              type,
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          );
        }).toList(),
        onChanged: (val) {
          controller.companyType.value = val ?? '';
        },
      );
    });
  }

  Widget _buildJobProfileDropdown() {
    final jobProfiles = ['Developer', 'Manager', 'Analyst'];

    return Obx(() {
      return commonWidgets.commonDropdown<String>(
        value: controller.jobProfile.value.isEmpty
            ? null
            : controller.jobProfile.value,
        focusNode: jobProfileFocusNode,
        labelText: 'Job Profile',
        hintText: 'Select Job Profile',
        floatingLabelBehavior: FloatingLabelBehavior.always,
        borderColor: Colors.white,
        hintStyle: TextStyle(
          fontSize: 14.sp,
          color: Colors.white.withOpacity(0.5),
        ),
        dropdownBackgroundColor: colors.iconContainer,
        items: jobProfiles.map((profile) {
          return DropdownMenuItem<String>(
            value: profile,
            child: Text(
              profile,
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          );
        }).toList(),
        onChanged: (val) {
          controller.jobProfile.value = val ?? '';
        },
      );
    });
  }

  Widget _buildFirmTypeDropdown() {
    final firmTypes = ['Proprietorship', 'Partnership', 'LLP', 'Pvt Ltd'];

    return Obx(() {
      return commonWidgets.commonDropdown<String>(
        value: controller.firmType.value.isEmpty
            ? null
            : controller.firmType.value,
        focusNode: firmTypeFocusNode,
        labelText: 'Firm Type',
        floatingLabelBehavior: FloatingLabelBehavior.always,
        hintText: 'Select Firm Type',
        hintStyle: TextStyle(
          fontSize: 14.sp,
          color: Colors.white.withOpacity(0.5),
        ),
        dropdownBackgroundColor: colors.iconContainer,
        borderColor: Colors.white,
        items: firmTypes.map((type) {
          return DropdownMenuItem<String>(
            value: type,
            child: Text(
              type,
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          );
        }).toList(),
        onChanged: (val) {
          controller.firmType.value = val ?? '';
        },
      );
    });
  }

  Widget _buildEmploymentForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // commonWidgets.textField(
        //   controller: controller.companyNameController,
        //   labelText: "Company Name",
        //   hintText: "Enter company name",
        //   floatingLabelBehavior: FloatingLabelBehavior.always,
        //   enabled: true,
        //   labelStyle: TextStyle(color: Colors.white),
        //   hintTextStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
        //   floatingLabelStyle: TextStyle(color: Colors.white),
        //   style: TextStyle(
        //     fontSize: 14.sp,
        //     fontWeight: FontWeight.w400,
        //     color: Colors.white,
        //   ),
        // ),

        TextFormField(
          focusNode: companyNameFocusNode,
          controller: controller.companyNameController,
          inputFormatters: [
            FilteringTextInputFormatter.deny(RegExp(r'\s')),
          ],
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
          decoration: InputDecoration(
            labelText: "Company Name",
            hintText: "Enter company name",
            floatingLabelBehavior: FloatingLabelBehavior.always,
            labelStyle: TextStyle(color: Colors.white),
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
            floatingLabelStyle: TextStyle(color: Colors.white),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: Colors.white.withOpacity(
                  companyNameFocusNode.hasFocus ||
                          controller.companyNameController.text.isNotEmpty
                      ? 1.0
                      : 0.5,
                ),
                width: 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: const BorderSide(
                color: Colors.white,
                width: 1.0,
              ),
            ),
            // contentPadding:
            //     const EdgeInsets.symmetric(horizontal: 13, vertical: 16),
          ),
        ),
        const SizedBox(height: 15),
        TextFormField(
          focusNode: addressFocusNode,
          controller: controller.addressController,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
          decoration: InputDecoration(
            labelText: "Address",
            hintText: "Enter address",
            floatingLabelBehavior: FloatingLabelBehavior.always,
            labelStyle: TextStyle(color: Colors.white),
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
            floatingLabelStyle: TextStyle(color: Colors.white),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: Colors.white.withOpacity(
                  addressFocusNode.hasFocus ||
                          controller.addressController.text.isNotEmpty
                      ? 1.0
                      : 0.5,
                ),
                width: 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: Colors.white,
                width: 1.0,
              ),
            ),
          ),
        ),
        const SizedBox(height: 15),
        _buildCompanyTypeDropdown(),
        const SizedBox(height: 15),
        _buildJobProfileDropdown(),
        const SizedBox(height: 15),
        TextFormField(
          focusNode: salaryFocusNode,
          controller: controller.monthlySalaryController,
          keyboardType: TextInputType.number,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
          decoration: InputDecoration(
            labelText: "Monthly Salary",
            hintText: "Enter monthly salary",
            floatingLabelBehavior: FloatingLabelBehavior.always,
            labelStyle: TextStyle(color: Colors.white),
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
            floatingLabelStyle: TextStyle(color: Colors.white),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: Colors.white.withOpacity(
                  salaryFocusNode.hasFocus ||
                          controller.monthlySalaryController.text.isNotEmpty
                      ? 1.0
                      : 0.5,
                ),
                width: 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: const BorderSide(
                color: Colors.white,
                width: 1.0,
              ),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 13, vertical: 16),
          ),
        ),
        const SizedBox(height: 15),
        TextFormField(
          focusNode: emailFocusNode,
          controller: controller.workEmailController,
          keyboardType: TextInputType.emailAddress,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
          decoration: InputDecoration(
            labelText: "Work Email ID",
            hintText: "Enter work email",
            floatingLabelBehavior: FloatingLabelBehavior.always,
            labelStyle: TextStyle(color: Colors.white),
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
            floatingLabelStyle: TextStyle(color: Colors.white),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: Colors.white.withOpacity(
                  emailFocusNode.hasFocus ||
                          controller.workEmailController.text.isNotEmpty
                      ? 1.0
                      : 0.5,
                ),
                width: 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: const BorderSide(
                color: Colors.white,
                width: 1.0,
              ),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 13, vertical: 16),
          ),
        ),
        const SizedBox(height: 15),
        TextFormField(
          focusNode: yearsOfExperienceFocusNode,
          controller: controller.yearsOfExperienceController,
          keyboardType: TextInputType.number,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
          decoration: InputDecoration(
            labelText: "Years of Experience",
            hintText: "Enter years of experience",
            floatingLabelBehavior: FloatingLabelBehavior.always,
            labelStyle: TextStyle(color: Colors.white),
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
            floatingLabelStyle: TextStyle(color: Colors.white),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: Colors.white.withOpacity(
                  yearsOfExperienceFocusNode.hasFocus ||
                          controller.yearsOfExperienceController.text.isNotEmpty
                      ? 1.0
                      : 0.5,
                ),
                width: 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: const BorderSide(
                color: Colors.white,
                width: 1.0,
              ),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 13, vertical: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildSelfEmployedForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          focusNode: firmNameFocusNode,
          controller: controller.companyNameController,
          inputFormatters: [
            FilteringTextInputFormatter.deny(RegExp(r'\s')),
          ],
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
          decoration: InputDecoration(
            labelText: "Firm Name",
            hintText: "Enter firm name",
            floatingLabelBehavior: FloatingLabelBehavior.always,
            labelStyle: TextStyle(color: Colors.white),
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
            floatingLabelStyle: TextStyle(color: Colors.white),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: Colors.white.withOpacity(
                  firmNameFocusNode.hasFocus ||
                          controller.companyNameController.text.isNotEmpty
                      ? 1.0
                      : 0.5,
                ),
                width: 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: const BorderSide(
                color: Colors.white,
                width: 1.0,
              ),
            ),
          ),
        ),
        const SizedBox(height: 15),
        TextFormField(
          focusNode: addressFocusNode,
          controller: controller.addressController,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
          decoration: InputDecoration(
            labelText: "Address",
            hintText: "Enter address",
            floatingLabelBehavior: FloatingLabelBehavior.always,
            labelStyle: TextStyle(color: Colors.white),
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
            floatingLabelStyle: TextStyle(color: Colors.white),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: Colors.white.withOpacity(
                  addressFocusNode.hasFocus ||
                          controller.addressController.text.isNotEmpty
                      ? 1.0
                      : 0.5,
                ),
                width: 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: Colors.white,
                width: 1.0,
              ),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 13, vertical: 16),
          ),
        ),
        const SizedBox(height: 15),
        _buildFirmTypeDropdown(),
        const SizedBox(height: 15),
        TextFormField(
          readOnly: true,
          controller: controller.dateOfIncorporationController,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
          decoration: InputDecoration(
            labelText: 'Date of Incorporation',
            hintText: 'DD/MM/YYYY',
            floatingLabelBehavior: FloatingLabelBehavior.always,
            labelStyle: TextStyle(color: Colors.white),
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
            floatingLabelStyle: TextStyle(color: Colors.white),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: Colors.white.withOpacity(1.0),
                width: 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: Colors.white.withOpacity(1.0),
                width: 1.0,
              ),
            ),
            // contentPadding:
            //     const EdgeInsets.symmetric(horizontal: 13, vertical: 16),
            suffixIcon: GestureDetector(
              onTap: () => _selectDate(context),
              child: const Icon(Icons.calendar_today_outlined,
                  color: Colors.white),
            ),
          ),
        ),
        const SizedBox(height: 15),
        TextFormField(
          focusNode: incomeITRFocusNode,
          controller: controller.incomeITRController,
          keyboardType: TextInputType.number,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
          decoration: InputDecoration(
            labelText: "Income as per ITR",
            hintText: "Enter income as per ITR",
            floatingLabelBehavior: FloatingLabelBehavior.always,
            labelStyle: TextStyle(color: Colors.white),
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
            floatingLabelStyle: TextStyle(color: Colors.white),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: incomeITRFocusNode.hasFocus ||
                        controller.incomeITRController.text.isNotEmpty
                    ? Colors.white.withOpacity(1.0)
                    : Colors.white.withOpacity(0.5),
                width: 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: Colors.white.withOpacity(1.0),
                width: 1.0,
              ),
            ),
            // contentPadding:
            //     const EdgeInsets.symmetric(horizontal: 13, vertical: 16),
          ),
        ),
        const SizedBox(height: 15),
        // Email field with dynamic border opacity
        Builder(
          builder: (context) {
            emailFocusNode.addListener(() {
              setState(() {});
            });
            controller.workEmailController.addListener(() {
              setState(() {});
            });

            bool isActive = emailFocusNode.hasFocus ||
                controller.workEmailController.text.isNotEmpty;

            return TextFormField(
              focusNode: emailFocusNode,
              controller: controller.workEmailController,
              keyboardType: TextInputType.emailAddress,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: Colors.white,
              ),
              decoration: InputDecoration(
                labelText: "Work Email ID",
                hintText: "Enter work email",
                floatingLabelBehavior: FloatingLabelBehavior.always,
                labelStyle: TextStyle(color: Colors.white),
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                floatingLabelStyle: TextStyle(color: Colors.white),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: isActive
                        ? Colors.white.withOpacity(1.0)
                        : Colors.white.withOpacity(0.5),
                    width: 1.0,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: Colors.white.withOpacity(1.0),
                    width: 1.0,
                  ),
                ),
                // contentPadding:
                //     const EdgeInsets.symmetric(horizontal: 13, vertical: 16),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildContinueButton() {
    return Obx(() {
      bool allFieldsFilled;

      if (controller.employmentType.value == "Salaried") {
        allFieldsFilled = controller.companyNameController.text.isNotEmpty &&
            controller.addressController.text.isNotEmpty &&
            controller.companyType.value.isNotEmpty &&
            controller.jobProfile.value.isNotEmpty &&
            controller.monthlySalaryController.text.isNotEmpty &&
            controller.workEmailController.text.isNotEmpty &&
            controller.yearsOfExperienceController.text.isNotEmpty;
      } else {
        allFieldsFilled = controller.companyNameController.text.isNotEmpty &&
            controller.addressController.text.isNotEmpty &&
            controller.firmType.value.isNotEmpty &&
            controller.dateOfIncorporationController.text.isNotEmpty &&
            controller.incomeITRController.text.isNotEmpty &&
            controller.workEmailController.text.isNotEmpty;
      }

      return Align(
        alignment: Alignment.bottomCenter,
        child: Opacity(
          opacity: allFieldsFilled ? 1.0 : 0.3,
          child: commonWidgets.primaryButton(
            allFieldsFilled,
            eventName: "Continue",
            onTap: allFieldsFilled
                ? () async {
                    final emailRegex =
                        RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                    if (!emailRegex
                        .hasMatch(controller.workEmailController.text.trim())) {
                      toast("Please enter a valid email address.");
                      return;
                    }

                    if (controller.employmentType.value == "Self Employed") {
                      try {
                        final parts = controller
                            .dateOfIncorporationController.text
                            .trim()
                            .split('/');
                        final dob = DateTime(int.parse(parts[2]),
                            int.parse(parts[1]), int.parse(parts[0]));
                      } catch (e) {
                        toast("Please enter a valid date.");
                        return;
                      }
                    }

                    if (controller.employmentType.value == "Salaried") {
                      // if (controller.companyNameController.text.isEmpty ||
                      //     controller.addressController.text.isEmpty ||
                      //     controller.companyType.value.isEmpty ||
                      //     controller.jobProfile.value.isEmpty ||
                      //     controller.monthlySalaryController.text.isEmpty ||
                      //     controller.workEmailController.text.isEmpty ||
                      //     controller.yearsOfExperienceController.text.isEmpty) {
                      //   toast("Please fill all salaried employment fields.");
                      //   return;
                      // }
                      await loanController.updateUserDetails(data: {
                        "data": {
                          "employmentDetails": {
                            "type": "Salaried",
                            "companyName":
                                controller.companyNameController.text,
                            "address": controller.addressController.text,
                            "companyType": controller.companyType.value,
                            "jobProfile": controller.jobProfile.value,
                            "monthlySalary":
                                controller.monthlySalaryController.text,
                            "workEmailId": controller.workEmailController.text,
                            "yearsOfExperience":
                                controller.yearsOfExperienceController.text,
                          }
                        }
                      }, quiet: true).then((value) async {
                        if (value == true) {
                          locator<UserTracing>().trace(
                              "",
                              ScreensTracing.documentScreen,
                              "Next Button Tapped");
                          Get.to(() => DocumentView());
                        }
                      });
                    } else {
                      // if (controller.companyNameController.text.isEmpty ||
                      //     controller.firmType.value.isEmpty ||
                      //     controller.dateOfIncorporationController.text.isEmpty ||
                      //     controller.incomeITRController.text.isEmpty ||
                      //     controller.workEmailController.text.isEmpty) {
                      //   toast("Please fill all self-employed fields");
                      //   return;
                      // }

                      await loanController.updateUserDetails(data: {
                        "data": {
                          "employmentDetails": {
                            "employmentType": "Self-Employed",
                            "firmName": controller.companyNameController.text,
                            "address": controller.addressController.text,
                            "firmType": controller.firmType.value,
                            "dateOfIncorporation":
                                controller.dateOfIncorporationController.text,
                            "incomeITR": controller.incomeITRController.text,
                            "workEmailId": controller.workEmailController.text,
                          }
                        }
                      }, quiet: true).then((value) async {
                        if (value == true) {
                          locator<UserTracing>().trace(
                              "",
                              ScreensTracing.documentScreen,
                              "Next Button Tapped");
                          Get.to(() => DocumentView());
                        }
                      });
                    }
                  }
                : null,
          ),
        ),
      );
    });
  }
}
