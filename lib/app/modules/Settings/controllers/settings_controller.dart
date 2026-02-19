import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:get/get.dart';
import 'package:html/parser.dart' as html;
import 'package:html/parser.dart' as htmlParser;
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:thefatmoney/app/modules/trading/views/search_stock_screen.dart';
import 'package:thefatmoney/app/utils/utils.dart';
import 'package:thefatmoney/di/di.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../bindings/initial_bindings.dart';
import '../../../core/constants/asset_url.dart';
import '../../../core/constants/tenant_id.dart';
import '../../../core/network/api_service.dart';
import '../../../core/network/app_url.dart';
import '../../../data/models/attachment/attachment_credentials_model.dart';
import '../../../data/models/users/user_model.dart';
import '../../../data/network/api_repo/auth_api/auth_api.dart';
import '../../../data/network/api_repo/setting_api/settings_api.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/services/common_service.dart';
import '../../../data/services/sms_service/sms_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/common_widgets/loader.dart';
import '../../../utils/constant/padding_side.dart';
import '../../../utils/constant/settings_enums.dart';
import '../../../utils/constant/toasts.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../../generated/locales.g.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../accounting/controllers/accounting_controller.dart';
import '../../accounting/controllers/accounting_dash_board_controller.dart';
import '../../accounting/controllers/add_entries_controller.dart';
import '../../accounting/controllers/new_transaction_controller.dart';
import '../../accounting/controllers/stats_controller.dart';
import '../../aiChatBot/controller/chatBotController.dart';
import '../../auth/view/auth_view.dart';
import '../../dashboard/controller/main_dashboard_controller.dart';
import '../../helpAndSupport/controllers/help_and_support_controller.dart';
import '../../loan/controllers/loan_controller.dart';
import '../../trading/controllers/trading_controller.dart';
import '../../utilities/controllers/utility_controller.dart';
import '../views/about_t_f_m_view.dart';
import '../views/privacy_policy_view.dart';
import '../views/terms_and_condition_view.dart';
import 'profile_controller.dart';

class SettingsController extends GetxController {
  RxString smsPermissionStatus = ''.obs;
  RxString notificationPermissionStatus = ''.obs;
  CustomLoader customLoader = CustomLoader();
  Rx<UserModel?> userModel = UserModel(avatars: [], tenants: []).obs;
  RxString documentUrl = "".obs;
  String? aboutTFMHeading;
  List profileModuleIcons = [
    {"imageUrl": AssetUrl.settings, "moduleOptions": "settings"},
    // {
    //   "imageUrl": AssetUrl.termsAndConditions,
    //   "moduleOptions": "Subscription Plans"
    // },
    {"imageUrl": AssetUrl.privacyPolicy, "moduleOptions": "privacyPolicy"},
    {
      "imageUrl": AssetUrl.termsAndConditions,
      "moduleOptions": "termsAndConditions"
    },
    // {"imageUrl": AssetUrl.faqs, "moduleOptions": "FAQs"},
    {"imageUrl": AssetUrl.aboutTFM, "moduleOptions": "aboutUs"},
    {"imageUrl": AssetUrl.helpAndSupport, "moduleOptions": "helpAndSupport"},
    {"imageUrl": AssetUrl.referral_Icon, "moduleOptions": "myReferral"},
    {"imageUrl": AssetUrl.tourguide, "moduleOptions": "tourGuide"},
    {"imageUrl": AssetUrl.emailIcon, "moduleOptions": "giveEmailConsent"},
    {
      "imageUrl": AssetUrl.notification_Icon,
      "moduleOptions": "notificationPermission"
    },
    {"imageUrl": AssetUrl.smsIcon, "moduleOptions": "smsPermission"},
    {"imageUrl": AssetUrl.bin, "moduleOptions": "requestToDeleteAccount"},
    {"imageUrl": AssetUrl.bin, "moduleOptions": "deleteAllData"},
    {"imageUrl": AssetUrl.exit, "moduleOptions": "signOut"},
  ];
  List settingsList = [
    {"imageUrl": AssetUrl.categorySetting, "moduleOptions": "Category Setting"},
    {"imageUrl": AssetUrl.currencySetting, "moduleOptions": "Currency Setting"},
    {"imageUrl": AssetUrl.currencySetting, "moduleOptions": "Calendar Setting"},
    {"imageUrl": AssetUrl.otherSetting, "moduleOptions": "Other Setting"},
    {"imageUrl": AssetUrl.passcode, "moduleOptions": "Passcode"},
    {
      "imageUrl": AssetUrl.languageSetting,
      " moduleOptions": "Language Setting"
    },
  ];

  List<String> otherSettingsList = ["timeInput", "autoComplete"];
  List<String> passcodeSettingsList = ["passcode", "changePasscode"];

  RxMap<String, dynamic> settingsData = <String, dynamic>{}.obs;

  List<String> timeInputList = [
    "Desc",
    "Asc",
  ];
  Future<void> fetchSmsPermissionStatus() async {
    try {
      smsPermissionStatus.value =
          await SMSFetchingServices.statusOfPermission();
    } catch (e) {
      smsPermissionStatus.value = 'ERROR';
    }
  }

  Future<void> fetchNotificationPermissionStatus() async {
    try {
      final status = await Permission.notification.status;
      notificationPermissionStatus.value =
          status.isGranted ? 'GRANTED' : 'DENIED';
    } catch (e) {
      notificationPermissionStatus.value = 'DENIED';
    }
  }

  var firstNameFocus = FocusNode();
  var lastNameFocus = FocusNode();
  var emailFocus = FocusNode();

  /// Settings Module Sub Settings Index Variable
  RxInt selectedLanguageIndex = 0.obs;
  RxInt screenStartIndex = 0.obs;
  RxInt incomeExpenseColorIndex = 2.obs;
  RxInt weeklyStartDayIndex = 0.obs;
  RxInt timeInputIndex = 0.obs;
  RxBool isPassVisible = true.obs;
  RxBool isConfPassVisible = true.obs;
  RxBool isSubCategoryOff = false.obs;
  RxBool isCarryOverOn = false.obs;
  RxBool isPasscodeOn = false.obs;
  RxBool isAutoCompleteOn = false.obs;
  // RxBool isNarrationOn = false.obs;
  // RxBool isSuspenseOn = false.obs;
  RxBool isLoading = false.obs;
  RxBool isDeleteAccountSubmitting = false.obs;

  // Referral related reactive variables
  var referralLoading = true.obs;
  var referrals = <Map<String, dynamic>>[].obs;
  var errorMessage = Rxn<String>();

  RxBool showDialog = true.obs;
  RxInt selectedSettingsIndex = 6.obs;
  RxString mailLastSyncTime = "Last synced: -".obs;
  RxString smsLastSyncTime = "Last synced: -".obs;
  RxBool isSyncTimeLoading = false.obs;
  RxBool isChangePasscodeFormValid = false.obs;
  RxBool isVerifyingPin = false.obs;
  RxBool isEditingFirstName = false.obs;
  RxBool isEditingLastName = false.obs;
  RxBool isEditingEmail = false.obs;
  RxBool isEditingPersonalInfo = false.obs;
  RxString emailError = ''.obs;

  // Store original values to compare change
  String originalFirstName = '';
  String originalLastName = '';
  String originalEmail = '';

  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailEditController = TextEditingController();
  dynamic privacyPolicy;
  dynamic terms;
  dynamic aboutTFM;
  TextEditingController passcode = TextEditingController();
  TextEditingController confirmPasscode = TextEditingController();
  TextEditingController newPasscode = TextEditingController();
  TextEditingController confirmNewPasscode = TextEditingController();
  TextEditingController deleteAccountReasonController = TextEditingController();
  RxBool isNewPassVisible = true.obs;
  RxBool isNewConfPassVisible = true.obs;
  RxString err = "".obs;
  dynamic faqs;
  RxBool isNameEditing = false.obs;
  RxBool isLastNameEditing = false.obs;
  RxBool isEmailEditing = false.obs;
  RxString firstName = "".obs;
  RxString lastName = "".obs;
  RxString email = "".obs;
  RxString userAvatar = "".obs;
  RxString phoneNumber = "".obs;
  HelpAndSupportController helpController =
      Get.find<HelpAndSupportController>();
  final debouncer = Debouncer(delay: Duration(seconds: 1));
  RxString selectedLanguage = "english".obs;

  void validateChangePasscodeForm() {
    isChangePasscodeFormValid.value =
        passcode.text.length == 4 && newPasscode.text.length == 4;
  }

  @override
  void onInit() {
    super.onInit();
    passcode.addListener(validateChangePasscodeForm);
    newPasscode.addListener(validateChangePasscodeForm);
    loadReferrals();
    initializePersonalInfo();
  }

  @override
  void onClose() {
    passcode.dispose();
    confirmPasscode.dispose();
    newPasscode.dispose();
    confirmNewPasscode.dispose();
    deleteAccountReasonController.dispose();

    // Remove listener before disposing
    emailEditController.removeListener(_validateEmail);
    firstNameController.dispose();
    lastNameController.dispose();
    emailEditController.dispose();
    super.onClose();
  }

  /// Initialize personal information controllers
  void initializePersonalInfo() {
    try {
      String? currentUserStr = box.read(PrefsKey.currentUser);
      if (currentUserStr != null && currentUserStr.isNotEmpty) {
        dynamic currentUserJson = jsonDecode(currentUserStr);
        UserModel currentUser = UserModel.fromJson(currentUserJson);

        firstNameController.text = currentUser.firstName ?? '';
        lastNameController.text = currentUser.lastName ?? '';
        emailEditController.text = currentUser.email ?? '';
        phoneNumber.value = currentUser.phoneNumber ?? '';

        // Store original values
        originalFirstName = currentUser.firstName ?? '';
        originalLastName = currentUser.lastName ?? '';
        originalEmail = currentUser.email ?? '';

        emailEditController.addListener(_validateEmail);
      }
    } catch (e) {
      debugPrint('Error initializing personal info: $e');
    }
  }

  initializeUserLanguage() {
    final tempSetting = box.read(PrefsKey.settings);

    if (tempSetting != null && tempSetting.containsKey("language")) {
      final languageStatus =
          tempSetting["language"]['languageSetting'].toString().toLowerCase();

      if (languageStatus == "en") {
        selectedLanguage.value = 'en';
        selectedLanguage.refresh();
      } else if (languageStatus == "hi") {
        selectedLanguage.value = 'hi';
        selectedLanguage.refresh();
      } else if (languageStatus == "bn") {
        selectedLanguage.value = 'bn';
        selectedLanguage.refresh();
      } else if (languageStatus == "gj") {
        selectedLanguage.value = 'gj';
        selectedLanguage.refresh();
      } else if (languageStatus == "te") {
        selectedLanguage.value = 'te';
        selectedLanguage.refresh();
      } else if (languageStatus == "mr") {
        selectedLanguage.value = 'mr';
        selectedLanguage.refresh();
      } else {
        selectedLanguage.value = 'en';
        selectedLanguage.refresh();
      }
    }
  }

  void changeLanguage(String langCode) {
    if (langCode == 'ar') {
      Get.updateLocale(const Locale('ar', 'AE'));
    } else if (langCode == 'hi') {
      Get.updateLocale(const Locale('hi', 'IN'));
    } else {
      Get.updateLocale(const Locale('en', 'US'));
    }
  }

  updateLanguageApiCall(
      {String language = "english", bool showLoader = true}) async {
    if (showLoader) {
      customLoader.showLoader();
    }
    final currentUserStr = box.read(PrefsKey.currentUser)?.toString();
    if (currentUserStr == null || currentUserStr.isEmpty) {
      if (showLoader) {
        customLoader.stopLoader();
      }
      return;
    }

    Map<String, dynamic> jsonMapData = {};

    if (settingsData.isNotEmpty) {
      jsonMapData = {...settingsData};
    } else {
      // Fallback: read directly from storage
      final tempSetting = box.read(PrefsKey.settings);
      if (tempSetting != null) {
        jsonMapData = {...tempSetting};
      }
    }

    jsonMapData = {
      ...jsonMapData,
      "language": {"languageSetting": '$language'}
    };

    final payLoad = {
      "data": {"settings": jsonMapData}
    };

    print("payload===>${payLoad}");

    var result = await ApiService.put(
      AppUrl.updateUser,
      isAuthRequest: true,
      data: payLoad,
      quiet: true,
    );

    if (result.data == true) {
      if (language == "en") {
        Get.updateLocale(const Locale('en', 'US'));
        await box.write(PrefsKey.selectedLanguage, 'en_US');
      } else if (language == "hi") {
        Get.updateLocale(const Locale('hi', 'IN'));
        await box.write(PrefsKey.selectedLanguage, 'hi_IN');
      } else if (language == "bn") {
        Get.updateLocale(const Locale('bn', 'IN'));
        await box.write(PrefsKey.selectedLanguage, 'bn_IN');
      } else if (language == "gj") {
        Get.updateLocale(const Locale('gu', 'IN'));
        await box.write(PrefsKey.selectedLanguage, 'gu_IN');
      } else if (language == "te") {
        Get.updateLocale(const Locale('te', 'IN'));
        await box.write(PrefsKey.selectedLanguage, 'te_IN');
      } else if (language == "mr") {
        Get.updateLocale(const Locale('mr', 'IN'));
        await box.write(PrefsKey.selectedLanguage, 'mr_IN');
      }

      await Future.delayed(Duration(milliseconds: 100));
      await AuthServiceCall().getUserDetails();
      await Future.wait([
        Utils.loadAccountingHomeScreenData(force: true),
        // Utils.loadLoanDashboardData(force: true),
        // Utils.loadTradingDashboardData(force: true),
        // Utils.loadUtilityData(force: true),
      ]).catchError((_) {
        debugPrint("Error in splash: $_");
        return <void>[];
      });

      // Refresh transaction filters to update category display names
      try {
        final transactionController = Get.find<NewTransactionController>();
        final accountingController = Get.find<AccountingController>();

        // Update filter names with new language category names
        final updatedFilters = <Map<String, dynamic>>[];
        for (var filter in transactionController.selectedFilters) {
          final identifier = filter['identifier'];
          final name = filter['name'];

          if (name.toString().toLowerCase() ==
              identifier.toString().toLowerCase()) {
            updatedFilters.add(filter);
            continue;
          }

          final category = accountingController.categories.firstWhereOrNull(
            (cat) => cat.identifier == identifier,
          );

          if (category != null && category.displayName != null) {
            updatedFilters.add({
              'name': category.displayName,
              'identifier': identifier,
            });
          } else {
            updatedFilters.add(filter);
          }
        }

        transactionController.selectedFilters.value = updatedFilters;
        transactionController.tempSelectedFilters.value =
            List.from(updatedFilters);
        transactionController.selectedFilters.refresh();
        transactionController.tempSelectedFilters.refresh();
      } catch (e) {
        debugPrint("Transaction controller not found: $e");
      }
      try {
        final mainDashboardController = Get.find<MainDashBoardController>();
        await mainDashboardController.getNews(
          searchKey: mainDashboardController.currentSearchKey,
          reset: true,
        );
        debugPrint("News refreshed after language change");
      } catch (e) {
        debugPrint("Error refreshing news after language change: $e");
      }
    }

    if (showLoader) {
      customLoader.stopLoader();
    }
  }

  void _validateEmail() {
    if (!isEditingEmail.value) return; // Only validate when editing

    String email = emailEditController.text.trim();

    if (email.isEmpty) {
      emailError.value = '';
      return;
    }

    // Email validation regex
    final emailRegex =
        RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');

    if (!emailRegex.hasMatch(email)) {
      emailError.value = 'Please enter a valid email';
    } else {
      emailError.value = '';
    }
  }

  /// Toggle field editing
  Future<void> toggleFieldEdit(String field) async {
    switch (field) {
      case "firstName":
        await _handleFieldToggle(
          isEditing: isEditingFirstName,
          controller: firstNameController,
          getOriginal: () => originalFirstName,
          setOriginal: (value) => originalFirstName = value,
          field: field,
        );
        break;
      case "lastName":
        await _handleFieldToggle(
          isEditing: isEditingLastName,
          controller: lastNameController,
          getOriginal: () => originalLastName,
          setOriginal: (value) => originalLastName = value,
          field: field,
        );
        break;
      case "email":
        await _handleEmailToggle();
        break;
    }
  }

  /// Generic field toggle handler
  Future<void> _handleFieldToggle({
    required RxBool isEditing,
    required TextEditingController controller,
    required String Function() getOriginal,
    required Function(String) setOriginal,
    required String field,
  }) async {
    if (!isEditing.value) {
      // Start editing - store original value
      setOriginal(controller.text);
      isEditing.value = true;
    } else {
      // Stop editing - check if value changed
      String newValue = controller.text.trim();
      if (newValue != getOriginal().trim()) {
        await savePersonalField(field, newValue, isEditing);
      } else {
        // No change, just exit edit mode
        isEditing.value = false;
      }
    }
  }

  Future<void> _handleEmailToggle() async {
    if (!isEditingEmail.value) {
      originalEmail = emailEditController.text;
      emailError.value = '';
      isEditingEmail.value = true;
    } else {
      if (emailError.value.isNotEmpty) {
        commonWidgets.showCustomToast(
          Get.context!,
          message: emailError.value,
          icon: Icon(Icons.error, color: colors.white),
          iconBackgroundColor: Colors.red,
          backgroundColor: colors.utilityToastColor,
          duration: const Duration(seconds: 3),
        );
        return;
      }
      String newValue = emailEditController.text.trim();
      if (newValue != originalEmail.trim()) {
        await savePersonalField("email", newValue, isEditingEmail);
      } else {
        isEditingEmail.value = false;
      }
    }
  }

  /// Check if any field is being edited
  bool isAnyFieldEditing() {
    return isEditingFirstName.value ||
        isEditingLastName.value ||
        isEditingEmail.value;
  }

  /// Save personal field
  Future<void> savePersonalField(
      String field, String value, RxBool isEditing) async {
    String normalizedValue = value.trim().replaceAll(RegExp(r'\s+'), ' ');

    if (normalizedValue.isEmpty) {
      commonWidgets.showCustomToast(
        Get.context!,
        message: "Field cannot be empty",
        icon: Icon(Icons.error, color: colors.white),
        iconBackgroundColor: Colors.red,
        backgroundColor: colors.utilityToastColor,
        duration: const Duration(seconds: 3),
      );
      initializePersonalInfo();
      isEditing.value = false;
      return;
    }
    if (field == "email") {
      final emailRegex =
          RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');

      if (!emailRegex.hasMatch(normalizedValue)) {
        commonWidgets.showCustomToast(
          Get.context!,
          message: "Please enter a valid email",
          icon: Icon(Icons.error, color: colors.white),
          iconBackgroundColor: Colors.red,
          backgroundColor: colors.utilityToastColor,
          duration: const Duration(seconds: 3),
        );
        initializePersonalInfo();
        isEditing.value = false;
        return;
      }
    }

    Map<String, String> updates = {field: normalizedValue};
    bool success = await updateUser(updates);
    isEditing.value = false;

    if (success) {
      if (field == "email") {
        emailError.value = '';
      }
      initializePersonalInfo();
    }
  }

  // @override
  void onReady() {
    var token = box.read(PrefsKey.userToken);
    if (token != null) {
      getInitialSettings();
    }
    super.onReady();
  }

  void updateSyncTimes() {
    isSyncTimeLoading.value = true;
    updateMailSyncTime();
    updateSMSSyncTime();
    isSyncTimeLoading.value = false;
  }

  getUserProfileInfo() {
    String? currentUserStr = box.read(PrefsKey.currentUser);
    if (currentUserStr == null || currentUserStr.isEmpty) {
      return;
    }

    dynamic currentUserJson = jsonDecode(currentUserStr);
    UserModel currentUser = UserModel.fromJson(currentUserJson);

    if (currentUser.avatars.isNotEmpty) {
      documentUrl.value = currentUser.avatars[0].downloadUrl.toString();
    }
    firstName.value = currentUser.firstName.toString();
    lastName.value = currentUser.lastName.toString();
    email.value = currentUser.email.toString();
    phoneNumber.value = currentUser.phoneNumber.toString();
    if (currentUser.avatars.isNotEmpty) {
      userAvatar.value = currentUser.avatars[0].downloadUrl.toString();
    }
    firstName.refresh();
    lastName.refresh();
    email.refresh();
    phoneNumber.refresh();
    userAvatar.refresh();
  }

  void updateMailSyncTime() {
    try {
      String? currentUserStr = box.read(PrefsKey.currentUser);
      if (currentUserStr != null) {
        dynamic currentUserJson = jsonDecode(currentUserStr);
        UserModel currentUser = UserModel.fromJson(currentUserJson);

        if (currentUser.mailLastSyncup != null) {
          DateTime localTime =
              DateTime.parse(currentUser.mailLastSyncup!).toUtc().toLocal();
          String formattedTime =
              DateFormat('dd MMM yyyy, hh:mm a').format(localTime);
          mailLastSyncTime.value =
              "${LocaleKeys.lastSynced.tr}: $formattedTime";
        } else {
          mailLastSyncTime.value = "${LocaleKeys.lastSynced.tr}: -";
        }
      } else {
        mailLastSyncTime.value = "${LocaleKeys.lastSynced.tr}: -";
      }
    } catch (e) {
      print("Error updating mail sync time: $e");
      mailLastSyncTime.value = "${LocaleKeys.lastSynced.tr}: -";
    }
    mailLastSyncTime.refresh();
  }

  void updateSMSSyncTime() {
    try {
      String? currentUserStr = box.read(PrefsKey.currentUser);
      if (currentUserStr != null) {
        dynamic currentUserJson = jsonDecode(currentUserStr);
        UserModel currentUser = UserModel.fromJson(currentUserJson);

        if (currentUser.smsLastSyncup != null) {
          DateTime localTime =
              DateTime.parse(currentUser.smsLastSyncup!).toUtc().toLocal();
          String formattedTime =
              DateFormat('dd MMM yyyy, hh:mm a').format(localTime);
          smsLastSyncTime.value = "Last synced: $formattedTime";
        } else {
          smsLastSyncTime.value = "Last synced: -";
        }
      } else {
        smsLastSyncTime.value = "Last synced: -";
      }
    } catch (e) {
      print("Error updating SMS sync time: $e");
      smsLastSyncTime.value = "Last synced: -";
    }
    smsLastSyncTime.refresh();
  }

  Future<void> refreshUserData() async {
    try {
      isLoading.value = true;
      await authServiceCall.getUserDetails();
      updateSyncTimes();
      update();
    } catch (e) {
      print("Error refreshing user data: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Map<String, dynamic> calenderSettings = {
    "screenStart": "daily",
    "monthlyStartDate": 1,
    "weeklyStartDate": "Monday",
    "carryOverSetting": "off",
  };
  Map<String, dynamic> categorySettings = {"subCategory": "OFF"};
  Map<String, dynamic> languageSettings = {"languageSetting": "English"};

  Map<String, dynamic> otherSettings = {
    "incomeExpenseColor": {
      "income": {"color": "Green"},
      "expense": {"color": "Red"},
      "option": "C"
    },
    "timeInput": "DESC",
    "autocomplete": "off",
  };

  updateSettings() async {
    settingsData.value = {
      ...settingsData,
    };
    update();
    // if (data) {
    //   Map<String, dynamic> setting = box.read(PrefsKey.settings);
    // }
  }

  testJsomMethod(
      {required SettingsEnums flag,
      required int index,
      required NewTransactionController newTransactionController,
      required AccountingController accountingController}) async {
    Map<String, dynamic> jsonMapData = {...settingsData};

    try {
      customLoader.showLoader();

      if (flag == SettingsEnums.categorySettings) {
        jsonMapData = {
          ...jsonMapData,
          "categorySettings": {
            ...categorySettings,
            "subCategory": isSubCategoryOff.value ? "on" : "off"
          }
        };
        Get.back();
      } else if (flag == SettingsEnums.otherSettings) {
        jsonMapData = {
          ...jsonMapData,
          "otherSettings": {
            ...otherSettings,
            "timeInput": timeInputList[timeInputIndex.value],
            "autocomplete": isAutoCompleteOn.value ? "on" : "off",
          }
        };
      }
      final payLoad = {
        "data": {"settings": jsonMapData}
      };

      print("payLoad $payLoad");

      final data = await AuthService.updateUser(data: payLoad);
      print("jsonMapData $jsonMapData");
      print("jsonData $data");

      if (data) {
        final savedSettings = box.read(PrefsKey.settings);
        settingsData.value = {
          ...savedSettings,
        };
        newTransactionController.getSettingsConfig();
        List<DateTime> dates =
            await accountingController.getSelectedGroupWiseDate();
        newTransactionController.getTransactionReport(dates,
            accountingController: accountingController, force: true);
        await newTransactionController.getIncomeTransactionReport(dates,
            accountingController: accountingController, force: true);

        await newTransactionController.getExpenseTransactionReport(dates,
            accountingController: accountingController, force: true);

        customLoader.stopLoader();

        update();
      }
    } catch (e) {
      customLoader.stopLoader();
    }
  }

  getInitialSettings() async {
    userModel.value = await AuthService.getUserDetails();
    userModel.refresh();
    updateSyncTimes();
    final tempSetting = await box.read(PrefsKey.settings);
    // print("Loading initial settings: $tempSetting");

    if (tempSetting != null) {
      Map<String, dynamic> setting = tempSetting;
      settingsData.value = {
        ...setting,
      };

      if (settingsData.containsKey("categorySettings")) {
        isSubCategoryOff.value =
            settingsData['categorySettings']['subCategory'] == "off"
                ? true
                : false;
      }
      if (settingsData.containsKey("language")) {
        languageSettings = {...settingsData['language']};
      }

      if (settingsData.containsKey("otherSettings")) {
        otherSettings = {...settingsData['otherSettings']};

        isAutoCompleteOn.value = settingsData['otherSettings']['autocomplete']
                    .toString()
                    .toLowerCase() ==
                "off"
            ? false
            : true;
      }
      if (settingsData.containsKey("calendarSettings")) {
        calenderSettings = {...settingsData['calendarSettings']};
      }
      if (settingsData.containsKey("passcodeSettings")) {
        final passcodeStatus = settingsData["passcodeSettings"]['passcode']
            .toString()
            .toLowerCase();
        isPasscodeOn.value = passcodeStatus == "on";
        print("Passcode setting loaded: ${isPasscodeOn.value}");
      } else {
        isPasscodeOn.value = false;
        // print("No passcode settings found, defaulting to false");
      }
    } else {
      isPasscodeOn.value = false;
      //print("No settings found, setting defaults");
    }

    update();
    updateSettings();
  }

  giveEmailConsent(BuildContext context) async {
    // Check if Google Auth is already present
    var authStatusResponse = await ApiService.get(
      AppUrl.getUser,
      isAuthRequest: true,
      quiet: true,
    );

    locator<UserTracing>().trace("", ScreensTracing.profileScreen.name,
        ScreensTracing.profileScreen.action.emailConsentButton);

    bool isGoogleAuthPresent =
        authStatusResponse.data['isGoogleAuthPresent'] == true;

    bool isEmailPresent = authStatusResponse.data['email'] != null;

    //if email not present, sign up with google first
    if (!isEmailPresent) {
      try {
        isEmailPresent = await AuthService.signupWithGoogle();
        // await authServiceCall.getUserDetails();
        // showBiometricsDialog(context);
      } catch (error) {
        print(error);
        Toasty.showGeneralToast(message: error.toString());
        customLoader.stopLoader();
        return false;
      } finally {
        customLoader.stopLoader();
      }
    }

    if (isEmailPresent) {
      if (!isGoogleAuthPresent) {
        customLoader.stopLoader();
        await commonWidgets.emailshowAlert(
          context,
          title: LocaleKeys.googleEmailConsentTitle.tr,
          body: LocaleKeys.googleEmailConsentBody.tr,
          cancelText: LocaleKeys.cancel.tr,
          continueText: LocaleKeys.continueButton.tr,
          onOKPressed: () async {
            Get.back();
            var response = await ApiService.get(
              AppUrl.googleEmailConsentUrl,
              isAuthRequest: true,
              withoutHeader: true,
            );
            if (response.statusCode == 200) {
              final url = response.data["redirectUrl"].toString();
              if (await canLaunchUrl(Uri.parse(url))) {
                await launchUrl(
                  Uri.parse(url),
                  mode: !Platform.isIOS
                      ? LaunchMode.inAppBrowserView
                      : LaunchMode.externalApplication,
                );
              }
            }
            await refreshUserData();
          },
        );
      } else {
        commonWidgets.showCustomToast(
          context,
          message: LocaleKeys.googleEmailConsentEnabled.tr,
          icon: Icon(Icons.info, color: colors.white),
          iconBackgroundColor: colors.blueColor,
          backgroundColor: colors.utilityToastColor,
          duration: const Duration(seconds: 4),
        );
      }
    }
  }

  giveSMSPermission(BuildContext context) async {
    try {
      final permissionStatus = await Permission.sms.status;
      locator<UserTracing>().trace("", ScreensTracing.profileScreen.name,
          ScreensTracing.profileScreen.action.smsPermissionButton);

      if (permissionStatus.isGranted) {
        await _showSyncAccountDialog(context);
      } else if (permissionStatus.isPermanentlyDenied) {
        // User has permanently denied, show settings dialog
        await commonWidgets.showAlert(
          context,
          title: LocaleKeys.smsPermissionRequired.tr,
          body: LocaleKeys.smsPermissionBody.tr,
          cancelButtonText: LocaleKeys.cancel.tr,
          okButtonText: LocaleKeys.openSettings.tr,
          onOKPressed: () async {
            Get.back();
            await openAppSettings();
          },
        );
        // Refresh permission status after dialog closes (whether user went to settings or not)
        await Future.delayed(const Duration(milliseconds: 300));
        await fetchSmsPermissionStatus();
      } else {
        // Request permission
        final status = await Permission.sms.request();

        if (status.isGranted) {
          await _showSyncAccountDialog(context);
        }
        await fetchSmsPermissionStatus();
      }
    } catch (e) {
      print("Error handling SMS permission: $e");
    }
  }

  Future<void> toggleNotificationPermission() async {
    await openAppSettings();
    await Future.delayed(const Duration(milliseconds: 500));
    await fetchNotificationPermissionStatus();
  }

  Future<void> _showSyncAccountDialog(BuildContext context) async {
    String syncTimeDisplay = smsLastSyncTime.value.isNotEmpty
        ? "${LocaleKeys.lastSynced.tr} :\n${smsLastSyncTime.value.replaceFirst(RegExp(r'^[^:]*: ?'), '')}"
        : "${LocaleKeys.lastSynced.tr} :\n${LocaleKeys.never.tr}";

    await commonWidgets.showAlert(
      context,
      title: syncTimeDisplay,
      cancelButtonText: LocaleKeys.cancel.tr,
      okButtonText: LocaleKeys.syncAccount.tr,
      onOKPressed: () async {
        Get.back();
        try {
          customLoader.showLoader();
          if (Platform.isAndroid) {
            // Start SMS listener if not already listening
            await SMSFetchingServices.startSMSListener();

            commonWidgets.showCustomToast(
              context,
              message: LocaleKeys.accountSyncInProgress.tr,
              icon: Icon(Icons.info, color: colors.white),
              iconBackgroundColor: colors.blueColor,
              backgroundColor: colors.utilityToastColor,
              duration: const Duration(seconds: 4),
            );
            await SMSFetchingServices.fetchSms();
          }

          // Refresh user data to get latest sync times
          await refreshUserData();
          update();
        } catch (e) {
          print("Error syncing SMS: $e");
          commonWidgets.showCustomToast(
            context,
            message: "Error syncing SMS. Please try again.",
            icon: Icon(Icons.error, color: colors.white),
            iconBackgroundColor: Colors.red,
            backgroundColor: colors.errorMessageColor,
            duration: const Duration(seconds: 3),
          );
        } finally {
          customLoader.stopLoader();
        }
      },
    );
  }

  showDeleteAccountDialog(BuildContext context) async {
    deleteAccountReasonController.clear();

    locator<UserTracing>().trace("", ScreensTracing.profileScreen.name,
        ScreensTracing.profileScreen.action.requestToDeleteAccountButton);

    await Get.dialog(
      commonWidgets.deleteAccountDialog(
        reasonController: deleteAccountReasonController,
        isSubmitting: isDeleteAccountSubmitting.value,
        onCancel: () {
          FocusScope.of(context).unfocus();
          Get.back();
        },
        onDelete: () async {
          if (isDeleteAccountSubmitting.value) return;

          final reason = deleteAccountReasonController.text.trim();

          FocusScope.of(context).unfocus();
          isDeleteAccountSubmitting.value = true;

          try {
            final success = await _submitDeleteAccountRequest(reason, context);

            isDeleteAccountSubmitting.value = false;

            if (success) {
              deleteAccountReasonController.clear();
              Get.back();
            } else {
              commonWidgets.showCustomToast(
                context,
                message: "Failed to submit delete account request",
                icon: Icon(Icons.close, color: colors.white),
                iconBackgroundColor: colors.redColor,
                backgroundColor: colors.errorMessageColor,
                duration: const Duration(seconds: 4),
              );
            }
          } catch (e) {
            //print("Delete account dialog error: $e");
            isDeleteAccountSubmitting.value = false;
            commonWidgets.showCustomToast(
              context,
              message:
                  "Failed to submit delete account request: ${e.toString()}",
              icon: const Icon(Icons.error, color: Colors.white),
              iconBackgroundColor: Colors.red,
              backgroundColor: const Color(0xFFECFFEA),
              duration: const Duration(seconds: 4),
            );
          }
        },
      ),
      barrierDismissible: false,
    );
  }

  Future<bool> _submitDeleteAccountRequest(
      String reason, BuildContext context) async {
    try {
      final originalQuery = helpController.queryController.text;
      final originalProductType = helpController.selectedProductType.value;
      helpController.queryController.text = reason;
      helpController.selectedProductType.value = "DeleteAccount";

      await helpController.submitHelpAndSupport(context: context);
      helpController.queryController.text = originalQuery;
      helpController.selectedProductType.value = originalProductType;

      return true;
    } catch (e) {
      debugPrint("Error submitting delete account request: $e");
      return false;
    }
  }

  showDeleteAllDialog(BuildContext context) async {
    locator<UserTracing>().trace("", ScreensTracing.profileScreen.name,
        ScreensTracing.profileScreen.action.deleteAllDataButton);
    await commonWidgets.deleteshowAlert(context,
        title: "deleteAllData".tr,
        body: "deleteDescription".tr, onOKPressed: () async {
      //delete account req
      bool isReqSubmitted = await AuthService.deleteAllData();
      if (isReqSubmitted) {
        commonWidgets.showCustomToast(
          context,
          message: "Data deleted successfully",
          icon: Icon(Icons.info, color: colors.white),
          iconBackgroundColor: colors.blueColor,
          backgroundColor: colors.utilityToastColor,
          duration: const Duration(seconds: 4),
        );
        // Toasty.showGeneralToast(message: 'Data deleted successfully');
        // Reset locale to English before clearing storage
        Get.updateLocale(const Locale('en', 'US'));
        await await clearBoxData();
        Get.deleteAll();
        Get.delete<AccountingDashboardController>(force: true);
        Get.delete<AddEntriesController>(force: true);
        Get.delete<ProfileController>(force: true);
        Get.delete<SettingsController>(force: true);
        Get.delete<AccountingController>(force: true);
        Get.delete<TradingController>(force: true);
        Get.delete<ChatBotController>(force: true);
        Get.delete<UtilityController>(force: true);
        Get.delete<LoanController>(force: true);
        Get.delete<NewTransactionController>(force: true);
        Get.delete<StatsController>(force: true);
        FatMoneyBinding.initBindings();
        locator<UserTracing>().trace(
            "", ScreensTracing.loginScreen, "Delete All Data Button Tapped");
        Get.offAll(() => AuthView(
              isLogin: true,
            ));
      } else {
        commonWidgets.showCustomToast(
          Get.context!,
          message: "Something went wrong! please try again later",
          icon: const Icon(Icons.error, color: Colors.white),
          iconBackgroundColor: Colors.red,
          backgroundColor: const Color(0xFFECFFEA),
          duration: const Duration(seconds: 4),
        );
        // Toasty.showGeneralToast(
        //   message: 'Something went wrong! please try again later',
        // );
      }
    });
  }

  signOutUser(BuildContext context) async {
    locator<UserTracing>().trace("", ScreensTracing.profileScreen.name,
        ScreensTracing.profileScreen.action.signOutButton);
    await commonWidgets.showAlert(context,
        title: "signOut".tr,
        body: "signOutDescription".tr, onOKPressed: () async {
      //delete account req
      // Reset locale to English before clearing storage
      Get.updateLocale(const Locale('en', 'US'));
      await await clearBoxData();
      Get.deleteAll(force: true);
      Get.delete<AccountingDashboardController>(force: true);
      Get.delete<NewTransactionController>(force: true);
      Get.delete<StatsController>(force: true);
      Get.delete<AccountingController>(force: true);
      Get.delete<LoanController>(force: true);
      Get.delete<UtilityController>(force: true);
      Get.delete<ChatBotController>(force: true);
      Get.delete<TradingController>(force: true);
      Get.delete<ProfileController>(force: true);
      Get.delete<SettingsController>(force: true);
      FatMoneyBinding.initBindings();
      locator<UserTracing>()
          .trace("", ScreensTracing.loginScreen, "Sign Out Button Tapped");
      Get.offAll(() => AuthView(
            isLogin: true,
          ));
    });
  }

  Future<AttachmentCredentialsModel> getSecureStorageToken(
      {required String storageId, required String fileName}) async {
    try {
      String url =
          'tenant/$appTenantId/file/credentials?filename=$fileName&storageId=$storageId';
      var response = await ApiService.get(url, quiet: true);
      if (response.statusCode == 200) {
        // final jsonResponse = jsonDecode(response.data);
        AttachmentCredentialsModel creds =
            AttachmentCredentialsModel.fromJson(response.data);
        return creds;
      } else {
        throw Exception(response.statusMessage);
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  getPrivacyPolicies(
      {bool isBottomSheet = false, BuildContext? context}) async {
    final data = await SettingsAPI.getPrivacyPolicy();
    print("privacyPolicy>>>>>> $privacyPolicy");

    if (data != null) {
      privacyPolicy = data['sections'][0]["content"];

      // Parse the HTML content to extract the title (assuming the title is in <h2>)
// Parse the HTML content to extract the title (assuming the title is in <h2>)
      var document = html.parse(privacyPolicy);
      String title = document.querySelector('h2')?.text ??
          'Privacy Policy'; // Extract text from <h2>

// Remove the <h2> tag from the HTML
      document.querySelector('h2')?.remove();
// Get the updated HTML with inline styles
      privacyPolicy = document.body?.innerHtml ?? privacyPolicy;

      // Extract text from <h2>

      if (isBottomSheet) {
        final ScrollController scrollController = ScrollController();
        await showModalBottomSheet(
          context: context!,
          isScrollControlled: true,
          backgroundColor: colors.whitebgColor,
          barrierColor: Colors.black.withOpacity(0.25),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(10.r),
              topLeft: Radius.circular(10.r),
            ),
          ),
          builder: (context) => Container(
            height: Get.height * 0.8,
            padding: EdgeInsets.symmetric(
              horizontal: Get.width * commonSize.paddingWidth,
              vertical: 16.h,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: colors.iconDarkColor,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Get.back();
                      },
                      child: Icon(
                        Icons.close,
                        color: colors.iconDarkColor,
                        size: 30.0.sp,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Divider(color: colors.dividerColour, thickness: 1.2),
                SizedBox(height: 10.h),

                // Scrollable content with scrollbar - modified to match TncWidget
                Expanded(
                  child: ScrollbarTheme(
                    data: ScrollbarThemeData(
                      thumbColor:
                          WidgetStateProperty.all(colors.ScaffoldGradient1),
                      thickness: WidgetStateProperty.all(4),
                      radius: Radius.circular(20),
                      mainAxisMargin: 10,
                      minThumbLength: 40,
                      crossAxisMargin: -15,
                    ),
                    child: Scrollbar(
                      controller: scrollController,
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        controller: scrollController,
                        child: HtmlWidget(
                          privacyPolicy,
                          onTapUrl: (url) async {
                            final uri = Uri.parse(url.trim());
                            try {
                              if (await canLaunchUrl(uri)) {
                                await launchUrl(uri,
                                    mode: LaunchMode.externalApplication);
                              } else {
                                final fallback = uri.scheme.isEmpty
                                    ? Uri.parse('https://$url')
                                    : uri;
                                if (await canLaunchUrl(fallback)) {
                                  await launchUrl(fallback,
                                      mode: LaunchMode.externalApplication);
                                } else {
                                  debugPrint('Could not launch $url');
                                }
                              }
                            } catch (e) {
                              debugPrint('Error launching URL: $e');
                            }
                            return true;
                          },
                          textStyle: TextStyle(
                            color: colors.privacyColor,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
                          ),
                          customStylesBuilder: (element) {
                            if (element.localName == 'a') {
                              return {
                                'color': AppTheme.isLightTheme.value
                                    ? '#1976D2'
                                    : '#2196F3',
                                'text-decoration': 'underline',
                              };
                            }
                            return null;
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        locator<UserTracing>().trace("", ScreensTracing.privacyPolicyScreen,
            ScreensTracing.profileScreen.action.privacyPolicyButton);
        Get.to(() => PrivacyPolicyView(
              heading: title,
              htmlContent: privacyPolicy,
            ));
      }
    }
  }

  getTerms({bool isBottomSheet = false, BuildContext? context}) async {
    final data = await SettingsAPI.getTermsAndCondition();
    if (data != null) {
      terms = data['sections'][0]["content"];

      // Extract and remove <h2> title
      var document = html.parse(terms);
      String title = document.querySelector('h2')?.text ?? 'Terms & Conditions';
      document.querySelector('h2')?.remove();
      terms = document.body?.innerHtml ?? terms;

      if (isBottomSheet) {
        final ScrollController scrollController = ScrollController();
        await showModalBottomSheet(
          context: context!,
          isScrollControlled: true,
          backgroundColor: colors.whitebgColor,
          barrierColor: Colors.black.withOpacity(0.25),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(10.r),
              topLeft: Radius.circular(10.r),
            ),
          ),
          builder: (context) => Container(
            height: Get.height * 0.8,
            padding: EdgeInsets.symmetric(
                horizontal: Get.width * commonSize.paddingWidth),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(10.r),
                topLeft: Radius.circular(10.r),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: colors.iconDarkColor,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Get.back();
                      },
                      child: Icon(
                        Icons.close,
                        color: colors.iconDarkColor,
                        size: 30.0.sp,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Divider(
                  color: colors.dividerColour,
                  thickness: 1.2,
                ),
                SizedBox(height: 10.h),
                Expanded(
                  child: ScrollbarTheme(
                    data: ScrollbarThemeData(
                      thumbColor:
                          WidgetStateProperty.all(colors.ScaffoldGradient1),
                      thickness: WidgetStateProperty.all(4),
                      radius: Radius.circular(20),
                      mainAxisMargin: 10,
                      minThumbLength: 40,
                      crossAxisMargin: -15,
                    ),
                    child: Scrollbar(
                      controller: scrollController,
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        controller: scrollController,
                        child: HtmlWidget(
                          terms,
                          onTapUrl: (url) async {
                            final uri = Uri.parse(url.trim());
                            try {
                              if (await canLaunchUrl(uri)) {
                                await launchUrl(uri,
                                    mode: LaunchMode.externalApplication);
                              } else {
                                final fallback = uri.scheme.isEmpty
                                    ? Uri.parse('https://$url')
                                    : uri;
                                if (await canLaunchUrl(fallback)) {
                                  await launchUrl(fallback,
                                      mode: LaunchMode.externalApplication);
                                } else {
                                  debugPrint('Could not launch $url');
                                }
                              }
                            } catch (e) {
                              debugPrint('Error launching URL: $e');
                            }
                            return true;
                          },
                          textStyle: TextStyle(
                            color: colors.privacyColor,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
                          ),
                          customStylesBuilder: (element) {
                            if (element.localName == 'a') {
                              return {
                                'color': AppTheme.isLightTheme.value
                                    ? '#1976D2'
                                    : '#2196F3',
                                'text-decoration': 'underline',
                              };
                            }
                            return null;
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        );
      } else {
        locator<UserTracing>().trace("", ScreensTracing.tncScreen,
            ScreensTracing.profileScreen.action.tncButton);
        Get.to(() => TermsAndConditionView(
              heading: title,
              htmlContent: terms,
            ));
      }
    }
  }

  getAboutTFMs() async {
    final data = await SettingsAPI.getAboutFTM();
    print("hsdfjshdfgjdfhj $privacyPolicy");
    if (data != null) {
      var rawHtml = data['sections'][0]["content"];
      // Parse heading
      var document = htmlParser.parse(rawHtml);
      var heading = document.querySelector('h1, h2, h3, h4, h5, h6');
      aboutTFMHeading = heading?.text ?? 'About';
      print("Extracted heading: $aboutTFMHeading");
      // Remove heading tag from the HTML content
      heading?.remove(); // Removes the heading node
      aboutTFM = document.body?.innerHtml ?? '';
      print("Cleaned HTML (without heading): $aboutTFM");
      update();
      locator<UserTracing>().trace(
          "",
          ScreensTracing.aboutTfmScreen,
          ScreensTracing
              .profileScreen.action.aboutUsButton); // Notify GetBuilder
      Get.to(() => const AboutTFMView());
    } else {
      print("No data received");
    }
  }

  setPasscode() async {
    final data = {"passcode": passcode.text};
    final isSetPasscode = await AuthService.setPasscode(data: data);
    if (isSetPasscode) {
      passcode.text = "";
      newPasscode.text = "";
      confirmPasscode.text = "";
      if (!isPasscodeOn.value) {
        isPasscodeOn.value = true;
        await updatePasscodeSettings();
      }
      Get.back(result: true);
    }
  }

  changePasscode() async {
    try {
      final oldPin = passcode.text.trim();
      final newPin = newPasscode.text.trim();

      if (oldPin.isEmpty || newPin.isEmpty) {
        err.value = "pleaseFillAllFields".tr;
        commonWidgets.showCustomToast(
          Get.context!,
          message: err.value,
          icon: const Icon(Icons.close, color: Colors.white),
          iconBackgroundColor: colors.redColor,
          backgroundColor: colors.errorMessageColor,
          duration: const Duration(seconds: 3),
        );
        return;
      }

      if (oldPin.length != 4 || newPin.length != 4) {
        err.value = "passcodeMustBe4Digits".tr;
        commonWidgets.showCustomToast(
          Get.context!,
          message: err.value,
          icon: const Icon(Icons.close, color: Colors.white),
          iconBackgroundColor: colors.redColor,
          backgroundColor: colors.errorMessageColor,
          duration: const Duration(seconds: 3),
        );
        return;
      }

      if (oldPin == newPin) {
        err.value = "newPasscodeSameAsOld".tr;
        commonWidgets.showCustomToast(
          Get.context!,
          message: err.value,
          icon: const Icon(Icons.close, color: Colors.white),
          iconBackgroundColor: colors.redColor,
          backgroundColor: colors.errorMessageColor,
          duration: const Duration(seconds: 3),
        );
        return;
      }

      customLoader.showLoader();

      final success = await AuthService.changePasscode(
        oldPasscode: oldPin,
        newPasscode: newPin,
      );

      customLoader.stopLoader();

      if (success) {
        passcode.clear();
        newPasscode.clear();
        if (!isPasscodeOn.value) {
          await updatePasscodeSettings();
        }
        Get.back();
        Get.back();
        commonWidgets.showCustomToast(
          Get.context!,
          message: "passcodeChangedSuccessfully".tr,
          icon: Icon(Icons.check, color: colors.white),
          iconBackgroundColor: colors.greenFont,
          backgroundColor: colors.white,
          duration: const Duration(seconds: 4),
        );
      } else {
        commonWidgets.showCustomToast(
          Get.context!,
          message: "incorrectOldPasscode".tr,
          icon: const Icon(Icons.error, color: Colors.white),
          iconBackgroundColor: colors.redColor,
          backgroundColor: colors.errorMessageColor,
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      customLoader.stopLoader();
      final message = e.toString();
      commonWidgets.showCustomToast(
        Get.context!,
        message: message,
        icon: const Icon(Icons.error, color: Colors.white),
        iconBackgroundColor: colors.redColor,
        backgroundColor: colors.errorMessageColor,
        duration: const Duration(seconds: 4),
      );
    } finally {
      update();
    }
  }

  updatePasscodeSettings() async {
    try {
      customLoader.showLoader();

      final jsonMapData = {
        ...settingsData,
        "passcodeSettings": {
          "passcode": isPasscodeOn.value ? "on" : "off",
        }
      };

      final payLoad = {
        "data": {"settings": jsonMapData}
      };
      final data = await AuthService.updateUser(data: payLoad);

      if (data) {
        await AuthService.getUserDetails();
        final savedSettings = box.read(PrefsKey.settings);

        if (savedSettings != null) {
          settingsData.value = {
            ...savedSettings,
          };
          if (settingsData.containsKey("passcodeSettings")) {
            final passcodeStatus = settingsData["passcodeSettings"]['passcode']
                .toString()
                .toLowerCase();
            isPasscodeOn.value = passcodeStatus == "on";
          }
          // print("Settings updated successfully: ${settingsData.value}");
          // print("Passcode status: ${isPasscodeOn.value}");
        }

        customLoader.stopLoader();
        update();
        return true;
      } else {
        customLoader.stopLoader();
        return false;
      }
    } catch (e) {
      // print("Error updating passcode settings: $e");
      customLoader.stopLoader();
      return false;
    }
  }

  // getFAQss() async {
  //   faqs = null;
  //   final data = await SettingsAPI.getFAQs();

  //   if (data != null) {
  //     faqs = data["rows"];

  //     // ✅ Print each FAQ title
  //     for (var faq in faqs) {
  //       final title = faq['content']?['title'] ?? 'No title';
  //       print("FAQ Title: $title");
  //     }

  //     Get.to(() => const FaqsView());
  //   }
  // }

  Future<bool> verifyPin(BuildContext context) async {
    final data = {"passcode": passcode.text};
    final isSuccess = await AuthService.verifyPasscode(data: data);

    if (!isSuccess) {
      err.value = "Sorry, we don't recognize your credentials";

      commonWidgets.showCustomToast(
        context,
        message: err.value,
        icon: Icon(Icons.close, color: colors.white),
        iconBackgroundColor: colors.redColor,
        backgroundColor: colors.errorMessageColor,
        duration: const Duration(seconds: 4),
      );
    } else {
      err.value = "";
    }

    return isSuccess;
  }

  /// Updates a single user field (like firstName, lastName, email)
  Future<bool> updateField(String field, String value) async {
    if (value.trim().isEmpty) return false;

    bool success = await AuthService.updateUser(data: {
      "data": {field: value}
    });

    if (success) {
      getUserProfileInfo();
      update();
      isEditingFirstName.value = false;
      isEditingLastName.value = false;
      isEditingEmail.value = false;
      commonWidgets.showCustomToast(
        Get.context!,
        message: LocaleKeys.updatedSuccessfully.tr,
        icon: Icon(Icons.check, color: colors.white),
        iconBackgroundColor: colors.greenFont,
        backgroundColor: colors.white,
        duration: const Duration(seconds: 4),
      );
      return true;
    } else {
      commonWidgets.showCustomToast(
        Get.context!,
        message: LocaleKeys.updateFailed.tr,
        icon: Icon(Icons.error_outline, color: colors.white),
        iconBackgroundColor: Colors.red,
        backgroundColor: colors.utilityToastColor,
        duration: const Duration(seconds: 4),
      );
      return false;
    }
  }

  /// Updates multiple user fields at once (like firstName AND lastName together)
  Future<bool> updateUser(Map<String, String> updates) async {
    bool success = await AuthService.updateUser(data: {"data": updates});

    if (success) {
      getUserProfileInfo();
      update();
      commonWidgets.showCustomToast(
        Get.context!,
        message: LocaleKeys.profileUpdatedSuccessfully.tr,
        icon: Icon(Icons.check, color: colors.white),
        iconBackgroundColor: colors.greenFont,
        backgroundColor: colors.white,
        duration: const Duration(seconds: 4),
      );
      return true;
    } else {
      commonWidgets.showCustomToast(
        Get.context!,
        message: LocaleKeys.profileUpdateFailed.tr,
        icon: Icon(Icons.error_outline, color: colors.white),
        iconBackgroundColor: Colors.red,
        backgroundColor: colors.utilityToastColor,
        duration: const Duration(seconds: 4),
      );
      return false;
    }
  }

  bool isPasscodeEnabled() {
    final settings = box.read(PrefsKey.settings);
    if (settings != null && settings.containsKey("passcodeSettings")) {
      final passcodeStatus =
          settings["passcodeSettings"]['passcode'].toString().toLowerCase();
      bool enabled = passcodeStatus == "on";
      // print("Checking passcode enabled: $enabled");
      return enabled;
    }
    // print("No passcode settings found, returning false");
    return false;
  }

  Future<void> loadReferrals() async {
    referralLoading.value = true;
    errorMessage.value = null;
    try {
      final rows = await CommonService.getMyReferrals();
      referrals.value = rows;
    } catch (e) {
      final errorMsg = 'Error: ${e.toString()}';
      errorMessage.value = errorMsg;
      referrals.clear();
      commonWidgets.showCustomToast(
        Get.context!,
        message: errorMsg,
        icon: const Icon(Icons.error, color: Colors.white),
        iconBackgroundColor: Colors.red,
        backgroundColor: Colors.red.shade100,
        duration: const Duration(seconds: 4),
      );
    } finally {
      referralLoading.value = false;
    }
  }
}
