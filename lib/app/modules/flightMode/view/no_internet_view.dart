import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:thefatmoney/app/theme/app_theme.dart';

import '../../../utils/common_widgets.dart';

class NoInternetView extends StatefulWidget {
  final VoidCallback onRetry;
  const NoInternetView({super.key, required this.onRetry});

  @override
  State<NoInternetView> createState() => _NoInternetViewState();
}

class _NoInternetViewState extends State<NoInternetView> {
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: Container(
          decoration: AppTheme.maindashboardTheme,
          child: Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              //crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  AssetUrl.flightMode,
                  height: 50.h,
                  width: 50.w,
                ),
                SizedBox(
                  height: 10.h,
                ),
                Text(
                  "No Connection",
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500),
                ),
                SizedBox(
                  height: 10.h,
                ),
                Text(
                  textAlign: TextAlign.center,
                  "Please check your internet connectivity and try again",
                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w400),
                ),
                SizedBox(
                  height: 10.h,
                ),
                commonWidgets.primaryButton(
                  true,
                  eventName: "Retry",
                  onTap: () => widget.onRetry(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
