import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:skeletons/skeletons.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:thefatmoney/app/data/services/auth_service.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/accounting_dash_board_controller.dart';
import 'package:thefatmoney/app/modules/accounting/views/transactions/add_entries_view.dart';
import 'package:thefatmoney/app/utils/common_widgets/loader.dart';
import 'package:thefatmoney/app/utils/constant/toasts.dart';
import 'package:thefatmoney/di/di.dart';
import 'package:thefatmoney/generated/locales.g.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/network/api_service.dart';
import '../../../../core/network/app_url.dart';
import '../../../../data/models/wallet/categories_model.dart';
import '../../../../data/services/sms_service/sms_service.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../controllers/accounting_controller.dart';
import 'sub_account_group.dart';

class AddSubAccountView extends StatefulWidget {
  final String? accountType;
  const AddSubAccountView({
    super.key,
    this.accountType,
  });

  @override
  State<AddSubAccountView> createState() => _AddSubAccountViewState();
}

class _AddSubAccountViewState extends State<AddSubAccountView>
    with WidgetsBindingObserver {
  final accountingController = Get.find<AccountingController>();
  AccountingDashboardController controller =
      Get.find<AccountingDashboardController>();

  bool _waitingForGoogleAuth = false;
  String? _pendingSubAccount;
  bool isSaveEnabled = false;
  bool _hasShownSyncPopup = false;
  final RxBool isSaving = false.obs;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    final arguments = Get.arguments;
    // Check if arguments are passed and set parent category
    if (arguments == null || arguments['preserveData'] != true) {
      controller.parentAccountCategoryName.clear();
      controller.subAccountCategoryController.clear();
      controller.descriptionController.clear();
      controller.reconfirmdescriptionController.clear();
      controller.customBankNameController.clear();
    }
    if (arguments != null && arguments['parentCategory'] != null) {
      String parentCategory = arguments['parentCategory'];

      // Translate the parent category name to the selected language
      String translatedCategory = parentCategory;
      if (parentCategory.toLowerCase() == "bank") {
        translatedCategory = LocaleKeys.bank.tr;
      } else if (parentCategory.toLowerCase() == "credit cards" ||
          parentCategory.toLowerCase() == "creditcards") {
        translatedCategory = LocaleKeys.creditCards.tr;
      } else {
        translatedCategory = parentCategory.tr;
      }

      controller.parentAccountCategoryName.text = translatedCategory;
      print(
          "📋 Group value set from arguments (translated): ${controller.parentAccountCategoryName.text}");

      // Set the required fields for API call
      if (arguments['parentCategoryId'] != null) {
        controller.parentCategoryId.value = arguments['parentCategoryId'];
      }
      if (arguments['parentIdentifier'] != null) {
        controller.parentIdentifier.value = arguments['parentIdentifier'];
      }
      if (arguments['categoryType'] != null) {
        controller.selectedCategoryType.value = arguments['categoryType'];
      }
      controller.groupController.text = getGroupName(translatedCategory);
      print("📋 Group controller text: ${controller.groupController.text}");
    }

    // Add listeners
    controller.parentAccountCategoryName.addListener(handleSaveButton);
    controller.subAccountCategoryController.addListener(handleSaveButton);
    controller.descriptionController.addListener(handleSaveButton);
    controller.reconfirmdescriptionController.addListener(handleSaveButton);
    controller.customBankNameController.addListener(handleSaveButton);

    // if (accountingController.bankList.isEmpty) {
    accountingController.loadBankList();
    // }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      handleSaveButton();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    // Remove listeners to prevent calling setState after dispose
    controller.parentAccountCategoryName.removeListener(handleSaveButton);
    controller.subAccountCategoryController.removeListener(handleSaveButton);
    controller.descriptionController.removeListener(handleSaveButton);
    controller.reconfirmdescriptionController.removeListener(handleSaveButton);
    controller.customBankNameController.removeListener(handleSaveButton);

    controller.parentAccountCategoryName.clear();
    controller.subAccountCategoryController.clear();
    controller.descriptionController.clear();
    controller.reconfirmdescriptionController.clear();
    controller.customBankNameController.clear();

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.resumed && _waitingForGoogleAuth) {
      debugPrint("App resumed after Google auth");

      _waitingForGoogleAuth = false;

      if (_pendingSubAccount != null) {
        //  Check Google Auth status
        var authStatusResponse = await ApiService.get(
          AppUrl.getUser,
          isAuthRequest: true,
          quiet: true,
        );

        bool isGoogleAuthPresent =
            authStatusResponse.data['isGoogleAuthPresent'] == true;

        debugPrint(" isGoogleAuthPresent after consent: $isGoogleAuthPresent");

        // Show sync popup only once after returning from Google consent
        if (isGoogleAuthPresent && !_hasShownSyncPopup) {
          _hasShownSyncPopup = true; // Mark as shown
          await _showSyncPopupWithAutoClose();
        }

        // Show success toast after handling sync
        _showSuccessAndNavigate(_pendingSubAccount!);
        _pendingSubAccount = null;
      }
    }
  }

  void handleSaveButton() {
    if (!mounted) return;
    bool hasParentName = controller.parentAccountCategoryName.text.isNotEmpty;
    bool hasSubAccount =
        controller.subAccountCategoryController.text.isNotEmpty;
    bool requiresAccountNum =
        requiresAccountNumber(controller.parentAccountCategoryName.text);

    //// Only check if Other is selected & custom bank name is required
    bool isOtherSelected =
        controller.subAccountCategoryController.text == "Other";
    bool hasCustomBankName =
        controller.customBankNameController.text.trim().isNotEmpty;
    bool isCustomBankNameValid = !isOtherSelected || hasCustomBankName;

    // Only check if fields are filled, not if they are valid
    bool isAccountNumberFilled = !requiresAccountNum ||
        (controller.descriptionController.text.isNotEmpty &&
            controller.reconfirmdescriptionController.text.isNotEmpty);

    bool isSubAccountValid = !hasParentName || hasSubAccount;

    bool newSaveEnabled = !isSaving.value &&
        hasParentName &&
        isSubAccountValid &&
        isAccountNumberFilled &&
        isCustomBankNameValid;

    bool newButtonDisabled = !newSaveEnabled || isSaving.value;

    if (mounted) {
      setState(() {
        isSaveEnabled = newSaveEnabled;
        controller.isButtonDisabled.value = newButtonDisabled;
      });
    }
  }

  // Helper method to show toast with proper iOS positioning
  Future<void> _showToast({
    required String message,
    required Icon icon,
    required Color iconBackgroundColor,
    required Color backgroundColor,
    Duration duration = const Duration(seconds: 4),
  }) async {
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    Get.focusScope?.unfocus();

    // Wait for keyboard to dismiss and context to be ready
    await Future.delayed(const Duration(milliseconds: 400));

    if (!mounted || !context.mounted) {
      //debugPrint("❌ Context not mounted, skipping toast");
      return;
    }

    try {
      commonWidgets.showCustomToast(
        context,
        message: message,
        icon: icon,
        iconBackgroundColor: iconBackgroundColor,
        backgroundColor: backgroundColor,
        duration: duration,
      );
    } catch (e) {
      debugPrint("❌ Error showing toast: $e");
    }
  }

  Future<void> onTabSave() async {
    if (isSaving.value) return; // prevent multiple taps
    isSaving.value = true;
    controller.isButtonDisabled.value = true;
    customLoader.showLoader();

    try {
      // Step 1: Force keyboard to close before validation
      final currentFocus = FocusScope.of(context);
      if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
        currentFocus.focusedChild!.unfocus();
      }
      FocusScope.of(context).unfocus();
      controller.parentAccountCategoryName.clearComposing();
      controller.subAccountCategoryController.clearComposing();
      controller.descriptionController.clearComposing();
      controller.reconfirmdescriptionController.clearComposing();
      controller.customBankNameController.clearComposing();

      SystemChannels.textInput.invokeMethod('TextInput.hide');
      await Future.delayed(const Duration(milliseconds: 400));
      FocusManager.instance.primaryFocus?.unfocus();

      // Step 2: Validation logic
      String parentCategory = controller.parentAccountCategoryName.text;
      String accountLabel = getAccountNumberLabel(parentCategory);

      // NEW: Validate custom bank name when "Other" is selected
      if (controller.subAccountCategoryController.text == "Other" &&
          controller.customBankNameController.text.trim().isEmpty) {
        customLoader.stopLoader();
        isSaving.value = false;
        controller.isButtonDisabled.value = false;
        _showToast(
          message:
              "${LocaleKeys.pleaseEnter.tr} ${getOtherFieldLabel(controller.parentAccountCategoryName.text)}.",
          icon: Icon(Icons.close, color: colors.white),
          iconBackgroundColor: colors.redColor,
          backgroundColor: colors.errorMessageColor,
          duration: const Duration(seconds: 4),
        );
        return;
      }

      bool accountNumberFilled =
          controller.descriptionController.text.isNotEmpty;
      bool confirmAccountNumberFilled =
          controller.reconfirmdescriptionController.text.isNotEmpty;

      if ((accountNumberFilled && !confirmAccountNumberFilled) ||
          (!accountNumberFilled && confirmAccountNumberFilled)) {
        customLoader.stopLoader();
        isSaving.value = false;
        controller.isButtonDisabled.value = false;
        _showToast(
          message:
              "${LocaleKeys.pleaseFillBoth.tr} $accountLabel ${LocaleKeys.and.tr} ${LocaleKeys.confirm.tr} $accountLabel.",
          icon: Icon(Icons.close, color: colors.white),
          iconBackgroundColor: colors.redColor,
          backgroundColor: colors.errorMessageColor,
          duration: const Duration(seconds: 4),
        );
        return;
      }

      // Checking if both fields are filled but don't match
      if (accountNumberFilled &&
          confirmAccountNumberFilled &&
          controller.descriptionController.text !=
              controller.reconfirmdescriptionController.text) {
        customLoader.stopLoader();
        isSaving.value = false;
        controller.isButtonDisabled.value = false;
        // Clear the reconfirm field so user can re-enter
        controller.reconfirmdescriptionController.clear();
        _showToast(
          message: "$accountLabel ${LocaleKeys.doNotMatch.tr}",
          icon: Icon(Icons.close, color: colors.white),
          iconBackgroundColor: colors.redColor,
          backgroundColor: colors.errorMessageColor,
          duration: const Duration(seconds: 2),
        );
        handleSaveButton();
        return;
      }

      if (accountNumberFilled &&
          (controller.descriptionController.text.length < 4 ||
              controller.descriptionController.text.length > 20)) {
        customLoader.stopLoader();
        isSaving.value = false;
        controller.isButtonDisabled.value = false;
        _showToast(
          message: "$accountLabel ${LocaleKeys.accountLabelDigitValidation.tr}",
          icon: Icon(Icons.close, color: colors.white),
          iconBackgroundColor: colors.redColor,
          backgroundColor: colors.errorMessageColor,
          duration: const Duration(seconds: 4),
        );
        handleSaveButton();
        return;
      }

      // Step 3: Final keyboard dismissal BEFORE saving
      FocusScope.of(context).unfocus();
      FocusManager.instance.primaryFocus?.unfocus();
      SystemChannels.textInput.invokeMethod('TextInput.hide');

      // Step 4: Proceed with saving logic
      String subAccount = controller.groupController.text;
      CategoryRow? category = accountingController.subAccountsCategories
          .firstWhereOrNull((ac) =>
              ac.displayName!.toString().toLowerCase() ==
              subAccount.toLowerCase());

      if (category == null) {
        List<DateTime> dates =
            await accountingController.getSelectedGroupWiseDate();
        bool isAdded = await controller.addSubCategory(
            dates, accountingController.selectedGroup.value,
            customBankName:
                controller.subAccountCategoryController.text == "Other"
                    ? controller.customBankNameController.text.trim()
                    : null,
            accountingController: accountingController);

        if (isAdded) {
          // 1. Check Google Auth status first
          var authStatusResponse = await ApiService.get(
            AppUrl.getUser,
            isAuthRequest: true,
            quiet: true,
          );

          if (!Platform.isAndroid) {
            bool isGoogleAuthPresent =
                authStatusResponse.data['isGoogleAuthPresent'] == true;
            bool isEmailPresent = authStatusResponse.data['email'] != null;

            if (isGoogleAuthPresent) {
              _showSuccessAndNavigate(subAccount);
              return;
            }

            // 2. If not given, show consent popup
            bool userConsent = await commonWidgets.emailshowAlert(
              context,
              title: "Google email consent",
              body:
                  "To securely link your bank or credit card, we need your permission to access your email via Google. You'll be redirected to Google to grant access.",
            );

            if (!userConsent) {
              // User cancelled consent popup
              _showSuccessAndNavigate(subAccount);
              return;
            }

            // 3. If user continues, check email
            if (!isEmailPresent) {
              try {
                customLoader.showLoader();
                await AuthService.signupWithGoogle();
                // customLoader.stopLoader();

                // After signup, refresh auth status
                authStatusResponse = await ApiService.get(
                  AppUrl.getUser,
                  isAuthRequest: true,
                  quiet: true,
                );
                isGoogleAuthPresent =
                    authStatusResponse.data['isGoogleAuthPresent'] == true;
                isEmailPresent = authStatusResponse.data['email'] != null;
              } catch (error) {
                print(error);
                Toasty.showGeneralToast(message: "${error.toString()}");
                customLoader.stopLoader();
                _showSuccessAndNavigate(subAccount);
                return;
              }
            }

            // 4. If email is now present, proceed to consent
            if (isEmailPresent) {
              SMSFetchingServices.init(context);
              var response = await ApiService.get(
                AppUrl.googleEmailConsentUrl,
                isAuthRequest: true,
                withoutHeader: true,
              );

              if (response.statusCode == 200) {
                final url = response.data["redirectUrl"].toString();
                if (await canLaunchUrl(Uri.parse(url))) {
                  _waitingForGoogleAuth = true;
                  _pendingSubAccount = subAccount;
                  if (Platform.isIOS) {
                    customLoader.showLoader();
                  }
                  await launchUrl(
                    Uri.parse(url),
                    mode: !Platform.isIOS
                        ? LaunchMode.inAppBrowserView
                        : LaunchMode.externalApplication,
                  );
                  return;
                }
              }
            }
            _showSuccessAndNavigate(subAccount);
          } else {
            _showSuccessAndNavigate(subAccount);
          }
        } else {
          customLoader.stopLoader();
          controller.isButtonDisabled.value = false;
          _showToast(
            message: LocaleKeys.accountAlreadyExists.tr,
            icon: Icon(Icons.close, color: colors.white),
            iconBackgroundColor: colors.redColor,
            backgroundColor: colors.errorMessageColor,
            duration: const Duration(seconds: 4),
          );
        }
      } else {
        customLoader.stopLoader();
        controller.isButtonDisabled.value = false;
        _showToast(
          message: LocaleKeys.accountAlreadyExists.tr,
          icon: Icon(Icons.close, color: colors.white),
          iconBackgroundColor: colors.redColor,
          backgroundColor: colors.errorMessageColor,
          duration: const Duration(seconds: 4),
        );
      }
    } finally {
      // ✅ This always runs, even if you returned early above
      isSaving.value = false;
      handleSaveButton();
    }
  }

  // New method to show sync popup with auto-close
  Future<void> _showSyncPopupWithAutoClose() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          // title: Text(
          //   "Syncing Your Account",
          //   style: TextStyle(
          //     fontSize: 18.sp,
          //     fontWeight: FontWeight.bold,
          //   ),
          // ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                color: colors.mediumBlue,
              ),
              SizedBox(height: 16.h),
              Text(
                LocaleKeys.accountSyncInProgress.tr,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14.sp),
              ),
            ],
          ),
        );
      },
    );

    // Auto-close the popup after 2 seconds
    await Future.delayed(const Duration(seconds: 2));

    if (mounted && Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  void _showSuccessAndNavigate(String subAccount) async {
    try {
      await accountingController.getCategories(quiet: true);

      if (!mounted) {
        return;
      }
      final currentLocale = Get.locale;
      debugPrint("🌍 Current locale: $currentLocale");

      if (Platform.isAndroid) {
        // Small delay to ensure locale context is fully loaded
        await Future.delayed(const Duration(milliseconds: 150));
        final syncMessage = LocaleKeys.accountSyncInProgress.tr;
        await _showToast(
          message: syncMessage,
          icon: Icon(Icons.info, color: colors.white),
          iconBackgroundColor: colors.blueColor,
          backgroundColor: colors.utilityToastColor,
          duration: const Duration(seconds: 4),
        );

        SMSFetchingServices.fetchSms(isNotificationSend: true);
        SMSFetchingServices.init(context);
      }
      await Future.delayed(const Duration(milliseconds: 300));

      if (!mounted) return;
      final successMessage = LocaleKeys.accountAddedSuccessfully.tr;
      debugPrint(
          "📝 Success message in ${currentLocale?.languageCode}: $successMessage");

      await _showToast(
        message: successMessage,
        icon: Icon(Icons.check, color: colors.white),
        iconBackgroundColor: colors.greenFont,
        backgroundColor: colors.white,
        duration: const Duration(seconds: 4),
      );

      controller.fetchData(accountingController: accountingController);

      final arguments = Get.arguments;
      bool isFromDashboard =
          arguments != null && arguments['source'] == 'dashboard';

      if (isFromDashboard) {
        customLoader.stopLoader();
        locator<UserTracing>().trace(ScreensTracing.backButton,
            ScreensTracing.backButton, ScreensTracing.backButton);
        Get.back();
        await Future.delayed(const Duration(milliseconds: 200));
        controller.changeTabIndex(1, Get.context!);
        locator<UserTracing>().trace(
            "",
            ScreensTracing.addTransactionScreen.name,
            "Bank Account Added and Navigates to Add Transaction View");
        Get.to(
          () => AddEntriesView(),
          arguments: {
            'record': null,
            'action': null,
          },
        );
      } else {
        customLoader.stopLoader();
        Get.back(result: {'success': true, 'category': subAccount});
      }
    } catch (e, stackTrace) {
      debugPrint("❌ Error in _showSuccessAndNavigate: $e");
      debugPrint("Stack trace: $stackTrace");
    }
  }

  bool isBankCategory(String parentCategory) {
    return parentCategory.toLowerCase() == "bank".tr.toLowerCase();
  }

  bool isCreditCardCategory(String parentCategory) {
    return parentCategory.toLowerCase() == "creditCards".tr.toLowerCase();
  }

  bool requiresAccountNumber(String parentCategory) {
    return isBankCategory(parentCategory) ||
        isCreditCardCategory(parentCategory);
  }

  List<Map<String, dynamic>> getDropdownItems(String parentCategory) {
    if (isBankCategory(parentCategory) ||
        isCreditCardCategory(parentCategory)) {
      return List.from(accountingController.bankList);
    }
    return [];
  }

  String getAccountNumberLabel(String parentCategory) {
    if (isBankCategory(parentCategory)) {
      return LocaleKeys.accountNumber.tr;
    } else if (isCreditCardCategory(parentCategory)) {
      return LocaleKeys.creditCardNumber.tr;
    }
    return LocaleKeys.accountNumber.tr;
  }

  String getOtherFieldLabel(String parentCategory) {
    if (isCreditCardCategory(parentCategory)) {
      return LocaleKeys.cardName.tr;
    } else if (isBankCategory(parentCategory)) {
      return LocaleKeys.bankName.tr;
    }
    return "Name"; // Default fallback
  }

  // Helper method to get correct group name
  String getGroupName(String parentCategory) {
    if (isBankCategory(parentCategory)) {
      return "bank".tr;
    } else if (isCreditCardCategory(parentCategory)) {
      return LocaleKeys.creditCards.tr;
    }
    return parentCategory;
  }

  @override
  Widget build(BuildContext context) {
    String parentCategory =
        controller.parentAccountCategoryName.text.tr.toLowerCase();
    print(
        "📋 Current group value in build: ${controller.parentAccountCategoryName.text}");

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor:
          AppTheme.isLightTheme.value ? colors.white : colors.ScaffoldGradient2,
      appBar: commonWidgets.customAppBarWithBack(
        title: LocaleKeys.addAccount.tr,
        onBackTap: () {
          locator<UserTracing>().trace(ScreensTracing.backButton,
              ScreensTracing.backButton, ScreensTracing.backButton);
          Get.back();
        },
      ),
      body: Stack(
        children: [
          Container(
            height: Get.height,
            width: Get.width,
            decoration: BoxDecoration(
              image: DecorationImage(
                 image: AssetImage(AssetUrl.compressedDashboard),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Column(
                      children: [
                        SizedBox(height: 10.h),
                        SubAccountGroup(),
                        // Only show bank selection if a group is selected
                        if (controller
                            .parentAccountCategoryName.text.isNotEmpty) ...[
                          SizedBox(height: 20),
                          Obx(() {
                            if (accountingController.isLoadingBanks.value) {
                              return SkeletonItem(
                                child: Container(
                                  height: 48.h,
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 12.w),
                                  decoration: BoxDecoration(
                                    color:
                                        Theme.of(context).colorScheme.surface,
                                    borderRadius: BorderRadius.circular(8.r),
                                    border: Border.all(
                                      color: Theme.of(context)
                                          .dividerColor
                                          .withOpacity(0.6),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      SkeletonLine(
                                        style: SkeletonLineStyle(
                                          height: 16.h,
                                          width: 100.w,
                                          borderRadius:
                                              BorderRadius.circular(4.r),
                                        ),
                                      ),
                                      Icon(Icons.arrow_drop_down,
                                          color: Colors.grey.shade400),
                                    ],
                                  ),
                                ),
                              );
                            }

                            String selectedValue =
                                controller.subAccountCategoryController.text;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                commonWidgets.dropdown(
                                  selectedValue.isNotEmpty
                                      ? selectedValue
                                      : null,
                                  getDropdownItems(parentCategory),
                                  (String? newValue, String? label) {
                                    controller.subAccountCategoryController
                                        .text = newValue ?? "";

                                    if (newValue == "Other") {
                                      controller.customBankNameController.text =
                                          "";
                                    }
                                  },
                                  context,
                                ),
                                if (controller
                                        .subAccountCategoryController.text ==
                                    "Other")
                                  Column(
                                    children: [
                                      SizedBox(height: 15.h),
                                      commonWidgets.textField(
                                        labelText:
                                            getOtherFieldLabel(parentCategory),
                                        controller:
                                            controller.customBankNameController,
                                        keyboardType: TextInputType.text,
                                        inputFormat: [
                                          FilteringTextInputFormatter.allow(
                                              RegExp(r'[a-zA-Z\s]')),
                                          LengthLimitingTextInputFormatter(15),
                                        ],
                                      ),
                                    ],
                                  ),
                              ],
                            );
                          }),
                          SizedBox(height: 15.h),
                          if (requiresAccountNumber(parentCategory)) ...[
                            commonWidgets.textField(
                              labelText: getAccountNumberLabel(parentCategory),
                              controller: controller.descriptionController,
                              keyboardType: TextInputType.number,
                              inputFormat: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(20),
                              ],
                            ),
                            SizedBox(height: 15.h),
                            commonWidgets.textField(
                              labelText:
                                  "${LocaleKeys.confirm.tr} ${getAccountNumberLabel(parentCategory)}",
                              controller:
                                  controller.reconfirmdescriptionController,
                              keyboardType: TextInputType.number,
                              inputFormat: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(20),
                              ],
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Obx(() {
                      final bool disabled =
                          controller.isButtonDisabled.value || isSaving.value;

                      return Opacity(
                        opacity: disabled ? 0.3 : 1.0,
                        child: commonWidgets.primaryButton(
                          true,
                          eventName: LocaleKeys.save.tr,
                          onTap: disabled ? null : () => onTabSave(),
                        ),
                      );
                    }),
                  ),
                  SizedBox(height: 50),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
