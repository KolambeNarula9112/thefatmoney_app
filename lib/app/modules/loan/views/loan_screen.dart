import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pagepilot/pagepilot.dart';
import 'package:pagepilot/widgets/page_pilot_banner.dart';
import 'package:pagepilot/widgets/page_pilot_widgets.dart';
import 'package:skeletons/skeletons.dart';

import '../../../../di/di.dart';
import '../../../../main.dart';
import '../../../core/constants/asset_url.dart';
import '../../../data/models/users/user_model.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/deep_link/deep_link.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../Notifications/notifications_screen.dart';
import '../../Settings/views/userData.dart';
import '../../trading/widgets/search_component.dart';
import '../../utilities/widgets/news_section_widget.dart';
import '../controllers/loan_controller.dart';
import '../widgets/insurance_widget.dart';
import '../widgets/loan_floating_button.dart';
import '../widgets/loan_grid_widget.dart';
import '../widgets/loan_summary_card.dart';

class LoanView extends StatefulWidget {
  const LoanView({super.key});

  @override
  State<LoanView> createState() => _LoanViewState();
}

class _LoanViewState extends State<LoanView> with RouteAware {
  final _pagepilotPlugin = Pagepilot();
  final LoanController loanController = Get.find<LoanController>();
  late UserModel currentUser;

  getUserDetails() {
    String currentUserStr = box.read(PrefsKey.currentUser);
    dynamic currentUserJson = jsonDecode(currentUserStr);
    currentUser = UserModel.fromJson(currentUserJson);
  }

  @override
  void initState() {
    super.initState();

    final loanTabParam = Get.parameters["loanTabIndex"];
    final index = loanTabParam != null ? int.tryParse(loanTabParam) ?? 0 : 0;
    loanController.selectedTabIndex.value = index;

    if (Get.parameters["addLoan"] == "true") {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        loanController.clickHandler(
            index: loanController.selectedTabIndex.value);
      });
    }
    loanController.getUserLoanDetails();

    getUserDetails();
    // _pagepilotPlugin.show(
    //   context: context,
    //   screen: Routes.LOANS_SCREEN,
    // );
    showKycFloater();
  }

  @override
  void dispose() {
    PagePilot.hideFloatingWidget();
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  showKycFloater() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Call your method that uses screenSize or Overlay.of(context)
      PagePilot.showFloatingWidget(
        context,
        isVisible: !(currentUser.isKYCVerified ?? false),
        position: "bottomleft",
        isDraggable: true,
        onTap: () {
          loanController.clickHandler(
              currentUser: currentUser,
              index: loanController.selectedTabIndex.value);
        },
        customWidget: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF874DFF), Color(0xFF2885FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              transform: GradientRotation(87.61 * 3.1415927 / 180),
            ),
            borderRadius: BorderRadius.horizontal(
              left: Radius.circular(20.r),
              right: Radius.circular(20.r),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                AssetUrl.verify,
                width: 16.w,
                height: 16.h,
                color: Colors.white,
              ),
              SizedBox(width: 4.w),
              Text(
                "verifyKyc".tr,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 4.w),
              Icon(
                Icons.keyboard_arrow_right_rounded,
                color: const Color(0xFF0069CA),
                size: 16.w,
              ),
            ],
          ),
        ),
      );
    });
  }

  @override
  void didPopNext() {
    showKycFloater();
  }

  @override
  void didPushNext() {
    print("User left this screen");
    _pagepilotPlugin.dispose();
    PagePilot.hideFloatingWidget();
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: AppTheme.maindashboardTheme,
      child: Scaffold(
        backgroundColor: isDark ? Colors.transparent : const Color(0xFFECF5FF),
        floatingActionButton: LoanFloatingButton(
          currentUser: currentUser,
        ),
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
                      padding: EdgeInsets.symmetric(
                          horizontal: 16.w, vertical: 10.h),
                      child: Row(
                        children: [
                          Expanded(
                            child: SearchComponent(
                              toScreen: "LoanScreen",
                              width: MediaQuery.of(context).size.width * 0.777 -
                                  32,
                              hintText: '${"search".tr} ${"loan".tr}...',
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
                                  ScreensTracing.profileScreen.action
                                      .profileScreenButton);
                              Get.to(() => const UserProfileView());
                            },
                            child: (currentUser.avatars.isNotEmpty &&
                                    currentUser.avatars[0].downloadUrl != null)
                                ? CircleAvatar(
                                    radius: 20.r,
                                    backgroundImage:
                                        (currentUser.avatars.isNotEmpty &&
                                                currentUser.avatars[0]
                                                        .downloadUrl !=
                                                    null)
                                            ? NetworkImage(currentUser
                                                .avatars[0]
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
                    commonWidgets.loanTabBar(loanController, context),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: RefreshIndicator(
          onRefresh: () async =>
              await loanController.fetchGroupedLoan(force: true),
          child: Obx(
            () => loanController.selectedTabIndex.value == 0
                ? SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 5.h),
                        loanController.isGroupedLoanLoading.value
                            ? Padding(
                                padding: EdgeInsets.only(
                                    left: 12.0.w, right: 12.0.w),
                                child: SkeletonAvatar(
                                  style: SkeletonAvatarStyle(
                                      borderRadius: BorderRadius.circular(8.r),
                                      width: double.maxFinite,
                                      height: 100.h),
                                ),
                              )
                            : loanController.groupedLoan.value != null
                                ? LoanSummaryCard(
                                    totalLoan: double.parse(loanController
                                            .groupedLoan.value!.totalAmount ??
                                        "0"),
                                    paidAmount: double.parse(loanController
                                            .groupedLoan.value!.paidAmount ??
                                        "0"),
                                    balanceAmount: double.parse(loanController
                                            .groupedLoan.value!.pendingAmount ??
                                        "0"),
                                  )
                                : NoFound(
                                    amountText: "₹ 0.00",
                                    titleText: "No Loan found !",
                                    buttonText: "Get Started",
                                    onButtonPressed: () {},
                                  ),
                        Container(
                          color: isDark ? Colors.transparent : Colors.white,
                          child: Column(
                            children: [
                              PagePilotBanner(
                                identifier: "loan",
                                backgroundcolor: Colors.transparent,
                                titleStyle: TextStyle(color: Colors.cyan),
                                descriptionStyle:
                                    TextStyle(color: Colors.black),
                                itemHeight: 157,
                                autoplay: true,
                                deepLinkPrefix: "thefatmoney://",
                                onDeeplinkTap: (String link) {
                                  DeepLink.handleDeepLinkRouting(
                                      action: link, fromScreen: "banner");
                                },
                                itemWidth: double.infinity,
                                radius: 10,
                                autoplayDelay: 5000,
                                bottomIndicatorColor: colors.blueColor,
                              ),
                              SizedBox(height: 4.h),
                              LoanGridWidget(
                                isDark: isDark,
                                // loanqQuickAcessItems: loanqQuickAcessItems,
                                currentUser: currentUser,
                              ),
                              SizedBox(height: 8.h),
                              NewsSectionWidget(
                                isDark: isDark,
                                sourceScreen: "loan",
                                searchKeyword: "personal+loan+news+india",
                              ),
                              SizedBox(height: 90.h),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                : loanController.screens[loanController.selectedTabIndex.value],
          ),
        ),
      ),
    );
  }
}
