class ScreensTracing {
  static final splash = SplashScreenTracing();
  static final digioEsignScreen = DigioEsignScreenTracing();
  static final razorPayScreen = RazorPayScreenTracing();
  static final chatBotScreen = ChatBotScreenTracing();
  static final sideMenuScreen = SideMenuScreenTracing();
  static final chatBotHistoryScreen = ChatBotHistoryScreenTracing();
  static final profileScreen = ProfileScreenTracing();
  static final transactionScreen = TransactionScreenTracing();
  static final filterScreen = FilterScreenTracing();
  static final incomeTransactionScreen = IncomeTransactionScreenTracing();
  static final expenseTransactionScreen = ExpenseTransactionScreenTracing();
  static final suspenseTransactionScreen = SuspenseTransactionScreenTracing();
  static final topGainerScreen = TopGainerScreenTracing();
  static final stockAnalysisScreen = StockAnalysisScreenTracing();
  static final transactionCategoryScreen = TransactionCategoryScreenTracing();
  static final editTransactionScreen = EditTransactionScreenTracing();
  static final detailTransactionScreen = DetailTransactionScreenTracing();
  static final addTransactionScreen = AddTransactionScreenTracing();
  static final statsScreen = StatsScreenTracing();
  static final subCategoryExpensePieChartScreen =
      ExpenseSubCategoryScreenTracing();
  static final accDashboardScreen = AccountingDashboardScreenTracing();
  static final subCategoryIncomePieChartScreen =
      IncomeSubCategoryScreenTracing();
  static final budgetScreen = BudgetScreenTracing();
  static final accountScreen = AccountScreenTracing();
  static final addBrokerScreen = ConnectBrokerScreenTracing();
  static final brokerScreen = BrokerScreenTracing();
  static final orderScreen = OrderScreenTracing();
  static final watchListScreen = WatchListScreenTracing();
  static final tradingNewsScreen = TradingNewsScreenTracing();
  static final portfolioScreen = PortfolioScreenTracing();
  static final settingsScreen = SettingsScreenTracing();
  static final otherSettingsScreen = OtherSettingScreenTracing();
  static final languageSettingsScreen = LanguageSettingScreenTracing();

  static final String splashScreen = "splash_screen";
  static final String loginScreen = "login_screen";
  static final String otpScreen = "otp_screen";
  static final String tncScreen = "tnc_screen";

  static final String addBudgetScreen = "add_budget_screen";
  static final String editBudgetScreen = "edit_budget_screen";
  static final String loanScreen = "loan_screen";
  static final String tradingScreen = "trading_dashboard_screen";
  static final String addAccountScreen = "add_bank_account_screen";
  static final String noInternetScreen = "no_internet_screen";
  static final String languageSelection = "language_selection_screen";
  static final String brokerConnectionSuccessScreen =
      "broker_connection_success_screen";
  static final String categoryTransactionReportScreen =
      "category_transaction_report_screen";

  static final String chatHistoryScreen = "chat_history_screen";
  static final String onboardingScreen = "onboarding_screen";
  static final String passcodeScreen = "passcode_screen";
  static final String subscriptionScreen = "subscription_screen";
  static final String utilitiesScreen = "utilities_screen";
  static final String notificationScreen = "notification_screen";
  static final String financialScoreScreen = "financial_score_screen";
  static final String loanRequirementScreen = "loan_requirement_screen";
  static final String kycScreen = "kyc_screen";
  static final String confirmLoanDeatilScreen = "confirm_loan_detail_screen";
  static final String loanDetailScreen = "loan_detail_screen";
  static final String documentScreen = "document_screen";
  static final String personalDeatilScreen = "personal_detail_screen";
  static final String employmentScreen = "employment_screen";
  static final String addressDetailScreen = "address_detail_screen";
  static final String searchStockScreen = "search_stock_screen";
  static final String congratulationScreen = "congratulation_screen";
  static final String forgotPasscodeScreen = "forgot_passcode_screen";
  static final String privacyPolicyScreen = "privacy_policy_screen";
  static final String aboutTfmScreen = "about_tfm_screen";
  static final String helpScreen = "help_screen";
  static final String inviteScreen = "invite_screen";
  static final String setPasscodeScreen = "set_passcode_screen";
  static final String turnOffPasscodeScreen = "turn_off_passcode_screen";
  static final String changePasscodeScreen = "change_passcode_screen";
  static final String getStartedScreen = "get_started_screen";
  static final String addStockScreen = "add_stock_screen";
  static final String placeOrderScreen = "place_order_screen";
  static final String portfolioDetailScreen = "portfolio_detail_screen";
  static final String loanSearchScreen = "loan_search_screen";
  static final String insuranceSearchScreen = "insurance_search_screen";

  static final String topLooserScreen = "top_loser_stock_screen";
  static final String watchListCreationScreen = "watchlist_creation_screen";
  static final String addStockToWatchListScreen =
      "add_stock_to_watchlist_screen";
  static final String creditCardDetailScreen = "credit_card_detail_screen";
  static final String allBillsScreen = "all_bills_screen";
  static final String allRechargeBillsScreen = "all_recharge_bills_screen";
  static final String billDetailScreen = "bill_detail_screen";
  static final String addCardScreen = "add_card_screen";
  static final String allCreditCardScreen = "all_credit_card_screen";
  static final String allRechargeScreen = "all_recharge_screen";
  static final String rechargeDetailScreen = "recharge_detail_screen";
  static final String rechargePlanScreen = "recharge_plan_screen";
  static final String payScreen = "pay_screen";
  static final String billerInfoScreen = "biller_info_screen";
  static final String creditCaredProviderScreen = "credit_card_provider_screen";
  static final String prepaidMobileScreen = "prepaid_mobile_screen";
  static final String utilityProviderScreen = "utility_provider_screen_screen";
  static final String allNewsScreen = "all_news_screen";
  static final String tfmScoreScreen = "tfm_score_screen";
  static final String faqScreen = "faq_screen";
  static final String feedbackScreen = "feedback_screen";
  static final String insuranceScreen = "insurance_screen";
  static final String addLoanScreen = "add_loan_screen";
  static final String personalLoanScreen = "personal_loan_screen";
  static final String backButton = "back_button";
  static final String aliceBlueScreen = "alice_blue_screen";
}

class SplashScreenTracing {
  final String name = "splash_screen";
  final String appUpdateDialog = "app_update_dialog";
  final action = SplashScreenAction();
}

class SplashScreenAction {
  final String splashUpdateDialogUpdateButton =
      "splash_update_dialog_update_button";
  final String splashUpdateDialogCloseButton =
      "splash_update_dialog_close_button";
  final String appUpdateCheck = "app_update_check";
  final String appLaunch = "app_launch";
  final String splashScreenLoginFailed = "splash_screen_login_failed";
}

class DigioEsignScreenTracing {
  final String name = "digio_esign_screen";
  final String digioEsignScreenSuccessScreen =
      "digio_esign_screen_success_screen";
  final String digioEsignScreenFailureScreen =
      "digio_esign_screen_failure_screen";
  final action = DigioEsignScreenAction();
}

class DigioEsignScreenAction {
  final String digioEsignScreenSuccess = "digio_esign_screen_success";
  final String digioEsignScreenFailure = "digio_esign_screen_failure";
}

class RazorPayScreenTracing {
  final String name = "razorpay_subscription_screen";
  final String premiumSuccessScreen = "premium_success_screen";
  final String razorPayScreenPaymentErrorScreen =
      "razopay_payment_error_screen";
  final action = RazorPayScreenAction();
}

class RazorPayScreenAction {
  final String razorPayScreenPaymentSuccess = "razopay_payment_success";
  final String razorPayScreenPaymentError = "razopay_payment_error";
}

class ProfileScreenTracing {
  final String name = "profile_screen";
  final action = ProfileScreenAction();
}

class ProfileScreenAction {
  final String profileScreenButton = "profile_screen_button";
  final String privacyPolicyButton = "privacy_policy_button";
  final String tncButton = "tnc_button";
  final String aboutUsButton = "about_us_button";
  final String helpAndSupportButton = "help_and_support_button";
  final String inviteButton = "invite_button";
  final String emailConsentButton = "invite_button";
  final String smsPermissionButton = "sms_permission_button";
  final String requestToDeleteAccountButton =
      "request_to_delete_account_button";
  final String deleteAllDataButton = "delete_all_data_button";
  final String signOutButton = "sign_out_button";
}

class ChatBotScreenTracing {
  final String name = "chatbot_screen";
  final action = ChatBotScreenAction();
}

class ChatBotScreenAction {
  final String chatBotScreenSendButton = "chat_bot_screen_send_button";
  final String chatBotScreenNewChatButton = "chat_bot_screen_new_chat_button";
  final String chatBotScreenMessageLiked = "chat_bot_screen_message_liked";
  final String chatBotScreenMessageDisLiked =
      "chat_bot_screen_message_disliked";
  final String chatBotScreenButton = "chat_bot_screen_button";
  final String chatBotScreenMessageUnCopied =
      "chat_bot_screen_message_uncopied";
  final String chatBotScreenMessageCopied = "chat_bot_screen_message_copied";
  final String chatBotScreenMessageSpeakerStart =
      "chat_bot_screen_message_speaker_start";
  final String chatBotScreenMessageSpeakerStop =
      "chat_bot_screen_message_speaker_stop";
  final String chatBotScreenMessageTapOutside =
      "chat_bot_screen_message_tap_outside";
  final String chatBotScreenMessageHeaderSpeakerStart =
      "chat_bot_screen_message_header_speaker_start";
  final String chatBotScreenMessageHeaderSpeakerStop =
      "chat_bot_screen_message_header_speaker_stop";
  final String chatBotScreenProfileButton = "chat_bot_screen_profile_button";
  final String chatBotScreenMicButtonStop = "chat_bot_screen_mic_button_stop";
  final String chatBotScreenMicButtonStart = "chat_bot_screen_mic_button_start";
  final String chatBotScreenCheckButton = "chat_bot_screen_check_button";
}

class SideMenuScreenTracing {
  final String name = "side_menu_screen";
  final action = SideMenuScreenAction();
}

class SideMenuScreenAction {
  final String sideMenuScreenHamburger = "side_menu_screen_hamburger";
}

class ChatBotHistoryScreenTracing {
  final String name = "chatbot_history_screen";
  final action = ChatBotHistoryScreenAction();
}

class ChatBotHistoryScreenAction {
  final String chatBotHistoryScreenBackButton =
      "chat_bot_history_screen_back_button";
  final String chatBotHistoryButton = "chat_bot_history_screen_button";
  final String createchatBotHistoryButton =
      "create_chat_bot_history_screen_button";
  final String chatBotHistoryTile = "chat_bot_history_screen_tile";
  final String renameChatSession = "rename_chat_session";
  final String deleteChatSession = "delete_chat_session";
  final String chatSessionNotdeleted = "chat_session_not_deleted";
  final String chatSessionViewAll = "chat_session_view_all";
}

class TransactionScreenTracing {
  final String name = "transaction_screen(all_transactions)";
  final action = TransactionScreenAction();
}

class TransactionScreenAction {
  final String transactionScreenButton =
      "transaction_screen_button(bottom_bar)";
  final String transactionScreenFilterCrossButton =
      "transaction_screen_filter_cross_button";

  final String transactionScreenScrollButton =
      "transaction_screen_filter_scroll_button";

  final String transactionScreenFilterButton =
      "transaction_screen_filter_button";

  final String transactionScreenClearFilterButton =
      "transaction_screen_clear_filter_button";

  final String transactionScreenTabChangedButton =
      "transaction_screen_tab_change_button";

  final String transactionScreenSummaryButton =
      "transaction_screen_summary_button";

  final String transactionScreenSuspenseTransacton =
      "transaction_screen_suspense_transaction";

  final String transactionScreenTransactonTapped =
      "transaction_screen_transaction_tapped";
}

class FilterScreenTracing {
  final String name = "filter_screen";
  final action = FilterScreenAction();
}

class FilterScreenAction {
  final String filterScreenButton = "filter_screen_button";
  final String filterScreenSearchCrossButton =
      "filter_screen_search_cross_button";
  final String filterScreenClearAllButton = "filter_screen_clear_all_button";
  final String filterScreenSelectFilter = "filter_screen_select_filter";
  final String filterScreenUnSelectFilter = "filter_screen_unselect_filter";
  final String filterScreenApplyFilterButton =
      "filter_screen_apply_filter_button";
}

class IncomeTransactionScreenTracing {
  final String name = "transaction_screen(income_transactions)";
  final action = TransactionScreenAction();
}

class ExpenseTransactionScreenTracing {
  final String name = "transaction_screen(expense_transactions)";
  final action = TransactionScreenAction();
}

class SuspenseTransactionScreenTracing {
  final String name = "transaction_screen(suspense_transactions)";
  final action = TransactionScreenAction();
}

class TopGainerScreenTracing {
  final String name = "top_gainer_screen";
  final action = TopGainerScreenAction();
}

class TopGainerScreenAction {
  final String topGainerViewAllButton = "top_gainer_view_all_button";
}

class StockAnalysisScreenTracing {
  final String name = "stock_analysis_screen";
  final action = StockAnalysisScreenAction();
}

class StockAnalysisScreenAction {
  final String stockAnalysisScreenStockButton =
      "stock_analysis_screen_stock_button";
  final String stockAnalysisScreenCreateWatchListButton =
      "stock_analysis_screen_create_watchlist_button";

  final String stockAnalysisScreenAddStockToWatchListButton =
      "stock_analysis_screen_add_stock_to_watchlist_button";

  final String stockAnalysisScreenSaveStockToWatchListButton =
      "stock_analysis_screen_save_stock_to_watchlist_button";
}

class TransactionCategoryScreenTracing {
  final String name = "transaction_category_screen";
  final action = TransactionCategoryScreenAction();
}

class TransactionCategoryScreenAction {
  final String transactionCategoryScreenButton =
      "transaction_category_screen_button";
}

class EditTransactionScreenTracing {
  final String name = "edit_transaction_screen";
  final action = EditTransactionScreenAction();
}

class EditTransactionScreenAction {
  final String editTransactionScreenButton = "edit_transaction_screen_button";
}

class DetailTransactionScreenTracing {
  final String name = "detail_transaction_screen";
  final action = DetailTransactionScreenAction();
}

class DetailTransactionScreenAction {
  final String editTransactionButton = "edit_transaction_button";
  final String bookmarkTransactionButton = "bookmark_transaction_button";
  final String flagTransactionButton = "flag_transaction_button";
  final String duplicateTransactionButton = "duplicate_transaction_button";
  final String deleteTransactionButton = "delete_transaction_button";
}

class AddTransactionScreenTracing {
  final String name = "add_transaction_screen";
  final action = AddTransactionScreenAction();
}

class AddTransactionScreenAction {
  final String addTransactionScreenButton = "add_transaction_screen_button";
}

class StatsScreenTracing {
  final String name = "stats_screen";
  final action = StatsScreenAction();
}

class StatsScreenAction {
  final String statsScreenButton = "stats_screen_button";
  final String statsScreenOutflowChartButton =
      "stats_screen_outflow_chart_button";
  final String statsScreenOutflowListButton =
      "stats_screen_outflow_chart_button";
  final String statsScreenInflowChartButton =
      "stats_screen_inflow_chart_button";
  final String statsScreenInflowListButton = "stats_screen_inflow_list_button";
}

class ExpenseSubCategoryScreenTracing {
  final String name = "expense_sub_category_screen";
  final action = ExpenseSubCategoryScreenAction();
}

class ExpenseSubCategoryScreenAction {
  final String expensePieChartTapped = "expense_pie_chart_tapped";
  final String expenseListTileTapped = "expense_list_tile_tapped";
}

class AccountingDashboardScreenTracing {
  final String name = "accounting_dashboard_screen";
  final action = AccountingDashboardScreenAction();
}

class AccountingDashboardScreenAction {
  final String accountingDashboardScreenButton =
      "accounting_dashboard_screen_button";
  final String accountingDashboardScreenShowOutflowGraphButton =
      "accounting_dashboard_screen_show_outflow_graph_button";
  final String accountingDashboardScreenShowOutflowListButton =
      "accounting_dashboard_screen_show_outflow_list_button";
  final String accountingDashboardScreenShowInflowListButton =
      "accounting_dashboard_screen_show_outflow_list_button";
  final String accountingDashboardScreenShowInflowGraphButton =
      "accounting_dashboard_screen_show_inflow_graph_button";
}

class IncomeSubCategoryScreenTracing {
  final String name = "income_sub_category_screen";
  final action = IncomeSubCategoryScreenAction();
}

class IncomeSubCategoryScreenAction {
  final String incomePieChartTapped = "income_pie_chart_tapped";
  final String incomeListTileTapped = "income_list_tile_tapped";
}

class BudgetScreenTracing {
  final String name = "budget_screen";
  final action = BudgetScreenAction();
}

class BudgetScreenAction {
  final String budgetScreenButton = "budget_screen_button";
  final String budgetScreenEditButton = "budget_screen_edit_button";
  final String budgetScreenDeleteButton = "budget_screen_delete_button";
}

class AccountScreenTracing {
  final String name = "account_screen";
  final action = AccountScreenAction();
}

class AccountScreenAction {
  final String accountScreenButton = "account_screen_button";
}

class ConnectBrokerScreenTracing {
  final String name = "connect_broker_screen";
  final action = ConnectBrokerScreenAction();
}

class ConnectBrokerScreenAction {
  final String connectBrokerScreenButton = "connect_broker_screen_button";
  final String buySellStockButton = "connect_broker_screen_button";
  final String tradingFloatingButton = "trading_floating_button";
}

class BrokerScreenTracing {
  final String name = "broker_screen";
  final action = BrokerScreenAction();
}

class BrokerScreenAction {
  final String brokerScreenButton = "broker_screen_button";
}

class OrderScreenTracing {
  final String name = "order_screen";
  final action = OrderScreenAction();
}

class OrderScreenAction {
  final String orderScreenButton = "order_screen_button";
}

class WatchListScreenTracing {
  final String name = "watchlist_screen";
  final action = WatchlistScreenAction();
}

class WatchlistScreenAction {
  final String watchlistScreenButton = "watchlist_screen_button";
}

class TradingNewsScreenTracing {
  final String name = "trading_news_screen";
  final action = TradingNewsScreenAction();
}

class TradingNewsScreenAction {
  final String tradingNewsScreenButton = "trading_news_screen_button";
}

class PortfolioScreenTracing {
  final String name = "portfolio_screen";
  final action = PortfolioScreenAction();
}

class PortfolioScreenAction {
  final String portfolioScreenButton = "portfolio_screen_button";
}

class SettingsScreenTracing {
  final String name = "settings_screen";
  final action = SettingsScreenAction();
}

class SettingsScreenAction {
  final String settingsScreenButton = "settings_screen_button";
}

class OtherSettingScreenTracing {
  final String name = "other_setting_screen";
  final action = OtherSettingScreenAction();
}

class OtherSettingScreenAction {
  final String otherSettingScreenButton = "other_setting_screen_button";
  final String timeInputButton = "time_input_button";
  final String autoCompleteButton = "auto_complete_button";
}

class LanguageSettingScreenTracing {
  final String name = "language_screen";
  final action = LanguageScreenAction();
}

class LanguageScreenAction {
  final String languageScreenButton = "language_screen_button";
  final String languageTapped = "language_tapped";
}
