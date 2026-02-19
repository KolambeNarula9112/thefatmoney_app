// Screen 1: Profile Setup
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import '../../../data/network/api_repo/auth_api/auth_api.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/constant/padding_side.dart';
import '../../../utils/constant/toasts.dart';
import '../../Settings/controllers/profile_controller.dart';
import '../../Settings/controllers/settings_controller.dart';
import '../../../utils/common_widgets/loader.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../core/network/api_service.dart';
import '../../../core/network/app_url.dart';

class ProfileSetupScreen extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;
  final bool? back;

  const ProfileSetupScreen(
      {super.key,
      required this.onNext,
      required this.onBack,
      this.back = true});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final ProfileController profileController = Get.find<ProfileController>();
  bool isBtnEnabled = false;

  String _getLanguageNameFromLocale(String localeCode) {
    const localeToLanguage = {
      'hi_IN': 'hi',
      'mr_IN': 'mr',
      'te_IN': 'te',
      'gu_IN': 'gj',
      'bn_IN': 'bn',
      'en_US': 'en',
    };
    return localeToLanguage[localeCode] ?? 'en';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      profileController.firstNameController.addListener(_validate);
      profileController.lastNameController.addListener(_validate);
      profileController.nickNameController.addListener(_validate);

      _validate();
    });
  }

  void _validate() {
    setState(() {
      isBtnEnabled =
          profileController.firstNameController.text.trim().isNotEmpty &&
              profileController.lastNameController.text.trim().isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (_) async {
        bool isPop = await commonWidgets.showAlert(
          context,
          title: "exitApp".tr,
          body: "exitAppConfirmation".tr,
        );
        if (isPop) {
          SystemNavigator.pop();
        }
      },
      child: Container(
        decoration: AppTheme.getBackgroundDecoration(),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                left: Get.width * commonSize.paddingWidth,
                right: Get.width * commonSize.paddingWidth,
                top: Get.height * commonSize.paddingHeight,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Back button and time
                    // if (widget.back! != false)
                    //   commonWidgets.basicAppBar(
                    //     onTap: widget.onBack,
                    //   ),
                    46.verticalSpace,
                    // const SizedBox(height: 24)
                    Text(
                      "setupYourProfile".tr,
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                    3.verticalSpace,

                    Text(
                      "enterBasicInformation".tr,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w400,
                        fontSize: 14.sp,
                      ),
                    ),
                    15.verticalSpace,

                    // Progress bar
                    // Row(
                    //   children: [
                    //     Expanded(
                    //       child: Container(
                    //         decoration: BoxDecoration(
                    //           borderRadius: BorderRadius.circular(12.r),
                    //           color: Color(0xFFD9D9D9).withOpacity(0.15),
                    //         ),
                    //         child: Row(
                    //           children: [
                    //             Expanded(
                    //               child: Container(
                    //                 height: 10.h,
                    //                 decoration: BoxDecoration(
                    //                   borderRadius: BorderRadius.circular(12.r),
                    //                   gradient: LinearGradient(
                    //                     colors: [
                    //                       Color(0xFF20FFFD),
                    //                       Color(0xFF0098E8)
                    //                     ],
                    //                   ),
                    //                 ),
                    //               ),
                    //             ),
                    //             Expanded(
                    //               flex: 3,
                    //               child: Container(),
                    //             ),
                    //           ],
                    //         ),
                    //       ),
                    //     ),
                    //     5.horizontalSpace,
                    //     SizedBox(width: 5.w),
                    //     // Progress text
                    //     Align(
                    //       alignment: Alignment.centerRight,
                    //       child: Text(
                    //         "1/2",
                    //         style: TextStyle(
                    //           color: Colors.white,
                    //           fontSize: 12.sp,
                    //         ),
                    //       ),
                    //     ),
                    //   ],
                    // ),
                    // 15.verticalSpace,

                    // Divider(
                    //   color: Colors.grey.withOpacity(0.5),
                    // ),
                    15.verticalSpace,

                    // Full Name field
                    commonWidgets.textField(
                        labelText: "firstName".tr,
                        labelStyle: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w400,
                            color: colors.greenFont.withOpacity(0.5)),
                        hintText: "firstNameHint".tr,
                        hintColor: colors.white.withOpacity(0.5),
                        keyboardType: TextInputType.text,
                        controller: profileController.firstNameController,
                        inputFormat: [
                          FilteringTextInputFormatter.allow(
                              RegExp('[a-zA-Z ]')),
                          LengthLimitingTextInputFormatter(50),
                        ],
                        maxLength: 15,
                        showCounter: false),
                    30.verticalSpace,

                    // PAN Number field
                    commonWidgets.textField(
                        labelText: "lastName".tr,
                        hintText: "lastNameHint".tr,
                        hintColor: colors.white.withOpacity(0.5),
                        keyboardType: TextInputType.text,
                        controller: profileController.lastNameController,
                        inputFormat: [
                          FilteringTextInputFormatter.allow(
                              RegExp('[a-zA-Z ]')),
                          LengthLimitingTextInputFormatter(50),
                        ],
                        maxLength: 15,
                        showCounter: false),
                    30.verticalSpace,
                    // DOB field
                    commonWidgets.textField(
                        labelText: "nickName".tr,
                        hintText: "nickNameHint".tr,
                        hintColor: colors.white.withOpacity(0.5),
                        keyboardType: TextInputType.text,
                        controller: profileController.nickNameController,
                        inputFormat: [
                          FilteringTextInputFormatter.allow(
                              RegExp('[a-zA-Z ]')),
                          LengthLimitingTextInputFormatter(50),
                        ],
                        maxLength: 15,
                        showCounter: false),
                    // PAN Number field
                    // commonWidgets.textField(
                    //   labelText: "PAN Number",
                    //   hintText: "Enter Your PAN Number",
                    //   controller: profileController.panNumber,
                    //   keyboardType: TextInputType.text,
                    //   inputFormat: [
                    //     UpperCaseTextFormatter(), // Converts to uppercase automatically
                    //     FilteringTextInputFormatter.allow(RegExp('[A-Z0-9]')),
                    //     LengthLimitingTextInputFormatter(
                    //         10), // Limits to 10 characters
                    //   ],
                    //   onChanged: (value) {
                    //     // Validate PAN format in real-time
                    //     if (value.length == 10) {
                    //       final panRegex =
                    //           RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$');
                    //       if (!panRegex.hasMatch(value)) {
                    //         toast("Invalid PAN format");
                    //         // Show error if PAN format is invalid
                    //         // You can set an error state or show a message
                    //       } else {
                    //         // PAN is valid
                    //       }
                    //     }
                    //   },
                    //   textCapitalization: TextCapitalization.characters,
                    // ),
                    // 30.height,
                    // // DOB field
                    // commonWidgets.textField(
                    //   controller: profileController.dob,
                    //   keyboardType: TextInputType.datetime,
                    //   hintText: "DD/MM/YYYY",
                    //   labelText: "Date of Birth",
                    //   inputFormat: [
                    //     FilteringTextInputFormatter.allow(RegExp(r'[0-9/]')),
                    //     LengthLimitingTextInputFormatter(10),
                    //   ],
                    //   suffixIcon: IconButton(
                    //     icon: const Icon(Icons.calendar_today),
                    //     onPressed: () async {
                    //       FocusScope.of(context).unfocus();
                    //       DateTime? picked = await showDatePicker(
                    //         context: context,
                    //         initialDate: DateTime.now().subtract(const Duration(
                    //             days: 365 * 18)), // Default to 18 years ago
                    //         firstDate: DateTime(1900),
                    //         lastDate: DateTime.now(),
                    //       );
                    //       if (picked != null) {
                    //         final formatted =
                    //             "${picked.day.toString().padLeft(2, '0')}/"
                    //             "${picked.month.toString().padLeft(2, '0')}/"
                    //             "${picked.year}";
                    //         profileController.dob.text = formatted;
                    //       }
                    //     },
                    //   ),
                    //   onChanged: (value) {
                    //     // Auto-format the date as user types
                    //     if (value.length > profileController.dob.text.length) {
                    //       // Only on insertion
                    //       final clean = value.replaceAll("/", "");
                    //       final buffer = StringBuffer();

                    //       for (int i = 0; i < clean.length; i++) {
                    //         buffer.write(clean[i]);
                    //         if ((i == 1 || i == 3) && i != clean.length - 1) {
                    //           buffer.write("/");
                    //         }
                    //       }

                    //       final formatted = buffer.toString();
                    //       if (value != formatted) {
                    //         profileController.dob.value = TextEditingValue(
                    //           text: formatted,
                    //           selection: TextSelection.collapsed(
                    //               offset: formatted.length),
                    //         );
                    //       }
                    //     }

                    //     // Validate when complete
                    //     if (value.length == 10) {
                    //       final parts = value.split('/');
                    //       if (parts.length == 3) {
                    //         try {
                    //           final day = int.parse(parts[0]);
                    //           final month = int.parse(parts[1]);
                    //           final year = int.parse(parts[2]);

                    //           // Basic date validation
                    //           if (day < 1 ||
                    //               day > 31 ||
                    //               month < 1 ||
                    //               month > 12 ||
                    //               year < 1900) {
                    //             profileController.dob.text = "";
                    //             return;
                    //           }

                    //           final lastDayOfMonth =
                    //               DateTime(year, month + 1, 0).day;
                    //           if (day > lastDayOfMonth) {
                    //             profileController.dob.text = "";
                    //             return;
                    //           }

                    //           final parsedDate = DateTime(year, month, day);
                    //           if (parsedDate.isAfter(DateTime.now())) {
                    //             profileController.dob.text =
                    //                 ""; // Future dates not allowed
                    //             return;
                    //           }

                    //           // If all validations pass
                    //           profileController.dob.text = value;
                    //         } catch (e) {
                    //           profileController.dob.text = "";
                    //         }
                    //       } else {
                    //         profileController.dob.text = "";
                    //       }
                    //     }
                    //   },
                    // ),
                    SizedBox(height: 30.h),

                    // Next button with profile image overlay
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20.0),
                      child: Opacity(
                        opacity: isBtnEnabled ? 1.0 : 0.3,
                        child: commonWidgets.primaryButton(
                          true,
                          eventName: "save".tr,
                          onTap: isBtnEnabled
                              ? () async {
                                  FocusScope.of(context).unfocus();
                                  try {
                                    customLoader.showLoader();
                                    final currentUserStr = box
                                        .read(PrefsKey.currentUser)
                                        ?.toString();
                                    if (currentUserStr == null ||
                                        currentUserStr.isEmpty) {
                                      customLoader.stopLoader();
                                      return;
                                    }

                                    if (profileController
                                            .firstNameController.text.isEmpty ||
                                        profileController
                                            .lastNameController.text.isEmpty) {
                                      customLoader.stopLoader();
                                      return;
                                    }

                                    dynamic currentUserJson =
                                        jsonDecode(currentUserStr);

                                    final updatedData = {
                                      "firstName": profileController
                                          .firstNameController.text
                                          .trim(),
                                      "lastName": profileController
                                          .lastNameController.text
                                          .trim(),
                                    };
                                    // Only add nickname if not empty
                                    if (profileController
                                        .nickNameController.text
                                        .trim()
                                        .isNotEmpty) {
                                      updatedData["nickName"] =
                                          profileController
                                              .nickNameController.text
                                              .trim();
                                    }
                                    var result = await ApiService.put(
                                      AppUrl.updateUser,
                                      isAuthRequest: true,
                                      data: {"data": updatedData},
                                      quiet: true,
                                    );
                                    await AuthServiceCall().getUserDetails();

                                    try {
                                      String? savedLanguage =
                                          box.read(PrefsKey.selectedLanguage);

                                      if (savedLanguage != null &&
                                          savedLanguage.isNotEmpty) {
                                        String languageName =
                                            _getLanguageNameFromLocale(
                                                savedLanguage);
                                        final settingsController =
                                            Get.find<SettingsController>();
                                        await settingsController
                                            .updateLanguageApiCall(
                                                language: languageName,
                                                showLoader: false);
                                      }
                                    } catch (languageError) {
                                      debugPrint(
                                          "Language sync failed: $languageError");
                                    }

                                    customLoader.stopLoader();
                                    widget.onNext();
                                  } catch (e) {
                                    customLoader.stopLoader();
                                    print(e.toString());
                                    Toasty.showGeneralToast(
                                        message: e.toString());
                                  }
                                }
                              : null, // Pass null when disabled (same as AuthView)
                        ),
                      ),
                    ),
                    24.verticalSpace,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}
