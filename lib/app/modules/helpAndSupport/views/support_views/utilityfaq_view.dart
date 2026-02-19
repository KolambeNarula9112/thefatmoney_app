import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../core/constants/asset_url.dart';
class FaqView extends StatelessWidget {
  FaqView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: commonWidgets.settingAppbar(title: 'FAQs'),
      body: Stack(
        children: [
          Container(
            height: Get.height,
            width: Get.width,
            decoration: AppTheme.updatedTheme,
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                 Image.asset(
                          AssetUrl.nobankaccount,
                          height: 79.h,
                          width: 87.w,
                        ),
                SizedBox(height: 16),
                Text(
                  'No FAQs are available at the moment',
                  style: TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}