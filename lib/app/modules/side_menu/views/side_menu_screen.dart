import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thefatmoney/app/modules/side_menu/controllers/side_menu_controller.dart';

import '../../../../di/di.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';

class SideMenuScreen extends StatefulWidget {
  const SideMenuScreen({super.key});

  @override
  State<SideMenuScreen> createState() => _SideMenuScreenState();
}

class _SideMenuScreenState extends State<SideMenuScreen> {
  final controller = Get.find<SideMenuController>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      body: Padding(
        padding: EdgeInsets.only(left: 18.0.w, right: 18.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 64.0.h,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "exploreFeatures".tr,
                  style: GoogleFonts.poppins(
                      fontSize: 16.0.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w600),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    locator<UserTracing>().trace(ScreensTracing.backButton,
                        ScreensTracing.backButton, ScreensTracing.backButton);
                    Get.back();
                  },
                  child: Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 20.0.sp,
                  ),
                )
              ],
            ),
            SizedBox(
              height: 16.0.h,
            ),
            listTile(
                title: "Accounts",
                imagePath: "assets/images/home_icon.png",
                index: 1),
            SizedBox(
              height: 16.0.h,
            ),
            listTile(
                title: "Trading",
                imagePath: "assets/images/trading_icon.png",
                index: 2),
            SizedBox(
              height: 16.0.h,
            ),
            // listTile(
            //     title: "Loans",
            //     imagePath: "assets/images/loans_icon.png",
            //     index: 3),
            // SizedBox(
            //   height: 16.0.h,
            // ),
            // listTile(
            //     title: "Utilities",
            //     imagePath: "assets/images/utilities_icon.png",
            //     index: 4),
            // SizedBox(
            //   height: 16.0.h,
            // ),
            // listTile(
            //     title: "Insurance",
            //     imagePath: "assets/images/insurance_icon.png",
            //     index: 5),
          ],
        ),
      ),
    );
  }

  Widget listTile(
      {required String title, required String imagePath, required int index}) {
    return Obx(() => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            controller.changeTab(index);
          },
          child: Container(
            height: 40.0.h,
            padding: EdgeInsets.symmetric(horizontal: 10.0.w, vertical: 8.0.h),
            decoration: BoxDecoration(
                color: controller.selectedIndex.value == index
                    ? null
                    : Color(0xFF1F2136),
                gradient: controller.selectedIndex.value == index
                    ? LinearGradient(colors: [
                        Color(0xFF0069CA),
                        Color(0xFF2885FF),
                      ])
                    : null,
                borderRadius: BorderRadius.circular(8.0.r)),
            child: Row(
              children: [
                Image.asset(imagePath, height: 25.h, width: 25.w),
                SizedBox(
                  width: 11.0.w,
                ),
                Text(
                  title,
                  style: GoogleFonts.poppins(
                      fontSize: 14.0.sp, fontWeight: FontWeight.w500),
                )
              ],
            ),
          ),
        ));
  }
}
