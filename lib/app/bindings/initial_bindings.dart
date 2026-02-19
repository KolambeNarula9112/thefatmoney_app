import 'package:get/get.dart';
import '../../socket_service.dart';
import '../modules/Settings/controllers/profile_controller.dart';
import '../modules/accounting/controllers/accounting_controller.dart';
import '../modules/accounting/controllers/accounting_dash_board_controller.dart';
import '../modules/accounting/controllers/add_entries_controller.dart';
import '../modules/Settings/controllers/settings_controller.dart';
import '../modules/accounting/controllers/loading_controller.dart';
import '../modules/accounting/controllers/socket_controller.dart';
import '../modules/helpAndSupport/controllers/help_and_support_controller.dart';
import '../modules/accounting/controllers/new_transaction_controller.dart';
import '../modules/accounting/controllers/stats_controller.dart';
import '../modules/aiChatBot/controller/chatBotController.dart';
import '../modules/auth/controllers/login_controller.dart';
import '../modules/bottomBar/controller/bottom_bar_controller.dart';
import '../modules/dashboard/controller/main_dashboard_controller.dart';
import '../modules/loan/controllers/loan_controller.dart';
import '../modules/new_acc_dashboard/controller/acc_bottom_bar_controller.dart';
import '../modules/Notifications/controller/notification_controller.dart';
import '../modules/onBoarding/controllers/onboarding_controller.dart';
import '../modules/side_menu/controllers/side_menu_controller.dart';
import '../modules/subscription/controllers/subscription_controller.dart';
import '../modules/trading/controllers/trading_controller.dart';
import '../modules/utilities/controllers/utility_controller.dart';

class FatMoneyBinding with Bindings {
  //  * Variables * //

  /// * Constructors * ///
  FatMoneyBinding();

  //  * Functions * //
  @override
  void dependencies() {
    initBindings();
  }

  static initBindings() {
    Get.put(HelpAndSupportController(), permanent: true);
    Get.put(SettingsController(), permanent: true);
    Get.put(OnboardingController(), permanent: true);
    Get.lazyPut<ProfileController>(() => ProfileController(), fenix: true);
    Get.put(AccountingController(), permanent: true);
    Get.put(LoginController(), permanent: true);
    Get.lazyPut<BottomBarController>(() => BottomBarController(), fenix: true);
    Get.put(AccBottomBarController(), permanent: true);
    Get.put(AccountingDashboardController(), permanent: true);
    Get.put(StatsController(), permanent: true);
    Get.put(LoadingController(), permanent: true);
    Get.put(TradingController(), permanent: true);
    Get.put(ChatBotController(), permanent: true);
    Get.put(UtilityController(), permanent: true);
    Get.put(AddEntriesController(), permanent: true);
    Get.put(LoanController(), permanent: true);
    Get.put(NotificationController(), permanent: true);
    Get.lazyPut<SettingsController>(() => SettingsController(), fenix: true);
    Get.put(MainDashBoardController(), permanent: true);
    Get.put(NewTransactionController(), permanent: true);
    Get.lazyPut<SubscriptionController>(() => SubscriptionController(),
        fenix: true);
    Get.put(SocketController(), permanent: true);
    Get.put(SideMenuController(), permanent: true);
  }
}
