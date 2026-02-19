import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pagepilot/pagepilot.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../main.dart';
import '../../../data/services/sms_service/sms_service.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../controllers/accounting_dash_board_controller.dart';
import 'add_floating_button.dart';
import 'get_app_bar.dart';

class AccountingTabBar extends StatefulWidget {
  const AccountingTabBar({super.key});

  @override
  State<AccountingTabBar> createState() => _AccountingTabBarState();
}

class _AccountingTabBarState extends State<AccountingTabBar>
    with WidgetsBindingObserver, RouteAware {
  final dashboardController = Get.find<AccountingDashboardController>();
  final _pagepilotPlugin = Pagepilot();
  final RxBool _isLoading = false.obs; // Added observable variable for Obx

  @override
  void initState() {
    WidgetsBinding.instance.addObserver(this);
    // _pagepilotPlugin.show(
    //   context: context,
    //   screen: Routes.ACCOUNT,
    // );
    loadData();
    super.initState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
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
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      // Called when app comes back to foreground
      final status = await Permission.sms.status;
      if (status.isGranted) {
        SMSFetchingServices
            .startSMSListener(); // or call a safe method from service
      }
    }
  }

  Future<void> loadData() async {
    _isLoading.value = true;
    try {
      await dashboardController.getSettingsConfig();
      SMSFetchingServices.init(context);
    } catch (e) {
      print("Error loading settings: $e");
    } finally {
      _isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor:
          AppTheme.isLightTheme.value ? colors.white : colors.ScaffoldGradient2,
      floatingActionButton: AddFloatingButton(),
      body: Stack(
        children: [
          Container(
              height: Get.height,
              width: Get.width,
              decoration: BoxDecoration(color: colors.ScaffoldGradient2)),
          Obx(() => _isLoading.value
              ? Center(child: CircularProgressIndicator())
              : SizedBox()),
          GetAppBar(),
        ],
      ),
    );
  }
}
