import 'dart:developer';

import 'package:get/get.dart';
import 'package:thefatmoney/app/modules/accounting/views/account/account_view.dart';
import 'package:thefatmoney/app/modules/accounting/views/stats/stats_view.dart';
import 'package:thefatmoney/app/modules/accounting/views/transactions/transactions_view.dart';
import 'package:thefatmoney/app/modules/accounting/views/transactions/widgets/budget.dart';
import 'package:thefatmoney/app/utils/common_widgets.dart';

import '../../../../di/di.dart';
import '../../../core/constants/asset_url.dart';
import '../../../core/network/api_service.dart';
import '../../../core/network/app_url.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../../utils/utils.dart';
import '../../accounting/controllers/accounting_dash_board_controller.dart';
import '../../accounting/views/dashboard/dashboard.dart';
import '../../aiChatBot/view/chatBotView.dart';

class AccBottomBarController extends GetxController {
  RxInt selectedIndex = 5.obs;

  List<String> get BottomNames => [
        "transactions".tr,
        "stats".tr,
        "logo",
        "monthlyBudget".tr,
        "accounts".tr,
        "logo",
      ];

  RxList<String> bottomIcons = <String>[
    AssetUrl.transactionIcon,
    AssetUrl.statsIcon,
    AssetUrl.bottomBarLogo,
    AssetUrl.budgetIcon,
    AssetUrl.accountIcon,
    AssetUrl.bottomBarLogo,
  ].obs;

  RxList screens = [
    TransactionsView(),
    StatsView(),
    AccountingDashboardView(),
    BudgetWidget(),
    AccountView(),
    ChatBotView()
  ].obs;

// This variable is used to check whether the user has sent a message and the chat is now waiting for a response.
  RxBool isChatBotMessaegsendLoading = false.obs;

  Future<void> changeSelectedIndex(int index) async {
    // if (selectedIndex.value == 5 && isChatBotMessaegsendLoading == true) {
    //   bool isLeaveChat = await showChatBotMessageAwaitingDialog();
    //   if (isLeaveChat == false) {
    //     return;
    //   }
    // }

    selectedIndex.value = index;
    locator<UserTracing>().trace("", getTabTitle(index), getTabAction(index));
  }

  String getTabTitle(num idx) {
    switch (idx) {
      case 0:
        return ScreensTracing.transactionScreen.name;
      case 1:
        return ScreensTracing.statsScreen.name;
      case 2:
        return ScreensTracing.accDashboardScreen.name;
      case 3:
        return ScreensTracing.budgetScreen.name;
      case 4:
        return ScreensTracing.accountScreen.name;
      case 5:
        return ScreensTracing.chatBotScreen.name;
      default:
        return '';
    }
  }

  String getTabAction(num idx) {
    switch (idx) {
      case 0:
        return ScreensTracing.transactionScreen.action.transactionScreenButton;
      case 1:
        return ScreensTracing.statsScreen.action.statsScreenButton;
      case 2:
        return ScreensTracing
            .accDashboardScreen.action.accountingDashboardScreenButton;
      case 3:
        return ScreensTracing.budgetScreen.action.budgetScreenButton;
      case 4:
        return ScreensTracing.accountScreen.action.accountScreenButton;
      case 5:
        return ScreensTracing.chatBotScreen.action.chatBotScreenButton;
      default:
        return '';
    }
  }

  Future<bool> showChatBotMessageAwaitingDialog(
      {Function()? onOKPressed, Function()? onCancelPressed}) async {
    return await commonWidgets.showAlert(
      Get.context!,
      title: "leaveChat".tr,
      body: "leaveChatDescription".tr,
    );
  }

  addUserToRefer() async {
    String? referralCode = await box.read(PrefsKey.referredBy);

    if (referralCode != null && referralCode.isNotEmpty) {
      try {
        var payLoad = {
          "data": {"referredBy": referralCode}
        };

        var result = await ApiService.patch(
            "tenant/${box.read(PrefsKey.tenantId)}/referrals",
            data: payLoad,
            quiet: true,
            isAuthRequest: true);

        print("Referral code applied successfully: $referralCode");
        print("Result: $result");
        await box.remove(PrefsKey.referredBy);
      } catch (e) {
        print("Invalid deep link or parsing error: $e");
      }
    } else {
      print("Deep link is empty or null");
    }
  }

  gettransactionUpdateStatus(AccountingDashboardController controller) async {
    var authStatusResponse = await ApiService.get(
      AppUrl.getUser,
      isAuthRequest: true,
      quiet: true,
    );

    bool isLatestTransactionUpdated =
        authStatusResponse.data['isLatestTransactionUpdated'];

    if (isLatestTransactionUpdated) {
      if (controller.isMessageSyncing.value) {
        await Utils.loadAccountingHomeScreenData(force: true);
        controller.isMessageSyncing.value = false;
        controller.isMessageSyncing.refresh();
      }
    }
  }
}
