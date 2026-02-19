import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:pagepilot/pagepilot.dart';
import 'package:pagepilot/widgets/page_pilot_banner.dart';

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
import '../../loan/widgets/insurance_widget.dart';
import '../../subscription/controllers/subscription_controller.dart';
import '../../trading/widgets/search_component.dart';
import '../../utilities/widgets/news_section_widget.dart';
import '../controllers/insurance_controller.dart';
import '../widgets/insurance_category_widget.dart';

class InsuranceView extends StatefulWidget {
  const InsuranceView({super.key});

  @override
  State<InsuranceView> createState() => _InsuranceViewState();
}

class _InsuranceViewState extends State<InsuranceView> with RouteAware {
  //final dashboardController = Get.find<AccountingDashBoardController>();
  final _pagepilotPlugin = Pagepilot();
  final InsuranceController insuranceController =
      Get.put(InsuranceController());
  final int itemCount = 3;
  final ScrollController _scrollController = ScrollController();
  final SubscriptionController subscriptionController =
      Get.find<SubscriptionController>();

  List quickAcessItems = [
    {
      "name": "Car",
      "color": const Color(0xFFF6AC0B),
      "image": "assets/images/insurance/car.svg"
    },
    {"name": "Travel", "image": "assets/images/insurance/travel.svg"},
    {
      "name": "Investment",
      "color": const Color(0xFF5895FF),
      "image": "assets/images/insurance/investment.svg"
    },
    {"name": "Family", "image": "assets/images/insurance/family.svg"},
    {
      "name": "Medical",
      "color": Colors.green,
      "image": "assets/images/insurance/health.svg"
    },
    {
      "name": "Savings",
      "color": const Color(0xFF96BD3F),
      "image": "assets/images/insurance/savings.svg"
    },
    {"name": "Health", "image": "assets/images/insurance/healthcare.svg"},
    {
      "name": "Life",
      "color": const Color(0xFFE05654),
      "image": "assets/images/insurance/life.svg"
    }
  ];

  @override
  void initState() {
    super.initState();
    // _pagepilotPlugin.show(
    //   context: context,
    //   screen: Routes.INSURANCE_SCREEN,
    // );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void didPopNext() {
    // _pagepilotPlugin.dispose();
  }

  @override
  void didPushNext() {
    _pagepilotPlugin.dispose();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Widget _buildRiskCategoryButtons(
      String title, bool isSelected, void Function() onTap, bool isDark) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(right: 8),
        padding: EdgeInsets.symmetric(vertical: 7, horizontal: 13),
        decoration: BoxDecoration(
          border: Border.all(
              color: isDark
                  ? isSelected
                      ? colors.textButtonColor
                      : colors.lightGreyContainerColor
                  : isSelected
                      ? Color(0xFF0069CA)
                      : Colors.transparent),
          color: isSelected
              ? isDark
                  ? colors.white
                  : Color(0xFFECF5FF)
              : (isDark ? colors.lightGreyContainerColor : Color(0xFFF4F4F4)),
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          title,
          style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isSelected
                  ? isDark
                      ? colors.textButtonColor
                      : Color(0xFF0069CA)
                  : isDark
                      ? colors.brownColor
                      : Color(0xFF616161)),
        ),
      ),
    );
  }

  scrollToFirst() {
    _scrollController.animateTo(0.0,
        duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    String currentUserStr = box.read(PrefsKey.currentUser);
    dynamic currentUserJson = jsonDecode(currentUserStr);
    UserModel currentUser = UserModel.fromJson(currentUserJson);
    return Container(
      decoration: AppTheme.maindashboardTheme,
      child: Scaffold(
        backgroundColor: isDark ? Colors.transparent : const Color(0xFFECF5FF),
        floatingActionButton: Stack(
          clipBehavior: Clip.none,
          children: [
            Obx(
              () => Positioned(
                bottom: subscriptionController
                            .userSubscriptionPlanModel.value?.status !=
                        "active"
                    ? 140.h
                    : 80.h,
                right: 10.w,
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    height: 55.h,
                    width: 55.w,
                    padding: EdgeInsets.all(12.r),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          colors.buttonGradient1,
                          colors.buttonGradient2
                        ],
                      ),
                    ),
                    child: InkWell(
                      child: Icon(Icons.add, color: colors.white, size: 30.r),
                    ),
                  ),
                ),
              ),
            )
          ],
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
                              hintText: 'Search Insurance...',
                              toScreen: "InsuranceView",
                              width: MediaQuery.of(context).size.width * 0.777,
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
                              Get.to(() => const UserProfileView())
                                  ?.then((value) {
                                if (value == true) {
                                  // Refresh logic if needed
                                }
                              });
                            },
                            child: commonWidgets.userAvatar(
                              radius: 20.r,
                              currentUser.avatars.isNotEmpty
                                  ? currentUser.avatars[0].downloadUrl
                                  : null,
                              currentUser.firstName.toString(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    commonWidgets.insuranceTabBar(insuranceController, context),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
              child: GetBuilder(
                  init: InsuranceController(),
                  builder: (InsuranceController insuranceController) {
                    return Obx(
                      () => Padding(
                        padding: EdgeInsets.only(top: 15),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              if (insuranceController.selectedTabIndex.value ==
                                  0)
                                Container(
                                  color: isDark
                                      ? Colors.transparent
                                      : Colors.white,
                                  child: Column(
                                    children: [
                                      NoFound(
                                        amountText: "₹ 0.00",
                                        titleText: "No Insurance found !",
                                        buttonText: "Get Started",
                                        onButtonPressed: () {},
                                      ),
                                      SizedBox(
                                        height: 5.h,
                                      ),
                                      PagePilotBanner(
                                        identifier: "insurance",
                                        backgroundcolor: Colors.transparent,
                                        titleStyle:
                                            TextStyle(color: Colors.cyan),
                                        descriptionStyle:
                                            TextStyle(color: Colors.black),
                                        itemHeight: 157,
                                        autoplay: true,
                                        deepLinkPrefix: "thefatmoney://",
                                        onDeeplinkTap: (String link) {
                                          DeepLink.handleDeepLinkRouting(
                                              action: link,
                                              fromScreen: "banner");
                                        },
                                        itemWidth: double.infinity,
                                        radius: 10,
                                        autoplayDelay: 5000,
                                        bottomIndicatorColor: colors.blueColor,
                                      ),
                                      SizedBox(height: 4),
                                      Container(
                                        padding: EdgeInsets.only(
                                            left: 16, right: 16, bottom: 16),
                                        color: isDark
                                            ? Colors.transparent
                                            : Colors.white,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Explore Insurance',
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            SizedBox(height: 8.h),
                                            GridView.builder(
                                              padding: EdgeInsets.zero,
                                              shrinkWrap: true,
                                              physics:
                                                  const NeverScrollableScrollPhysics(),
                                              itemCount: quickAcessItems.length,
                                              gridDelegate:
                                                  SliverGridDelegateWithFixedCrossAxisCount(
                                                      crossAxisCount: 4,
                                                      crossAxisSpacing: 9,
                                                      mainAxisSpacing: 8),
                                              itemBuilder:
                                                  (BuildContext context,
                                                      int index) {
                                                return GestureDetector(
                                                  behavior:
                                                      HitTestBehavior.opaque,
                                                  onTap: () {},
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      gradient: LinearGradient(
                                                        begin:
                                                            Alignment.topCenter,
                                                        end: Alignment
                                                            .bottomCenter,
                                                        colors: [
                                                          colors
                                                              .circlegradient1,
                                                          colors.circlegradient2
                                                        ],
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                    ),
                                                    child: Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceEvenly,
                                                      children: [
                                                        Center(
                                                          child:
                                                              SvgPicture.asset(
                                                            color: colors.white,
                                                            quickAcessItems[
                                                                index]["image"],
                                                          ),
                                                        ),
                                                        Text(
                                                          quickAcessItems[index]
                                                              ["name"],
                                                          style: TextStyle(
                                                              color: isDark
                                                                  ? Colors.white
                                                                  : Colors
                                                                      .black,
                                                              fontSize: 10,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      InsuranceCategoryWidget(
                                        insuranceController:
                                            insuranceController,
                                        isDark: isDark,
                                        scrollController: _scrollController,
                                        onCategoryChanged: scrollToFirst,
                                      ),
                                      SizedBox(height: 8.h),
                                      NewsSectionWidget(
                                        isDark: isDark,
                                        sourceScreen: "insurance",
                                        searchKeyword: "insurance+news+india",
                                      ),
                                    ],
                                  ),
                                )
                              else
                                CommonWidgets().noDataWidget(height: 150)

                              // Container(
                              //     height: 150.0.h,
                              //     alignment: Alignment.center,
                              //     child: Column(
                              //       children: [
                              //         Image.asset(
                              //           "assets/images/no_stats.png",
                              //           height: 97.0.h,
                              //           width: 107.0.w,
                              //         ),
                              //         Text("No data found !",
                              //             style: GoogleFonts.roboto(
                              //                 fontWeight: FontWeight.w500,
                              //                 fontSize: 16.0.sp)),
                              //       ],
                              //     )),
                            ]),
                      ),
                    );
                  })),
        ),
      ),
    );
  }
}
