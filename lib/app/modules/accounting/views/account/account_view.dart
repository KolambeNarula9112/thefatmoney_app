import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pagepilot/pagepilot.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:skeletons/skeletons.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:thefatmoney/generated/locales.g.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../di/di.dart';
import '../../../../../main.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/app_url.dart';
import '../../../../data/models/users/user_model.dart';
import '../../../../data/services/auth_service.dart';
import '../../../../data/services/sms_service/sms_service.dart';
import '../../../../routes/app_pages.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
// import '../../../../utils/amount_util.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/common_widgets/common_extension.dart';
import '../../../../utils/common_widgets/loader.dart';
import '../../../../utils/constant/padding_side.dart';
import '../../../../utils/constant/toasts.dart';
import '../../../../utils/storage/prefs_key.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../../Settings/controllers/settings_controller.dart';
import '../../controllers/accounting_controller.dart';
import '../../controllers/accounting_dash_board_controller.dart';
import '../../controllers/new_transaction_controller.dart';
import '../transactions/widgets/balance_income_expense_section.dart';

class AccountView extends StatefulWidget {
  const AccountView({super.key});

  @override
  State<AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<AccountView> with RouteAware {
  final dashboardController = Get.find<AccountingDashboardController>();
  final accountingController = Get.find<AccountingController>();
  final settingsController = Get.find<SettingsController>();
  final NewTransactionController transactionsController =
      Get.find<NewTransactionController>();
  List<DateTime> dates = [];
  final _pagepilotPlugin = Pagepilot();

  @override
  void initState() {
    _pagepilotPlugin.show(
      keys: {"#addAccountKey": addAccountKey},
      context: context,
      screen: Routes.ACCOUNT,
    );
    super.initState();
    fetch();
  }

  @override
  void dispose() {
    dashboardController.removeListener(() {});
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

  fetch() async {
    dates = await accountingController.getSelectedGroupWiseDate();
    await dashboardController.getWalletReport(
        dates, accountingController.selectedGroup.value,
        accountingController: accountingController, force: true);
    await dashboardController.getExpenseAndIncomeCategoryWise(
        force: true, accountingController: accountingController);

    await dashboardController.getParentWiseSubcategory(
      accountingController: accountingController,
      force: true,
    );

    // await dashboardController.getCurrentBalance();

    await Future.delayed(Duration(milliseconds: 100));

    dashboardController.isLoading.value = false;
  }

  @override
  Widget build(BuildContext context) {
    String currentUserStr = box.read(PrefsKey.currentUser);
    dynamic currentUserJson = jsonDecode(currentUserStr);
    UserModel currentUser = UserModel.fromJson(currentUserJson);
    return RefreshIndicator(
      onRefresh: () async {
        dates = await accountingController.getSelectedGroupWiseDate();
        await accountingController.getCategories();
        await dashboardController.getWalletReport(
            dates, accountingController.selectedGroup.value,
            accountingController: accountingController, force: true);
        await dashboardController.getExpenseAndIncomeCategoryWise(
            force: true, accountingController: accountingController);
        await dashboardController.getParentWiseSubcategory(
          accountingController: accountingController,
          force: true,
        );

        // await dashboardController.getCurrentBalance();
      },
      child: Container(
        // padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            TransactionBalanceIncomeExpenseSection(),
            16.height,
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16.w,
                  right: 16.w,
                ),
                child: Obx(() {
                  if (dashboardController.isLoading.value == 1) {
                    return const SizedBox();
                  }

                  // 👇 PLACE THE CODE HERE
                  final categories =
                      List.from(dashboardController.categoriesToShow);

                  // Move Cash to the end
                  categories.sort((a, b) {
                    if (a.categoryName == "Cash") return 1;
                    if (b.categoryName == "Cash") return -1;
                    return 0;
                  });
                  return ListView.builder(
                    padding: EdgeInsets.only(bottom: 120.0.h),
                    itemCount: categories.length,
                    shrinkWrap: true,
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemBuilder: (BuildContext context, int index) {
                      final category =
                          dashboardController.categoriesToShow[index];
                      final categoryName = category.categoryName.toString();

                      return
                          // categoryName.toLowerCase() != "cash"
                          //     ?
                          Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () {
                              if (categoryName == "Bank") {
                                accountingController.isBankExpanded.value =
                                    !accountingController.isBankExpanded.value;
                              } else {
                                accountingController.isCardExpanded.value =
                                    !accountingController.isCardExpanded.value;
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: Get.width * commonSize.paddingWidth,
                                vertical: 14,
                              ),
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: colors.mediumBlue.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        category.displayName.toString(),
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14.0.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      (categoryName == "Bank" &&
                                                  dashboardController
                                                      .bankSubCategories
                                                      .isEmpty) ||
                                              (categoryName == "Credit Cards" &&
                                                  dashboardController
                                                      .creditCardSubCategories
                                                      .isEmpty)
                                          ? GestureDetector(
                                              onTap: () {
                                                locator<UserTracing>().trace(
                                                    "",
                                                    ScreensTracing
                                                        .addAccountScreen,
                                                    "Add Button Tapped");
                                                Get.toNamed(
                                                    Routes.ADD_ACCOUNT_VIEW,
                                                    arguments: {
                                                      "parentCategory":
                                                          category.categoryName,
                                                      "parentCategoryId":
                                                          category.id,
                                                      "parentIdentifier":
                                                          category.identifier,
                                                      "categoryType":
                                                          category.categoryType,
                                                    });
                                              },
                                              child: Padding(
                                                padding: const EdgeInsets.only(
                                                    right: 10.0),
                                                child: Container(
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: 4.w),
                                                  height: 28.0.h,
                                                  width: 98.0.w,
                                                  decoration: BoxDecoration(
                                                    color: colors.mediumBlue,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8.r),
                                                  ),
                                                  child: Center(
                                                    child: Text(
                                                      categoryName == "Bank"
                                                          ? LocaleKeys
                                                              .addBank.tr
                                                          : LocaleKeys
                                                              .addCard.tr,
                                                      style:
                                                          GoogleFonts.poppins(
                                                        fontSize: 12.sp,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: colors.white,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            )
                                          : GestureDetector(
                                              onTap: () {
                                                if (categoryName == "Bank") {
                                                  accountingController
                                                          .isBankExpanded
                                                          .value =
                                                      !accountingController
                                                          .isBankExpanded.value;
                                                } else {
                                                  accountingController
                                                          .isCardExpanded
                                                          .value =
                                                      !accountingController
                                                          .isCardExpanded.value;
                                                }
                                              },
                                              child: categoryName == "Bank"
                                                  ? Obx(() => Icon(
                                                        accountingController
                                                                .isBankExpanded
                                                                .value
                                                            ? Icons
                                                                .keyboard_arrow_up_outlined
                                                            : Icons
                                                                .keyboard_arrow_down_outlined,
                                                      ))
                                                  : categoryName ==
                                                          "Credit Cards"
                                                      ? Obx(() => Icon(
                                                            accountingController
                                                                    .isCardExpanded
                                                                    .value
                                                                ? Icons
                                                                    .keyboard_arrow_up_outlined
                                                                : Icons
                                                                    .keyboard_arrow_down_outlined,
                                                          ))
                                                      : Text(
                                                          "${dashboardController.categoriesToShow[index].expenseAmount}",
                                                          style: GoogleFonts
                                                              .poppins(
                                                            fontSize: 12.sp,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            color: colors.white,
                                                          ),
                                                        ),
                                            ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (categoryName == "Bank" &&
                              dashboardController.bankSubCategories.isNotEmpty)
                            Obx(() => accountingController.isBankExpanded.value
                                ? Container(
                                    height: dashboardController
                                            .bankSubCategories.length *
                                        60.0.h,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 1.h,
                                    ),
                                    child: ListView.builder(
                                      padding: EdgeInsets.zero,
                                      itemCount: dashboardController
                                          .bankSubCategories.length,
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemBuilder: (context, subIndex) {
                                        final item = dashboardController
                                            .bankSubCategories[subIndex];
                                        //  Split bank at '-' and mask
                                        final formatted = commonWidgets
                                            .formatMaskedSubAccountName(
                                                item.displayName ?? "");
                                        final split = formatted.split('-');
                                        final bankName = split[0].trim();
                                        final maskedAccount = split.length > 1
                                            ? split[1].trim()
                                            : "";

                                        debugPrint(
                                          "Subcategory Name: $bankName, Account: $maskedAccount",
                                        );

                                        return Column(
                                          children: [
                                            Padding(
                                              padding: EdgeInsets.only(
                                                  top: 8.0.h, right: 15.w),
                                              child: Container(
                                                  height: 51.0.h,
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          commonWidgets
                                                              .mediumText(
                                                            text: bankName,
                                                            fontSize: 14.0,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            Color: colors.white,
                                                          ),
                                                          commonWidgets
                                                              .mediumText(
                                                            text: maskedAccount,
                                                            fontSize: 12.0,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            Color: colors.white,
                                                          ),
                                                        ],
                                                      ),
                                                      Obx(
                                                        () {
                                                          bool isSyncing = dashboardController.isRunningBackgroundService.value ||
                                                              dashboardController
                                                                  .isMessageSyncing
                                                                  .value ||
                                                              dashboardController
                                                                  .isManualSyncing
                                                                  .value;
                                                          return Row(
                                                            children: [
                                                              categoryName ==
                                                                      "Bank"
                                                                  ? GestureDetector(
                                                                      onTap: isSyncing
                                                                          ? null // Disable tap when syncing
                                                                          : () async {
                                                                              isSyncing = true;
                                                                              dashboardController.isManualSyncing.value = true;
                                                                              var authStatusResponse = await ApiService.get(
                                                                                AppUrl.getUser,
                                                                                isAuthRequest: true,
                                                                                quiet: true,
                                                                              );
                                                                              bool isTester = currentUser.userType == "TESTER";

                                                                              if (Platform.isIOS || isTester) {
                                                                                bool isGoogleAuthPresent = authStatusResponse.data['isGoogleAuthPresent'] == true;

                                                                                bool isEmailPresent = authStatusResponse.data['email'] != null;

                                                                                if (!isEmailPresent) {
                                                                                  try {
                                                                                    customLoader.showLoader();
                                                                                    isEmailPresent = await AuthService.signupWithGoogle();
                                                                                  } catch (error) {
                                                                                    print(
                                                                                      error,
                                                                                    );
                                                                                    Toasty.showGeneralToast(
                                                                                      message: error.toString(),
                                                                                    );
                                                                                    customLoader.stopLoader();
                                                                                  }
                                                                                }

                                                                                if (isEmailPresent) {
                                                                                  if (!isGoogleAuthPresent) {
                                                                                    customLoader.stopLoader();
                                                                                    await commonWidgets.emailshowAlert(
                                                                                      context,
                                                                                      title: "Google email consent",
                                                                                      body: "To securely link your bank or credit card, we need your permission to access your email via Google. You’ll be redirected to Google to grant access.",
                                                                                      onOKPressed: () async {
                                                                                        locator<UserTracing>().trace(ScreensTracing.backButton, ScreensTracing.backButton, ScreensTracing.backButton);
                                                                                        Get.back();
                                                                                        var response = await ApiService.get(
                                                                                          AppUrl.googleEmailConsentUrl,
                                                                                          isAuthRequest: true,
                                                                                          withoutHeader: true,
                                                                                        );
                                                                                        if (response.statusCode == 200) {
                                                                                          final url = response.data["redirectUrl"].toString();
                                                                                          if (await canLaunchUrl(
                                                                                            Uri.parse(
                                                                                              url,
                                                                                            ),
                                                                                          )) {
                                                                                            await launchUrl(
                                                                                              Uri.parse(
                                                                                                url,
                                                                                              ),
                                                                                              mode: LaunchMode.inAppBrowserView,
                                                                                            );
                                                                                          }
                                                                                          dashboardController.syncMailApiCall(
                                                                                            context,
                                                                                          );
                                                                                        }
                                                                                      },
                                                                                    );
                                                                                  } else {
                                                                                    dashboardController.syncMailApiCall(
                                                                                      context,
                                                                                    );
                                                                                  }
                                                                                }
                                                                              } else {
                                                                                final permissionStatus = await Permission.sms.status;
                                                                                if (permissionStatus.isGranted) {
                                                                                  commonWidgets.showCustomToast(
                                                                                    context,
                                                                                    message: LocaleKeys.accountSyncInProgress.tr,
                                                                                    icon: Icon(Icons.info, color: colors.white),
                                                                                    iconBackgroundColor: colors.blueColor,
                                                                                    backgroundColor: colors.utilityToastColor,
                                                                                  );
                                                                                  SMSFetchingServices.fetchSms(isNotificationSend: true);
                                                                                } else if (permissionStatus.isPermanentlyDenied) {
                                                                                  // User has permanently denied, show settings dialog
                                                                                  await commonWidgets.showAlert(
                                                                                    context,
                                                                                    title: "SMS Permission Required",
                                                                                    body: "SMS permission is required to sync your account. Please enable it in app settings.",
                                                                                    cancelButtonText: "Cancel",
                                                                                    okButtonText: "Open Settings",
                                                                                    onOKPressed: () async {
                                                                                      locator<UserTracing>().trace(ScreensTracing.backButton, ScreensTracing.backButton, ScreensTracing.backButton);
                                                                                      Get.back();
                                                                                      await openAppSettings();
                                                                                    },
                                                                                  );
                                                                                  // Refresh permission status after dialog closes (whether user went to settings or not)
                                                                                  await Future.delayed(const Duration(milliseconds: 300));
                                                                                  await settingsController.fetchSmsPermissionStatus();
                                                                                } else {
                                                                                  // Request permission
                                                                                  final status = await Permission.sms.request();

                                                                                  if (status.isGranted) {
                                                                                    commonWidgets.showCustomToast(
                                                                                      context,
                                                                                      message: LocaleKeys.accountSyncInProgress.tr,
                                                                                      icon: Icon(Icons.info, color: colors.white),
                                                                                      iconBackgroundColor: colors.blueColor,
                                                                                      backgroundColor: colors.utilityToastColor,
                                                                                    );
                                                                                    SMSFetchingServices.fetchSms(isNotificationSend: true);
                                                                                  }
                                                                                  await settingsController.fetchSmsPermissionStatus();
                                                                                }
                                                                              }
                                                                            },
                                                                      child: Image
                                                                          .asset(
                                                                        AssetUrl
                                                                            .syncIcon,
                                                                        height:
                                                                            16.h,
                                                                        width:
                                                                            16.h,
                                                                        color: isSyncing
                                                                            ? colors.liteGrayIcon
                                                                            : AppTheme.getBrightness(),
                                                                      ),
                                                                    )
                                                                  : SizedBox(),
                                                              SizedBox(
                                                                width: 5.w,
                                                              ),
                                                              GestureDetector(
                                                                onTap: isSyncing
                                                                    ? () {}
                                                                    : () async {
                                                                        isSyncing =
                                                                            true;
                                                                        // dashboardController.isManualSyncing.value = true;
                                                                        commonWidgets
                                                                            .deleteshowAlert(
                                                                          context,
                                                                          title:
                                                                              'deleteBankAccountTitle'.tr,
                                                                          body:
                                                                              'deleteBankAccountBody'.tr,
                                                                          onOKPressed:
                                                                              () async {
                                                                            locator<UserTracing>().trace(
                                                                                ScreensTracing.backButton,
                                                                                ScreensTracing.backButton,
                                                                                ScreensTracing.backButton);
                                                                            Get.back();
                                                                            showDialog(
                                                                              context: context,
                                                                              barrierDismissible: false,
                                                                              builder: (BuildContext context) {
                                                                                return Dialog(
                                                                                  shape: RoundedRectangleBorder(
                                                                                    borderRadius: BorderRadius.circular(12),
                                                                                  ),
                                                                                  backgroundColor: Colors.transparent,
                                                                                  child: Container(
                                                                                    decoration: BoxDecoration(
                                                                                      gradient: LinearGradient(
                                                                                        colors: [
                                                                                          colors.ScaffoldGradient1,
                                                                                          colors.ScaffoldGradient2,
                                                                                        ],
                                                                                        begin: Alignment.topCenter,
                                                                                        end: Alignment.bottomCenter,
                                                                                      ),
                                                                                      borderRadius: BorderRadius.circular(12.r),
                                                                                    ),
                                                                                    padding: EdgeInsets.all(16.r),
                                                                                    child: Column(
                                                                                      mainAxisSize: MainAxisSize.min,
                                                                                      children: [
                                                                                        SizedBox(height: 16.r),
                                                                                        Text(
                                                                                          'deletingYourAccountTitle'.tr,
                                                                                          style: TextStyle(
                                                                                            fontSize: 16.sp,
                                                                                            fontWeight: FontWeight.w700,
                                                                                            color: colors.white,
                                                                                            letterSpacing: 0.5,
                                                                                          ),
                                                                                        ),
                                                                                        SizedBox(height: 16),
                                                                                        Row(
                                                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                                                          children: [
                                                                                            Expanded(
                                                                                              child: Text(
                                                                                                'accountDeletionInProcessText'.tr,
                                                                                                style: TextStyle(
                                                                                                  color: colors.white.withOpacity(0.9),
                                                                                                  fontSize: 12.sp,
                                                                                                ),
                                                                                              ),
                                                                                            ),
                                                                                          ],
                                                                                        ),
                                                                                      ],
                                                                                    ),
                                                                                  ),
                                                                                );
                                                                              },
                                                                            );

                                                                            var payload =
                                                                                {
                                                                              "identifier": item.identifier.toString(),
                                                                              "id": item.id.toString(),
                                                                            };

                                                                            final tenantId =
                                                                                await box.read(
                                                                              PrefsKey.tenantId,
                                                                            );
                                                                            final token =
                                                                                await box.read(
                                                                              PrefsKey.userToken,
                                                                            );

                                                                            dashboardController.runInBackground(
                                                                              payload,
                                                                              tenantId,
                                                                              token,
                                                                              "delete",
                                                                              accountingController: accountingController,
                                                                              transactionsController: transactionsController,
                                                                            );
                                                                            // dashboardController.bankSubCategories.removeAt(
                                                                            //   subIndex,
                                                                            // );
                                                                          },
                                                                        );
                                                                      },
                                                                child:
                                                                    Container(
                                                                  padding: EdgeInsets
                                                                      .only(
                                                                          left:
                                                                              4,
                                                                          right:
                                                                              2,
                                                                          top:
                                                                              2,
                                                                          bottom:
                                                                              2),
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(
                                                                      50,
                                                                    ),
                                                                  ),
                                                                  child: Image
                                                                      .asset(
                                                                    AssetUrl
                                                                        .bin,
                                                                    height:
                                                                        15.h,
                                                                    width: 15.h,
                                                                    color: isSyncing
                                                                        ? colors
                                                                            .liteGrayIcon
                                                                        : AppTheme
                                                                            .getBrightness(),
                                                                  ),
                                                                ),
                                                              )
                                                            ],
                                                          );
                                                        },
                                                      )
                                                    ],
                                                  )),
                                            ),
                                            if (subIndex <
                                                dashboardController
                                                        .bankSubCategories
                                                        .length -
                                                    1)
                                              Divider(
                                                height: 0.5,
                                                color: colors.white
                                                    .withOpacity(0.3),
                                                thickness: 1,
                                                indent: 0,
                                                endIndent: 0,
                                              ),
                                          ],
                                        );
                                      },
                                    ),
                                  )
                                : SizedBox.shrink())
                          else if (categoryName == "Credit Cards" &&
                              dashboardController
                                  .creditCardSubCategories.isNotEmpty)
                            Obx(() => accountingController.isCardExpanded.value
                                ? Container(
                                    height: dashboardController
                                            .creditCardSubCategories.length *
                                        65.0.h,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 5.h,
                                    ),
                                    child: ListView.builder(
                                      padding: EdgeInsets.zero,
                                      itemCount: dashboardController
                                          .creditCardSubCategories.length,
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemBuilder: (context, subIndex) {
                                        final item = dashboardController
                                            .creditCardSubCategories[subIndex];
                                        //  Split credit cards at '-' and mask
                                        final fullCategoryName =
                                            item.displayName ?? "";
                                        final parts =
                                            fullCategoryName.split('-');
                                        final formatted = commonWidgets
                                            .formatMaskedSubAccountName(
                                                item.displayName ?? "");
                                        final split = formatted.split('-');
                                        final cardName = split[0].trim();
                                        final maskedAccount = split.length > 1
                                            ? split[1].trim()
                                            : "";

                                        return Column(
                                          children: [
                                            Padding(
                                              padding: EdgeInsets.only(
                                                  top: 8.0.h, right: 15.w),
                                              child: Container(
                                                  height: 50.0.h,
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          commonWidgets
                                                              .mediumText(
                                                            text: cardName,
                                                            fontSize: 14.0,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            Color: colors.white,
                                                          ),
                                                          commonWidgets
                                                              .mediumText(
                                                            text: maskedAccount,
                                                            fontSize: 12.0,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            Color: colors.white,
                                                          ),
                                                        ],
                                                      ),
                                                      Obx(
                                                        () {
                                                          bool isSyncing = dashboardController.isRunningBackgroundService.value ||
                                                              dashboardController
                                                                  .isMessageSyncing
                                                                  .value ||
                                                              dashboardController
                                                                  .isManualSyncing
                                                                  .value;
                                                          return Row(
                                                            children: [
                                                              categoryName ==
                                                                      "Credit Cards"
                                                                  ? GestureDetector(
                                                                      onTap: isSyncing
                                                                          ? null // Disable tap when syncing
                                                                          : () async {
                                                                              isSyncing = true;
                                                                              dashboardController.isManualSyncing.value = true;
                                                                              var authStatusResponse = await ApiService.get(
                                                                                AppUrl.getUser,
                                                                                isAuthRequest: true,
                                                                                quiet: true,
                                                                              );
                                                                              bool isTester = currentUser.userType == "TESTER";

                                                                              if (Platform.isIOS || isTester) {
                                                                                bool isGoogleAuthPresent = authStatusResponse.data['isGoogleAuthPresent'] == true;

                                                                                bool isEmailPresent = authStatusResponse.data['email'] != null;

                                                                                //if email not present, sign up with google first
                                                                                if (!isEmailPresent) {
                                                                                  try {
                                                                                    customLoader.showLoader();
                                                                                    isEmailPresent = await AuthService.signupWithGoogle();
                                                                                  } catch (error) {
                                                                                    print(
                                                                                      error,
                                                                                    );
                                                                                    Toasty.showGeneralToast(
                                                                                      message: error.toString(),
                                                                                    );
                                                                                    customLoader.stopLoader();
                                                                                  }
                                                                                }

                                                                                if (isEmailPresent) {
                                                                                  if (!isGoogleAuthPresent) {
                                                                                    customLoader.stopLoader();
                                                                                    await commonWidgets.emailshowAlert(
                                                                                      context,
                                                                                      title: "Google email consent",
                                                                                      body: "To securely link your bank or credit card, we need your permission to access your email via Google. You’ll be redirected to Google to grant access.",
                                                                                      onOKPressed: () async {
                                                                                        Get.back();
                                                                                        locator<UserTracing>().trace(ScreensTracing.backButton, ScreensTracing.backButton, ScreensTracing.backButton);
                                                                                        var response = await ApiService.get(
                                                                                          AppUrl.googleEmailConsentUrl,
                                                                                          isAuthRequest: true,
                                                                                          withoutHeader: true,
                                                                                        );
                                                                                        if (response.statusCode == 200) {
                                                                                          final url = response.data["redirectUrl"].toString();
                                                                                          if (await canLaunchUrl(
                                                                                            Uri.parse(
                                                                                              url,
                                                                                            ),
                                                                                          )) {
                                                                                            await launchUrl(
                                                                                              Uri.parse(
                                                                                                url,
                                                                                              ),
                                                                                              mode: !Platform.isIOS ? LaunchMode.inAppBrowserView : LaunchMode.externalApplication,
                                                                                            );
                                                                                          }
                                                                                          dashboardController.syncMailApiCall(
                                                                                            context,
                                                                                          );
                                                                                        }
                                                                                      },
                                                                                    );
                                                                                  } else {
                                                                                    dashboardController.syncMailApiCall(
                                                                                      context,
                                                                                    );
                                                                                  }
                                                                                }
                                                                              } else {
                                                                                final permissionStatus = await Permission.sms.status;
                                                                                if (permissionStatus.isGranted) {
                                                                                  commonWidgets.showCustomToast(
                                                                                    context,
                                                                                    message: LocaleKeys.accountSyncInProgress.tr,
                                                                                    icon: Icon(Icons.info, color: colors.white),
                                                                                    iconBackgroundColor: colors.blueColor,
                                                                                    backgroundColor: colors.utilityToastColor,
                                                                                  );
                                                                                  SMSFetchingServices.fetchSms(isNotificationSend: true);
                                                                                } else if (permissionStatus.isPermanentlyDenied) {
                                                                                  // User has permanently denied, show settings dialog
                                                                                  await commonWidgets.showAlert(
                                                                                    context,
                                                                                    title: "SMS Permission Required",
                                                                                    body: "SMS permission is required to sync your account. Please enable it in app settings.",
                                                                                    cancelButtonText: "Cancel",
                                                                                    okButtonText: "Open Settings",
                                                                                    onOKPressed: () async {
                                                                                      locator<UserTracing>().trace(ScreensTracing.backButton, ScreensTracing.backButton, ScreensTracing.backButton);
                                                                                      Get.back();
                                                                                      await openAppSettings();
                                                                                    },
                                                                                  );
                                                                                  // Refresh permission status after dialog closes (whether user went to settings or not)
                                                                                  await Future.delayed(const Duration(milliseconds: 300));
                                                                                  await settingsController.fetchSmsPermissionStatus();
                                                                                } else {
                                                                                  // Request permission
                                                                                  final status = await Permission.sms.request();

                                                                                  if (status.isGranted) {
                                                                                    commonWidgets.showCustomToast(
                                                                                      context,
                                                                                      message: LocaleKeys.accountSyncInProgress.tr,
                                                                                      icon: Icon(Icons.info, color: colors.white),
                                                                                      iconBackgroundColor: colors.blueColor,
                                                                                      backgroundColor: colors.utilityToastColor,
                                                                                    );
                                                                                    SMSFetchingServices.fetchSms(isNotificationSend: true);
                                                                                  }
                                                                                  await settingsController.fetchSmsPermissionStatus();
                                                                                }
                                                                              }
                                                                            },
                                                                      child: Image
                                                                          .asset(
                                                                        AssetUrl
                                                                            .syncIcon,
                                                                        height:
                                                                            16.h,
                                                                        width:
                                                                            16.h,
                                                                        color: isSyncing
                                                                            ? colors.liteGrayIcon
                                                                            : AppTheme.getBrightness(),
                                                                      ),
                                                                    )
                                                                  : SizedBox(),
                                                              SizedBox(
                                                                width: 5.w,
                                                              ),
                                                              GestureDetector(
                                                                onTap: isSyncing
                                                                    ? () {}
                                                                    : () async {
                                                                        isSyncing =
                                                                            true;
                                                                        commonWidgets
                                                                            .deleteshowAlert(
                                                                          context,
                                                                          title:
                                                                              'deleteCreditCardTitle'.tr,
                                                                          body:
                                                                              'deleteCreditCardBody'.tr,
                                                                          onOKPressed:
                                                                              () async {
                                                                            locator<UserTracing>().trace(
                                                                                ScreensTracing.backButton,
                                                                                ScreensTracing.backButton,
                                                                                ScreensTracing.backButton);
                                                                            Get.back();
                                                                            showDialog(
                                                                              context: context,
                                                                              barrierDismissible: false,
                                                                              builder: (BuildContext context) {
                                                                                return Dialog(
                                                                                  shape: RoundedRectangleBorder(
                                                                                    borderRadius: BorderRadius.circular(12.r),
                                                                                  ),
                                                                                  backgroundColor: Colors.transparent,
                                                                                  child: Container(
                                                                                    decoration: BoxDecoration(
                                                                                      gradient: LinearGradient(
                                                                                        colors: [
                                                                                          colors.ScaffoldGradient1,
                                                                                          colors.ScaffoldGradient2,
                                                                                        ],
                                                                                        begin: Alignment.topCenter,
                                                                                        end: Alignment.bottomCenter,
                                                                                      ),
                                                                                      borderRadius: BorderRadius.circular(12.r),
                                                                                    ),
                                                                                    padding: EdgeInsets.all(16.r),
                                                                                    child: Column(
                                                                                      mainAxisSize: MainAxisSize.min,
                                                                                      children: [
                                                                                        SizedBox(height: 16.r),
                                                                                        Text(
                                                                                          'deletingYourCreditCardTitle'.tr,
                                                                                          style: TextStyle(
                                                                                            fontWeight: FontWeight.bold,
                                                                                            color: colors.white,
                                                                                            fontSize: 16.sp,
                                                                                          ),
                                                                                        ),
                                                                                        SizedBox(height: 16.h),
                                                                                        Row(
                                                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                                                          children: [
                                                                                            Expanded(
                                                                                              child: Text(
                                                                                                'creditCardDeletionInProcessText'.tr,
                                                                                                style: TextStyle(
                                                                                                  color: colors.white.withOpacity(0.9),
                                                                                                  fontSize: 14.sp,
                                                                                                ),
                                                                                              ),
                                                                                            ),
                                                                                          ],
                                                                                        ),
                                                                                      ],
                                                                                    ),
                                                                                  ),
                                                                                );
                                                                              },
                                                                            );

                                                                            var payload =
                                                                                {
                                                                              "identifier": item.identifier.toString(),
                                                                              "id": item.id.toString(),
                                                                            };
                                                                            final tenantId =
                                                                                await box.read(
                                                                              PrefsKey.tenantId,
                                                                            );
                                                                            final token =
                                                                                await box.read(
                                                                              PrefsKey.userToken,
                                                                            );
                                                                            // dashboardController.creditCardSubCategories.removeAt(
                                                                            //   subIndex,
                                                                            // );

                                                                            dashboardController.runInBackground(
                                                                              payload,
                                                                              tenantId,
                                                                              token,
                                                                              "delete",
                                                                              accountingController: accountingController,
                                                                              transactionsController: transactionsController,
                                                                            );

                                                                            // await dashboardController
                                                                            //     .getCurrentBalance();
                                                                            await accountingController.getSelectedGroupWiseDate();
                                                                            await dashboardController.getExpenseAndIncomeCategoryWise(
                                                                                force: true,
                                                                                accountingController: accountingController);

                                                                            await dashboardController.getParentWiseSubcategory(
                                                                              accountingController: accountingController,
                                                                              force: true,
                                                                            );
                                                                            await dashboardController.getWalletReport(dates,
                                                                                accountingController.selectedGroup.value,
                                                                                accountingController: accountingController,
                                                                                force: true);
                                                                          },
                                                                        );
                                                                      },
                                                                child:
                                                                    Container(
                                                                  padding: EdgeInsets
                                                                      .only(
                                                                          left:
                                                                              4,
                                                                          right:
                                                                              2,
                                                                          top:
                                                                              2,
                                                                          bottom:
                                                                              2),
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(
                                                                      50,
                                                                    ),
                                                                  ),
                                                                  child: Image
                                                                      .asset(
                                                                    AssetUrl
                                                                        .bin,
                                                                    height:
                                                                        15.h,
                                                                    width: 15.h,
                                                                    color: isSyncing
                                                                        ? colors
                                                                            .liteGrayIcon
                                                                        : AppTheme
                                                                            .getBrightness(),
                                                                  ),
                                                                ),
                                                              )
                                                            ],
                                                          );
                                                        },
                                                      )
                                                    ],
                                                  )),
                                            ),
                                            if (subIndex <
                                                dashboardController
                                                        .creditCardSubCategories
                                                        .length -
                                                    1)
                                              Divider(
                                                height: 0.5,
                                                color: colors.white
                                                    .withOpacity(0.3),
                                                thickness: 1,
                                                indent: 0,
                                                endIndent: 0,
                                              ),
                                          ],
                                        );
                                      },
                                    ),
                                  )
                                : SizedBox.shrink())
                        ],
                      );
                      // : Container();
                    },
                  );
                }),
              ),
            ),
            SizedBox(height: 60.h)
          ],
        ),
      ),
    );
  }
}
