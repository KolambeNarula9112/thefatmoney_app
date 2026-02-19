import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:thefatmoney/app/modules/Settings/controllers/settings_controller.dart';
import 'package:thefatmoney/app/utils/common_widgets/common_extension.dart';

import '../../../../data/models/users/user_model.dart';
import '../../../../routes/app_pages.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/storage/prefs_key.dart';

class PersonalInformation extends StatefulWidget {
  const PersonalInformation({super.key});

  @override
  State<PersonalInformation> createState() => _PersonalInformationState();
}

class _PersonalInformationState extends State<PersonalInformation> {
  final controller = Get.find<SettingsController>();

  @override
  void initState() {
    super.initState();
    // Initialize controllers
    String currentUserStr = box.read(PrefsKey.currentUser);
    if (currentUserStr.isNotEmpty) {
      dynamic currentUserJson = jsonDecode(currentUserStr);
      UserModel currentUser = UserModel.fromJson(currentUserJson);

      controller.firstNameController.text = currentUser.firstName ?? '';
      controller.lastNameController.text = currentUser.lastName ?? '';
      controller.emailEditController.text = currentUser.email ?? '';
      controller.phoneNumber.value = currentUser.phoneNumber ?? '';
    }
  }

  Widget buildField(String label, TextEditingController ctrl, String field,
      {int? maxLength, bool filterSpecialChars = false}) {
    bool isEditable =
        field != 'phone' && !(field == 'email' && ctrl.text.isNotEmpty);

    return Obx(() {
      bool isEditing = false;
      if (field == "firstName") {
        isEditing = controller.isEditingFirstName.value;
      } else if (field == "lastName") {
        isEditing = controller.isEditingLastName.value;
      } else if (field == "email") {
        isEditing = controller.isEditingEmail.value;
      }

      // Check if another field is being edited
      bool isAnotherFieldEditing = controller.isAnyFieldEditing() && !isEditing;
      List<TextInputFormatter> formatters = [];
      if (maxLength != null) {
        formatters.add(LengthLimitingTextInputFormatter(maxLength));
      }
      if (filterSpecialChars) {
           // Allow only letters (a-z, A-Z) and spaces
        formatters.add(FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z]| (?! )')));
      }

      return Row(
        children: [
          SizedBox(
            width: 140.w,
            child: Padding(
              padding: EdgeInsets.only(left: 4.w),
              child: commonWidgets.mediumText(
                text: label,
                Color: (field == 'phone' || !isEditable)
                    ? colors.white.withOpacity(0.5)
                    : (AppTheme.isLightTheme.value
                        ? colors.white.withOpacity(0.5)
                        : colors.white),
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  readOnly: !isEditable || !isEditing,
                  controller: ctrl,
                  maxLength: maxLength,
                  inputFormatters: formatters.isNotEmpty ? formatters : null,
                  textAlignVertical: TextAlignVertical.center,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: (field == 'phone' || !isEditable)
                        ? colors.white.withOpacity(0.5)
                        : ((!isEditing)
                            ? Colors.white.withOpacity(0.7)
                            : Colors.white),
                  ),
                  cursorColor: Colors.white,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 0),
                    counterText: "",
                    hintText: isEditing && isEditable ? "Enter $label" : null,
                    hintStyle: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 12.sp,
                    ),
                    border: !isEditing
                        ? InputBorder.none
                        : UnderlineInputBorder(
                            borderSide: BorderSide(
                            color: field == 'email' &&
                                    controller.emailError.value.isNotEmpty
                                ? Colors.red
                                : Colors.grey,
                          )),
                    enabledBorder: !isEditing
                        ? InputBorder.none
                        : UnderlineInputBorder(
                            borderSide: BorderSide(
                            color: field == 'email' &&
                                    controller.emailError.value.isNotEmpty
                                ? Colors.red
                                : Colors.grey,
                            width: 1.2,
                          )),
                    focusedBorder: !isEditing
                        ? InputBorder.none
                        : UnderlineInputBorder(
                            borderSide: BorderSide(
                            color: field == 'email' &&
                                    controller.emailError.value.isNotEmpty
                                ? Colors.red
                                : colors.profileBorderColor,
                            width: 2,
                          )),
                  ),
                ),
                if (field == 'email' &&
                    isEditing &&
                    controller.emailError.value.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 4.h),
                    child: Text(
                      controller.emailError.value,
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 9.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (isEditable)
            GestureDetector(
              onTap: isAnotherFieldEditing
                  ? null // Disable tap when another field is editing
                  : () => controller.toggleFieldEdit(field),
              child: Padding(
                padding: EdgeInsets.only(left: 4.w),
                child: Opacity(
                    opacity: isAnotherFieldEditing ? 0.3 : 1.0,
                    child: isEditing
                        ? Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 8.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: colors.greenColor,
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            child: Text(
                              "update".tr,
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w600,
                                color: colors.white,
                              ),
                            ),
                          )
                        : Image.asset(
                            AssetUrl.edit_pen_Icon,
                            scale: 3,
                          )),
              ),
            ),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    String currentUserStr = box.read(PrefsKey.currentUser);
    dynamic currentUserJson = jsonDecode(currentUserStr);
    UserModel currentUser = UserModel.fromJson(currentUserJson);

    return Obx(() {
      final isExpanded = controller.selectedSettingsIndex.value == 8;

      return Container(
        margin: EdgeInsets.only(bottom: 10.h),
        decoration: BoxDecoration(
          // border: Border(
          //   left: BorderSide(
          //     color: isExpanded ? colors.settingLeftborder : colors.mediumBlue,
          //     width: 3.w,
          //   ),
          // ),
          // border: GradientBoxBorder(
          //   gradient: LinearGradient(
          //     begin: Alignment.centerLeft,
          //     end: Alignment.centerRight,
          //     colors: [
          //     //  isExpanded ? colors.unSelected : colors.settingsGradientColor1,
          //       colors.settingsGradientColor1,
          //       colors.settingsGradientColor2,
          //       colors.settingsGradientColor3,
          //       colors.settingsGradientColor4,
          //       colors.settingsGradientColor5,
          //       colors.settingsGradientColor6,
          //     ],
          //   ),
          //   width: 1.2.w,
          // ),
          borderRadius: BorderRadius.circular(8.r),
          color: isExpanded ? null : colors.blueColor.withOpacity(0.2),
          gradient: isExpanded
              ? LinearGradient(
                  colors: [colors.ScaffoldGradient1, colors.ScaffoldGradient2],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                )
              : null,
        ),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: colors.settingsGradientColor1,
                width: 2.w,
              ),
            ),
            borderRadius: BorderRadius.circular(6.r),
          ),
          child: Column(
            children: [
              /// Header (Personal Information)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  controller.selectedSettingsIndex.value = isExpanded ? 7 : 8;
                },
                child: Container(
                  height: 57.h,
                  padding: EdgeInsets.only(left: 10.0.w, right: 10.0.w),
                  color: Colors.transparent,
                  child: Row(
                    children: [
                      Image.asset(
                        AssetUrl.personalinfo,
                        color: AppTheme.isLightTheme.value
                            ? colors.darkGreyIcon
                            : colors.white,
                        scale: 3.5,
                      ),

                      10.width,
                      Padding(
                        padding: EdgeInsets.only(left: 12.w),
                        child: commonWidgets.mediumText(
                          text: "personalInfromation".tr,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          Color: AppTheme.isLightTheme.value
                              ? colors.darkGreyIcon
                              : colors.white,
                        ),
                      ),
                      const Spacer(),
                      // if (isExpanded)
                      //   Obx(() => GestureDetector(
                      //         onTap: () {
                      //           if (controller.isEditingPersonalInfo.value) {
                      //             saveAllFields();
                      //           } else {
                      //             controller.isEditingPersonalInfo.value = true;
                      //           }
                      //         },
                      //         child: Container(
                      //           padding: EdgeInsets.symmetric(
                      //               horizontal: 8.w, vertical: 4.h),
                      //           decoration: BoxDecoration(
                      //             color: controller.isEditingPersonalInfo.value
                      //                 ? Colors.green
                      //                 : colors.profileBorderColor,
                      //             borderRadius: BorderRadius.circular(4.r),
                      //           ),
                      //           child: Text(
                      //             controller.isEditingPersonalInfo.value
                      //                 ? 'Save'
                      //                 : 'Edit',
                      //             style: TextStyle(
                      //               color: Colors.white,
                      //               fontSize: 12.sp,
                      //               fontWeight: FontWeight.w600,
                      //             ),
                      //           ),
                      //         ),
                      //       )),
                      SizedBox(width: 8.w),
                      AnimatedRotation(
                        duration: const Duration(milliseconds: 200),
                        turns: isExpanded ? 0.5 : 0,
                        child: Icon(
                          Icons.keyboard_arrow_down_outlined,
                          size: 24.r,
                          color: AppTheme.isLightTheme.value
                              ? colors.lightGreyColor
                              : colors.white.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              /// Divider
              if (isExpanded)
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 16.w),
                  height: 1,
                  color: Colors.white.withOpacity(0.2),
                ),

              /// Other Settings - Expanded Content
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: isExpanded ? null : 0,
                child: isExpanded
                    ? Padding(
                        padding: EdgeInsets.all(12.0.r),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            buildField("firstName".tr,
                                controller.firstNameController, "firstName",
                                maxLength: 15, filterSpecialChars: true),
                            SizedBox(height: 10.h),
                            Container(
                              height: 1,
                              color: Colors.white.withOpacity(0.2),
                            ),
                            SizedBox(height: 10.h),
                            buildField("lastName".tr,
                                controller.lastNameController, "lastName",
                                maxLength: 15, filterSpecialChars: true),
                            SizedBox(height: 10.h),
                            Container(
                              height: 1,
                              color: Colors.white.withOpacity(0.2),
                            ),
                            SizedBox(height: 10.h),
                            if (currentUser.email != null &&
                                currentUser.email!.isNotEmpty) ...[
                              buildField("email".tr,
                                  controller.emailEditController, "email"),
                              SizedBox(height: 10.h),
                              Container(
                                height: 1,
                                color: Colors.white.withOpacity(0.2),
                              ),
                              SizedBox(height: 10.h),
                            ],
                            Row(
                              children: [
                                SizedBox(
                                  width: 140.w,
                                  child: Padding(
                                    padding: EdgeInsets.only(left: 4.w),
                                    child: commonWidgets.mediumText(
                                      text: "phoneNumber".tr,
                                      Color: colors.white.withOpacity(0.5),
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: commonWidgets.mediumText(
                                    text: controller.phoneNumber.value.isEmpty
                                        ? ""
                                        : controller.phoneNumber.value,
                                    Color: colors.white.withOpacity(0.7),
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 10.h),
                            // Container(
                            //   height: 1,
                            //   color: Colors.white.withOpacity(0.2),
                            // ),
                            // SizedBox(height: 10.h),
                            // Row(
                            //   children: [
                            //     SizedBox(
                            //       width: 140.w,
                            //       child: Padding(
                            //         padding: EdgeInsets.only(left: 4.w),
                            //         child: commonWidgets.mediumText(
                            //           text: "Subscription Plan",
                            //           Color: colors.white,
                            //           fontSize: 12.sp,
                            //           fontWeight: FontWeight.w600,
                            //         ),
                            //       ),
                            //     ),
                            //     Expanded(
                            //       child: Row(
                            //         children: [
                            //           Expanded(
                            //             child: commonWidgets.mediumText(
                            //               text: currentUser.tenants.isNotEmpty
                            //                   ? currentUser.tenants[0].tenant.plan
                            //                   : "",
                            //               Color: colors.white,
                            //               fontSize: 12.sp,
                            //               fontWeight: FontWeight.w600,
                            //             ),
                            //           ),
                            //           GestureDetector(
                            //             onTap: () {
                            //               Get.toNamed(Routes.SUBSCRIPTION_VIEW);
                            //             },
                            //             child: Padding(
                            //               padding: EdgeInsets.only(left: 4.w),
                            //               child: Icon(
                            //                 Icons.info_outline,
                            //                 size: 12.sp,
                            //                 color: colors.white,
                            //               ),
                            //             ),
                            //           ),
                            //         ],
                            //       ),
                            //     ),
                            //   ],
                            // ),
                            SizedBox(height: 8.h),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    });
  }
}
