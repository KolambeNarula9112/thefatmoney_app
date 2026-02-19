import 'dart:convert';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:nb_utils/nb_utils.dart' as nb;
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';
import 'package:thefatmoney/app/theme/app_theme.dart';
import 'package:thefatmoney/app/utils/common_widgets.dart';
import 'package:thefatmoney/app/utils/storage/prefs_key.dart';

import '../../data/models/users/user_model.dart';
import '../../utils/utils.dart';
import '../Settings/controllers/settings_controller.dart';

class InviteView extends StatefulWidget {
  const InviteView({super.key});

  @override
  State<InviteView> createState() => _InviteViewState();
}

class _InviteViewState extends State<InviteView> {
  final settingsController = Get.find<SettingsController>();
  @override
  Widget build(BuildContext context) {
    String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
    dynamic currentUserJson = jsonDecode(currentUserStr);
    UserModel currentUser = UserModel.fromJson(currentUserJson);
    return Scaffold(
      appBar: commonWidgets.settingAppbar(
        title: "invite".tr,
        showMyRefferalsText: true
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: AppTheme.updatedTheme,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 20.h, left: 16.w, right: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(
                    AssetUrl.invite_Icon,
                    scale: 3,
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    "referYourFriendTo".tr,
                    style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: colors.white),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    "theFatMoney".tr,
                    style: TextStyle(
                        fontSize: 32.sp,
                        fontWeight: FontWeight.w600,
                        color: colors.white),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    "inviteFriendsEarnCashback".tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                      color: colors.white,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  GestureDetector(
                    onTap: () {
                      settingsController.getTerms();
                    },
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w400,
                          color: Colors.white,
                        ),
                        children: [
                          TextSpan(
                              text: "byContinuingAgree".tr),
                          TextSpan(
                            text: "termsAndConditions".tr,
                            style: TextStyle(
                              color: colors.cyanColor,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Divider(color: colors.white.withOpacity(0.5)),
                  SizedBox(height: 16.h),

                  // Share Invite Link
                  DottedBorder(
                    options: RoundedRectDottedBorderOptions(
                      radius: Radius.circular(6.r),
                      dashPattern: [6, 3],
                      strokeWidth: 1,
                      padding: EdgeInsets.all(4.r),
                      color: colors.white,
                    ),
                    child: GestureDetector(
                      onTap: () {
                        Utils.refferalCodeShare(currentUser.referralCode ?? "");
                      },
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.share,
                                  color: colors.white, size: 18.sp),
                              SizedBox(width: 6.w),
                              Text(
                                "shareInviteLink".tr,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                  color: colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),

                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(ClipboardData(
                              text:
                                  "https://deeplink.thefatmoney.com/sign_up?referrer=${currentUser.referralCode ?? ""}"))
                          .then((value) => nb.toast(
                                "copiedToClipboard".tr,
                              ));
                      Fluttertoast.showToast(
                        msg: "copiedToClipboard".tr,
                        toastLength: Toast.LENGTH_SHORT,
                        gravity: ToastGravity.BOTTOM,
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      decoration: BoxDecoration(
                        color: colors.cyanColor,
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.copy, color: colors.white, size: 18.sp),
                            SizedBox(width: 6.w),
                            Text(
                              "copyLink".tr,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),

                  // Invite via WhatsApp
                  // Container(
                  //   width: double.infinity,
                  //   padding: EdgeInsets.symmetric(vertical: 14.h),
                  //   decoration: BoxDecoration(
                  //       borderRadius: BorderRadius.circular(8.r),
                  //       color: colors.greenColor),
                  //   child: Center(
                  //     child: Row(
                  //       mainAxisSize: MainAxisSize.min,
                  //       children: [
                  //         Image.asset(
                  //           AssetUrl.whatsapp_Icon,
                  //           scale: 3,
                  //         ),
                  //         SizedBox(width: 6.w),
                  //         Text("Invite via Whatsapp",
                  //             style: TextStyle(
                  //                 fontSize: 14.sp,
                  //                 fontWeight: FontWeight.w500,
                  //                 color: colors.white)),
                  //       ],
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
            Material(
              color: colors.blueColor,
              child: InkWell(
                onTap: () {
                  commonWidgets.openHowItWorksSheet(context);
                },
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(10.r),
                  topRight: Radius.circular(10.r),
                ),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: colors.blueColor,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(10.r),
                      topRight: Radius.circular(10.r),
                    ),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "seeHowItWorks".tr,
                        style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: colors.white),
                      ),
                      SizedBox(
                        width: 5.w,
                      ),
                      Image.asset(
                        AssetUrl.arrow_upward_Icon,
                        scale: 3,
                      )
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
