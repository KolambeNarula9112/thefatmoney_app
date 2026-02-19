import 'package:get/get.dart';
import 'package:thefatmoney/app/modules/new_acc_dashboard/views/acc_bottom_bar_view.dart';
import 'package:thefatmoney/app/modules/subscription/view/subscription_view.dart';
import 'package:thefatmoney/app/modules/loan/widgets/applyloan/personal_details_view.dart';
import 'package:thefatmoney/app/modules/trading/views/connect_broker_screen.dart';

import '../data/services/broker/aliceblue/aliceblue.dart';
import '../data/services/broker/angelone/angelone.dart';
import '../data/services/broker/upstox/upstox.dart';
import '../data/services/broker/zerodha/zerodha.dart';
import '../modules/Dashboard/views/dashboard_view.dart';
import '../modules/Getstarted/views/getStarted.dart';
import '../modules/Passcode/bindings/passcode_binding.dart';
import '../modules/Passcode/views/forgot_passcode_view.dart';
import '../modules/Passcode/views/passcode_view.dart';
import '../modules/Settings/bindings/settings_binding.dart';
import '../modules/Settings/views/settings_view.dart';
import '../modules/accounting/views/account/account_view.dart';
import '../modules/accounting/views/account/add_sub_account_view.dart';
import '../modules/accounting/views/dashboard/dashboard.dart';
import '../modules/accounting/views/shared/add_budget_view.dart';
import '../modules/accounting/views/shared/budget_view.dart';
import '../modules/accounting/views/stats/stats_view.dart';
import '../modules/accounting/views/transactions/add_entries_view.dart';
import '../modules/accounting/views/transactions/transactions_view.dart';
import '../modules/aiChatBot/view/chatBotView.dart';
import '../modules/aiChatBot/view/chat_session_screen.dart';
import '../modules/auth/view/auth_view.dart';
import '../modules/bottomBar/views/bottom_bar_view.dart';
import '../modules/insurance/views/insurance_screen.dart';
import '../modules/loan/widgets/applyloan/congratulation_view.dart';
import '../modules/onBoarding/views/onBoarding_view.dart';
import '../modules/onBoarding/views/onboarding_profile_completion_screen.dart';
import '../modules/splash/views/splash_view.dart';
import '../modules/trading/views/place_order_screen.dart';
import '../modules/trading/views/stock_analysis_screen.dart';
import '../modules/trading/views/trading_screen.dart';
import '../modules/trading/widgets/portfolio_details.dart';
import '../modules/utilities/view/pay_bills.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.SPLASH;

  static final routes = [
    GetPage(
      name: _Paths.BOTTOM_BAR,
      page: () => const BottomBarView(),
    ),
    GetPage(
      name: _Paths.NEW_BOTTOM_BAR,
     page: () => const AccBottomBarView(),
    ),
    GetPage(
      name: _Paths.ACCOUNTING_DASH_BOARD,
      page: () => AccountingDashboardView(),
    ),
    GetPage(
      name: _Paths.DASHBOARD,
      page: () => DashboardView(),
    ),
    GetPage(
      name: _Paths.STATS,
      page: () => const StatsView(),
    ),
    GetPage(
      name: _Paths.ACCOUNT,
      page: () => const AccountView(),
    ),
    GetPage(
      name: _Paths.TRANSACTIONS,
      page: () => const TransactionsView(),
    ),
    GetPage(
      name: _Paths.ADD_ENTRIES,
      page: () => AddEntriesView(),
    ),
    GetPage(
      name: _Paths.BUDGET,
      page: () => const BudgetView(),
    ),
    GetPage(
      name: _Paths.PASSCODE,
      page: () => const PasscodeView(),
      binding: PasscodeBinding(),
    ),
    GetPage(
      name: _Paths.FORGOT_PASSCODE,
      page: () => const ForgotPasscodeView(),
      binding: PasscodeBinding(),
    ),
    GetPage(
      name: _Paths.SETTINGS,
      page: () => const SettingsView(),
      binding: SettingsBinding(),
    ),
    GetPage(
      name: _Paths.TRADING_SCREEN,
      page: () => const TradingScreen(),
      // binding: FatMoneyBinding(),
    ),
    GetPage(
      name: _Paths.INSURANCE_SCREEN,
      page: () => const InsuranceView(),
      // binding: FatMoneyBinding(),
    ),
    GetPage(
      name: _Paths.ONBOARDING_FLOW,
      page: () => const OnboardingFlow(),
    ),
    GetPage(
      name: _Paths.SPLASH,
      page: () => const SplashView(),
    ),
    GetPage(
      name: _Paths.GETSTARTED,
      page: () => const GetStarted(),
    ),
    GetPage(
      name: _Paths.ONBOARD,
      page: () => const OnBoardingView(),
    ),
    GetPage(
      name: _Paths.AUTH,
      page: () => AuthView(),
    ),
    GetPage(
      name: _Paths.ANGELONE_CONNECTION,
      page: () => const AngelOneConnection(),
    ),
    GetPage(
      name: _Paths.ZERODHA_CONNECTION,
      page: () => const ZerodhaConnection(),
    ),
    GetPage(
      name: _Paths.UPSTOX_CONNECTION,
      page: () => const UpstoxConnection(),
    ),
    GetPage(
      name: _Paths.ALICEBLUE_CONNECTION,
      page: () => const AliceblueConnection(),
    ),
    GetPage(
      name: _Paths.CONGRATULATIONS,
      page: () => const CongratulationView(),
    ),
    GetPage(
      name: _Paths.STOCK_ANALYSIS,
      page: () => const StockAnalysisScreen(),
    ),
    GetPage(
      name: _Paths.CONNECT_BROKER,
      page: () => const ConnectBrokerScreen(),
    ),
    GetPage(
      name: _Paths.PORTFOLIO_DETAILS_SCREEN,
      page: () => const PortfolioDetails(),
    ),
    GetPage(
      name: _Paths.UTILITIES,
      page: () => const PayBills(),
    ),
    GetPage(
      name: _Paths.CHAT_BOT_VIEW,
      page: () => const ChatBotView(),
    ),
    GetPage(
      name: _Paths.ADD_ACCOUNT_VIEW,
      page: () => const AddSubAccountView(),
    ),
    GetPage(
      name: _Paths.ADD_BUDGET_VIEW,
      page: () => const AddBudgetView(),
    ),
    GetPage(
      name: _Paths.PLACE_ORDER_SCREEN,
      page: () => const PlaceOrderScreen(),
    ),
    GetPage(
      name: _Paths.PERSONAL_LOAN_SCREEN,
      page: () => PersonalDetailsView(),
    ),
    GetPage(
      name: _Paths.SUBSCRIPTION_VIEW,
      page: () => SubscriptionView(),
    ),GetPage(
      name: _Paths.CHAT_HISTORY,
      page: () => ChatSessionScreen(),
    ),
  ];
}
