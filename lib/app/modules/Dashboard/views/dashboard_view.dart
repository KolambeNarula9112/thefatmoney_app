import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nb_utils/nb_utils.dart' as nb;
import 'package:pagepilot/pagepilot.dart';
import 'package:pagepilot/widgets/page_pilot_banner.dart';
import 'package:thefatmoney/app/modules/insurance/widgets/insurance_summary_widget.dart';
import 'package:thefatmoney/app/modules/utilities/widgets/news_section_widget.dart';

import '../../../../di/di.dart';
import '../../../../main.dart';
import '../../../core/constants/asset_url.dart';
import '../../../data/models/users/user_model.dart';
import '../../../data/network/api_repo/auth_api/auth_api.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/amount_util.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/constant/padding_side.dart';
import '../../../utils/deep_link/deep_link.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../../utils/utils.dart';
import '../../Notifications/notifications_screen.dart';
import '../../Settings/views/userData.dart';
import '../../accounting/controllers/accounting_controller.dart';
import '../../accounting/controllers/accounting_dash_board_controller.dart';
import '../../accounting/views/dashboard/widgets/balance_income_expense_section.dart';
import '../../bottomBar/controller/bottom_bar_controller.dart';
import '../../loan/controllers/loan_controller.dart';
import '../../loan/widgets/loan_summary_card.dart';
import '../../subscription/controllers/subscription_controller.dart';
import '../../trading/controllers/trading_controller.dart';
import '../../trading/widgets/search_component.dart';
import '../controller/main_dashboard_controller.dart';
import '../widgets/dashboard_floating_button_widget.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({Key? key}) : super(key: key);

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> with RouteAware {
  final _pagepilotPlugin = Pagepilot();
  final accountingController = Get.find<AccountingController>();
  final bottomBarController = Get.put(BottomBarController());

  final LoanController loanController = Get.find<LoanController>();
  final SubscriptionController subscriptionController =
      Get.find<SubscriptionController>();
  final TradingController tradingController = Get.put(TradingController());
  final accountingDashboardController =
      Get.find<AccountingDashboardController>();
  final MainDashBoardController mainController =
      Get.find<MainDashBoardController>();
  bool isSharing = false;
  ScrollController scrollController = ScrollController();

  @override
  void initState() {
    // _pagepilotPlugin.show(
    //   context: context,
    //   screen: Routes.DASHBOARD,
    // );
    super.initState();
    Timer? _scrollStopTimer;
    bool _wasScrolling = false;
    fetch();

    scrollController.addListener(() {
      // Detect scroll start
      if (!_wasScrolling) {
        _wasScrolling = true;
        print("Scroll started");
        mainController.isScrolling.value = true;
      }

      // Reset the timer on every scroll update
      _scrollStopTimer?.cancel();
      _scrollStopTimer = Timer(const Duration(milliseconds: 200), () {
        _wasScrolling = false;
        print("Scroll ended");
        mainController.isScrolling.value = false;
      });
    });
  }

  void fetch() async {
    await subscriptionController.getUserSubscriptionPlans();
    await loanController.fetchTfmScore();
  }

  @override
  void dispose() {
    super.dispose();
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
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
    dynamic currentUserJson = jsonDecode(currentUserStr);
    UserModel currentUser = UserModel.fromJson(currentUserJson);

    void updateUserDetails() {
      AuthServiceCall().getUserDetails();
      accountingDashboardController.getSettingsConfig();
      loanController.fetchTfmScore();
    }

    bool hasBankOrCreditCard = accountingController.subAccountsCategories.any(
      (subAccount) {
        String parentCategoryName =
            subAccount.parentCategory?.name.toString().toLowerCase() ?? '';
        return parentCategoryName == "bank" ||
            parentCategoryName == "creditcard";
      },
    );

    return Container(
      decoration: AppTheme.maindashboardTheme,
      child: Scaffold(
        backgroundColor: colors.transparent,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(80.h),
          child: ClipRRect(
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20.r),
              bottomRight: Radius.circular(20.r),
            ),
            child: Container(
              color: colors.appbar,
              child: SafeArea(
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  child: Row(
                    children: [
                      Expanded(
                        child: SearchComponent(
                          toScreen: "DashboardView",
                          width: MediaQuery.of(context).size.width * 0.777 - 30,
                          hintText: '${"search".tr}...',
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
                          updateUserDetails();
                          locator<UserTracing>().trace(
                              "",
                              ScreensTracing.profileScreen.name,
                              ScreensTracing
                                  .profileScreen.action.profileScreenButton);
                          Get.to(() => const UserProfileView());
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
              ),
              // AppBar(
              //   backgroundColor: Colors.transparent,
              //   elevation: 0,
              //   automaticallyImplyLeading: false,
              //   toolbarHeight: 80,
              //   title: SearchComponent(
              //     toScreen: "DashboardView",
              //     width: MediaQuery.of(context).size.width * 0.777 - 30,
              //     hintText: 'Search here...',
              //   ),
              //   actions: [
              //     InkWell(
              //       onTap: () {
              //         Get.to(() => NotificationScreen());
              //       },
              //       child: Image.asset(
              //         AssetUrl.bellNotificationIcon,
              //         height: 27.h,
              //         width: 27.w,
              //       ),
              //     ),
              //     SizedBox(width: 5.w),
              //     Padding(
              //       padding: EdgeInsets.only(
              //         right: Get.width * commonSize.paddingWidth * 0.6,
              //       ),
              //       child: InkWell(
              //         onTap: () {
              //           updateUserDetails();
              //           Get.to(() => const UserProfileView());
              //         },
              //         child: (currentUser.avatars.isNotEmpty &&
              //                 currentUser.avatars[0].downloadUrl != null)
              //             ? CircleAvatar(
              //                 radius: 20.r,
              //                 backgroundImage: (currentUser
              //                             .avatars.isNotEmpty &&
              //                         currentUser.avatars[0].downloadUrl !=
              //                             null)
              //                     ? NetworkImage(
              //                             currentUser.avatars[0].downloadUrl!)
              //                         as ImageProvider
              //                     : AssetImage(AssetUrl.profile)
              //                         as ImageProvider,
              //                 backgroundColor: Colors.transparent,
              //               )
              //             : CircleAvatar(
              //                 radius: 20.r,
              //                 backgroundColor: colors.accBottomColor2,
              //                 child: Center(
              //                   child: Text(
              //                     (currentUser.firstName ?? "")[0]
              //                         .toUpperCase(),
              //                     style: TextStyle(
              //                       fontSize: 16.sp,
              //                       color: Colors.white,
              //                     ),
              //                   ),
              //                 ),
              //               ),
              //       ),
              //     ),
              //   ],
              // ),
            ),
          ),
        ),
        floatingActionButton: DashboardFloatingAction(),
        body: RefreshIndicator(
          onRefresh: () async {
            await subscriptionController.getUserSubscriptionPlans();
            AuthServiceCall().getUserDetails();
            accountingDashboardController.getSettingsConfig();
            await loanController.fetchTfmScore(force: true);
            // await accountingDashboardController.getCurrentBalance();
            await loanController.fetchGroupedLoan(force: true);
            await tradingController.getUserPortFolioSummary(force: true);
          },
          child: SingleChildScrollView(
            controller: scrollController,
            physics: AlwaysScrollableScrollPhysics(),
            child: Obx(
              () => Container(
                padding: EdgeInsets.only(top: 15, bottom: 120),
                // decoration: AppTheme.maindashboardTheme,
                child: Column(
                  children: [
                    NotificationListener<ScrollNotification>(
                      onNotification: (ScrollNotification notification) {
                        if (notification is ScrollStartNotification) {
                          print("Scrolling...");
                          mainController.isScrolling.value = true;

                          // Cancel any pending timer
                          mainController.scrollStopTimer?.cancel();
                        } else if (notification is ScrollEndNotification) {
                          print("Stopped scrolling... waiting to reset");

                          // Cancel previous timer if any
                          mainController.scrollStopTimer?.cancel();

                          // Start new timer
                          mainController.scrollStopTimer =
                              Timer(const Duration(seconds: 1), () {
                            print("Actually stopped.");
                            mainController.isScrolling.value = false;
                          });
                        }
                        return true;
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 5.0),
                        child: commonWidgets.scoreContainer(
                          currentUser: currentUser,
                          scoreGrade: 'Best',
                        ),
                      ),
                    ),
                    PagePilotBanner(
                      identifier: "dashboard",
                      backgroundcolor: Colors.transparent,
                      titleStyle: TextStyle(color: Colors.cyan),
                      descriptionStyle: TextStyle(color: Colors.black),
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
                    // Container(
                    //   height: 225.h,
                    //   child: Column(
                    //     children: [
                    //       Expanded(
                    //         child: GestureDetector(
                    //           // Stop auto-scroll when user interacts
                    //           onPanStart: (_) => _stopAutoScroll(),
                    //           onPanEnd: (_) => _resumeAutoScroll(),
                    //           child: PageView.builder(
                    //             controller: _pageController,
                    //             itemCount: dashboardImages.length,
                    //             onPageChanged: (index) {
                    //               setState(() {
                    //                 _currentPageIndex = index;
                    //               });
                    //             },
                    //             itemBuilder: (context, index) =>
                    //                 DashboardCard(
                    //                     imagePath: dashboardImages[index]),
                    //           ),
                    //         ),
                    //       ),
                    //       SizedBox(height: 2.h),
                    //       SmoothPageIndicator(
                    //         controller: _pageController,
                    //         count: 4,
                    //         effect: ExpandingDotsEffect(
                    //           spacing: 5,
                    //           dotHeight: 6,
                    //           dotWidth: 6,
                    //           activeDotColor: colors.white,
                    //           dotColor: colors.blueColor.withOpacity(0.5),
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    // ),
                    SizedBox(height: 3.h),
                    // hasBankOrCreditCard
                    //     ?
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            buildSummaryTitle("accounting".tr),
                            GestureDetector(
                              onTap: () {
                                print("Accounting arrow tapped");
                                Get.offAllNamed(Routes.BOTTOM_BAR,
                                    parameters: {"tabIndex": "5"});
                              },
                              child: Container(
                                margin: EdgeInsets.only(right: 20.w),
                                padding: EdgeInsets.symmetric(
                                    vertical: 3, horizontal: 3),
                                decoration: BoxDecoration(
                                    color: colors.textButtonColor,
                                    borderRadius: BorderRadius.circular(6.r)),
                                child: Icon(
                                  Icons.keyboard_arrow_right_rounded,
                                  color: Colors.white,
                                ),
                              ),
                            )
                          ],
                        ),
                        SizedBox(height: 2.h),
                        GestureDetector(
                          onTap: () {
                            Get.offAllNamed(Routes.BOTTOM_BAR,
                                parameters: {"tabIndex": "5"});
                          },
                          child: BalanceIncomeExpenseSection(
                            gradient: LinearGradient(colors: [
                              Color(0xff15265C),
                              Color(0xff1E3683),
                              Color(0xff15265C),
                            ]),
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            buildSummaryTitle("loan".tr),
                            GestureDetector(
                              onTap: () {
                                print("Accounting arrow tapped");
                                Get.offAllNamed(Routes.BOTTOM_BAR,
                                    parameters: {"tabIndex": "1"});
                              },
                              child: Container(
                                margin: EdgeInsets.only(right: 20.w),
                                padding: EdgeInsets.symmetric(
                                    vertical: 3, horizontal: 3),
                                decoration: BoxDecoration(
                                    color: colors.textButtonColor,
                                    borderRadius: BorderRadius.circular(6.r)),
                                child: Icon(
                                  Icons.keyboard_arrow_right_rounded,
                                  color: Colors.white,
                                ),
                              ),
                            )
                          ],
                        ),
                        GestureDetector(
                          onTap: () {
                            Get.offAllNamed(Routes.BOTTOM_BAR,
                                parameters: {"tabIndex": "1"});
                          },
                          child: LoanSummaryCard(
                            totalLoan: double.parse(
                                loanController.groupedLoan.value?.totalAmount ??
                                    "0"),
                            paidAmount: double.parse(
                                loanController.groupedLoan.value?.paidAmount ??
                                    "0"),
                            balanceAmount: double.parse(loanController
                                    .groupedLoan.value?.pendingAmount ??
                                "0"),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            buildSummaryTitle("trading".tr),
                            GestureDetector(
                              onTap: () {
                                print("Accounting arrow tapped");
                                Get.offAllNamed(Routes.BOTTOM_BAR,
                                    parameters: {"tabIndex": "3"});
                              },
                              child: Container(
                                margin: EdgeInsets.only(right: 20.w),
                                padding: EdgeInsets.symmetric(
                                    vertical: 3, horizontal: 3),
                                decoration: BoxDecoration(
                                    color: colors.textButtonColor,
                                    borderRadius: BorderRadius.circular(6.r)),
                                child: Icon(
                                  Icons.keyboard_arrow_right_rounded,
                                  color: Colors.white,
                                ),
                              ),
                            )
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: GestureDetector(
                            onTap: () {
                              Get.offAllNamed(Routes.BOTTOM_BAR,
                                  parameters: {"tabIndex": "3"});
                            },
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(10.r),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(colors: [
                                  Color(0xff15265C),
                                  Color(0xff1E3683),
                                  Color(0xff15265C),
                                ]),
                                border: Border.all(
                                  color: Color(0xffECF5FF).withOpacity(0.15),
                                  width: 1.w,
                                ),
                                borderRadius: BorderRadius.circular(9.r),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Text("invested".tr,
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w700)),
                                      SizedBox(height: 4),
                                      Text(
                                        formatAmount(tradingController
                                                .userPortfolioSummary
                                                .value
                                                .invested ??
                                            0.00),
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Text("current".tr,
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w700)),
                                      SizedBox(height: 4),
                                      Text(
                                        formatAmount(tradingController
                                                .userPortfolioSummary
                                                .value
                                                .current ??
                                            0.00),
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Text("PL".tr,
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w700)),
                                      SizedBox(height: 4),
                                      Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            formatAmount(tradingController
                                                    .userPortfolioSummary
                                                    .value
                                                    .pnl ??
                                                0.00),
                                            style: TextStyle(
                                                color: (tradingController
                                                                .userPortfolioSummary
                                                                .value
                                                                .pnl ??
                                                            0.00) >=
                                                        0
                                                    ? Color(0xFF0FBA00)
                                                    : Colors.red,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12.sp),
                                          ),
                                          Text(
                                            (tradingController
                                                            .userPortfolioSummary
                                                            .value
                                                            .pnlPct ??
                                                        0.00)
                                                    .toString() +
                                                "%",
                                            style: TextStyle(
                                                color: (tradingController
                                                                .userPortfolioSummary
                                                                .value
                                                                .pnlPct ??
                                                            0.00) >=
                                                        0
                                                    ? Color(0xFF0FBA00)
                                                    : Colors.red,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12.sp),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            buildSummaryTitle("insurance".tr),
                            GestureDetector(
                              onTap: () {
                                Get.offAllNamed(Routes.BOTTOM_BAR,
                                    parameters: {"tabIndex": "4"});
                              },
                              behavior: HitTestBehavior.translucent,
                              child: Container(
                                margin: EdgeInsets.only(right: 20.w),
                                padding: EdgeInsets.symmetric(
                                    vertical: 3, horizontal: 3),
                                decoration: BoxDecoration(
                                    color: colors.textButtonColor,
                                    borderRadius: BorderRadius.circular(6.r)),
                                child: Icon(
                                  Icons.keyboard_arrow_right_rounded,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () {
                            Get.offAllNamed(Routes.BOTTOM_BAR,
                                parameters: {"tabIndex": "4"});
                          },
                          child: InsuranceSummaryWidget(
                            insuredValue: 0,
                            insuranceCount: 0,
                            nextRenewalDate: "NA",
                          ),
                        ),
                      ],
                    ),

                    // : CardsDashboard(
                    //     isDark: isDark,
                    //   ),
                    SizedBox(height: 8.h),
                    NewsSectionWidget(
                      isDark: isDark,
                      sourceScreen: "default",
                      searchKeyword:
                          "finance+stocks+insurance+personal+loans+bill+payments+India",
                    ),
                    5.height,
                    Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 22),
                          child: Row(
                            children: [
                              Image.asset(
                                "assets/images/referral_icon.png",
                                width: Get.width * 0.4,
                              ),
                              SizedBox(width: 10),
                              Flexible(
                                child: RichText(
                                  text: TextSpan(
                                      text: 'referDescription'.tr,
                                      style: TextStyle(
                                        fontSize: 14.0,
                                        color: AppTheme.isLightTheme.value
                                            ? colors.darkGreyFont
                                            : colors.white,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: '${"earnCashBack".tr} 🎉💰',
                                          style: TextStyle(
                                            fontSize: 14.0,
                                            color: AppTheme.isLightTheme.value
                                                ? colors.darkGreyFont
                                                : colors.white,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ]),
                                ),
                              ),
                            ],
                          ),
                        ),
                        10.height,
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onTap: () {
                                  // Comment out API call
                                  Clipboard.setData(ClipboardData(
                                          text:
                                              "https://deeplink.thefatmoney.com/sign_up?referrer=${currentUser.referralCode ?? ""}"))
                                      .then((value) => nb.toast(
                                            "Copied to clipboard",
                                          ));
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 11.h, horizontal: 10.w),
                                  margin: EdgeInsets.only(right: 10, left: 10),
                                  decoration: BoxDecoration(
                                    // color: Color(0xFF0098E8).withOpacity(0.11),
                                    borderRadius: BorderRadius.circular(6.r),
                                    border: Border.all(
                                      color: colors.white,
                                      width: 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "copyLink".tr,
                                        style: TextStyle(
                                            color: colors.white,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w500),
                                      ),
                                      SizedBox(width: 5),
                                      SvgPicture.asset(
                                        "assets/images/copy.svg",
                                        color: colors.white,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onTap: () async {
                                  if (isSharing)
                                    return; // Prevent multiple taps

                                  setState(() {
                                    isSharing = true;
                                  });

                                  Utils.refferalCodeShare(
                                      currentUser.referralCode ?? "");

                                  // Once the share popup closes
                                  setState(() {
                                    isSharing = false;
                                  });
                                },
                                child: Opacity(
                                  opacity: isSharing ? 0.5 : 1.0,
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                        vertical: 12.h, horizontal: 10.w),
                                    margin: EdgeInsets.only(right: 10.w),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(6.r),
                                      color: colors.mediumBlue,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "shareLink".tr,
                                          style: TextStyle(
                                              color: colors.white,
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w500),
                                        ),
                                        SizedBox(width: 5.w),
                                        Icon(Icons.chevron_right_sharp,
                                            color: colors.white, size: 20.r),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            )
                          ],
                        ),
                        50.height,
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildSummaryTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(left: commonSize.paddingWidth * 250),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title,
            style: GoogleFonts.poppins(
                fontSize: 16.sp,
                color: AppTheme.isLightTheme.value
                    ? colors.darkGreyFont
                    : colors.white,
                fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class DashboardCard extends StatelessWidget {
  final String imagePath;
  const DashboardCard({Key? key, required this.imagePath}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colors.linearGradient1,
            colors.linearGradient2,
            colors.linearGradient1,
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colors.white.withOpacity(0.2),
          width: 1.5.w,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          imagePath,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
        ),
      ),
    );
  }
}
