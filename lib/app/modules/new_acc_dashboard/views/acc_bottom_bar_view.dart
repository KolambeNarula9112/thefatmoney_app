import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pagepilot/pagepilot.dart';
import 'package:thefatmoney/app/utils/common_widgets.dart';
import 'package:thefatmoney/app/utils/deep_link/deep_link.dart';
import 'package:thefatmoney/main.dart';

import '../../../data/models/users/user_model.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../Settings/controllers/settings_controller.dart';
import '../../accounting/controllers/accounting_controller.dart';
import '../../accounting/controllers/accounting_dash_board_controller.dart';
import '../../accounting/controllers/loading_controller.dart';
import '../../accounting/controllers/new_transaction_controller.dart';
import '../../accounting/controllers/socket_controller.dart';
import '../../accounting/controllers/stats_controller.dart';
import '../../aiChatBot/controller/chatBotController.dart';
import '../controller/acc_bottom_bar_controller.dart';
import '../widgets/floating_button.dart';

class AccBottomBarView extends StatefulWidget {
  const AccBottomBarView({super.key});

  @override
  State<AccBottomBarView> createState() => _AccBottomBarViewState();
}

class _AccBottomBarViewState extends State<AccBottomBarView> with RouteAware {
  final controller = Get.find<AccBottomBarController>();
  final _pagepilotPlugin = Pagepilot();

  final NewTransactionController transactionsController =
      Get.find<NewTransactionController>();
  final accountingController = Get.find<AccountingController>();
  final dashboardController = Get.find<AccountingDashboardController>();

  final statsController = Get.find<StatsController>();
  final chatBotController = Get.find<ChatBotController>();
  final loadingController = Get.find<LoadingController>();
  final settingsController = Get.find<SettingsController>();
  final socketController = Get.find<SocketController>();
  ChatBotController chatController = Get.find<ChatBotController>();
  Timer? _timer;

  int tabIndex = 0;

  final keyAccTransaction = GlobalKey();
  final keyAccBudget = GlobalKey();
  final keyAccStats = GlobalKey();
  final keyAccAccounts = GlobalKey();
  final keyAccChatbot = GlobalKey();
  final keyDashboardProfileIcon = GlobalKey();

  @override
  void initState() {
    _pagepilotPlugin.show(
      keys: {
        "#keyAccTransaction": keyAccTransaction,
        "#keyAccBudget": keyAccBudget,
        "#keyAccStats": keyAccStats,
        "#keyAccAccounts": keyAccAccounts,
        "#keyAccChatbot": keyAccChatbot,
        '#keyDashboardProfileIcon': keyDashboardProfileIcon,
      },
      context: context,
      screen: Routes.NEW_BOTTOM_BAR,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
      dynamic currentUserJson = jsonDecode(currentUserStr);
      UserModel currentUser = UserModel.fromJson(currentUserJson);
      // if (currentUser.userType != "DEVTESTER") {
      //   Utils.showLoggerFloater(context: context);
      // }
      if (Get.parameters["tabIndex"] != null) {
        tabIndex = int.parse(Get.parameters["tabIndex"] ?? "0");
        controller.changeSelectedIndex(tabIndex);
        Get.parameters.remove("tabIndex");
      }
      // () async {
      //   await subscriptionController.getSubscriptionPlans();
      // }();
      // Handle deep link routing after build is complete - only if there's a pending deep link
      String? pendingDeepLink = box.read(PrefsKey.deepLinkUri);
      if (pendingDeepLink != null && pendingDeepLink.isNotEmpty) {
        Future.delayed(Duration.zero, () async {
          DeepLink.handleDeepLinkRouting(
              fromScreen: "home", controller: controller);
        });
      }
      settingsController.getUserProfileInfo();
    });

    () async {
      await controller.addUserToRefer();
    }();

    () async {
      _timer = Timer.periodic(const Duration(seconds: 20), (timer) async {
        await controller.gettransactionUpdateStatus(dashboardController);
      });
    }();

    super.initState();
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
    _timer?.cancel();
    super.dispose();
  }

  Widget _buildIcon(int index, Key? key) {
    return Container(
      key: key,
      color: colors.transparent,
      height: Get.height * 0.1,
      // width: Get.width * 0.1794,
      child: InkWell(
        onTap: () {
          controller.changeSelectedIndex(index);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          verticalDirection: VerticalDirection.down,
          children: [
            Obx(
              () => SizedBox(
                height: 30.h,
                width: 30.h,
                child: Image.asset(
                  controller.bottomIcons[index],
                  color: (controller.selectedIndex.value == index)
                      ? colors.selectedColor
                      : Colors.white,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Obx(
              () => commonWidgets.mediumText(
                text: controller.BottomNames[index].tr,
                fontSize: (controller.selectedIndex.value == index)
                    ? 11.0.sp
                    : 10.0.sp,
                OverFlow: TextOverflow.visible,
                fontWeight: (controller.selectedIndex.value == index)
                    ? FontWeight.w700
                    : FontWeight.w500,
                Color: (controller.selectedIndex.value == index)
                    ? colors.selectedColor
                    : Colors.white,
              ),
            )
          ],
        ),
      ),
    );
  }

  getAppBar(UserModel currentUser, BuildContext context) {
    switch (controller.selectedIndex.value) {
      case 2: //dashboard
        return commonWidgets.accountingAppBar(
          settingsController: settingsController,
          accBottomBarController: controller,
          controller: accountingController,
          context: context,
          onValuesChanged: (dates, selectedGroup) async {
            dashboardController.isLoading.value = true;
            await dashboardController.getWalletReport(
                dates, accountingController.selectedGroup.value,
                accountingController: accountingController, force: true);
            loadingController.loadDashboard(
                transactionController: transactionsController,
                accountingController: accountingController,
                dashboardController: dashboardController);
            dashboardController.isLoading.value = false;
            loadingController.loadTransactionDashboard(
                transactionController: transactionsController,
                accountingController: accountingController,
                dashboardController: dashboardController);
          },
          onChange: (dates, selectedGroup) async {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              controller.changeSelectedIndex(0);
              transactionsController.selectedTabValue.value = 0;
              await transactionsController.getTransactionReport(dates,
                  accountingController: accountingController, force: true);
            });
          },
          actions: [],
        );
      case 0: //transactions
        return commonWidgets.accountingAppBar(
          settingsController: settingsController,
          accBottomBarController: controller,
          controller: accountingController,
          context: context,
          onValuesChanged: (dates, selectedGroup) async {
            await dashboardController.getWalletReport(
                dates, accountingController.selectedGroup.value,
                accountingController: accountingController, force: true);
            loadingController.loadTransactionDashboard(
                transactionController: transactionsController,
                accountingController: accountingController,
                dashboardController: dashboardController);
            loadingController.loadDashboard(
                transactionController: transactionsController,
                accountingController: accountingController,
                dashboardController: dashboardController);
          },
          onChange: (dates, selectedGroup) async {
            transactionsController.selectedTabValue.value = 0;
            await transactionsController.getTransactionReport(dates,
                accountingController: accountingController, force: true);
          },
          actions: [],
        );
      case 1: //stats
        return commonWidgets.accountingAppBar(
          settingsController: settingsController,
          accBottomBarController: controller,
          controller: accountingController,
          context: context,
          onValuesChanged: (dates, group) async {
            dashboardController.isLoading.value = true;
            await dashboardController.getWalletReport(
                dates, accountingController.selectedGroup.value,
                accountingController: accountingController, force: true);
            loadingController.loadDashboard(
                transactionController: transactionsController,
                accountingController: accountingController,
                dashboardController: dashboardController);
            loadingController.loadTransactionDashboard(
                transactionController: transactionsController,
                accountingController: accountingController,
                dashboardController: dashboardController);
            dashboardController.isLoading.value = false;
          },
          onChange: (dates, selectedGroup) async {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              controller.changeSelectedIndex(0);
              transactionsController.selectedTabValue.value = 0;
              await transactionsController.getTransactionReport(dates,
                  accountingController: accountingController, force: true);
            });
          },
          actions: [],
        );
      case 3: //budget
        return commonWidgets.accountingAppBar(
          settingsController: settingsController,
          accBottomBarController: controller,
          controller: accountingController,
          context: context,
          onValuesChanged: (dates, group) async {
            await dashboardController.getWalletReport(
                dates, accountingController.selectedGroup.value,
                accountingController: accountingController, force: true);
            loadingController.loadDashboard(
                transactionController: transactionsController,
                accountingController: accountingController,
                dashboardController: dashboardController);

            loadingController.loadTransactionDashboard(
                transactionController: transactionsController,
                accountingController: accountingController,
                dashboardController: dashboardController);
          },
          onChange: (dates, selectedGroup) async {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              controller.changeSelectedIndex(0);
              transactionsController.selectedTabValue.value = 0;
              await transactionsController.getTransactionReport(dates,
                  accountingController: accountingController, force: true);
            });
          },
          actions: [],
        );

      case 5: //chatbot
        return Container();

      default:
        return commonWidgets.accountingAppBar(
          settingsController: settingsController,
          accBottomBarController: controller,
          controller: accountingController,
          context: context,
          onValuesChanged: (dates, selectedGroup) async {
            await accountingController.getCategories();

            await dashboardController.getExpenseAndIncomeCategoryWise(
                force: true, accountingController: accountingController);
            await dashboardController.getParentWiseSubcategory(
              accountingController: accountingController,
              force: true,
            );
            await dashboardController.getWalletReport(
                dates, accountingController.selectedGroup.value,
                accountingController: accountingController, force: true);
            loadingController.loadDashboard(
                transactionController: transactionsController,
                accountingController: accountingController,
                dashboardController: dashboardController);
            loadingController.loadTransactionDashboard(
                transactionController: transactionsController,
                accountingController: accountingController,
                dashboardController: dashboardController);
          },
          onChange: (dates, selectedGroup) async {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              controller.changeSelectedIndex(0);
              transactionsController.selectedTabValue.value = 0;
              await transactionsController.getTransactionReport(dates,
                  accountingController: accountingController, force: true);
            });
          },
          actions: [],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    String? currentUserStr = box.read(PrefsKey.currentUser);

    if (currentUserStr == null || currentUserStr.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    dynamic currentUserJson = jsonDecode(currentUserStr);
    UserModel currentUser = UserModel.fromJson(currentUserJson);
    return GetBuilder<AccBottomBarController>(
      init: AccBottomBarController(),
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
              backgroundColor: colors.ScaffoldGradient2,
              extendBody: true,
              bottomNavigationBar: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Obx(
                    () => Visibility(
                      visible: dashboardController.isMessageSyncing.value,
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 15.h),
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
                        child: Padding(
                          padding: EdgeInsets.only(left: 8.0.w, right: 8.0.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "analyzingSMSServices".tr,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF333333),
                                    ),
                                  ),
                                  GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () {
                                        dashboardController
                                            .isMessageSyncing.value = false;
                                        dashboardController.isMessageSyncing
                                            .refresh();
                                      },
                                      child: Icon(Icons.close,
                                          color: Colors.black, size: 18.sp)),
                                ],
                              ),
                              SizedBox(
                                height: 10.0.h,
                              ),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4.r),
                                child: LinearProgressIndicator(
                                  backgroundColor: Colors.grey.shade300,
                                  color: Colors.blueAccent,
                                  minHeight: 4.h,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  AnimatedContainer(
                    color: colors.transparent,
                    duration: const Duration(seconds: 2),
                    child: Container(
                      height: 79.0.h +
                          (Platform.isIOS
                              ? 0
                              : MediaQuery.of(context).padding.bottom),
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
                        padding: EdgeInsets.only(
                            left: 8.0.w, right: 8.0.w, bottom: 8.0.h),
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
                                    _buildIcon(0, keyAccTransaction),
                                    SizedBox(
                                      width: 4.0.w,
                                    ),
                                    _buildIcon(1, keyAccStats),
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
                                          if (controller.selectedIndex.value ==
                                              2) {
                                            controller.changeSelectedIndex(5);
                                          } else {
                                            controller.changeSelectedIndex(2);
                                          }
                                        },
                                        onLongPress: () {
                                          if (controller.selectedIndex == 5) {
                                            controller.changeSelectedIndex(2);
                                          } else {
                                            controller.changeSelectedIndex(5);
                                          }
                                        },
                                        child: Container(
                                          key: keyAccChatbot,
                                          height: 75.h,
                                          width: 75.w,
                                          decoration: BoxDecoration(
                                            //  color: colors.bottomBar,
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
                                            child: Center(
                                              child: Image.asset(
                                                "assets/icons/elephant.png",
                                                height: 40.h,
                                                width: 41.w,
                                                filterQuality:
                                                    FilterQuality.high,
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    _buildIcon(3, keyAccBudget),
                                    _buildIcon(4, keyAccAccounts),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              body: Stack(
                children: [
                  Column(
                    children: [
                      Obx(
                        () => getAppBar(currentUser, context),
                      ),
                      Obx(() => Expanded(
                          child: controller
                              .screens[controller.selectedIndex.value])),
                    ],
                  ),
                  Align(
                    key: keyDashboardProfileIcon,
                    alignment: Alignment.bottomRight,
                    child: Obx(
                      () => controller.selectedIndex.value == 5
                          ? Container()
                          : AccFloatingButton(),
                    ),
                  ),
                ],
              )),
        );
      },
    );
  }
}
