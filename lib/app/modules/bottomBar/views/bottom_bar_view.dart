import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/main.dart';

import '../../../../di/di.dart';
import '../../../data/models/users/user_model.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/deep_link/deep_link.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../../utils/utils.dart';
import '../../new_acc_dashboard/controller/acc_bottom_bar_controller.dart';
import '../../subscription/controllers/subscription_controller.dart';
import '../controller/bottom_bar_controller.dart';

class BottomBarView extends StatefulWidget {
  const BottomBarView({Key? key}) : super(key: key);

  @override
  State<BottomBarView> createState() => _BottomBarViewState();
}

class _BottomBarViewState extends State<BottomBarView> {
  final controller = Get.put(BottomBarController());
  final SubscriptionController subscriptionController =
      Get.find<SubscriptionController>();
  final AccBottomBarController accController =
      Get.find<AccBottomBarController>();
  int tabIndex = 0;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
      dynamic currentUserJson = jsonDecode(currentUserStr);
      UserModel currentUser = UserModel.fromJson(currentUserJson);
      if (currentUser.userType == "DEVTEST") {
        Utils.showLoggerFloater(context: context);
      }
      if (Get.parameters["tabIndex"] != null) {
        tabIndex = int.parse(Get.parameters["tabIndex"] ?? "0");
        controller.changeSelectedIndex(tabIndex);
        Get.parameters.remove("tabIndex");
      }
      () async {
        await subscriptionController.getSubscriptionPlans();
      }();
      // Handle deep link routing after build is complete
      Future.delayed(Duration.zero, () async {
        DeepLink.handleDeepLinkRouting(
            fromScreen: "home", controller: controller);
      });
    });

    () async {
      await accController.addUserToRefer();
    }();

    super.initState();
  }

  Widget _buildIcon(int index) {
    return Container(
      // key: index == 0
      //     ? keyDashboardAccounting
      //     : index == 1
      //         ? keyDashboardLoan
      //         : index == 3
      //             ? keyDashboardTrading
      //             : index == 4
      //                 ? keyDashboardInsurance
      //                 : null,
      color: colors.transparent,
      height: Get.height * 0.1,
      // width: Get.width * 0.1794,
      child: InkWell(
        onTap: () {
          if (index == 0) {
            // Get.to(() => AccountingDashboardView());
            controller.changeSelectedIndex(5);
          } else if (index == 1) {
            //Get.to(() => LoanScreen());//disable loan screen
            controller.changeSelectedIndex(index);
          } else {
            // controller.selectedIndex.value = index;
            controller.changeSelectedIndex(index);
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          verticalDirection: VerticalDirection.down,
          children: [
            Obx(
              () => SizedBox(
                height: 30,
                width: 30,
                child: Image.asset(
                  controller.bottomIcons[index],
                  color: (controller.selectedIndex.value == index && index != 0)
                      ? (controller.selectedIndex.value == 5)
                          ? null
                          : colors.selectedColor
                      : (controller.selectedIndex.value == 5 && index == 0)
                          ? colors.selectedColor
                          : colors.white,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Obx(
              () => commonWidgets.mediumText(
                text: controller.BottomNames[index].tr,
                fontSize: 9.0,
                OverFlow: TextOverflow.visible,
                fontWeight: FontWeight.w500,
                Color: (controller.selectedIndex.value == index && index != 0)
                    ? (controller.selectedIndex.value == 5)
                        ? null
                        : colors.selectedColor
                    : (controller.selectedIndex.value == 5 && index == 0)
                        ? colors.selectedColor
                        : colors.white,
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BottomBarController>(
      init: BottomBarController(),
      assignId: true,
      builder: (logic) {
        return PopScope(
          canPop: false,
          onPopInvoked: (_) async {
            bool isPop = await commonWidgets.showAlert(
              context,
              title: "exitApp".tr,
              body: "exitAppConfirmation".tr,
            );
            if (isPop) {
              exit(0); //for full app kill
            }
          },
          child: Scaffold(
            extendBody: true,
            bottomNavigationBar: Visibility(
              visible: MediaQuery.of(context).viewInsets.bottom == 0.0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Obx(
                    () => Visibility(
                      visible: subscriptionController
                              .userSubscriptionPlanModel.value?.status !=
                          "active",
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          // showModalBottomSheet(
                          //   context: context,
                          //   isScrollControlled: true,
                          //   backgroundColor: Colors.transparent,
                          //   barrierColor: Colors.black.withOpacity(0.25),
                          //   shape: RoundedRectangleBorder(
                          //     borderRadius: BorderRadius.only(
                          //       topRight: Radius.circular(10.r),
                          //       topLeft: Radius.circular(10.r),
                          //     ),
                          //   ),
                          //   builder: (context) => SubscriptionBottomSheet(),
                          // );
                          locator<UserTracing>().trace(
                              "",
                              ScreensTracing.subscriptionScreen,
                              "Subscription Button Tapped");
                          Get.toNamed(Routes.SUBSCRIPTION_VIEW);
                        },
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                              horizontal: 10.w, vertical: 10.h),
                          decoration:
                              BoxDecoration(color: Colors.white, boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.25),
                              spreadRadius: 0,
                              blurRadius: 4,
                              offset: const Offset(
                                  0, 4), // changes position of shadow
                            ),
                            BoxShadow(
                              color: Colors.black.withOpacity(0.25),
                              spreadRadius: 0,
                              blurRadius: 4,
                              offset: const Offset(
                                  1, 1), // changes position of shadow
                            ),
                          ]),
                          child: Row(
                            children: [
                              SvgPicture.asset(
                                "assets/icons/subscription_premium.svg",
                              ),
                              SizedBox(width: 10.w),
                              Flexible(
                                child: Text(
                                  "upgradeDescription".tr,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF333333),
                                  ),
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Icon(Icons.keyboard_arrow_right,
                                  size: 20.h, color: Colors.black),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  AnimatedContainer(
                    color: colors.transparent,
                    duration: const Duration(seconds: 2),
                    // height: isShow.value ? 120 : 0,
                    child: Container(
                      height: 90,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.bottomBar,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            flex: 35,
                            child: Container(
                              decoration: BoxDecoration(
                                color: colors.bottomBar,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  _buildIcon(0),
                                  _buildIcon(1),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 30,
                            child: Stack(
                              alignment: Alignment.topCenter,
                              children: [
                                Container(
                                  height: 95.h, //80
                                  decoration: BoxDecoration(
                                    color: colors.bottomBar,
                                  ),
                                ),
                                SizedBox(
                                  height: 100.h,
                                  child: Transform.translate(
                                    offset: Offset(0, -20),
                                    child: GestureDetector(
                                      onTap: () {
                                        controller.changeSelectedIndex(2);
                                      },
                                      onLongPress: () {
                                        locator<UserTracing>().trace(
                                            "",
                                            ScreensTracing.chatBotScreen.name,
                                            ScreensTracing.chatBotScreen.action.chatBotScreenButton);
                                        Get.toNamed(Routes.CHAT_BOT_VIEW);
                                      },
                                      child: UnconstrainedBox(
                                        child: Container(
                                          // height: 90.h,
                                          // width: 90.w,
                                          decoration: BoxDecoration(
                                            color: colors.bottomBar,
                                            // border: Border.all(
                                            //     color: Color(0xFF20FFFD),
                                            //     width: 0.4.w),
                                            shape: BoxShape.circle,
                                          ),
                                          child: UnconstrainedBox(
                                            child: Container(
                                              // height: 79.h,
                                              // width: 79.w,
                                              decoration: BoxDecoration(
                                                color: colors.bottomBar,
                                                border: Border.all(
                                                    color: Color(0xFF20FFFD),
                                                    width: 0.8.w),
                                                shape: BoxShape.circle,
                                              ),
                                              child: Container(
                                                height: 72.h,
                                                width: 72.w,
                                                decoration: BoxDecoration(
                                                  image: DecorationImage(
                                                    image: AssetImage(
                                                      "assets/images/logo_bg.gif",
                                                    ),
                                                    filterQuality:
                                                        FilterQuality.high,
                                                    fit: BoxFit.cover,
                                                  ),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: UnconstrainedBox(
                                                  child: Image.asset(
                                                    "assets/icons/elephant.png",
                                                    height: 45.h,
                                                    width: 48.w,
                                                    filterQuality:
                                                        FilterQuality.high,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 35,
                            child: Container(
                              decoration: BoxDecoration(
                                color: colors.bottomBar,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  _buildIcon(3),
                                  _buildIcon(4),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // This is the critical change - use controller screens
            body: Obx(() => controller.screens[controller.selectedIndex.value]),
          ),
        );
      },
    );
  }
}
