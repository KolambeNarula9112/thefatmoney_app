import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';

import '../../../utils/common_widgets.dart';

class EmptyWatchlistContainer extends StatefulWidget {
  final VoidCallback? onButtonPressed;
  const EmptyWatchlistContainer({super.key, required this.onButtonPressed});

  @override
  State<EmptyWatchlistContainer> createState() =>
      _EmptyWatchlistContainerState();
}

class _EmptyWatchlistContainerState extends State<EmptyWatchlistContainer> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(10.w, 0, 10.w, 0),
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.only(top: 24.h, left: 8.h, right: 8.h),
          child: Container(
            width: double.infinity,
            height: 301.h,
            decoration: BoxDecoration(
              border: Border.all(
                color: colors.lightBlueShade.withOpacity(0.15),
                width: 1,
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colors.linearGradient1,
                  colors.linearGradient2,
                  colors.linearGradient1
                ],
              ),
              borderRadius: BorderRadius.all(Radius.circular(20.r)),
            ),
            child: Padding(
              padding: EdgeInsets.only(bottom: 20.h),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 50.h,
                    width: 100.w,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          AssetUrl.nowatchlist,
                          height: 70.h,
                          width: 70.w,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'emptyWatchList'.tr,
                    style: TextStyle(
                      color: colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    '${"startBuildingBy".tr}\n${"clickingButtonBelow".tr}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: colors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400),
                  ),
                  SizedBox(height: 20.h),
                  commonWidgets.primaryButton(
                    false,
                    eventName: "createNewWatchList".tr,
                    onTap: widget.onButtonPressed,
                    width: 290.w,
                    height: 50.h,
                    fontSize: 16.sp,
                    isDark: true,
                    icon: Icon(Icons.add, size: 16.sp, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
