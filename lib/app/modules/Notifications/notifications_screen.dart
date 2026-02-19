import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/generated/locales.g.dart';
import 'package:skeletons/skeletons.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import '../../../di/di.dart';
import '../../data/models/users/user_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../utils/storage/prefs_key.dart';
import '../../utils/deep_link/deep_link.dart';
import '../../utils/tracing/user_tracing.dart';
import '../../utils/tracing/user_tracing_screens_name.dart';
import 'Widgets/Notification_card.dart';
import 'controller/notification_controller.dart';

class NotificationScreen extends GetView<NotificationController> {
  const NotificationScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
    dynamic currentUserJson = jsonDecode(currentUserStr);
    UserModel currentUser = UserModel.fromJson(currentUserJson);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.refreshNotifications();
    });

    return GetBuilder<NotificationController>(
      init: NotificationController(),
      assignId: true,
      builder: (logic) {
        return Scaffold(
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(70.h),
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(12.r),
                bottomRight: Radius.circular(12.r),
              ),
              child: AppBar(
                toolbarHeight: 80.h,
                backgroundColor: colors.appbar,
                elevation: 0,
                automaticallyImplyLeading: false,
                leading: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: 15.w),
                    child: GestureDetector(
                      onTap: () {
                        locator<UserTracing>().trace(
                            ScreensTracing.backButton,
                            ScreensTracing.backButton,
                            ScreensTracing.backButton);
                        Get.back();
                      },
                      child: Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color: colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_back,
                          color: colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
                title: Obx(() {
                  final unreadCount = controller.unreadNotificationCount;
                  final titleText = unreadCount > 0
                      ? '${LocaleKeys.notifications.tr} ($unreadCount)'
                      : LocaleKeys.notifications.tr;
                  return Text(
                    titleText,
                    style: TextStyle(
                      color: colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  );
                }),
              ),
            ),
          ),
          body: Container(
            decoration: AppTheme.maindashboardTheme,
            child: Obx(() {
              if (controller.isLoading.value &&
                  controller.NotificationArray.isEmpty) {
                return ListView.builder(
                  padding: EdgeInsets.all(12.sp),
                  itemCount: 5,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: EdgeInsets.all(5.r),
                      child: Container(
                        padding: EdgeInsets.all(12.r),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              colors.notificationCard1,
                              colors.notificationCard2
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border(
                            left:
                                BorderSide(color: colors.blueColor, width: 3.w),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: SkeletonAvatar(
                                    style: SkeletonAvatarStyle(
                                      width: double.infinity,
                                      height: 16.h,
                                      borderRadius: BorderRadius.circular(4.r),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                SkeletonAvatar(
                                  style: SkeletonAvatarStyle(
                                    width: 16.w,
                                    height: 16.h,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 6.h),
                            SkeletonAvatar(
                              style: SkeletonAvatarStyle(
                                width: double.infinity,
                                height: 12.h,
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                            ),
                            SizedBox(height: 4.h),
                            SkeletonAvatar(
                              style: SkeletonAvatarStyle(
                                width: 200.w,
                                height: 12.h,
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Row(
                              children: [
                                SkeletonAvatar(
                                  style: SkeletonAvatarStyle(
                                    width: 16.w,
                                    height: 16.h,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                SizedBox(width: 5.w),
                                SkeletonAvatar(
                                  style: SkeletonAvatarStyle(
                                    width: 80.w,
                                    height: 12.h,
                                    borderRadius: BorderRadius.circular(4.r),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }

              // Show error state
              if (controller.error.value.isNotEmpty &&
                  controller.NotificationArray.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 80,
                        color: colors.white.withOpacity(0.5),
                      ),
                      SizedBox(height: 16),
                      Text(
                        "Oops!",
                        style: TextStyle(
                          color: colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        controller.error.value,
                        style: TextStyle(
                          color: colors.white.withOpacity(0.7),
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () {
                          controller.refreshNotifications();
                        },
                        child: Text('Retry'),
                      ),
                    ],
                  ),
                );
              }
              // Show empty state
              if (controller.NotificationArray.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // SizedBox(height: 90),
                      Image.asset(AssetUrl.noNotifications,
                          height: 34.h, width: 34.w),
                      SizedBox(height: 12.h),
                      Text(
                        LocaleKeys.noNotifications.tr,
                        style: TextStyle(
                          color: colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        LocaleKeys.noNotificationsDescription.tr,
                        style: TextStyle(
                          color: colors.white,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                );
              }

              // Show notifications list
              return RefreshIndicator(
                onRefresh: () {
                  return controller.refreshNotifications();
                },
                child: ListView.builder(
                  padding: EdgeInsets.all(12.sp),
                  itemCount: controller.NotificationArray.length,
                  itemBuilder: (context, index) {
                    final data = controller.NotificationArray[index];
                    final bool isTester = currentUser.userType == "TESTER";
                    final notificationKey =
                        data.id ?? data.sId ?? index.toString();

                    return NotificationCard(
                      key: ValueKey('notification_$notificationKey'),
                      date: controller.getTimeAgo(data.createdAt),
                      isRead: isTester ? true : (data.isRead ?? true),
                      title: data.title?.toString() ?? "No Title",
                      subtitle:
                          data.description?.toString() ?? "No Description",
                      onPressed:
                          // isTester
                          //     ? () {
                          //         String? extractedLoanId;

                          //         try {
                          //           if (data.data != null && data.data is Map) {
                          //             final dataMap = data.data as Map;
                          //             extractedLoanId =
                          //                 dataMap['loanId']?.toString();
                          //           }

                          //           extractedLoanId ??= data.loanId?.toString();

                          //           // Try toJson fallback
                          //           if (extractedLoanId == null ||
                          //               extractedLoanId.isEmpty) {
                          //             final dataJson = data.toJson();
                          //             final loanIdFromJson =
                          //                 dataJson['data']?['loanId'];
                          //             if (loanIdFromJson != null) {
                          //               extractedLoanId = loanIdFromJson.toString();
                          //             }
                          //           }
                          //         } catch (e) {
                          //           print('Error extracting loanId: $e');
                          //         }

                          //         if (extractedLoanId != null &&
                          //             extractedLoanId.isNotEmpty &&
                          //             extractedLoanId != 'null') {
                          //           locator<UserTracing>().trace(
                          //               "",
                          //               ScreensTracing.congratulationScreen,
                          //               "Congratulations");
                          //           Get.toNamed('/congratulations',
                          //               parameters: {'loanId': extractedLoanId});
                          //         } else {
                          //           locator<UserTracing>().trace(
                          //               "",
                          //               ScreensTracing.congratulationScreen,
                          //               "Congratulations");
                          //           Get.toNamed('/congratulations');
                          //         }
                          //       }
                          () async {
                        // Mark notification as read
                        if (data.id != null && !(data.isRead ?? true)) {
                          await controller.markAsRead(data.id!, index);
                        }
                        // Force route to transaction tab
                        await DeepLink.handleDeepLinkRouting(
                          action: '/transactions',
                          fromScreen: "notification",
                        );
                      },
                    );
                  },
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
