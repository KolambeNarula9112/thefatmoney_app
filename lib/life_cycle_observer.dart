import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/app/utils/utils.dart';

import 'app/modules/accounting/controllers/accounting_dash_board_controller.dart';

class AppLifecycleObserver with WidgetsBindingObserver {
  final dashBoardController = Get.put(AccountingDashboardController());
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      if (dashBoardController.isMessageSyncing.value == true) {
        dashBoardController.isMessageSyncing.value = true;
        dashBoardController.isMessageSyncing.refresh();
        Utils.loadAccountingHomeScreenData(force: true);
      } else {
        dashBoardController.isMessageSyncing.value = false;
        dashBoardController.isMessageSyncing.refresh();
        dashBoardController.isRunningBackgroundService.value = false;
        dashBoardController.isRunningBackgroundService.refresh();
        dashBoardController.isManualSyncing.value = false;
        dashBoardController.isManualSyncing.refresh();
      }
      debugPrint("Status >>> resumed");
    } else if (state == AppLifecycleState.paused) {
      dashBoardController.isMessageSyncing.value = false;
      dashBoardController.isMessageSyncing.refresh();
      Utils.loadAccountingHomeScreenData(force: true);
      debugPrint("Status >>> paused");
    } else if (state == AppLifecycleState.inactive) {
      if (dashBoardController.isMessageSyncing.value == true) {
        dashBoardController.isMessageSyncing.value = true;
        dashBoardController.isMessageSyncing.refresh();
      } else {
        dashBoardController.isMessageSyncing.value = false;
        dashBoardController.isMessageSyncing.refresh();
      }
      debugPrint("Status >>> inactive");
    } else if (state == AppLifecycleState.detached) {
      if (dashBoardController.isMessageSyncing.value == true) {
        dashBoardController.isMessageSyncing.value = true;
        dashBoardController.isMessageSyncing.refresh();
      } else {
        dashBoardController.isMessageSyncing.value = false;
        dashBoardController.isMessageSyncing.refresh();
      }
      debugPrint("Status >>> detached");
    } else if (state == AppLifecycleState.hidden) {
      dashBoardController.isMessageSyncing.value = false;
      dashBoardController.isMessageSyncing.refresh();
      debugPrint("Status >>> hidden");
    }
  }
}
