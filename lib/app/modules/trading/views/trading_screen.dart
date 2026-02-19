import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:pagepilot/pagepilot.dart';

import '../../../../di/di.dart';
import '../../../core/constants/asset_url.dart';
import '../../../data/models/users/user_model.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../Notifications/controller/notification_controller.dart';
import '../../Notifications/notifications_screen.dart';
import '../../Settings/controllers/settings_controller.dart';
import '../../Settings/views/userData.dart';
import '../../accounting/controllers/accounting_dash_board_controller.dart';
import '../../side_menu/views/side_menu_screen.dart';
import '../controllers/trading_controller.dart';
import '../widgets/search_component.dart';
import '../widgets/trading_floating_button.dart';
import 'search_stock_screen.dart';

class TradingScreen extends StatefulWidget {
  const TradingScreen({super.key});

  @override
  State<TradingScreen> createState() => _TradingScreenState();
}

List stackItems = [
  {
    "name": "Premium",
    "color": const Color(0xFF895CC4),
    "image": "assets/logo.png",
    "desc": "Data driven\ninsights"
  },
  {
    "name": "Fundamental",
    "image": "assets/logo.png",
    "desc": "Data driven\ninsights"
  },
  {
    "name": "Bubble",
    "color": const Color(0xFF895CC4),
    "image": "assets/logo.png",
    "desc": "Market\nsentiments"
  },
  {"name": "Industry", "image": "assets/logo.png", "desc": "Check\nsectors"},
  {
    "name": "Risk Analysis",
    "color": Color(0xFF895CC4),
    "image": "assets/logo.png",
    "desc": "Know your\nrisk profile"
  },
  {
    "name": "Predict",
    "color": const Color(0xFF895CC4),
    "image": "assets/logo.png",
    "desc": "AI driven\nprediction"
  },
  {
    "name": "Technical",
    "image": "assets/logo.png",
    "desc": "Earn more on\nyour cash."
  },
  {
    "name": "Review Order",
    "color": const Color(0xFF895CC4),
    "image": "assets/logo.png",
    "desc": "Earn more on\nyour cash."
  }
];

class _TradingScreenState extends State<TradingScreen> {
  final TradingController tradingController = Get.put(TradingController());
  ValueNotifier<String> selectedHomeTab = ValueNotifier("Stocks");
  bool hasData = false;
  late UserModel currentUser;
  // commented out controller
  final dashboardController = Get.find<AccountingDashboardController>();
  // final _pagepilotPlugin = Pagepilot();
  final settingsController = Get.find<SettingsController>();
  final _pagepilotPlugin = Pagepilot();
  final keyPortfolio = GlobalKey();
  final keyWatchlist = GlobalKey();
  final keyNews = GlobalKey();
  final keyOrders = GlobalKey();
  List quickAcessItems = [
    {
      "name": "Premium",
      "color": const Color(0xFF895CC4),
      "image": "assets/icons/more/Premium.svg"
    },
    {
      "name": "Fundamental\nAnalysis",
      "image": "assets/icons/more/Fundamental.svg"
    },
    {
      "name": "Bubble",
      "color": const Color(0xFF895CC4),
      "image": "assets/icons/more/Bubble.svg"
    },
    {"name": "Industry\nAnalysis", "image": "assets/icons/more/Industry.svg"},
    {
      "name": "Risk\nAnalysis",
      "color": Color(0xFF895CC4),
      "image": "assets/icons/more/Risk Analysis.svg"
    },
    {
      "name": "Predict",
      "color": const Color(0xFF895CC4),
      "image": "assets/icons/more/Predict.svg"
    },
    {"name": "Technical\nAnalysis", "image": "assets/icons/more/Technical.svg"},
    {
      "name": "Review\nOrder",
      "color": const Color(0xFF895CC4),
      "image": "assets/icons/more/Review Order.svg"
    }
  ];

  @override
  void initState() {
    super.initState();
    _pagepilotPlugin.show(
      keys: {
        "#keyPortfolio": keyPortfolio,
        "#keyWatchlist": keyWatchlist,
        "#keyNews": keyNews,
        "#keyOrders": keyOrders
      },
      context: context,
      screen: Routes.TRADING_SCREEN,
    );
    tradingController.selectedTabIndex.value =
        Get.parameters["tradingTabIndex"] != null
            ? int.parse(Get.parameters["tradingTabIndex"]!)
            : 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      tradingController.selectedTabIndex.refresh();
    });
    getUserDetails();
    () async {
      await tradingController.getUserPortFolioSummary(force: false);
      await tradingController.fetchAvailableBroker();
      await tradingController.getUserWatchList(force: false);
    }();
    // commented out pagepilot
    // _pagepilotPlugin.show(context: context, screen: Routes.TRADING_SCREEN);
  }

  getUserDetails() {
    String currentUserStr = box.read(PrefsKey.currentUser);
    dynamic currentUserJson = jsonDecode(currentUserStr);
    currentUser = UserModel.fromJson(currentUserJson);
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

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
      child: Container(
        decoration: AppTheme.updatedTheme,
        child: Scaffold(
          backgroundColor: isDark
              ? const Color.fromARGB(0, 195, 28, 28)
              : const Color(0xFFECF5FF),
          floatingActionButton: TradingFloatingButton(),
          floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
          bottomNavigationBar: AnimatedContainer(
            color: colors.transparent,
            duration: const Duration(seconds: 2),
            child: Container(
              height: 79.0.h +
                  (Platform.isIOS ? 0 : MediaQuery.of(context).padding.bottom),
              padding: EdgeInsets.only(
                bottom: (Platform.isIOS
                    ? 0
                    : MediaQuery.of(context).padding.bottom),
              ),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.bottomBar,
                border: Border(
                  top: BorderSide(
                    color: Colors.white.withOpacity(0.2),
                    width: 1.0,
                  ),
                ),
              ),
              child: Padding(
                padding:
                    EdgeInsets.only(left: 8.0.w, right: 8.0.w, bottom: 8.0.h),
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
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildIcon(0, keyPortfolio),
                            SizedBox(
                              width: 4.0.w,
                            ),
                            _buildIcon(1, keyWatchlist),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 25,
                      child: Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          Container(
                            height: 100.h, //80
                            decoration: BoxDecoration(
                              color: colors.bottomBar,
                            ),
                          ),
                          SizedBox(
                            height: 100.h,
                            child: Transform.translate(
                              offset: Offset(0, -18),
                              child: GestureDetector(
                                onTap: () {
                                  if (tradingController.selectedIndex.value ==
                                      2) {
                                    tradingController.changeSelectedIndex(5);
                                  } else {
                                    tradingController.changeSelectedIndex(2);
                                  }
                                },
                                onLongPress: () {
                                  if (tradingController.selectedIndex == 5) {
                                    tradingController.changeSelectedIndex(2);
                                  } else {
                                    tradingController.changeSelectedIndex(5);
                                  }
                                },
                                child: OverflowBox(
                                  maxHeight: 75.h,
                                  maxWidth: 75.w,
                                  child: Container(
                                    height: 75.h,
                                    width: 75.w,
                                    decoration: BoxDecoration(
                                      color: colors.bottomBar,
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
                                          filterQuality: FilterQuality.high,
                                          fit: BoxFit.cover,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Image.asset(
                                          "assets/icons/elephant.png",
                                          height: 40.h,
                                          width: 41.w,
                                          filterQuality: FilterQuality.high,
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
                      flex: 32,
                      child: Container(
                        decoration: BoxDecoration(
                          color: colors.bottomBar,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildIcon(3, keyNews),
                            _buildIcon(4, keyOrders),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          body: RefreshIndicator(
            onRefresh: () async {
              await tradingController.getUserPortFolioSummary();
            },
            child: Column(
              children: [
                Obx(
                  () => tradingController.selectedIndex.value == 5
                      ? Container()
                      : ClipRRect(
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(20.r),
                            bottomRight: Radius.circular(20.r),
                          ),
                          child: Container(
                            color: colors.appbar,
                            child: SafeArea(
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16.w, vertical: 15.h),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 5.0.w,
                                    ),
                                    GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () {
                                          locator<UserTracing>().trace(
                                              "",
                                              ScreensTracing
                                                  .sideMenuScreen.name,
                                              ScreensTracing
                                                  .sideMenuScreen
                                                  .action
                                                  .sideMenuScreenHamburger);
                                          Get.to(() => SideMenuScreen(),
                                              transition:
                                                  Transition.leftToRight);
                                        },
                                        child: Icon(Icons.menu,
                                            color: Colors.white, size: 24.h)),
                                    SizedBox(
                                      width: 10.0.w,
                                    ),
                                    GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () {
                                        locator<UserTracing>().trace(
                                            "",
                                            ScreensTracing.searchStockScreen,
                                            "Search Stock Button Tapped");
                                        Get.to(() => SearchStockScreen());
                                      },
                                      child: IgnorePointer(
                                        child: SizedBox(
                                          height: 44.h,
                                          child: SearchComponent(
                                            toScreen: "home_screen",
                                            width: 208.0.w,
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
                                      child: Obx(() {
                                        final notifController =
                                            Get.find<NotificationController>();

                                        notifController
                                            .NotificationArray.length;
                                        return Image.asset(
                                          notifController.hasUnreadNotifications
                                              ? AssetUrl.bellNotificationIcon
                                              : AssetUrl
                                                  .notification_appbar_Icon,
                                          scale: 2.5,
                                        );
                                      }),
                                    ),
                                    SizedBox(width: 7.w),
                                    InkWell(
                                      onTap: () {
                                        locator<UserTracing>().trace(
                                            "",
                                            ScreensTracing.profileScreen.name,
                                            ScreensTracing.profileScreen.action
                                                .profileScreenButton);
                                        Get.to(() => const UserProfileView());
                                      },
                                      child: commonWidgets.userAvatar(
                                        radius: 20.r,
                                        settingsController
                                                .userAvatar.value.isNotEmpty
                                            ? settingsController
                                                .userAvatar.value
                                            : null,
                                        currentUser.firstName.toString(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
                Obx(() => Expanded(
                    child: tradingController
                        .screens[tradingController.selectedIndex.value])),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(int index, Key? key) {
    return Container(
      key: key,
      color: colors.transparent,
      height: Get.height * 0.1,
      // width: Get.width * 0.1794,
      child: InkWell(
        onTap: () {
          tradingController.changeSelectedIndex(index);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          verticalDirection: VerticalDirection.down,
          children: [
            Obx(
              () => SizedBox(
                height: 20.h,
                width: 20.h,
                child: SvgPicture.asset(
                  tradingController.bottomIcons[index],
                  color: (tradingController.selectedIndex.value == index)
                      ? colors.selectedColor
                      : Colors.white,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Obx(
              () => commonWidgets.mediumText(
                text: tradingController.BottomNames[index].tr,
                fontSize: (tradingController.selectedIndex.value == index)
                    ? 11.0.sp
                    : 10.0.sp,
                OverFlow: TextOverflow.visible,
                fontWeight: (tradingController.selectedIndex.value == index)
                    ? FontWeight.w700
                    : FontWeight.w500,
                Color: (tradingController.selectedIndex.value == index)
                    ? colors.selectedColor
                    : Colors.white,
              ),
            )
          ],
        ),
      ),
    );
  }
}

class FirstCard extends StatelessWidget {
  const FirstCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: EdgeInsets.symmetric(vertical: 14, horizontal: 14),
      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      decoration: BoxDecoration(
          color: Colors.lightBlueAccent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: isDark
                  ? const Color(0xFFB0B0B0).withOpacity(0.2)
                  : Colors.transparent.withOpacity(0.2))),
      child: Row(
        children: [
          Expanded(flex: 2, child: SizedBox()),
          Expanded(
            flex: 3,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 0),
                  child: Text(
                    "Start Trading & Unlock Exclusive Offers!",
                    style: TextStyle(
                      fontSize: 20.83,
                      fontWeight: FontWeight.w400,
                      color: !isDark ? Colors.white : const Color(0xFF343434),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(bottom: 10, top: 6),
                  child: Text(
                    "Don't Miss Out – Start Trading Today! ✅",
                    style: TextStyle(
                      fontSize: 8.27,
                      fontWeight: FontWeight.w400,
                      color: !isDark ? Colors.white : const Color(0xFF343434),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {},
                  child: Container(
                      padding:
                          EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: Colors.white),
                      child: Text(
                        "Start Now",
                        style: TextStyle(
                            fontSize: 7.91,
                            color: Color(0xFF895CC4),
                            fontWeight: FontWeight.w600),
                      )),
                ),
                // Row(
                //   children: List.generate(
                //       3,
                //       (index) => Expanded(
                //             child: GestureDetector(
                //               onTap: () {},
                //               child: Container(
                //                 height: 90,
                //                 margin:
                //                     EdgeInsets.symmetric(horizontal: 3, vertical: 3),
                //                 padding:
                //                     EdgeInsets.symmetric(horizontal: 3, vertical: 2),
                //                 decoration: BoxDecoration(
                //                     color: isDark
                //                         ? const Color(0xFF1A1329)
                //                         : const Color(0xFFF9F7FF),
                //                     borderRadius: BorderRadius.circular(10),
                //                     border: Border.all(
                //                         color: isDark
                //                             ? const Color(0xFFB0B0B0).withOpacity(0.2)
                //                             : Colors.transparent.withOpacity(0.2),
                //                         width: 1)),
                //                 child: Column(
                //                     crossAxisAlignment: CrossAxisAlignment.center,
                //                     mainAxisAlignment: MainAxisAlignment.center,
                //                     children: [
                //                       Image.asset(
                //                         stackItems[index]["image"],
                //                         height: 23,
                //                       ),
                //                       Padding(
                //                         padding: EdgeInsets.only(top: 8, bottom: 3),
                //                         child: Text(stackItems[index]["name"],
                //                             style: TextStyle(
                //                                 fontSize: 12,
                //                                 fontWeight: FontWeight.w500,
                //                                 color: isDark
                //                                     ? Colors.white
                //                                     : const Color(0xFF343434))),
                //                       ),
                //                       Text(stackItems[index]["desc"],
                //                           textAlign: TextAlign.center,
                //                           style: TextStyle(
                //                               fontSize: 11,
                //                               fontWeight: FontWeight.w400,
                //                               color: isDark
                //                                   ? Colors.white
                //                                   : Colors.black)),
                //                     ]),
                //               ),
                //             ),
                //           )),
                // ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildRiskCategoryButtons(
    String title, bool isSelected, void Function() onTap, bool isDark) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      margin: EdgeInsets.only(right: 8),
      padding: EdgeInsets.symmetric(vertical: 5, horizontal: 22),
      decoration: BoxDecoration(
        border: Border.all(
            color: isDark
                ? isSelected
                    ? Color(0xFFB0B0B0).withOpacity(0.2)
                    : Colors.transparent.withOpacity(0.5)
                : Colors.transparent),
        color: isSelected
            ? isDark
                ? Color(0xFFF3F4F8)
                : Colors.transparent
            : (isDark ? Colors.transparent.withOpacity(0.2) : Colors.grey),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        title,
        style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isSelected
                ? isDark
                    ? Color(0xFF343434)
                    : Colors.white
                : isDark
                    ? Colors.white
                    : Colors.black),
      ),
    ),
  );
}
