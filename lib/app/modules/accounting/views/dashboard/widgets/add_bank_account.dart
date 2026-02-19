import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thefatmoney/generated/locales.g.dart';

import '../../../../../../di/di.dart';
import '../../../../../core/constants/asset_url.dart';
import '../../../../../routes/app_pages.dart';
import '../../../../../theme/app_colors.dart';
import '../../../../../utils/tracing/user_tracing.dart';
import '../../../../../utils/tracing/user_tracing_screens_name.dart';
// import '../../account/add_sub_account_view.dart'; // unused

class AddBankAccount extends StatefulWidget {
  const AddBankAccount({super.key});

  @override
  State<AddBankAccount> createState() => _AddBankAccountState();
}

class _AddBankAccountState extends State<AddBankAccount> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      child: Column(
        children: [
          SizedBox(
            height: 17.0.h,
          ),
          Image.asset(
            AssetUrl.nobankaccount,
            height: 50.h,
            width: 50.w,
          ),
          Text(
            LocaleKeys.noAccountFound.tr,
            style: GoogleFonts.poppins(
                fontSize: 12.sp, fontWeight: FontWeight.w400),
          ),
          SizedBox(
            height: 6.h,
          ),
          GestureDetector(
            onTap: () {
              // Get.to(() => AddBankAccountView());
              locator<UserTracing>().trace("", ScreensTracing.addAccountScreen,
                  "Add Bank Account Button Tapped");
              Get.toNamed(
                Routes.ADD_ACCOUNT_VIEW,
                arguments: {
                  'source': 'dashboard', // Add source
                },
              );
            },
            child: Container(
              padding:
                  EdgeInsets.only(left: 4.w, right: 4.w, top: 3.h, bottom: 3.h),
              height: 28.0.h,
              width: 98.0.w,
              decoration: BoxDecoration(
                  color: colors.mediumBlue,
                  borderRadius: BorderRadius.all(Radius.circular(8.r))),
              child: Center(
                child: Text(
                  LocaleKeys.addAccount.tr,
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: colors.white,
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
