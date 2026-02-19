class AppUrl {
  AppUrl._();

  // base url
  static const String baseUrl =
      "https://staging-api-zlwf4mgukq-el.a.run.app/api/";
  static const String authBaseUrl =
      "https://user-service-529375250234.asia-south1.run.app/api/";

  static const String baseUrlLoan =
      "https://p2p-staging-api-zlwf4mgukq-el.a.run.app/api/";

  static const String baseUrlDigio =
      "https://digio-529375250234.asia-south1.run.app/api/";

  static const String utilityBaseUrl =
      "https://utilities-services-529375250234.asia-south1.run.app/api";

  static const String tradingBaseUrl =
      "https://trading-service-529375250234.asia-south1.run.app/api/";

  static const String paymentBaseUrl =
      "https://payment-service-529375250234.asia-south1.run.app/api/";

  static const String walletBaseUrl =
      "https://reporting-api-jb667k7zaq-em.a.run.app/api";

  static const String syncEmailBaseUrl =
      "https://mail-reader-529375250234.asia-south2.run.app/api/";

  static const String aiBaseUrl =
      "https://ai-agent-529375250234.asia-south1.run.app/api";

  static const String chatBaseUrl =
      "https://ai-agent-zlwf4mgukq-el.a.run.app/api";

  // receiveTimeout
  static const Duration receiveTimeout = Duration(minutes: 2);

  // connectTimeout
  static const Duration connectionTimeout = Duration(minutes: 2);

  static const String auth = "auth";
  static const String tenant = "tenant";

  static const String sendOtp = '$auth/send-otp';
  static const String verifyOtp = '$auth/verify-otp';
  static const String login = '$auth/sign-in';
  static const String signUp = '$auth/sign-up';
  static const String googleSignUp = '$auth/googleLoginOrSignup';
  static const String googleEmailConsentUrl = '$auth/googleEmailConsentUrl';
  static const String getUser = '$auth/me';
  static const String deleteAccount = '$auth/delete-account';
  static const String deleteAllData = '/userAllData';
  static const String updateUser = '$auth/profile';
  static const String listNotification = 'list_notification';
  static const String loginByThirdParty = 'login_by_thirdparty';
  static const String subscriptionPlans = 'subscriptionplans';
  static const String usersubscriptionPlan = 'userSubscriptionsFind';

  /// Profile Update And Settings Module
  static const String getTenant = tenant;
  static const String updateTenant = tenant;
  static const String createTenant = tenant;
  static const String deleteTenant = tenant;

  static const String getServiceType = 'tenant';
  static String getStatesAndCities(String tenantId) =>
      'tenant/$tenantId/citiesAndStatesList';
}
