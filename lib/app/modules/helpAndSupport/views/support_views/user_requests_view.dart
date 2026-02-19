import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../di/di.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import 'package:thefatmoney/app/modules/helpAndSupport/controllers/help_and_support_controller.dart';

import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';

class UserRequestsView extends StatelessWidget {
  final HelpAndSupportController controller =
      Get.find<HelpAndSupportController>();

  UserRequestsView({super.key});

  Color getStatusColor(String? status) {
    switch (status?.toLowerCase().replaceAll('_', ' ')) {
      case 'open':
        return Colors.red;
      case 'closed':
        return Colors.grey;
      case 'in progress':
        return Colors.orange;
      case 'completed':
        return Colors.green;
      case 'resolved':
        return Colors.blue;
      case 'on hold':
        return Colors.amber;
      default:
        return Colors.blueGrey;
    }
  }

  String getTranslatedStatus(String? status) {
    switch (status?.toLowerCase().replaceAll('_', ' ')) {
      case 'open':
        return 'statusOpen'.tr;
      case 'closed':
        return 'statusClosed'.tr;
      case 'in progress':
        return 'statusInProgress'.tr;
      case 'completed':
        return 'statusCompleted'.tr;
      case 'resolved':
        return 'statusResolved'.tr;
      case 'on hold':
        return 'statusOnHold'.tr;
      default:
        return status ?? '';
    }
  }

  String getTranslatedProductType(String? productType) {
    switch (productType?.toLowerCase()) {
      case 'accounting':
        return 'accounting'.tr;
      case 'investment':
        return 'investment'.tr;
      case 'loan':
        return 'loan'.tr;
      case 'trading':
        return 'trading'.tr;
      case 'insurance':
        return 'insurance'.tr;
      default:
        return productType ?? '';
    }
  }

  String formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('d MMMM yyyy').format(date);
    } catch (e) {
      return dateStr.split('T').first;
    }
  }

  void showFullScreenImage(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (_) {
        final double maxHeight = MediaQuery.of(context).size.height * 0.7;
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 40),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: maxHeight,
              maxWidth: MediaQuery.of(context).size.width * 0.95,
            ),
            child: Stack(
              children: [
                Center(
                  child: InteractiveViewer(
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    icon:
                        const Icon(Icons.close, color: Colors.white, size: 28),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ValueNotifier<String> selectedTab = ValueNotifier('All');
    return Scaffold(
      appBar: commonWidgets.settingAppbar(
        title: "myRequests".tr,
        iconOnRight: true,
        onRightIconTap: () {
          locator<UserTracing>().trace(ScreensTracing.backButton,
              ScreensTracing.backButton, ScreensTracing.backButton);
          Get.back();
        },
      ),
      body: Container(
        decoration: AppTheme.updatedTheme,
        child: Column(
          children: [
            // Tab Bar
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: ValueListenableBuilder<String>(
                valueListenable: selectedTab,
                builder: (context, tab, _) => Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => selectedTab.value = 'All',
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            vertical: 8.h, horizontal: 8.w),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: tab == 'All'
                                  ? Colors.blue
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                        ),
                        child: Text(
                          "all".tr,
                          style: TextStyle(
                            color: tab == 'All' ? Colors.blue : Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 15.sp,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 24.w),
                    GestureDetector(
                      onTap: () => selectedTab.value = 'Resolved',
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            vertical: 8.h, horizontal: 8.w),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: tab == 'Resolved'
                                  ? Colors.blue
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                        ),
                        child: Text(
                          "resolved".tr,
                          style: TextStyle(
                            color:
                                tab == 'Resolved' ? Colors.blue : Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 15.sp,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoadingRequests.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.requests.isEmpty) {
                  return Center(
                    child: Text("noRequestsFound".tr),
                  );
                }

                return ValueListenableBuilder<String>(
                  valueListenable: selectedTab,
                  builder: (context, tab, _) {
                    final filteredRequests = tab == 'All'
                        ? controller.requests
                        : controller.requests
                            .where((r) => (r.status?.toLowerCase() == 'closed'))
                            .toList();
                    if (filteredRequests.isEmpty) {
                      return Center(child: Text("noRequestsFound".tr));
                    }
                    return ListView.builder(
                      padding: EdgeInsets.all(16.w),
                      itemCount: filteredRequests.length,
                      itemBuilder: (context, index) {
                        final request = filteredRequests[index];
                        final expanded = false.obs;
                        // ...existing code for request card...
                        return Container(
                          margin: EdgeInsets.only(bottom: 12.h),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0xFF15265C),
                                Color(0xFF1E3683),
                                Color(0xFF15265C),
                              ],
                              stops: [0.0, 0.536, 1.0],
                            ),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2),
                              width: 1.w,
                            ),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.all(12.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Status Badge
                              Container(
                                padding: EdgeInsets.symmetric(
                                  vertical: 4.h,
                                  horizontal: 8.w,
                                ),
                                decoration: BoxDecoration(
                                  color: getStatusColor(request.status),
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                child: Text(
                                  getTranslatedStatus(request.status),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.sp,
                                    height: 1,
                                  ),
                                ),
                              ),
                              SizedBox(height: 8.h),

                              // Product type
                              Text(
                                getTranslatedProductType(request.productType),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16.sp,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Obx(() {
                                final text = request.query ?? '';
                                final isExpanded = expanded.value;
                                const cutoff = 100;

                                String visibleText = text;
                                if (!isExpanded && text.length > cutoff) {
                                  visibleText = text.substring(0, cutoff);
                                }

                                return RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: visibleText,
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          color: Colors.white70,
                                        ),
                                      ),
                                      if (text.length > cutoff)
                                        TextSpan(
                                          text:
                                              isExpanded ? " Less" : " ...More",
                                          style: TextStyle(
                                            color: Colors.blue,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13.sp,
                                          ),
                                          recognizer: TapGestureRecognizer()
                                            ..onTap = () => expanded.value =
                                                !expanded.value,
                                        ),
                                    ],
                                  ),
                                );
                              }),
                              SizedBox(height: 6.h),

                              // Created date
                              Text(
                                formatDate(request.createdAt),
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: Colors.white54,
                                ),
                              ),
                              if (request.screenShots != null &&
                                  request.screenShots!.isNotEmpty) ...[
                                SizedBox(height: 10.h),
                                Text(
                                  "issueScreenshot".tr,
                                  style: TextStyle(
                                    color: Colors.blue,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 6.h),
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children:
                                        request.screenShots!.map((screenshot) {
                                      return Stack(
                                        children: [
                                          // Screenshot Thumbnail
                                          GestureDetector(
                                            onTap: () {
                                              if (screenshot.publicUrl !=
                                                  null) {
                                                showFullScreenImage(context,
                                                    screenshot.publicUrl!);
                                              }
                                            },
                                            child: Container(
                                              margin:
                                                  EdgeInsets.only(right: 8.w),
                                              width: 60.w,
                                              height: 47.h,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(2.r),
                                                image:
                                                    screenshot.publicUrl != null
                                                        ? DecorationImage(
                                                            image: NetworkImage(
                                                                screenshot
                                                                    .publicUrl!),
                                                            fit: BoxFit.cover,
                                                          )
                                                        : null,
                                                color: Colors.black26,
                                              ),
                                            ),
                                          ),
                                          if (screenshot.publicUrl != null)
                                            Positioned(
                                              top: 2,
                                              right: 10,
                                              child: GestureDetector(
                                                onTap: () {
                                                  showFullScreenImage(context,
                                                      screenshot.publicUrl!);
                                                },
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    color: Colors.black54,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            4.r),
                                                  ),
                                                  padding: EdgeInsets.all(2.w),
                                                  child: const Icon(
                                                    Icons.fullscreen,
                                                    color: Colors.white,
                                                    size: 14,
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
