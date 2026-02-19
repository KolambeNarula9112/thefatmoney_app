import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../di/di.dart';
import '../../../core/constants/asset_url.dart';
import '../../../data/models/users/user_model.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../Notifications/notifications_screen.dart';
import '../../Settings/views/userData.dart';
import '../../trading/views/search_stock_screen.dart';
import '../../trading/widgets/search_component.dart';
import '../../trading/widgets/trading_floating_button.dart';

class TradingBottomBarView extends StatefulWidget {
  const TradingBottomBarView({super.key});

  @override
  State<TradingBottomBarView> createState() => _TradingBottomBarViewState();
}

class _TradingBottomBarViewState extends State<TradingBottomBarView> {
  late UserModel currentUser;

  getUserDetails() {
    String currentUserStr = box.read(PrefsKey.currentUser);
    dynamic currentUserJson = jsonDecode(currentUserStr);
    currentUser = UserModel.fromJson(currentUserJson);
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark
          ? const Color.fromARGB(0, 195, 28, 28)
          : const Color(0xFFECF5FF),
      floatingActionButton: TradingFloatingButton(),
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(120.h),
        child: ClipRRect(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20.r),
            bottomRight: Radius.circular(20.r),
          ),
          child: Container(
            color: colors.appbar,
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              locator<UserTracing>().trace(
                                  "",
                                  ScreensTracing.searchStockScreen,
                                  "Search Tapped");
                              Get.to(() => SearchStockScreen());
                            },
                            child: IgnorePointer(
                              child: SearchComponent(
                                toScreen: "home_screen",
                                width:
                                    MediaQuery.of(context).size.width * 0.777 -
                                        30,
                                hintText: '${"search".tr}...',
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        InkWell(
                          onTap: () {
                            locator<UserTracing>().trace(
                                "",
                                ScreensTracing.notificationScreen,
                                "Notification Button Tapped");
                            Get.to(() => NotificationScreen());
                          },
                          child: Image.asset(
                            AssetUrl.bellNotificationIcon,
                            height: 27.h,
                            width: 27.w,
                          ),
                        ),
                        SizedBox(width: 5.w),
                        InkWell(
                          onTap: () {
                            locator<UserTracing>().trace(
                                "",
                                ScreensTracing.profileScreen.name,
                                ScreensTracing
                                    .profileScreen.action.profileScreenButton);
                            Get.to(() => const UserProfileView());
                          },
                          child: (currentUser.avatars.isNotEmpty &&
                                  currentUser.avatars[0].downloadUrl != null)
                              ? CircleAvatar(
                                  radius: 20.r,
                                  backgroundImage: (currentUser
                                              .avatars.isNotEmpty &&
                                          currentUser.avatars[0].downloadUrl !=
                                              null)
                                      ? NetworkImage(currentUser.avatars[0]
                                          .downloadUrl!) as ImageProvider
                                      : AssetImage(AssetUrl.profile)
                                          as ImageProvider,
                                  backgroundColor: Colors.transparent,
                                )
                              : CircleAvatar(
                                  radius: 20.r,
                                  backgroundColor: colors.accBottomColor2,
                                  child: Center(
                                    child: Text(
                                      (currentUser.firstName ?? "")[0]
                                          .toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),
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
