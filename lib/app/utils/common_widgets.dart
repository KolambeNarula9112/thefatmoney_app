import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:skeletons/skeletons.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/accounting_controller.dart';
import 'package:thefatmoney/app/modules/myreferal/my_referal_view.dart';
import 'package:thefatmoney/di/di.dart';
import 'package:thefatmoney/generated/locales.g.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../main.dart';
import '../core/constants/asset_url.dart';
import '../data/models/users/user_model.dart';
import '../modules/Dashboard/views/financial_gauge_view.dart';
import '../modules/Dashboard/views/tfm_score_calculate_view.dart';
import '../modules/Notifications/controller/notification_controller.dart';
import '../modules/Notifications/notifications_screen.dart';
import '../modules/Settings/controllers/settings_controller.dart';
import '../modules/Settings/views/userData.dart';
import '../modules/accounting/controllers/accounting_dash_board_controller.dart';
import '../modules/accounting/controllers/add_entries_controller.dart';
import '../modules/accounting/controllers/new_transaction_controller.dart';
import '../modules/accounting/widgets/date_selector.dart';
import '../modules/bottomBar/views/bottom_bar_view.dart';
import '../modules/helpAndSupport/views/support_views/feedback_view.dart';
import '../modules/helpAndSupport/views/support_views/help_view.dart';
import '../modules/helpAndSupport/views/support_views/user_requests_view.dart';
import '../modules/helpAndSupport/views/support_views/utilityfaq_view.dart';
import '../modules/insurance/controllers/insurance_controller.dart';
import '../modules/loan/controllers/loan_controller.dart';
import '../modules/new_acc_dashboard/controller/acc_bottom_bar_controller.dart';
import '../modules/side_menu/views/side_menu_screen.dart';
import '../modules/trading/controllers/trading_controller.dart';
import '../modules/trading/widgets/search_component.dart';
import '../modules/utilities/view/creditcard/credit_card_banks_view.dart';
import '../modules/utilities/widgets/pay_bill_banner_widget.dart';
import '../routes/app_pages.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'amount_util.dart';
import 'common_widgets/style_decoration.dart';
import 'constant/padding_side.dart';
import 'deep_link/deep_link.dart';
import 'storage/prefs_key.dart';
import 'tracing/user_tracing.dart';
import 'tracing/user_tracing_screens_name.dart';

CommonWidgets commonWidgets = CommonWidgets();

class CommonWidgets {
  Widget accountingTabBar(
      AccountingDashboardController dashboardController, BuildContext context) {
    List tabs = ['dashBoard'.tr, 'transactions'.tr, 'stats'.tr, 'accounts'.tr];
    return Obx(
      () => Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: colors.appbar,
          // borderRadius: BorderRadius.only(
          //   bottomLeft: Radius.circular(16),
          //   bottomRight: Radius.circular(16),
          // ),
        ),
        padding: EdgeInsets.symmetric(horizontal: 16),
        //  margin: EdgeInsets.only(bottom: 16),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              tabs.length,
              (index) {
                final dataKey = new GlobalKey();
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: GestureDetector(
                    key: dataKey,
                    onTap: () {
                      dashboardController.changeTabIndex(index, context);
                      Scrollable.ensureVisible(dataKey.currentContext!,
                          alignmentPolicy: index == 0
                              ? ScrollPositionAlignmentPolicy.keepVisibleAtStart
                              : ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
                    },
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration:
                          dashboardController.selectedTabIndex.value == index
                              ? BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      colors.accBottomColor,
                                      colors.accBottomColor2
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                )
                              : BoxDecoration(
                                  color: colors.white,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                      child: Text(
                        tabs[index].toString(),
                        style: TextStyle(
                          fontSize: 11,
                          color: dashboardController.selectedTabIndex.value ==
                                  index
                              ? colors.white
                              : AppTheme.isLightTheme.value
                                  ? colors.darkGreyFont
                                  : colors.black,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget loanTabBar(LoanController loanController, BuildContext context) {
    List tabs = [
      'dashBoard'.tr,
      'application'.tr,
      'allLoans'.tr,
      'upcoming'.tr
    ];
    return Obx(
      () => Container(
        decoration: BoxDecoration(
          color: colors.appbar,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
          ),
        ),
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              tabs.length,
              (index) {
                final dataKey = new GlobalKey();
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: GestureDetector(
                    key: dataKey,
                    onTap: () {
                      loanController.changeTabIndex(index, context);
                      Scrollable.ensureVisible(dataKey.currentContext!,
                          alignmentPolicy: index == 0
                              ? ScrollPositionAlignmentPolicy.keepVisibleAtStart
                              : ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
                    },
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: loanController.selectedTabIndex.value == index
                          ? BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  colors.accBottomColor,
                                  colors.accBottomColor2
                                ],
                              ),
                              borderRadius: BorderRadius.circular(6),
                            )
                          : BoxDecoration(
                              color: colors.white,
                              borderRadius: BorderRadius.circular(6),
                            ),
                      child: Text(
                        tabs[index],
                        style: TextStyle(
                          fontSize: 11,
                          color: loanController.selectedTabIndex.value == index
                              ? colors.white
                              : AppTheme.isLightTheme.value
                                  ? colors.darkGreyFont
                                  : colors.black,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget insuranceTabBar(
      InsuranceController insuranceController, BuildContext context) {
    List tabs = ['DASHBOARD', 'MY POLICIES', 'INSURANCES', 'UPCOMING'];
    return Obx(
      () => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(
              tabs.length,
              (index) {
                final dataKey = GlobalKey();
                final bool isSelected =
                    insuranceController.selectedTabIndex.value == index;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: GestureDetector(
                    key: dataKey,
                    onTap: () {
                      insuranceController.changeTabIndex(index, context);
                      Scrollable.ensureVisible(
                        dataKey.currentContext!,
                        alignmentPolicy: index == 0
                            ? ScrollPositionAlignmentPolicy.keepVisibleAtStart
                            : ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? LinearGradient(
                                colors: [
                                  colors.accBottomColor,
                                  colors.accBottomColor2,
                                ],
                              )
                            : null,
                        color: isSelected ? null : colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : Colors.grey.shade300,
                        ),
                      ),
                      child: Text(
                        tabs[index],
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : AppTheme.isLightTheme.value
                                  ? colors.darkGreyFont
                                  : colors.black,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget customAppBarWithBack({
    required String title,
    required VoidCallback onBackTap,
  }) {
    return PreferredSize(
      preferredSize: Size.fromHeight(70.h),
      child: ClipRRect(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(12.r),
          bottomRight: Radius.circular(12.r),
        ),
        child: AppBar(
          toolbarHeight: 80.h,
          backgroundColor: colors.appbar,
          elevation: 0,
          automaticallyImplyLeading: false,
          leading: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(left: 15.w),
              child: GestureDetector(
                onTap: onBackTap,
                child: Container(
                  padding: EdgeInsets.all(8.r),
                  decoration: BoxDecoration(
                    color: colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_back,
                    color: colors.black,
                  ),
                ),
              ),
            ),
          ),
          title: Text(
            title,
            style: TextStyle(
              color: colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget tradingTabBar(
      TradingController tradingController, BuildContext context) {
    List tabs = ['dashBoard'.tr, 'portfolio'.tr, 'watchlist'.tr, 'orders'.tr];
    return Obx(
      () => Container(
        decoration: BoxDecoration(),
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              tabs.length,
              (index) {
                final dataKey = new GlobalKey();
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: GestureDetector(
                    key: dataKey,
                    onTap: () {
                      tradingController.changeTabIndex(index, context);
                      Scrollable.ensureVisible(dataKey.currentContext!,
                          alignmentPolicy: index == 0
                              ? ScrollPositionAlignmentPolicy.keepVisibleAtStart
                              : ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
                    },
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration:
                          tradingController.selectedTabIndex.value == index
                              ? BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      colors.accBottomColor,
                                      colors.accBottomColor2
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                )
                              : BoxDecoration(
                                  color: colors.white,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                      child: Text(
                        tabs[index],
                        style: TextStyle(
                          fontSize: 11,
                          color:
                              tradingController.selectedTabIndex.value == index
                                  ? colors.white
                                  : AppTheme.isLightTheme.value
                                      ? colors.darkGreyFont
                                      : colors.black,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget settingDialogBorderButton(
      {decoration,
      width,
      required String eventName,
      required Function() onTap,
      required Color textColor}) {
    return InkWell(
      splashColor: Colors.transparent,
      hoverColor: Colors.transparent,
      highlightColor: Colors.transparent,
      focusColor: Colors.transparent,
      onTap: onTap,
      child: Container(
        width: width ?? Get.width,
        height: 35.h,

        decoration: decoration,
        // decoration: styleAndDecoration.settingbtnDecoration,
        alignment: Alignment.center,
        child: semiBoldText(
          text: eventName.tr,
          Color: textColor,
          fontSize: 12.sp,
        ),
      ),
    );
  }

  Text semiBoldText({
    Color,
    text,
    fontSize,
    textAlign,
    overflow,
    softWrap,
    maxLines,
  }) {
    return Text(
      text,
      softWrap: softWrap,
      overflow: overflow,
      textAlign: textAlign,
      maxLines: maxLines,
      style: TextStyle(
        color: Color,
        fontSize: fontSize != null ? double.parse(fontSize.toString()) : null,
        fontFamily: 'semibold',
      ),
    );
  }

  Widget primaryButton(
    bool isLoading, {
    Decoration? decoration,
    String eventName = "",
    required void Function()? onTap,
    double? width,
    double? height,
    double? fontSize,
    bool? isDark = true,
    Widget? icon,
    Color? textColor,
  }) {
    return InkWell(
      splashColor: Colors.transparent,
      hoverColor: Colors.transparent,
      highlightColor: Colors.transparent,
      focusColor: Colors.transparent,
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            width: width ?? Get.width,
            height: height ?? 54.h,
            decoration:
                decoration ?? styleAndDecoration.liteGradientBoxDecoration,
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                      ),
                    ),
                    child: Center(child: icon),
                  ),
                  const SizedBox(width: 8),
                ],
                semiBoldText(
                  text: eventName,
                  Color: textColor ?? colors.white,
                  fontSize: fontSize ?? 16.0,
                ),
              ],
            ),
          ),
          if (!isLoading)
            Container(
              width: width ?? Get.width,
              height: height ?? 54.h,
              decoration: BoxDecoration(
                  // color: isDark!
                  //     ? Colors.black.withOpacity(0.5)
                  //     : Colors.white.withOpacity(0.3),
                  ),
              alignment: Alignment.center,
              // child: const CircularProgressIndicator(
              //   color: Colors.white,
              //   strokeWidth: 2,
              // ),
            ),
        ],
      ),
    );
  }

  //basic app bar with only back button
  Widget basicAppBar({void Function()? onTap}) {
    return Container(
      child: Row(
        children: [
          InkWell(
            onTap: onTap ??
                () {
                  Get.back();
                },
            child: Container(
              height: 36,
              width: 36,
              decoration: BoxDecoration(
                color: colors.lightBlueShade,
                shape: BoxShape.circle,
              ),
              child: fetchIcon(Icons.arrow_back),
            ),
          ),
        ],
      ),
    );
  }

  Icon fetchIcon(IconData icons, {size}) {
    return Icon(
      icons,
      color: colors.iconDarkColor,
      size: size ?? 20,
      fill: 1,
    );
  }

  Text mediumText(
      {Color,
      text,
      fontSize,
      textAlign,
      maxLines,
      fontWeight,
      OverFlow = TextOverflow.visible}) {
    return Text(
      text ?? "",
      overflow: TextOverflow.ellipsis,
      textAlign: textAlign,
      maxLines: maxLines,
      softWrap: false,
      style: TextStyle(
          color: Color,
          fontSize: fontSize,
          fontFamily: 'medium',
          overflow: OverFlow,
          fontWeight: fontWeight),
    );
  }

  Widget borderButton(bool isLoading,
      {decoration,
      bool isSelected = false,
      required String eventName,
      required Function() onTap}) {
    return InkWell(
      splashColor: Colors.transparent,
      hoverColor: Colors.transparent,
      highlightColor: Colors.transparent,
      focusColor: Colors.transparent,
      onTap: onTap,
      child: Container(
        width: Get.width,
        height: 45,
        decoration: isSelected
            ? styleAndDecoration.borderButtonDecoration
            : styleAndDecoration.borderlessButtonDecoration,
        alignment: Alignment.center,
        child: regularText(
          text: eventName.tr,
          Color: isSelected ? colors.textButtonColor : colors.darkGreyFont,
        ),
      ),
    );
  }

  AppBar settingAppbar({
    required String title,
    bool iconOnRight = false,
    bool showMyRefferalsText = false,
    bool showMyRequestsText = false,
    VoidCallback? onRightIconTap,
  }) {
    return AppBar(
      backgroundColor: colors.appbar,
      shadowColor: colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(10),
          bottomLeft: Radius.circular(10),
        ),
      ),
      centerTitle: false,

      // Always have a left icon
      leading: Padding(
        padding: const EdgeInsets.only(left: 16.0),
        child: Container(
          height: 30.h,
          width: 30.w,
          decoration: BoxDecoration(
            color: colors.white,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            iconSize: 20,
            icon: Icon(
              Icons.arrow_back, // Always the back icon
              color: colors.black,
            ),
            onPressed: () {
              Get.back();
            },
          ),
        ),
      ),

      title: mediumText(
        text: title,
        fontSize: 16.0,
        Color: AppTheme.isLightTheme.value ? colors.blueColor : colors.white,
        fontWeight: FontWeight.w500,
      ),

      actions: [
        if (iconOnRight)
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Container(
              height: 30.h,
              width: 30.w,
              decoration: BoxDecoration(
                color: colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                iconSize: 20,
                icon: Icon(
                  Icons.add,
                  color: colors.black,
                ),
                onPressed: () {
                  if (onRightIconTap != null) {
                    onRightIconTap();
                    return;
                  }

                  final ctx = Get.context;
                  if (ctx != null) {
                    openHowItWorksSheet(ctx);
                  }
                },
              ),
            ),
          ),
        if (showMyRequestsText || showMyRefferalsText)
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: () {
                showMyRequestsText
                    ? Get.to(() => UserRequestsView())
                    : Get.to(() => MyReferralView());
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text(
                  showMyRequestsText ? "myRequests".tr : "myReferrals".tr,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    height: 1.0,
                    letterSpacing: 0,
                    color: Color(0xFF0098E8),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  //myreferral
  void openHowItWorksSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      // useRootNavigator: true,
      useSafeArea: true,
      builder: (context) {
        return SafeArea(
          top: false,
          left: false,
          right: false,
          bottom: true,
          child: Wrap(
            children: [
              Container(
                margin: EdgeInsets.only(top: 12.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF0E0837),
                      Color(0xFF2C51AD),
                    ],
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(18.r),
                    topRight: Radius.circular(18.r),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                          left: 40.w, top: 20.h, bottom: 20.h, right: 20.w),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              "howToInviteEarnRewards".tr,
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: colors.white,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => Navigator.of(context).pop(),
                            borderRadius: BorderRadius.circular(20.r),
                            child: Container(
                              height: 22.h,
                              width: 22.h,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.close,
                                  size: 18.sp, color: colors.black),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10.h),
                    checkItem(
                      "sendInviteToFriend".tr,
                      "inviteNewFriendsTFM".tr,
                    ),
                    checkItem(
                      "theySignup".tr,
                      "friendDownloadsApp".tr,
                    ),
                    checkItem(
                      "rewardCreditedBoth".tr,
                      "bothGet100Cashback".tr,
                    ),
                    SizedBox(height: 10.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      child: Container(
                        height: 1.h,
                        color: Colors.white.withOpacity(0.12),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      child: SizedBox(
                        width: double.infinity,
                        height: 44.h,
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  colors.buttonGradient1,
                                  colors.buttonGradient2,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Container(
                              alignment: Alignment.center,
                              child: Text(
                                "okGotIt".tr,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                  color: colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget checkItem(String strongText, String normalText) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 14.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(top: 2.h),
            child: Icon(Icons.check, size: 20.sp, color: colors.greenColor),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: strongText,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: colors.white,
                    ),
                  ),
                  TextSpan(
                    text: normalText,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  AppBar viewAllAppbar(
      {required String title, String sourceScreen = "default"}) {
    // Determine the appropriate title based on sourceScreen
    String displayTitle = title;
    if (title == 'All News' && sourceScreen != "default") {
      if (sourceScreen == "loan") {
        displayTitle = "Loan News";
      } else if (sourceScreen == "insurance") {
        displayTitle = "Insurance News";
      } else if (sourceScreen == "accounting") {
        displayTitle = "Accounting News";
      } else if (sourceScreen == "trading") {
        displayTitle = "Trading News";
      } else {
        displayTitle = sourceScreen;
      }
    }

    return AppBar(
      backgroundColor: colors.appbar,
      shadowColor: colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(10),
          bottomLeft: Radius.circular(10),
        ),
      ),
      titleSpacing: 0,
      centerTitle: false,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16.0),
        child: Container(
          height: 30.h,
          width: 30.w,
          decoration: BoxDecoration(
            color: colors.white,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            iconSize: 20,
            icon: Icon(
              Icons.arrow_back,
              color: colors.black,
            ),
            onPressed: () {
              Get.back();
            },
          ),
        ),
      ),
      title: Row(
        children: [
          SizedBox(width: 12.w),
          Flexible(
            child: mediumText(
              text: displayTitle,
              fontSize: 16.0,
              Color:
                  AppTheme.isLightTheme.value ? colors.blueColor : colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildPayBillsPageView({
    required PageController controller,
    required int itemCount,
    double height = 200,
  }) {
    return Container(
      height: height,
      child: PageView.builder(
        controller: controller,
        itemCount: itemCount,
        itemBuilder: (context, index) => NewPayBillsWidget(),
      ),
    );
  }

  Text mediumTextAlignment({colors, text, fontSize}) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: colors ?? colors.liteText,
        fontSize: fontSize,
        fontFamily: 'medium',
      ),
    );
  }

  Text regularText({
    Color,
    text,
    double? fontSize,
    weight,
    textAlign,
    maxLines,
  }) {
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      style: TextStyle(
          color: Color ?? AppTheme.getBrightness(),
          fontSize: fontSize,
          fontFamily: 'regular',
          fontWeight: weight ?? FontWeight.w500),
    );
  }

  Widget dropdown(
      String? value,
      dynamic list,
      void Function(String? value, String? displayValue) onChanged,
      BuildContext context) {
    return GestureDetector(
      onTap: () {
        TextEditingController searchController = TextEditingController();
        RxList filteredList = RxList(list);

        showModalBottomSheet(
          context: context,
          useSafeArea: true,
          //useRootNavigator: true,
          isScrollControlled: true,
          backgroundColor: colors.transparent,
          builder: (context) => SafeArea(
            top: false,
            left: false,
            right: false,
            bottom: true,
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.isLightTheme.value
                      ? colors.white
                      : colors.accountingCatcolor,
                ),
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(vertical: 10.h, horizontal: 3.w),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Header with title and close icon
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            commonWidgets.mediumText(
                              text: "selectBank".tr,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w400,
                              Color: AppTheme.getBrightness(),
                            ),
                            GestureDetector(
                              onTap: () => Get.back(),
                              child: Container(
                                width: 28.w,
                                height: 28.h,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: colors.white,
                                    width: 1.5,
                                  ),
                                ),
                                child: Icon(
                                  Icons.close,
                                  color: AppTheme.getBrightness(),
                                  size: 16.sp,
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 15.h),
                        Container(height: 1.h, color: colors.black),
                        // SizedBox(height: 5.h),

                        TextField(
                          controller: searchController,
                          onChanged: (text) {
                            filteredList.value = list
                                .where((item) => item
                                    .toString()
                                    .toLowerCase()
                                    .contains(text.toLowerCase()))
                                .toList();
                          },
                          decoration: InputDecoration(
                            hintText: "search".tr,
                            prefixIcon: Icon(Icons.search),
                            filled: true,
                            fillColor: AppTheme.isLightTheme.value
                                ? colors.white
                                : colors.accountingSearchcolor,
                            border: OutlineInputBorder(
                              //    borderRadius: BorderRadius.circular(8.r),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        Container(height: 1.h, color: colors.black),
                        SizedBox(height: 1.h),

                        Obx(() {
                          return ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight:
                                  MediaQuery.of(context).size.height * 0.5,
                            ),
                            child: ListView.builder(
                              shrinkWrap: true,
                              physics: const ClampingScrollPhysics(),
                              itemCount: filteredList.length,
                              itemBuilder: (context, index) {
                                final option = filteredList[index]['value'];
                                return InkWell(
                                  onTap: () {
                                    onChanged(filteredList[index]['key'],
                                        filteredList[index]['value']);
                                    Get.back();
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                        vertical: 12.h, horizontal: 8.w),
                                    margin: EdgeInsets.only(bottom: 3.h),
                                    decoration: BoxDecoration(
                                      color: value == option
                                          ? colors.blueColor
                                          : colors.containeraccColor,
                                    ),
                                    child: Row(
                                      children: [
                                        Flexible(
                                          child: commonWidgets.mediumText(
                                            text: option,
                                            Color: Colors.white,
                                            OverFlow: TextOverflow.ellipsis,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 10.h),
        decoration: BoxDecoration(
          color: colors.transparent,
          border: Border.all(
            color: colors.white.withOpacity(0.5),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                value?.isEmpty == true || value == null
                    ? "selectBank".tr
                    : (list.firstWhere(
                          (item) => item['key'] == value,
                          orElse: () => {'value': value},
                        )['value'] ??
                        value),
                style: TextStyle(
                  color: colors.white,
                  fontSize: 14.sp,
                ),
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down,
              color: colors.white,
            ),
          ],
        ),
      ),
    );
  }

  TextField textField({
    String? hintText,
    FocusNode? focusNode,
    TextInputType? keyboardType,
    TextEditingController? controller,
    bool? isActive,
    Widget? suffixIcon,
    int? maxLines,
    int? minLines,
    TextStyle? hintTextStyle,
    String? labelText,
    TextStyle? labelStyle,
    TextStyle? floatingLabelStyle,
    bool? isSecure,
    RxBool? obscure,
    Color? hintColor,
    List<TextInputFormatter>? inputFormat,
    void Function()? onTap,
    Function(String)? onChanged,
    bool? readOnly,
    bool? enabled,
    int? maxLength,
    TextCapitalization textCapitalization = TextCapitalization.none,
    Widget? prefixIcon,
    bool isError = false,
    TextStyle? style,
    InputDecoration? decoration,
    FloatingLabelBehavior? floatingLabelBehavior,
    bool showCounter = true,
    bool isEditMode = false,
  }) {
    final bool isReadOnly = readOnly ?? false;
    Color getBorderColor() {
      if (isEditMode) {
        return colors.white.withOpacity(0.15);
      }
      if (isReadOnly) {
        return colors.white.withOpacity(0.5);
      }
      return AppTheme.isLightTheme.value
          ? colors.borderColor
          : colors.white.withOpacity(0.5);
    }

    Color getFocusedBorderColor() {
      if (isEditMode) {
        return colors.white.withOpacity(0.15);
      }
      if (isReadOnly) {
        return colors.white.withOpacity(0.5);
      }
      return AppTheme.isLightTheme.value ? colors.black : colors.white;
    }

    InputDecoration defaultDecoration = InputDecoration(
      labelText: labelText,
      prefixIcon: prefixIcon,
      labelStyle: TextStyle(
        color: AppTheme.isLightTheme.value
            ? colors.hintTextColor
            : colors.white.withOpacity(0.5),
        fontSize: 16.0.sp,
        fontWeight: FontWeight.w400,
      ),
      focusColor: colors.black,
      floatingLabelStyle: TextStyle(
        color: AppTheme.isLightTheme.value ? colors.black : colors.white,
        fontSize: 16.0,
        fontWeight: FontWeight.w400,
      ),
      floatingLabelBehavior:
          floatingLabelBehavior ?? FloatingLabelBehavior.auto,
      alignLabelWithHint: true,
      enabled: true,
      suffixIcon: suffixIcon,
      prefixIconConstraints: prefixIcon != null
          ? BoxConstraints(minWidth: 25.w, maxWidth: 30.w)
          : null,
      contentPadding: prefixIcon != null
          ? EdgeInsets.symmetric(vertical: 16, horizontal: 8.w)
          : const EdgeInsets.symmetric(vertical: 16, horizontal: 13),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.r),
        borderSide: BorderSide(
          width: 1,
          color: getBorderColor(),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.r),
        borderSide: BorderSide(
          width: 1,
          color: getFocusedBorderColor(),
        ),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.r),
        borderSide: BorderSide(
          width: 1,
          color: isEditMode
              ? colors.white.withOpacity(0.15)
              : (isReadOnly
                  ? colors.white.withOpacity(0.5)
                  : (AppTheme.isLightTheme.value
                      ? colors.black
                      : colors.white)),
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.r),
        borderSide: BorderSide(
          color: isError ? colors.redColor : colors.borderColor,
        ),
      ),
      hintText: hintText,
      hintStyle: TextStyle(
        color: hintColor ??
            (AppTheme.isLightTheme.value
                ? colors.hintTextColor
                : colors.white.withOpacity(0.5)),
        fontSize: 14.0,
        fontWeight: FontWeight.w400,
        fontFamily: "medium",
      ),
      counterText: showCounter ? null : "",
      counterStyle: TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w400,
        color: colors.white.withOpacity(0.5),
      ),
    );

    if (decoration != null) {
      defaultDecoration = defaultDecoration.copyWith(
        hintText: decoration.hintText ?? defaultDecoration.hintText,
        hintStyle: decoration.hintStyle ?? defaultDecoration.hintStyle,
        contentPadding:
            decoration.contentPadding ?? defaultDecoration.contentPadding,
        prefixIconConstraints: decoration.prefixIconConstraints ??
            defaultDecoration.prefixIconConstraints,
      );
    }

    return TextField(
      cursorColor: colors.buttonGradient2,
      controller: controller,
      maxLines: maxLines ?? 1,
      keyboardType: keyboardType,
      onTap: onTap,
      enabled: enabled ?? true,
      readOnly: isReadOnly,
      focusNode: focusNode,
      obscureText: obscure?.value ?? isSecure ?? false,
      style: style ??
          TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
          ),
      onChanged: onChanged,
      obscuringCharacter: "*",
      textCapitalization: textCapitalization,
      inputFormatters: inputFormat,
      maxLength: maxLength,
      decoration: defaultDecoration,
    );
  }

  Widget commonDropdown<T>({
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
    required FocusNode focusNode,
    required String labelText,
    bool isLoading = false,
    double height = 48,
    Color dropdownBackgroundColor = const Color(0xFF2A2A2A),
    String hintText = '',
    TextStyle? hintStyle,
    Color? borderColor,
    FloatingLabelBehavior? floatingLabelBehavior,
  }) {
    if (isLoading) {
      return Container(
        height: height.h,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white, width: 1.5),
          borderRadius: BorderRadius.circular(11.0.r),
        ),
        child: Center(
          child: Text(
            'Loading $labelText...',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w500,
              fontSize: 14.sp,
              color: Colors.white.withOpacity(0.5),
            ),
          ),
        ),
      );
    }

    final bool hasFocus = focusNode.hasFocus;
    return SizedBox(
      height: 52.h,
      child: DropdownButtonFormField2<T>(
        focusNode: focusNode,
        value: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: TextStyle(
            fontSize: 16.sp,
            color: Colors.white,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w400,
          ),
          // contentPadding: EdgeInsets.symmetric(vertical: 9.h, horizontal: 10.w),
          border: _customBorder(hasFocus, borderColor),
          enabledBorder: _customBorder(hasFocus, borderColor),
          focusedBorder: _customBorder(true, borderColor),
          disabledBorder: _customBorder(false, borderColor),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          filled: false,
        ),
        iconStyleData: IconStyleData(
          icon: Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            child: const Icon(
              Icons.keyboard_arrow_down_sharp,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
        dropdownStyleData: DropdownStyleData(
          maxHeight: 250.h,
          decoration: BoxDecoration(
            color: dropdownBackgroundColor,
            borderRadius: BorderRadius.circular(9.0.r),
          ),
          elevation: 2,
          offset: const Offset(0, 0),
          useRootNavigator: true,
        ),
        buttonStyleData: ButtonStyleData(
          height: height.h,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9.0.r),
            color: Colors.transparent,
          ),
          padding: EdgeInsets.zero,
        ),
        hint: Text(
          hintText,
          style: hintStyle ??
              GoogleFonts.poppins(
                fontSize: 14.sp,
                color: Colors.white.withOpacity(0.7),
                fontWeight: FontWeight.w400,
              ),
        ),
        items: items,
        onChanged: onChanged,
      ),
    );
  }

  OutlineInputBorder _customBorder(bool isActive, [Color? borderColor]) {
    final Color color =
        borderColor ?? Colors.white.withOpacity(isActive ? 1.0 : 0.5);
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(9.0.r),
      borderSide: BorderSide(
        color: color,
        width: 1,
      ),
    );
  }

  TextFormField textFieldWatchlist(
      {String? hintText,
      FocusNode? focusNode,
      TextInputType? keyboardType,
      TextEditingController? controller,
      bool? isActive,
      Widget? suffixIcon,
      int? maxLines,
      TextStyle? hintTextStyle,
      String? labelText,
      TextStyle? floatingLabelStyle,
      bool? isSecure,
      Color? hintColor,
      List<TextInputFormatter>? inputFormat,
      void Function()? onTap,
      Function(String)? onChanged,
      bool? readOnly,
      bool? enabled,
      int? maxLength,
      TextCapitalization textCapitalization = TextCapitalization.none,
      Widget? prefixIcon}) {
    return TextFormField(
      cursorColor: colors.blueColor,
      controller: controller,
      maxLines: maxLines ?? 1,
      keyboardType: keyboardType,
      onTap: onTap,
      enabled: enabled ?? true,
      readOnly: readOnly ?? false,
      focusNode: focusNode,
      obscureText: isSecure ?? false,
      onChanged: onChanged,
      obscuringCharacter: "*",
      textCapitalization: textCapitalization,
      style: hintTextStyle,
      inputFormatters: inputFormat,
      maxLength: maxLength,
      decoration: InputDecoration(
        labelText: labelText,
        prefixIcon: prefixIcon,
        labelStyle: TextStyle(
          color: colors.hintTextColor,
          fontSize: 16.0,
        ),
        focusColor: colors.black,
        floatingLabelStyle: TextStyle(
            color: AppTheme.isLightTheme.value ? colors.black : colors.white,
            fontSize: 16.0,
            fontWeight: FontWeight.w400),
        alignLabelWithHint: true,
        enabled: true,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        suffixIcon: suffixIcon,
        contentPadding:
            const EdgeInsets.symmetric(vertical: 16, horizontal: 13),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(
            color:
                AppTheme.isLightTheme.value ? colors.borderColor : colors.white,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(
            color: AppTheme.isLightTheme.value
                ? colors.black
                : colors.lightBlueColor,
          ),
        ),
        hintText: hintText,
        hintStyle: TextStyle(
          color: hintColor ??
              (AppTheme.isLightTheme.value
                  ? colors.hintTextColor
                  : colors.white),
          fontSize: 14.0,
          fontWeight: FontWeight.w400,
          fontFamily: "medium",
        ),
      ),
    );
  }

  TextField profileTextField(
      {String? hintText,
      FocusNode? focusNode,
      TextInputType? keyboardType,
      TextEditingController? controller,
      bool? isActive,
      suffixIcon,
      int? maxLines,
      TextStyle? hintTextStyle,
      String? labelText,
      bool isSecure = false,
      Color? hintColor,
      void Function()? onTap,
      bool? readOnly,
      Widget? prefixIcon}) {
    return TextField(
      controller: controller,
      maxLines: maxLines ?? 1,
      keyboardType: keyboardType,
      onTap: onTap,
      readOnly: readOnly ?? false,
      focusNode: focusNode,
      obscureText: isSecure,
      obscuringCharacter: "*",
      style: hintTextStyle,
      decoration: InputDecoration(
        labelText: labelText,
        prefixIcon: prefixIcon,
        labelStyle: TextStyle(
          color: colors.darkGreyFont.withOpacity(0.6),
          fontSize: 16.0,
        ),
        focusColor: colors.black,
        floatingLabelStyle: TextStyle(
          color: colors.black,
          fontSize: 16.0,
        ),
        alignLabelWithHint: true,
        enabled: true,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        suffixIcon: suffixIcon,
        contentPadding:
            const EdgeInsets.symmetric(vertical: 16, horizontal: 13),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: BorderSide(color: colors.darkGreyFont.withOpacity(0.7)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colors.black),
        ),
        hintText: hintText,
        hintStyle: TextStyle(
          color: hintColor ?? colors.hintTextColor,
          fontSize: 16.0,
          fontFamily: "medium",
        ),
      ),
    );
  }

  Widget colorBalls({
    required Color color,
    required borderColor,
    required Function() onTap,
  }) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        height: 30,
        width: 30,
        decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(50)),
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(50)),
          child: Container(
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }

  InkWell socialButton(
      {required String imagePath,
      required String socialName,
      required Function() onTap}) {
    return InkWell(
      onTap: onTap,
      focusColor: colors.transparent,
      splashColor: colors.transparent,
      hoverColor: colors.transparent,
      highlightColor: colors.transparent,
      child: Container(
        height: 54,
        decoration: BoxDecoration(
            border: Border.all(color: colors.blankFieldBorder),
            borderRadius: BorderRadius.circular(8)),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(imagePath, scale: 4),
            10.width,
            mediumText(
                text: socialName,
                fontSize: 16.0,
                Color: colors.liteText,
                fontWeight: FontWeight.w600),
          ],
        ),
      ),
    );
  }

  Widget scoreContainer({
    required UserModel currentUser,
    required String scoreGrade,
    EdgeInsets? margin,
  }) {
    final LoanController loanController = Get.find<LoanController>();
    return Obx(
      () => Container(
        margin: margin,
        padding: EdgeInsets.only(
          left: Get.width * commonSize.paddingWidth * 0.6,
          right: Get.width * commonSize.paddingWidth * 0.9,
          top: Get.height * commonSize.paddingHeight * 0.6,
          bottom: Get.height * commonSize.paddingHeight * 0.6,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0E0837),
              Color(0xFF2C51AD),
              Color(0xFF0E0837),
            ],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            stops: [0.0, 0.45, 0.9],
          ),
          border: Border.all(
            color: colors.white.withOpacity(0.2),
            width: 1.w,
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // Left side: Welcome text and score
            Expanded(
              flex: 65,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: "${"Welcome".tr},\n",
                          style: styleAndDecoration.richTextStyle.copyWith(
                            color: AppTheme.isLightTheme.value
                                ? colors.onBoardText
                                : colors.white,
                            fontWeight: FontWeight.w400,
                            fontFamily: 'Poppins',
                            fontSize: 16.sp,
                            letterSpacing: 0.8,
                            height: 1,
                          ),
                        ),
                        TextSpan(
                          text:
                              "${(currentUser.nickName == null || currentUser.nickName!.trim().isEmpty) ? (currentUser.firstName ?? "User") : currentUser.nickName}!",
                          style: styleAndDecoration.richTextStyle.copyWith(
                            color: AppTheme.isLightTheme.value
                                ? colors.onBoardText
                                : colors.white,
                            fontWeight: FontWeight.w600,
                            overflow: TextOverflow.ellipsis,
                            fontFamily: 'Poppins',
                            fontSize: 16.sp,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ],
                    ),
                  ),
                  1.height,
                  Padding(
                    padding: EdgeInsets.only(
                      right: Get.width * commonSize.paddingWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (loanController.tfmScoreModel.value?.score != null)
                          RichText(
                            text: TextSpan(
                              text: 'yourFinancialScoreIs'.tr,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w400,
                                fontSize: 12.sp,
                                color: Colors.white,
                              ),
                              children: [
                                TextSpan(
                                  text:
                                      '${loanController.tfmScoreModel.value!.score}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _getScoreColor(
                                      (loanController.tfmScoreModel.value!.score
                                              is num)
                                          ? (loanController.tfmScoreModel.value!
                                                  .score as num)
                                              .toDouble()
                                          : double.tryParse(loanController
                                                  .tfmScoreModel.value!.score
                                                  .toString()) ??
                                              0,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else ...[
                          Text(
                            "calculateYourScore".tr,
                            style: styleAndDecoration.richTextStyle.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w400,
                              color: AppTheme.isLightTheme.value
                                  ? colors.darkText
                                  : colors.white,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          GestureDetector(
                            onTap: () {
                              locator<UserTracing>().trace(
                                  "",
                                  ScreensTracing.tfmScoreScreen,
                                  "Calculate Button Tapped");
                              Get.to(() => CalculateTFMScore());
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 11.w,
                                vertical: 6.h,
                              ),
                              decoration: BoxDecoration(
                                color: colors.mediumBlue,
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "getStarted".tr,
                                    style: TextStyle(
                                      fontFamily: 'Roboto',
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 12.sp,
                                    ),
                                  ),
                                  SizedBox(width: 3.w),
                                  Image.asset(
                                    AssetUrl.arrow_right,
                                    color: colors.white,
                                    width: 20.w,
                                    height: 20.h,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // SizedBox(
            //   width: 0.w,
            // ),
            Expanded(
              flex: 35,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                // crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Container(
                  //   padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  //   decoration: BoxDecoration(
                  //     color: Colors.white,
                  //     borderRadius: BorderRadius.circular(4),
                  //   ),
                  //   child: Text(
                  //     "Great👌",
                  //     style: styleAndDecoration.richTextStyle.copyWith(
                  //       fontSize: 14,
                  //       fontWeight: FontWeight.w500,
                  //       color: colors.onBoardText,
                  //     ),
                  //   ),
                  // ),
                  // SizedBox(height: 2),
                  SizedBox(
                    height: 100.h,
                    child: loanController.tfmScoreModel.value?.score != null
                        ? FinancialScoreGauge(
                            score: (loanController.tfmScoreModel.value!.score
                                    is num)
                                ? (loanController.tfmScoreModel.value!.score
                                        as num)
                                    .toDouble()
                                : double.tryParse(loanController
                                        .tfmScoreModel.value!.score
                                        .toString()) ??
                                    0,
                            status:
                                loanController.tfmScoreModel.value?.status ??
                                    "",
                          )
                        : Image.asset(AssetUrl.creditScore, scale: 2.5),
                  ),
                  // TextButton(
                  //   onPressed: () {},
                  //   child: Container(
                  //     height: 32.h,
                  //     width: 100.w,
                  //     decoration: BoxDecoration(
                  //       gradient: LinearGradient(
                  //         colors: [
                  //           Color(0xffAE89FB),
                  //           Color(0xff824FE3),
                  //         ],
                  //       ),
                  //       borderRadius: BorderRadius.all(
                  //         Radius.circular(22),
                  //       ),
                  //     ),
                  //     child: Row(
                  //       mainAxisAlignment: MainAxisAlignment.center,
                  //       children: [
                  //         Image.asset(
                  //           AssetUrl.kycIcon,
                  //           height: 12,
                  //           width: 12,
                  //         ),
                  //         5.horizontalSpace,
                  //         Text(
                  //           "Verify your KYC",
                  //           style: TextStyle(
                  //               fontSize: 10.sp,
                  //               fontWeight: FontWeight.w500,
                  //               color: colors.white),
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  // )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return const Color(0xFF00D09C);
    if (score >= 60) return const Color(0xFF2081FF);
    if (score >= 40) return const Color(0xFFFFDE20);
    return Colors.red;
  }

  getBalanceColor(String amount) {
    if (amount.startsWith("₹0")) {
      return AppTheme.getBrightness();
    }
    return amount.contains("-")
        ? colors.redFont
        : colors.greenFont; //AppTheme.getBrightness();
  }

  Widget balanceWidget({
    required List<String> param,
    required List<double> amount,
    required List<double> percentage,
    Gradient? gradient,
    Color? backgroundColor,
  }) {
    return _balanceContainer(
      param: param,
      amount: amount,
      gradient: gradient,
      backgroundColor: backgroundColor,
      isFirst: false,
    );
  }

  Future<String> getFormattedDateRange(
      AccountingController accountingController) async {
    List<DateTime> dates =
        await accountingController.getSelectedGroupWiseDate();
    if (dates.isEmpty) return "";

    DateTime endDate = dates.last;
    endDate = endDate.isAfter(DateTime.now()) ? DateTime.now() : endDate;

    return DateFormat("dd MMM yyyy").format(endDate);
  }

  Future<void> showInfoSheet(
    BuildContext context,
    int index,
    AccountingController accountingController,
  ) async {
    final dateRange = await getFormattedDateRange(accountingController);
    final title = (index == 1) ? 'Assets' : 'Liabilities';
    final message = (index == 1)
        ? "Shows the aggregated difference between inflows and outflows (Bank + Cash) for the period $dateRange."
        : "Shows the aggregated difference between inflows and outflows (Credit) for the period $dateRange.";

    showModalBottomSheet(
      context: context,
      backgroundColor: colors.transparent,
      isScrollControlled: true,
      // useRootNavigator: true,
      useSafeArea: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (context) {
        return SafeArea(
          top: false,
          left: false,
          right: false,
          bottom: true,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colors.ScaffoldGradient1, colors.ScaffoldGradient2],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
            ),
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
            child: SafeArea(
              child: categoryInfoContent(title: title, message: message),
            ),
          ),
        );
      },
    );
  }

  Widget categoryInfoContent({required String title, required String message}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 14.sp,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 10.h),
        Text(
          message,
          style: GoogleFonts.poppins(
            fontSize: 12.sp,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget accountBalanceWidget({
    required BuildContext context,
    required List<String> param,
    required List<double> amount,
    required AccountingDashboardController controller, // dashboard controller
    required AccountingController accountingController, // pass this from caller
    Gradient? gradient,
    Color? backgroundColor,
  }) {
    return Container(
      padding: EdgeInsets.all(8.r),
      margin: EdgeInsets.only(top: 10.r),
      decoration: BoxDecoration(
        gradient: gradient,
        color: gradient == null ? backgroundColor : null,
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1.w,
        ),
        borderRadius: BorderRadius.circular(9.r),
      ),
      child: Obx(
        () => controller.isLoading.value
            ? Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  param.length,
                  (index) => Column(
                    children: [
                      SkeletonAvatar(
                        style: SkeletonAvatarStyle(
                          borderRadius: BorderRadius.circular(4.r),
                          width: 80.w,
                          height: 16.h,
                        ),
                      ),
                      5.height,
                      SkeletonAvatar(
                        style: SkeletonAvatarStyle(
                          borderRadius: BorderRadius.circular(4.r),
                          width: 60.w,
                          height: 16.h,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(
                  param.length,
                  (index) {
                    final title = param[index];
                    final value = amount[index];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              title.tr,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w700,
                                fontSize: 12.0.sp,
                              ),
                            ),
                            // SizedBox(width: 4.w),
                            // InkWell(
                            //   onTap: () => showInfoSheet(
                            //     context,
                            //     index + 1,
                            //     accountingController, // forwarded here
                            //   ),
                            //   child: Icon(
                            //     Icons.info_outline,
                            //     color: Colors.white,
                            //     size: 15.r,
                            //   ),
                            // ),
                          ],
                        ),
                        5.height,
                        Text(
                          formatAmount(value),
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                              fontSize: 12.0.sp,
                              color: title == "Inflow"
                                  ? colors.greenFont
                                  : colors.redFont),
                        ),
                      ],
                    );
                  },
                ),
              ),
      ),
    );
  }

  Widget _balanceContainer({
    required List<String> param,
    required List<double> amount,
    Gradient? gradient,
    Color? backgroundColor,
    required bool isFirst,
  }) {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(
          amount.length,
          (index) => Padding(
            padding:
                index == 0 ? EdgeInsets.zero : EdgeInsets.only(left: 8.0.w),
            child: Container(
              height: 68.0.h,
              width: 160.0.w,
              padding: EdgeInsets.only(
                top: 15.h,
              ),
              decoration: BoxDecoration(
                gradient: gradient,
                color: gradient == null ? backgroundColor : null,
                border: Border.all(
                  color: Color(0xffECF5FF).withOpacity(0.15),
                  width: 1.w,
                ),
                borderRadius: BorderRadius.circular(9.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    param[index],
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700, fontSize: 12.0.sp),
                  ),
                  5.height,
                  Text(
                    formatAmount(amount[index]),
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 12.0.sp,
                      color: isFirst
                          ? (amount[index] == 0
                              ? commonWidgets.getBalanceColor(
                                  formatAmount(amount[index]),
                                )
                              : amount[index] > 0
                                  ? colors.greenFont
                                  : colors.redFont)
                          : (index == 0 ? colors.greenFont : colors.redFont),
                    ),
                  ),
                  5.height,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget listviewContainer({
    required String category,
    required var expense,
    required dynamic percentage,
    required Color categoryColor,
    required Color textColor,
    bool isBoxWrapped = true,
  }) {
    print("percentage $percentage");
    double newPercentage = double.parse(percentage.toString()) * 100;
    print("newPercentage ${newPercentage}");
    final double progressBarHeight = 10.0.h;
    final double labelWidth = 50.0.w;
    return Padding(
      padding: EdgeInsets.only(top: 8.0.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                category,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                  fontSize: 12.0.sp,
                  color: Colors.white,
                ),
              ),
              Text(
                formatAmount(expense),
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                  fontSize: 12.0.sp,
                  color: expense < 0 ? colors.redColor : textColor,
                ),
              ),
            ],
          ),
          Container(
            height: 45.0.h,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                /// Progress bar
                Align(
                  alignment: Alignment.center,
                  child: LinearPercentIndicator(
                    lineHeight: 10.0.h,
                    percent: newPercentage.clamp(0.0, 1.0),
                    animationDuration: 1000,
                    barRadius: Radius.circular(10.0.r),
                    animation: true,
                    linearStrokeCap: LinearStrokeCap.butt,
                    linearGradient: const LinearGradient(
                      colors: [Color(0xff00D09C), Color(0xffEB5B3C)],
                    ),
                    backgroundColor: AppTheme.getSecondaryBackground(
                      lightThemecolor: colors.lightBlueShade,
                    ),
                  ),
                ),

                /// Percentage label aligned above progress end
                Align(
                  alignment: Alignment((newPercentage.clamp(0.0, 1.0) * 2) - 1,
                      -0.2), // X aligns left to right; Y moves it above the bar
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: 10.0.w, vertical: 4.0.h),
                    decoration: BoxDecoration(
                      color: (newPercentage * 100) > 0 &&
                              (newPercentage * 100) <= 20
                          ? const Color(0xFF00D09C)
                          : (newPercentage * 100) > 20 &&
                                  (newPercentage * 100) <= 50
                              ? const Color(0xFF15C56A)
                              : (newPercentage * 100) > 50 &&
                                      (newPercentage * 100) <= 70
                                  ? const Color(0xFF64C515)
                                  : Colors.red,
                      borderRadius: BorderRadius.circular(4.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      '${(newPercentage * 100).toStringAsFixed(0)}%',
                      style: GoogleFonts.poppins(
                        color: Colors.black,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget transactionBudgetContainer({
    required BuildContext context,
    required String? parentCategoryId,
    required String? budgetId,
    required String? alertFrequency,
    String? timeFrame,
    bool? isRecurring,
    bool? isLinked,
    required String category,
    required var expense,
    required Color categoryColor,
    required Color textColor,
    required bool isSetting,
    required double totalBudget,
    bool isBoxWrapped = true,
    Function()? onSettingTap,
  }) {
    double percentage = (totalBudget > 0)
        ? expense == null
            ? 0.0
            : (double.parse(expense.toString()) / totalBudget) * 100
        : 0.0;
    percentage = percentage.clamp(0.0, 100.0);
    return percentage.toString() != "NaN" && percentage.toString() != "Infinity"
        ? Container(
            margin: const EdgeInsets.only(bottom: 10),
            height: 75.0.h,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.31],
                colors: [
                  colors.gradientColorr,
                  colors.appbargradientColor,
                ],
              ),
              border: Border.all(
                color: colors.lightBlueShade.withOpacity(0.15),
                width: 1.w,
              ),
              // gradient: LinearGradient(
              //   colors: [colors.gradientBgColor1, colors.gradientBgColor2],
              // ),
              // border: Border.all(
              //   color: colors.white.withOpacity(0.2),
              //   width: 1.w,
              // ),
              borderRadius: BorderRadius.circular(9.r),
            ),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                      left: Get.width * commonSize.paddingWidth * 0.4,
                      right: Get.width * commonSize.paddingWidth,
                      top: 10),
                  child: GestureDetector(
                    onTap: onSettingTap,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                              color: isBoxWrapped
                                  ? categoryColor.withOpacity(0.1)
                                  : colors.transparent,
                              borderRadius: BorderRadius.circular(4)),
                          child: mediumText(
                            text: category,
                            Color: isBoxWrapped
                                ? colors.white
                                : AppTheme.getBrightness(),
                            fontSize: 14.0,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        5.width,
                        mediumText(
                          text: formatAmount(expense ?? "0.0"),
                          Color: colors.redFont,
                          fontSize: 14.0,
                          fontWeight: FontWeight.w600,
                        ),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "/",
                                style: TextStyle(
                                  fontSize: 14.0,
                                  fontWeight: FontWeight.w600,
                                  color: colors.white.withOpacity(0.5),
                                  fontFamily: 'medium',
                                ),
                              ),
                              TextSpan(
                                text: formatAmountWithoutDecimal(totalBudget),
                                style: TextStyle(
                                  fontSize: 14.0,
                                  fontWeight: FontWeight.w600,
                                  color: colors.greenFont,
                                  fontFamily: 'medium',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (timeFrame != null && timeFrame.isNotEmpty)
                          mediumText(
                            text: timeFrame.toUpperCase(),
                            Color: isBoxWrapped
                                ? colors.white.withOpacity(0.7)
                                : AppTheme.getBrightness().withOpacity(0.7),
                            fontSize: 10.0,
                            fontWeight: FontWeight.w400,
                          ),
                        Spacer(),
                        parentCategoryId == null && budgetId == null
                            ? SizedBox()
                            : GestureDetector(
                                onTap: () {
                                  // print("parentCategoryId = = =$parentCategoryId");
                                  final record = {
                                    'name': category,
                                    'amount': totalBudget.toStringAsFixed(0),
                                    'parentCategory': parentCategoryId ?? '',
                                    "budgetId": budgetId ?? '',
                                    'metadata': {
                                      'alertFrequency': alertFrequency ?? 'low',
                                      'timeFrame': timeFrame ?? 'monthly',
                                      'isRecurring': isRecurring ?? false,
                                      'isLinked': isLinked ?? false,
                                    }
                                  };
                                  locator<UserTracing>().trace(
                                      "",
                                      ScreensTracing.editBudgetScreen,
                                      ScreensTracing.budgetScreen.action
                                          .budgetScreenEditButton,
                                      params: {"record": jsonEncode(record)});

                                  Get.toNamed(Routes.ADD_BUDGET_VIEW,
                                      parameters: {
                                        'record': jsonEncode(record),
                                      });
                                },
                                child: Image.asset(
                                  AssetUrl.notesIcon,
                                  scale: 2.5,
                                ),
                              ),
                        10.width,
                        parentCategoryId == null && budgetId == null
                            ? SizedBox()
                            : GestureDetector(
                                onTap: () async {
                                  await commonWidgets.deleteshowAlert(context,
                                      title: LocaleKeys.deleteBudget.tr,
                                      body: LocaleKeys.doYouWantToDeleteBudget
                                          .tr, onOKPressed: () async {
                                    final dashboardController = Get.find<
                                        AccountingDashboardController>();
                                    final budgetController =
                                        Get.find<NewTransactionController>();
                                    final accountingController =
                                        Get.find<AccountingController>();
                                    final addEntriesController =
                                        Get.find<AddEntriesController>();
                                    final selectedDates =
                                        await accountingController
                                            .getSelectedGroupWiseDate();
                                    bool isSucess = await budgetController
                                        .deleteBudget(
                                            budgetId: budgetId.toString(),
                                            dates: selectedDates,
                                            selectedGroup: accountingController
                                                .selectedGroup.value,
                                            accountingController:
                                                accountingController,
                                            addEntriesController:
                                                addEntriesController);

                                    if (isSucess) {
                                      List<DateTime> dates =
                                          await accountingController
                                              .getSelectedGroupWiseDate();

                                      await dashboardController.getWalletReport(
                                          dates,
                                          accountingController
                                              .selectedGroup.value,
                                          accountingController:
                                              accountingController,
                                          force: true);
                                    }
                                  });
                                  // if (isPop) {
                                  //   final budgetController =
                                  //       Get.find<NewTransactionController>();
                                  //   final accountingController =
                                  //       Get.find<AccountingController>();
                                  //   final addEntriesController =
                                  //       Get.find<AddEntriesController>();
                                  //   final selectedDates =
                                  //       await accountingController
                                  //           .getSelectedGroupWiseDate();
                                  //   budgetController.deleteBudget(
                                  //       budgetId: budgetId.toString(),
                                  //       dates: selectedDates,
                                  //       selectedGroup: accountingController
                                  //           .selectedGroup.value,
                                  //       accountingController:
                                  //           accountingController,
                                  //       addEntriesController:
                                  //           addEntriesController);
                                  // }
                                },
                                child: Image.asset(
                                  AssetUrl.bin,
                                  scale: 2.5,
                                ),
                              ),
                      ],
                    ),
                  ),
                ),
                10.height,
                LinearPercentIndicator(
                  linearGradient: LinearGradient(
                    colors: percentage >= 100
                        ? [Colors.red, Colors.red, Colors.red]
                        : percentage <= 50
                            ? [Colors.green, Colors.green, Colors.white]
                            : percentage <= 80
                                ? [Colors.green, Colors.yellow, Colors.white]
                                : [Colors.green, Colors.yellow, Colors.red],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  lineHeight: 10.0,
                  percent: percentage / 100,
                  animationDuration: 3000,
                  restartAnimation: true,
                  animateFromLastPercent: true,
                  barRadius: const Radius.circular(10),
                  widgetIndicator: Container(
                      alignment: Alignment.center,
                      height: 20,
                      width: 40,
                      decoration: BoxDecoration(
                          color: const Color(0xff48A7FF),
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: [
                            BoxShadow(
                                color: colors.black.withOpacity(0.1),
                                blurRadius: 2,
                                spreadRadius: 1.2)
                          ]),
                      child: Text(
                        "${percentage.toStringAsFixed(0)}%",
                        style: TextStyle(fontSize: 12.0, color: colors.white),
                      )),
                  linearStrokeCap: LinearStrokeCap.butt,
                  backgroundColor: isSetting
                      ? colors.lightGreyContainerColor
                      : colors.white.withOpacity(0.5),
                ),
                10.height,
              ],
            ),
          )
        : SizedBox();
  }

  Widget transactionBudgetContainerList(
      {required BuildContext context,
      required String? parentCategoryId,
      required String? budgetId,
      required String? alertFrequency,
      required AccountingController controller,
      required AccountingDashboardController dashboardController,
      String? timeFrame,
      bool? isRecurring,
      bool? isLinked,
      required String category,
      required var expense,
      required Color categoryColor,
      required Color textColor,
      required bool isSetting,
      required double totalBudget,
      bool isBoxWrapped = true,
      Function()? onSettingTap,
      Function()? onChanged}) {
    double percentage = (totalBudget > 0)
        ? expense == null
            ? 0.0
            : (double.parse(expense.toString()) / totalBudget) * 100
        : 0.0;
    percentage = percentage.clamp(0.0, 100.0);

    return percentage.toString() != "NaN" && percentage.toString() != "Infinity"
        ? Obx(() {
            bool showEditDelete = dashboardController.isCurrentMonth.value;

            return Container(
              height: 75.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9.r),
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: onSettingTap,
                    child: Row(
                      children: [
                        mediumText(
                          text: category,
                          Color: isBoxWrapped
                              ? colors.white
                              : AppTheme.getBrightness(),
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        if (isRecurring == true) ...[
                          5.width,
                          Image.asset(
                            AssetUrl.recur_icon,
                            scale: 2.8,
                          ),
                        ],
                        5.width,
                        Spacer(),
                        parentCategoryId == null && budgetId == null
                            ? SizedBox()
                            : Visibility(
                                visible: showEditDelete,
                                child: GestureDetector(
                                  onTap: () async {
                                    final record = {
                                      'name': category,
                                      'amount': totalBudget.toStringAsFixed(0),
                                      'parentCategory': parentCategoryId ?? '',
                                      "budgetId": budgetId ?? '',
                                      'metadata': {
                                        'alertFrequency':
                                            alertFrequency ?? 'low',
                                        'timeFrame': timeFrame ?? 'monthly',
                                        'isRecurring': isRecurring ?? false,
                                        'isLinked': isLinked ?? false,
                                      }
                                    };

                                    var result = await Get.toNamed(
                                        Routes.ADD_BUDGET_VIEW,
                                        parameters: {
                                          'record': jsonEncode(record),
                                        });
                                    if (result == true) {
                                      onChanged!();
                                    }
                                  },
                                  child: Image.asset(
                                    AssetUrl.notesIcon,
                                    scale: 2.5,
                                  ),
                                ),
                              ),
                        10.width,
                        parentCategoryId == null && budgetId == null
                            ? SizedBox()
                            : Visibility(
                                visible: showEditDelete,
                                child: GestureDetector(
                                  onTap: () async {
                                    final localizedMonths = [
                                      LocaleKeys.jan.tr,
                                      LocaleKeys.feb.tr,
                                      LocaleKeys.mar.tr,
                                      LocaleKeys.apr.tr,
                                      LocaleKeys.may.tr,
                                      LocaleKeys.jun.tr,
                                      LocaleKeys.jul.tr,
                                      LocaleKeys.aug.tr,
                                      LocaleKeys.sep.tr,
                                      LocaleKeys.oct.tr,
                                      LocaleKeys.nov.tr,
                                      LocaleKeys.dec.tr,
                                    ];
                                    final monthName = localizedMonths[
                                        DateTime.now().month - 1];

                                    bool isPop = await commonWidgets
                                        .deleteshowAlert(context,
                                            title: LocaleKeys.deleteBudget.tr,
                                            body:
                                                "${LocaleKeys.doYouWantToDeleteYourMonthBudget.tr.replaceAll('{month}', monthName)}");
                                    if (isPop) {
                                      final budgetController =
                                          Get.find<NewTransactionController>();
                                      final accountingController =
                                          Get.find<AccountingController>();
                                      final addEntriesController =
                                          Get.find<AddEntriesController>();
                                      final selectedDates =
                                          await accountingController
                                              .getSelectedGroupWiseDate();
                                      bool result =
                                          await budgetController.deleteBudget(
                                        budgetId: budgetId.toString(),
                                        dates: selectedDates,
                                        selectedGroup: accountingController
                                            .selectedGroup.value,
                                        accountingController:
                                            accountingController,
                                        addEntriesController:
                                            addEntriesController,
                                      );
                                      if (result) {
                                        onChanged!();
                                      }
                                    }
                                  },
                                  child: Image.asset(AssetUrl.bin,
                                      scale: 5, color: colors.buttonGradient2),
                                ),
                              ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      mediumText(
                        text: formatAmount(expense ?? "0.0"),
                        Color: colors.redFont,
                        fontSize: 14.0,
                        fontWeight: FontWeight.w500,
                      ),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: "/ ",
                              style: TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.w600,
                                color: colors.white.withOpacity(0.5),
                                fontFamily: 'medium',
                              ),
                            ),
                            TextSpan(
                              text: formatAmountWithoutDecimal(totalBudget),
                              style: TextStyle(
                                fontSize: 14.0.sp,
                                fontWeight: FontWeight.w400,
                                color: colors.greenFont,
                                fontFamily: 'medium',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  10.height,
                  Row(
                    children: [
                      Expanded(
                        child: LinearPercentIndicator(
                            linearGradient: LinearGradient(
                              colors: percentage >= 100
                                  ? [Colors.red, Colors.red, Colors.red]
                                  : percentage <= 50
                                      ? [
                                          Colors.green,
                                          Colors.green,
                                          Colors.white
                                        ]
                                      : percentage <= 80
                                          ? [
                                              Colors.green,
                                              Colors.yellow,
                                              Colors.white
                                            ]
                                          : [
                                              Colors.green,
                                              Colors.yellow,
                                              Colors.red
                                            ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            lineHeight: 8.0.h,
                            percent: percentage / 100,
                            animationDuration: 3000,
                            restartAnimation: true,
                            animateFromLastPercent: true,
                            barRadius: Radius.circular(10.0.r),
                            padding: EdgeInsets.only(left: 2.w),
                            widgetIndicator: Container(
                                alignment: Alignment.center,
                                height: 20,
                                width: 40,
                                decoration: BoxDecoration(
                                    color: const Color(0xff48A7FF),
                                    borderRadius: BorderRadius.circular(4),
                                    boxShadow: [
                                      BoxShadow(
                                          color: colors.black.withOpacity(0.1),
                                          blurRadius: 2,
                                          spreadRadius: 1.2)
                                    ]),
                                child: Text(
                                  "${percentage.toStringAsFixed(0)}%",
                                  style: TextStyle(
                                      fontSize: 12.0, color: colors.white),
                                )),
                            linearStrokeCap: LinearStrokeCap.butt,
                            backgroundColor: isSetting
                                ? colors.lightGreyContainerColor
                                : colors.linearbar.withOpacity(0.1)),
                      ),
                    ],
                  ),
                ],
              ),
            );
          })
        : SizedBox();
  }

  Widget budgetContainer({
    required var budget,
    required Function onRefresh,
    required String categories,
    required String parentCategoryId,
    required String budgetId,
    required String alertFrequency,
    required var totalBudget,
    required Color categoryColor,
  }) {
    print("parentCategoryId $parentCategoryId");
    print("budgetId $budgetId");
    double percentage = (totalBudget > 0)
        ? budget == null
            ? 0.0
            : (double.parse(budget.toString()) / totalBudget) * 100
        : 0.0; // Handle zero totalBudget case

    percentage = percentage.clamp(0.0, 100.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          categories,
          style: GoogleFonts.poppins(
              fontWeight: FontWeight.w400,
              fontSize: 14.0.sp,
              color: (categoryColor.opacity == 0 ||
                      categoryColor == Colors.transparent)
                  ? Colors.white
                  : Colors.white //: categoryColor,
              ),
        ),
        SizedBox(
          height: 5.h,
        ),
        RichText(
          textAlign: TextAlign.start,
          text: TextSpan(
            children: [
              TextSpan(
                  text: formatAmount(budget ?? "0.0"),
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w500,
                      fontSize: 12.0.sp,
                      color: colors.redFont)),
              TextSpan(
                  text: "/${formatAmountWithoutDecimal(totalBudget ?? "0")}",
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w500,
                      fontSize: 12.0.sp,
                      color: colors.greenFont)),
            ],
          ),
        ),
        10.height,
      ],
    );
  }

  Widget suspenseSummaryCard() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 10.w),
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 12.w),
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.redFont,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Suspense",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w500,
              fontSize: 14.sp,
              color: colors.white,
            ),
          ),
          SizedBox(height: 4.h),
          Row(
            children: [
              Text(
                "4 Suspense Entries",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w400,
                  fontSize: 12.sp,
                  color: colors.white,
                ),
              ),
              Spacer(),
              Text(
                "₹5000.00",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                  fontSize: 12.sp,
                  color: colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String convertMonthYear(String fullMonthYear) {
    try {
      // Create a DateFormat for parsing the full month-year format
      final DateFormat fullFormat = DateFormat('MMMM yyyy');
      // Create a DateFormat for the abbreviated month-year format
      final DateFormat abbreviatedFormat = DateFormat('MMM yyyy');

      // Parse the full month-year string to a DateTime object
      DateTime date = fullFormat.parse(fullMonthYear);

      // Format the DateTime object to abbreviated format
      return abbreviatedFormat.format(date);
    } catch (e) {
      print('Error converting date: $fullMonthYear');
      return fullMonthYear; // Return the original string if parsing fails
    }
  }

  Widget timeGroupDropdown({
    required String selectedValue,
    required List items,
    required Color textColors,
    Color? borderColor,
    required void Function(Object? value) onChange,
    dynamic value,
    double? width,
    double? height,
    double? padding,
    double? fontSize,
  }) {
    return SizedBox(
      height: height ?? 30,
      width: width ?? Get.width * 0.25,
      child: DecoratedBox(
        decoration: BoxDecoration(
            color: textColors,
            border: Border.all(color: borderColor!),
            borderRadius: BorderRadius.circular(8.0.r)),
        child: DropdownButton(
          dropdownColor:
              AppTheme.isLightTheme.value ? colors.white : colors.blueColor,
          padding: EdgeInsets.only(
              top: padding ?? 3,
              left: padding ?? 5,
              right: padding ?? 0,
              bottom: padding ?? 1),
          icon: Icon(Icons.keyboard_arrow_down),
          // iconEnabledColor: colors.hintTextColor,
          // iconDisabledColor: colors.hintTextColor,
          value: value,
          underline: SizedBox(),
          hint: selectedValue.isEmpty
              ? commonWidgets.mediumText(
                  text: "Time".tr,
                  OverFlow: TextOverflow.visible,
                  fontSize: fontSize ?? 10.0,
                  Color: AppTheme.isLightTheme.value
                      ? colors.blueColor
                      : colors.white,
                )
              : commonWidgets.mediumText(
                  text: convertMonthYear(selectedValue),
                  fontSize: fontSize ?? 12.0,
                  fontWeight: FontWeight.w400,
                  Color: AppTheme.isLightTheme.value
                      ? colors.blueColor
                      : colors.white,
                ),
          isExpanded: true,
          iconSize: 25.0,
          iconEnabledColor:
              AppTheme.isLightTheme.value ? colors.blueColor : colors.white,
          iconDisabledColor:
              AppTheme.isLightTheme.value ? colors.blueColor : colors.white,
          style: TextStyle(
              color:
                  AppTheme.isLightTheme.value ? colors.blueColor : colors.white,
              fontSize: fontSize ?? 12),
          items: items.map((value) {
            return DropdownMenuItem(
              value: value,
              onTap: () {
                // controller.selectedAresID.value =
                //     value.serviceAreaId;
                // print(
                //     controller.selectedAresID.value);
                // print("goal Id");
              },
              child: commonWidgets.mediumText(
                  text: value.toString(),
                  fontSize: fontSize ?? 12.0,
                  OverFlow: TextOverflow.visible),
            );
          }).toList(),
          onChanged: onChange,
        ),
      ),
    );
  }

  Widget boxLessDropDown({
    required String selectedValue,
    required List items,
    required Color textColors,
    Color? borderColor,
    required void Function(Object? value) onChange,
    required void Function()? onTap,
  }) {
    return Container(
      height: 30.0.h,
      width: 130.0.w,
      child: DropdownButton(
        dropdownColor:
            AppTheme.isLightTheme.value ? colors.white : colors.blueColor,
        padding: EdgeInsets.only(left: 2),
        icon: Icon(
          Icons.keyboard_arrow_down,
          color: AppTheme.isLightTheme.value ? colors.blueColor : colors.white,
        ),
        // iconEnabledColor: colors.hintTextColor,
        // iconDisabledColor: colors.hintTextColor,
        underline: SizedBox(),
        hint: selectedValue.isEmpty
            ? commonWidgets.mediumText(
                text: "Time".tr,
                OverFlow: TextOverflow.visible,
                fontSize: 14.0,
                Color: AppTheme.isLightTheme.value
                    ? colors.blueColor
                    : colors.white,
                fontWeight: FontWeight.w400)
            : commonWidgets.mediumText(
                text: selectedValue,
                fontSize: 12.0,
                fontWeight: FontWeight.normal,
                Color: AppTheme.isLightTheme.value
                    ? colors.blueColor
                    : colors.white,
                OverFlow: TextOverflow.visible),
        isExpanded: true,
        iconSize: 25.0,
        iconEnabledColor:
            AppTheme.isLightTheme.value ? colors.blueColor : colors.white,
        iconDisabledColor:
            AppTheme.isLightTheme.value ? colors.blueColor : colors.white,
        onTap: onTap,
        style: TextStyle(
            color:
                AppTheme.isLightTheme.value ? colors.blueColor : colors.white,
            fontSize: 12),
        items: items.map((value) {
          return DropdownMenuItem(
            value: value,
            child: commonWidgets.mediumText(
                text: value.toString(),
                fontSize: 12.0,
                OverFlow: TextOverflow.visible),
          );
        }).toList(),
        onChanged: onChange,
      ),
    );
  }

  userAvatar(String? avatarUrl, String firstName, {double radius = 20.0}) {
    return Container(
      width: radius * 2.1,
      height: radius * 2.1,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            colors.settingsGradientColor2,
            colors.settingsGradientColor1,
            colors.settingsGradientColor3,
            colors.settingsGradientColor7,
            colors.settingsGradientColor6,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      padding: EdgeInsets.all(1.5.w),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [
              colors.ScaffoldGradient1,
              colors.ScaffoldGradient2,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: (avatarUrl != null && avatarUrl.isNotEmpty)
            ? ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: Image.network(
                  avatarUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, error, stackTrace) => Center(
                    child: Text(
                      firstName[0].toUpperCase(),
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              )
            : Center(
                child: Text(
                  firstName[0].toUpperCase(),
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Colors.white,
                  ),
                ),
              ),
      ),
    );
  }

  Container cachedNetworkImage({
    height,
    height1,
    width,
    width1,
    fit,
    image,
    circular,
    placeholder,
    clipRRectBorderRadius,
  }) {
    return Container(
      height: height,
      width: width,
      child: ClipRRect(
        borderRadius: clipRRectBorderRadius,
        child: CachedNetworkImage(
          width: width,
          height: height,
          fit: fit,
          imageUrl: image ?? '',
          placeholder: (context, url) => Container(
            decoration: BoxDecoration(
              // color: Colors.transparent,
              borderRadius: BorderRadius.circular(circular),
            ),
            child: image != null
                ? Center(
                    child: SizedBox(),
                  )
                : Container(
                    height: height,
                    width: width,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(circular),
                      image: DecorationImage(
                        fit: BoxFit.cover,
                        image: AssetImage(placeholder),
                      ),
                    ),
                  ),
          ),
          errorWidget: (context, url, error) => Container(
            height: height1,
            width: width1,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(circular),
              image: DecorationImage(
                fit: BoxFit.cover,
                image: AssetImage('assets/placeholder/noBill.png'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  final customIndicator = Center(
    child: SpinKitCircle(
      itemBuilder: (BuildContext context, int index) {
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                colors.blueColor,
              ],
            ),
          ),
        );
      },
    ),
  );

  accountingAppBar(
      {required Function(List<DateTime>, String) onValuesChanged,
      required List<Widget> actions,
      required BuildContext context,
      Widget? leading,
      final Function(List<DateTime>, String)? onChange,
      AccountingController? controller,
      required AccBottomBarController accBottomBarController,
      required SettingsController settingsController}) {
    String? currentUserStr = box.read(PrefsKey.currentUser);

    dynamic currentUserJson = jsonDecode(currentUserStr ?? "");
    UserModel currentUser = UserModel.fromJson(currentUserJson);
    return Container(
      width: Get.width,
      padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 10.h, bottom: 10.h),
      decoration: BoxDecoration(
        color: colors.appbar,
        borderRadius: accBottomBarController.selectedIndex.value == 0
            ? BorderRadius.zero
            : BorderRadius.only(
                bottomLeft: Radius.circular(12.0.r),
                bottomRight: Radius.circular(12.0.r),
              ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SizedBox(
            width: 10.w,
          ),
          currentUser.userType == "TESTER"
              ? GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    locator<UserTracing>().trace(
                        "",
                        ScreensTracing.sideMenuScreen.name,
                        ScreensTracing
                            .sideMenuScreen.action.sideMenuScreenHamburger);
                    Get.to(() => SideMenuScreen(),
                        transition: Transition.leftToRight);
                  },
                  child: Icon(Icons.menu, color: Colors.white, size: 24.h))
              : SizedBox.shrink(),
          GestureDetector(
            onTap: () {
              showDialog(
                barrierDismissible: true,
                context: context,
                builder: (context) {
                  return CustomDateSelectorDialog(
                      onValuesChanged: onValuesChanged);
                },
              );
            },
            child: Container(
              height: 45.0.h,
              margin: EdgeInsets.all(5.0),
              padding: EdgeInsets.all(6.0),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6.0.r),
                  border: Border.all(
                      width: 1.0.w,
                      color: Colors.white.withValues(alpha: 0.35))),
              child: Center(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 2.0.h),
                      child: SvgPicture.asset(
                        "assets/icons/cal.svg",
                        height: 16.0.h,
                        width: 16.0.w,
                      ),
                    ),
                    SizedBox(width: 6.0.w),
                    Padding(
                        padding: EdgeInsets.only(top: 2.0.h),
                        child: Obx(
                          () {
                            return Text(
                              controller?.selectedDateString.value ??
                                  "Select Date",
                              style: GoogleFonts.poppins(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.white),
                            );
                          },
                        )),
                    Icon(
                      Icons.arrow_drop_down,
                      color: Colors.white,
                    )
                  ],
                ),
              ),
            ),
          ),
          SizedBox(width: 4.w),
          SizedBox(
            height: 44.h,
            child: SearchComponent(
              toScreen: "Account Screen",
              width: currentUser.userType == "TESTER" ? 105.0.w : 125.0.w,
              hintText: "${"search".tr}...",
              onTap: onChange,
            ),
          ),
          currentUser.userType == "TESTER"
              ? SizedBox(width: 5.w)
              : SizedBox(width: 7.w),
          InkWell(
            onTap: () {
              locator<UserTracing>().trace(
                  "",
                  ScreensTracing.notificationScreen,
                  "Notification Button Tapped");
              Get.to(() => NotificationScreen());
            },
            child: Obx(() {
              final notifController = Get.find<NotificationController>();

              notifController.NotificationArray.length;
              return Image.asset(
                notifController.hasUnreadNotifications
                    ? AssetUrl.bellNotificationIcon
                    : AssetUrl.notification_appbar_Icon,
                scale: 2.6,
              );
            }),
          ),
          SizedBox(width: 5.w),
          Spacer(),
          ...actions,
          Padding(
            padding: EdgeInsets.only(
                right: Get.width * commonSize.paddingWidth * 0.7),
            child: InkWell(
              onTap: () {
                locator<UserTracing>().trace(
                    "",
                    ScreensTracing.profileScreen.name,
                    ScreensTracing.profileScreen.action.profileScreenButton);
                Get.to(() => const UserProfileView());
                // ?.then((value) {
                //   print("VALUE IS $value");
                //   if (value == true) {
                //     setState(() {
                //       AuthService.getUserDetails();
                //       dashboardController.getSettingsConfig();
                //     });
                //   }
                // });
              },
              child: commonWidgets.userAvatar(
                radius: 20.r,
                settingsController.userAvatar.value.isNotEmpty
                    ? settingsController.userAvatar.value
                    : null,
                currentUser.firstName.toString(),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget addEntriesAppBar({
    required String title,
    required VoidCallback onBackPressed,
  }) {
    return AppBar(
      backgroundColor: colors.appbar,
      elevation: 0,
      automaticallyImplyLeading: false,
      leading: Padding(
        padding: EdgeInsets.only(left: 20.w, bottom: 4.h),
        child: GestureDetector(
          onTap: onBackPressed,
          child: Container(
            height: 32.h,
            width: 32.w,
            decoration: BoxDecoration(
              color: colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_back,
              color: colors.black,
            ),
          ),
        ),
      ),
      title: Text(
        title,
        style:
            GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 16.0.sp),
      ),
      centerTitle: false,
    );
  }

  AppBar settingsAppBar({required String title, UserModel? currentUser}) {
    return AppBar(
      backgroundColor: colors.appbar,
      shadowColor: colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(12.r),
          bottomLeft: Radius.circular(12.r),
        ),
      ),
      titleSpacing: 0,
      centerTitle: false,
      leading: Padding(
        padding: EdgeInsets.only(left: 12.0.w, top: 12.0.h),
        child: Container(
          height: 36.0.h,
          width: 36.0.w,
          decoration:
              BoxDecoration(shape: BoxShape.circle, color: colors.white),
          child: IconButton(
            onPressed: () {
              Get.back();
            },
            icon: Icon(
              Icons.arrow_back,
              color: colors.black,
            ),
          ),
        ),
      ),
      title: Row(
        children: [
          SizedBox(width: 10.0.w),
          Padding(
            padding: EdgeInsets.only(left: 8.0.w, top: 12.0.h),
            child: mediumText(
              text: title,
              fontSize: 16.0.sp,
              Color:
                  AppTheme.isLightTheme.value ? colors.blueColor : colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: EdgeInsets.only(left: 8.0.w, top: 12.0.h),
          child: InkWell(
            onTap: () {
              locator<UserTracing>().trace(
                  "",
                  ScreensTracing.notificationScreen,
                  "Notification Button Tapped");
              Get.to(() => NotificationScreen());
            },
            child: Obx(() {
              final notifController = Get.find<NotificationController>();
              notifController.NotificationArray.length;
              return Image.asset(
                notifController.hasUnreadNotifications
                    ? AssetUrl.bellNotificationIcon
                    : AssetUrl.notification_appbar_Icon,
                scale: 2.5,
              );
            }),
          ),
        ),
        SizedBox(
          width: 8.0.w,
        ),
        Padding(
          padding: EdgeInsets.only(right: 13.0.h, top: 5.0.h),
          child: InkWell(
            onTap: () {
              locator<UserTracing>().trace(
                  "",
                  ScreensTracing.profileScreen.name,
                  ScreensTracing.profileScreen.action.profileScreenButton);
              Get.to(() => const UserProfileView());
            },
            child: (currentUser != null &&
                    currentUser.avatars.isNotEmpty &&
                    currentUser.avatars[0].downloadUrl != null)
                ? CircleAvatar(
                    radius: 20.r,
                    backgroundImage: (currentUser != null &&
                            currentUser.avatars.isNotEmpty &&
                            currentUser.avatars[0].downloadUrl != null)
                        ? NetworkImage(currentUser.avatars[0].downloadUrl!)
                            as ImageProvider
                        : AssetImage(AssetUrl.profile) as ImageProvider,
                    backgroundColor: Colors.transparent,
                  )
                : CircleAvatar(
                    radius: 20.r,
                    backgroundColor: colors.accBottomColor2,
                    child: Center(
                      child: Text(
                        (currentUser?.firstName ?? "")[0].toUpperCase(),
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ],
      toolbarHeight: 80.0.h,
    );
  }

  AppBar utilitiesAppBar({required String title, UserModel? currentUser}) {
    return AppBar(
      backgroundColor: colors.appbar,
      shadowColor: colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(12.r),
          bottomLeft: Radius.circular(12.r),
        ),
      ),
      titleSpacing: 0,
      centerTitle: false,
      leading: Padding(
        padding: EdgeInsets.only(left: 12.0.w, top: 12.0.h),
        child: Container(
          height: 36.0.h,
          width: 36.0.w,
          decoration:
              BoxDecoration(shape: BoxShape.circle, color: colors.white),
          child: IconButton(
            onPressed: () {
              Get.offAll(() => const BottomBarView());
            },
            icon: Icon(
              Icons.arrow_back,
              color: colors.black,
            ),
          ),
        ),
      ),
      title: Row(
        children: [
          SizedBox(width: 10.0.w),
          Padding(
            padding: EdgeInsets.only(left: 8.0.w, top: 12.0.h),
            child: mediumText(
              text: title,
              fontSize: 16.0.sp,
              Color:
                  AppTheme.isLightTheme.value ? colors.blueColor : colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      actions: [
        InkWell(
          onTap: () {
            locator<UserTracing>().trace("", ScreensTracing.notificationScreen,
                "Notification Button Tapped");
            Get.to(() => NotificationScreen());
          },
          child: Obx(() {
            final notifController = Get.find<NotificationController>();
            notifController.NotificationArray.length;
            return Image.asset(
              notifController.hasUnreadNotifications
                  ? AssetUrl.bellNotificationIcon
                  : AssetUrl.notification_appbar_Icon,
              scale: 2.5,
            );
          }),
        ),
        SizedBox(
          width: 8.0.w,
        ),
        Padding(
          padding: EdgeInsets.only(right: 13.0.h, top: 5.0.h),
          child: InkWell(
            onTap: () {
              locator<UserTracing>().trace(
                  "",
                  ScreensTracing.profileScreen.name,
                  ScreensTracing.profileScreen.action.profileScreenButton);
              Get.to(() => const UserProfileView());
            },
            child: (currentUser != null &&
                    currentUser.avatars.isNotEmpty &&
                    currentUser.avatars[0].downloadUrl != null)
                ? CircleAvatar(
                    radius: 20.r,
                    backgroundImage: (currentUser != null &&
                            currentUser.avatars.isNotEmpty &&
                            currentUser.avatars[0].downloadUrl != null)
                        ? NetworkImage(currentUser.avatars[0].downloadUrl!)
                            as ImageProvider
                        : AssetImage(AssetUrl.profile) as ImageProvider,
                    backgroundColor: Colors.transparent,
                  )
                : CircleAvatar(
                    radius: 20.r,
                    backgroundColor: colors.accBottomColor2,
                    child: Center(
                      child: Text(
                        (currentUser?.firstName ?? "")[0].toUpperCase(),
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ],
      toolbarHeight: 80.0.h,
    );
  }

  List<TextSpan> parseText(String text, TextStyle baseStyle) {
    try {
      final List<TextSpan> spans = [];
      final lines = text.split('\n');

      for (int i = 0; i < lines.length; i++) {
        var line = lines[i].trimRight(); // remove trailing spaces
        TextStyle style = baseStyle;

        // Empty line → add line break
        if (line.trim().isEmpty) {
          spans.add(const TextSpan(text: '\n'));
          continue;
        }

        // Detect list item (main or nested)
        final indentMatch = RegExp(r'^(\s*)[\*\-]\s+(.*)').firstMatch(line);

        if (indentMatch != null) {
          final indent = indentMatch.group(1)?.length ?? 0;
          final content = indentMatch.group(2)?.trim() ?? '';

          // Indentation: 4 spaces per level
          final indentSpaces = ' ' * (indent ~/ 2);

          // Parse inline markdown (bold, italic, underline, links)
          final inlineSpans = _parseInlineMarkdownAndLinks(content, baseStyle);

          spans.add(
            TextSpan(
              children: [
                TextSpan(text: '$indentSpaces• ', style: baseStyle),
                ...inlineSpans,
              ],
            ),
          );
        } else {
          // Normal text (non-list lines)
          final inlineSpans = _parseInlineMarkdownAndLinks(line, style);
          spans.addAll(inlineSpans);
        }

        // Only add newline if it’s NOT the last line
        if (i != lines.length - 1) {
          spans.add(const TextSpan(text: '\n'));
        }
      }

      return spans;
    } catch (e) {
      return [TextSpan(text: text, style: baseStyle)];
    }
  }

// Handles inline markdown like **bold**, *italic*, _underline_ and [text](url)
  List<TextSpan> _parseInlineMarkdownAndLinks(
      String text, TextStyle baseStyle) {
    final List<TextSpan> spans = [];

    // Regex for bold, italic, underline, or markdown links
    final RegExp regex = RegExp(
        r'(\[([^\]]+)\]\(([^)]+)\)|\*\*.*?\*\*|\*.*?\*|_.*?_|[^\*_[]+)',
        dotAll: true);

    final matches = regex.allMatches(text);
    for (final match in matches) {
      final part = match.group(0);
      if (part == null || part.isEmpty) continue;

      TextStyle style = baseStyle;

      // Check for link
      if (part.startsWith('[') && part.contains('](') && part.endsWith(')')) {
        final textPart = match.group(2) ?? '';
        final url = match.group(3) ?? '';

        spans.add(TextSpan(
          text: textPart,
          style: style.merge(
            const TextStyle(
              color: Colors.blue,
              decoration: TextDecoration.underline,
            ),
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () {
              if (url.startsWith('http://') || url.startsWith('https://')) {
                launchUrl(Uri.parse(url));
              } else {
                Future.delayed(
                    Duration.zero,
                    () => DeepLink.handleDeepLinkRouting(
                        action: url, fromScreen: "chat"));
              }
            },
        ));
      }
      // Bold
      else if (part.startsWith('**') &&
          part.endsWith('**') &&
          part.length > 4) {
        style =
            baseStyle.merge(GoogleFonts.poppins(fontWeight: FontWeight.bold));
        spans.add(TextSpan(
            text: part.substring(2, part.length - 2).trim(), style: style));
      }
      // Italic
      else if (part.startsWith('*') &&
          part.endsWith('*') &&
          part.length > 2 &&
          !part.startsWith('**')) {
        style =
            baseStyle.merge(GoogleFonts.poppins(fontStyle: FontStyle.italic));
        spans.add(TextSpan(
            text: part.substring(1, part.length - 1).trim(), style: style));
      }
      // Underline
      else if (part.startsWith('_') && part.endsWith('_') && part.length > 2) {
        style = baseStyle
            .merge(GoogleFonts.poppins(decoration: TextDecoration.underline));
        spans.add(TextSpan(
            text: part.substring(1, part.length - 1).trim(), style: style));
      }
      // Normal text
      else {
        spans.add(TextSpan(text: part, style: style));
      }
    }

    return spans;
  }

  AppBar utilityProviderAppBar({
    required TextEditingController controller,
    required String hintText,
  }) {
    return AppBar(
      backgroundColor: colors.appbar,
      shadowColor: colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(12.r),
          bottomLeft: Radius.circular(12.r),
        ),
      ),
      titleSpacing: 0,
      centerTitle: false,
      leading: Padding(
        padding: EdgeInsets.only(left: 12.0.w, top: 12.0.h),
        child: Container(
          height: 36.0.h,
          width: 36.0.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.white,
          ),
          child: IconButton(
            onPressed: () {
              Get.back();
            },
            icon: Icon(
              Icons.arrow_back,
              color: colors.black,
              size: 20.sp,
            ),
          ),
        ),
      ),
      title: Padding(
        padding: EdgeInsets.only(left: 9.0.w, top: 12.0.h),
        child: SizedBox(
          height: 41.0.h,
          width: 267.0.w,
          child: Stack(
            alignment: Alignment.centerRight,
            children: [
              Container(
                height: 41.0.h,
                width: 267.0.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100.0.r),
                  border: Border.all(
                    color: const Color(0xffD1E8FD).withOpacity(0.2),
                    width: 1.0.w,
                  ),
                ),
                child: TextFormField(
                  controller: controller,
                  style: TextStyle(
                    fontSize: 12.0.sp,
                    fontWeight: FontWeight.w400,
                  ),
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      Icons.search,
                      color: colors.blueColor,
                      size: 22.sp,
                    ),
                    prefixIconConstraints: BoxConstraints(
                      minWidth: 32.w,
                      minHeight: 32.h,
                    ),
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 10.0.h,
                      horizontal: 7.0.h,
                    ),
                    hintText: hintText,
                    hintStyle: TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: 10.0.sp,
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, child) {
                  return Visibility(
                    visible: value.text.isNotEmpty,
                    child: GestureDetector(
                      onTap: () {
                        controller.clear();
                      },
                      child: Padding(
                        padding: EdgeInsets.only(right: 8.0.w),
                        child: Image.asset(
                          AssetUrl.utilitycross,
                          width: 16.w,
                          height: 16.h,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        Builder(
          builder: (context) {
            return GestureDetector(
              onTapDown: (TapDownDetails details) {
                final Offset tapPosition = details.globalPosition;
                showCustomMenu(context, tapPosition);
              },
              child: Padding(
                padding: EdgeInsets.only(right: 12.0.w, top: 12.0.h),
                child: SizedBox(
                  width: 23.0.w,
                  height: 33.0.h,
                  child: Icon(
                    Icons.more_vert,
                    color: colors.white,
                    size: 20.sp,
                  ),
                ),
              ),
            );
          },
        ),
      ],
      toolbarHeight: 80.0.h,
    );
  }

  AppBar creditProviderAppBar({
    required TextEditingController controller,
    required String hintText,
  }) {
    return AppBar(
      backgroundColor: colors.appbar,
      shadowColor: colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(12.r),
          bottomLeft: Radius.circular(12.r),
        ),
      ),
      titleSpacing: 0,
      centerTitle: false,
      leading: Padding(
        padding: EdgeInsets.only(left: 12.0.w, top: 12.0.h),
        child: Container(
          height: 36.0.h,
          width: 36.0.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.white,
          ),
          child: IconButton(
            onPressed: () {
              Get.back();
            },
            icon: Icon(
              Icons.arrow_back,
              color: colors.black,
              size: 20.sp,
            ),
          ),
        ),
      ),
      title: Padding(
        padding: EdgeInsets.only(left: 9.0.w, top: 12.0.h),
        child: Row(
          children: [
            SizedBox(
              height: 41.0.h,
              width: 160.0.w,
              child: Stack(
                alignment: Alignment.centerRight,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100.0.r),
                      border: Border.all(
                        color: const Color(0xffD1E8FD).withOpacity(0.2),
                        width: 1.0.w,
                      ),
                    ),
                    child: TextFormField(
                      controller: controller,
                      style: TextStyle(
                        fontSize: 12.0.sp,
                        fontWeight: FontWeight.w400,
                      ),
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.search,
                          color: colors.blueColor,
                          size: 22.sp,
                        ),
                        prefixIconConstraints: BoxConstraints(
                          minWidth: 32.w,
                          minHeight: 32.h,
                        ),
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          vertical: 10.0.h,
                          horizontal: 7.0.h,
                        ),
                        hintText: hintText,
                        hintStyle: TextStyle(
                          fontWeight: FontWeight.w400,
                          fontSize: 10.0.sp,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controller,
                    builder: (context, value, child) {
                      return Visibility(
                        visible: value.text.isNotEmpty,
                        child: GestureDetector(
                          onTap: () {
                            controller.clear();
                          },
                          child: Padding(
                            padding: EdgeInsets.only(right: 8.0.w),
                            child: Image.asset(
                              AssetUrl.utilitycross,
                              width: 16.w,
                              height: 16.h,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.0.w),
            GestureDetector(
              onTap: () {
                locator<UserTracing>()
                    .trace("", "Credit Card Bank Screen", " Button Tapped");
                Get.to(() => CreditCardBanks());
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 7.5.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.0.r),
                  color: colors.mediumBlue,
                ),
                child: Row(
                  children: [
                    Text(
                      "Add Card",
                      style: TextStyle(
                        color: colors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Icon(
                      Icons.keyboard_arrow_right_rounded,
                      color: Colors.white,
                      size: 18.sp,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        Builder(
          builder: (context) {
            return GestureDetector(
              onTapDown: (TapDownDetails details) {
                final Offset tapPosition = details.globalPosition;
                showCustomMenu(context, tapPosition);
              },
              child: Padding(
                padding: EdgeInsets.only(right: 12.0.w, top: 12.0.h),
                child: SizedBox(
                  width: 23.0.w,
                  height: 33.0.h,
                  child: Icon(
                    Icons.more_vert,
                    color: colors.white,
                    size: 20.sp,
                  ),
                ),
              ),
            );
          },
        ),
      ],
      toolbarHeight: 80.0.h,
    );
  }

  AppBar searchComponentAppBar({
    required TextEditingController controller,
    required String hintText,
  }) {
    return AppBar(
      backgroundColor: colors.appbar,
      shadowColor: colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(12.r),
          bottomLeft: Radius.circular(12.r),
        ),
      ),
      titleSpacing: 0,
      centerTitle: false,
      leading: Padding(
        padding: EdgeInsets.only(left: 12.0.w, top: 5.h, bottom: 5.h),
        child: Container(
          height: 36.0.h,
          width: 36.0.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.white,
          ),
          child: IconButton(
            onPressed: () {
              Get.back();
            },
            icon: Icon(
              Icons.arrow_back,
              color: colors.black,
            ),
          ),
        ),
      ),
      title: Padding(
        padding: EdgeInsets.only(left: 9.0.w, right: 10.w),
        child: Container(
          height: 42.0.h,
          width: 267.0.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100.0.r),
            border: Border.all(
              color: const Color(0xffD1E8FD).withOpacity(0.2),
              width: 1.0.w,
            ),
          ),
          child: TextFormField(
            style: TextStyle(
              fontSize: 12.0.sp,
              fontWeight: FontWeight.w400,
            ),
            cursorColor: colors.blueColor,
            controller: controller,
            decoration: InputDecoration(
              prefixIcon: Icon(
                Icons.search,
                color: colors.blueColor,
                size: 26.r,
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: Get.width * 0.04,
                vertical: Get.height * 0.014,
              ),
              hintText: hintText,
              hintStyle: TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: 12.0.sp,
              ),
              border: InputBorder.none,
            ),
          ),
        ),
      ),
    );
  }

  void showCustomMenu(BuildContext context, Offset position) {
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;

    showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(position.dx + 4, position.dy + 25, 0, 0),
        Offset.zero & overlay.size,
      ),
      color: colors.iconContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      items: [
        PopupMenuItem<String>(
          value: 'faq',
          height: 40,
          child: Text(
            'FAQ',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14.0.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        PopupMenuItem<String>(
          value: 'help',
          height: 40,
          child: Text(
            'Get Help',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14.0.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        PopupMenuItem<String>(
          value: 'feedback',
          height: 40,
          child: Text(
            'Send Feedback',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14.0.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    ).then((value) {
      switch (value) {
        case 'faq':
          {
            locator<UserTracing>()
                .trace("", ScreensTracing.faqScreen, "Faq Button Tapped");
            Get.to(() => FaqView());
          }
          break;
        case 'help':
          {
            locator<UserTracing>()
                .trace("", ScreensTracing.helpScreen, "Help Button Tapped");
            Get.to(() => HelpView());
          }
          break;
        case 'feedback':
          {
            locator<UserTracing>().trace(
                "", ScreensTracing.feedbackScreen, "Feedback Button Tapped");
            Get.to(() => FeedbackView());
          }
          break;
      }
    });
  }

  Color generateColorFromString(String input) {
    final hash = input.codeUnits
        .fold(0, (prev, char) => (prev * 31 + char) & 0x7FFFFFFF);
    final hue = (hash % 360).toDouble();
    return HSLColor.fromAHSL(1.0, hue, 0.55, 0.88).toColor();
  }

  Color darkenColor(Color color, [double amount = 0.3]) {
    final hsl = HSLColor.fromColor(color);
    final darkened =
        hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return darkened.toColor();
  }

  AppBar rechargeDetailAppBar({
    String? mobileNo,
    String? contactName,
    String? operatorCode,
    String? circleCode,
  }) {
    final bgColor = operatorCode != null && operatorCode.isNotEmpty
        ? generateColorFromString(operatorCode)
        : Colors.white.withOpacity(0.2);
    return AppBar(
      backgroundColor: colors.appbar,
      shadowColor: colors.transparent,
      toolbarHeight: 80.0.h,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(12.r),
          bottomLeft: Radius.circular(12.r),
        ),
      ),
      titleSpacing: 0,
      centerTitle: false,
      leading: Padding(
        padding: EdgeInsets.only(left: 12.0.w),
        child: Container(
          height: 36.0.h,
          width: 36.0.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.white,
          ),
          child: IconButton(
            onPressed: () {
              Get.back();
            },
            icon: Icon(
              Icons.arrow_back,
              color: colors.black,
            ),
          ),
        ),
      ),
      title: Padding(
        padding: EdgeInsets.only(left: 8.0.w, right: 8.0.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              height: 48.0.h,
              width: 48.0.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: operatorCode != null && operatorCode.isNotEmpty
                    ? generateColorFromString(operatorCode)
                    : Colors.white.withOpacity(0.2),
              ),
              child: Text(
                (operatorCode?.isNotEmpty ?? false)
                    ? operatorCode![0].toUpperCase()
                    : '',
                style: GoogleFonts.poppins(
                  fontSize: 18.0.sp,
                  color: darkenColor(bgColor),
                ),
              ),
            ),
            SizedBox(width: 12.0.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4.0.w,
                    children: [
                      Text(
                        contactName ?? "",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w400,
                          fontSize: 14.0.sp,
                        ),
                      ),
                      Text(
                        mobileNo ?? "",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 14.0.sp,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6.0.h),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "${operatorCode ?? ''}${(circleCode?.isNotEmpty ?? false) ? ' / $circleCode' : ''}",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                          fontSize: 14.0.sp,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          Get.back();
                        },
                        child: Text(
                          "Change",
                          style: GoogleFonts.poppins(
                            fontSize: 14.0.sp,
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSize simpleAppBar({required String title}) {
    return PreferredSize(
        preferredSize: Size.fromHeight(70.h),
        child: ClipRRect(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(12.r),
            bottomRight: Radius.circular(12.r),
          ),
          child: AppBar(
              backgroundColor: colors.appbar,
              shadowColor: colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                  bottomRight: Radius.circular(12.r),
                  bottomLeft: Radius.circular(12.r),
                ),
              ),
              titleSpacing: 0,
              centerTitle: false,
              leading: Padding(
                padding: EdgeInsets.only(left: 15.0.w),
                child: Container(
                  height: 32.0.h,
                  width: 32.0.w,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle, color: colors.white),
                  child: IconButton(
                    onPressed: () {
                      Get.back();
                    },
                    icon: Icon(
                      Icons.arrow_back,
                      color: colors.black,
                    ),
                  ),
                ),
              ),
              title: Padding(
                padding: EdgeInsets.only(left: 12.0.w),
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                      fontSize: 16.0.sp, fontWeight: FontWeight.w500),
                ),
              )),
        ));
  }

  AppBar electricityProviderDetailAppBar({required String title}) {
    return AppBar(
      backgroundColor: colors.appbar,
      shadowColor: colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(12.r),
          bottomLeft: Radius.circular(12.r),
        ),
      ),
      titleSpacing: 0,
      centerTitle: false,
      leading: Padding(
        padding: EdgeInsets.only(left: 12.0.w),
        child: Container(
          height: 36.0.h,
          width: 36.0.w,
          margin: EdgeInsets.symmetric(vertical: 12.0.h),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.white,
          ),
          child: IconButton(
            onPressed: () {
              Get.back();
            },
            icon: Icon(
              Icons.arrow_back,
              color: colors.black,
              size: 20.sp,
            ),
          ),
        ),
      ),
      title: Padding(
        padding: EdgeInsets.only(left: 9.0.w, right: 8.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 14.0.sp,
                fontWeight: FontWeight.w500,
                color: colors.white,
              ),
            ),
            SizedBox(height: 2.0.h),
            Text(
              "Bharat Connect",
              style: GoogleFonts.poppins(
                fontSize: 12.0.sp,
                fontWeight: FontWeight.w400,
                color: colors.white,
              ),
            ),
          ],
        ),
      ),
      actions: [
        Builder(
          builder: (context) {
            return GestureDetector(
              onTapDown: (TapDownDetails details) {
                final Offset tapPosition = details.globalPosition;
                showCustomMenu(context, tapPosition);
              },
              child: Padding(
                padding: EdgeInsets.only(right: 12.0.w),
                child: SizedBox(
                  width: 23.0.w,
                  height: 33.0.h,
                  child: Icon(
                    Icons.more_vert,
                    color: colors.white,
                    size: 20.sp,
                  ),
                ),
              ),
            );
          },
        ),
      ],
      toolbarHeight: 80.0.h,
    );
  }

  Future<bool> showAlert(
    BuildContext context, {
    required String title,
    String? body,
    String? cancelButtonText,
    String? okButtonText,
    void Function()? onOKPressed,
    void Function()? onCancelPressed,
    Color? okButtonColor,
  }) async {
    return await showDialog(
          barrierDismissible: false,
          context: context,
          builder: (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15.r),
            ),
            elevation: 0,
            backgroundColor: colors.ScaffoldGradient1,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colors.ScaffoldGradient1, colors.ScaffoldGradient2],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(15.r),
              ),
              padding: EdgeInsets.symmetric(vertical: 26.h, horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                      color: colors.white,
                    ),
                  ),
                  if (body != null) ...[
                    SizedBox(height: 4.h),
                    Text(
                      body,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: colors.white,
                        fontWeight: FontWeight.w400,
                      ),
                      // textAlign: TextAlign.center,
                    ),
                  ],
                  SizedBox(height: 15.h),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () =>
                              onCancelPressed ?? Navigator.pop(context, false),
                          style: TextButton.styleFrom(
                            backgroundColor: colors.transparent,
                            foregroundColor: colors.white,
                            side: BorderSide(color: colors.white),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),

                          // style: TextButton.styleFrom(
                          //   backgroundColor: colors.blueColor,
                          //   foregroundColor: colors.white,
                          //   shape: RoundedRectangleBorder(
                          //     borderRadius: BorderRadius.circular(10.r),
                          //   ),
                          //   padding: EdgeInsets.symmetric(vertical: 12.h),
                          // ),
                          child: Text(
                            cancelButtonText ?? "no".tr,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12.sp,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: TextButton(
                          onPressed:
                              onOKPressed ?? () => Navigator.pop(context, true),
                          style: TextButton.styleFrom(
                            backgroundColor: okButtonColor ?? colors.blueColor,
                            foregroundColor: colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),

                          // style: TextButton.styleFrom(
                          //   backgroundColor: colors.transparent,
                          //   foregroundColor: colors.white,
                          //   side: BorderSide(color: colors.white),
                          //   shape: RoundedRectangleBorder(
                          //     borderRadius: BorderRadius.circular(10.r),
                          //   ),
                          //   padding: EdgeInsets.symmetric(vertical: 12.h),
                          // ),
                          child: Text(
                            okButtonText ?? "yes".tr,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14.sp,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ) ??
        false;
  }

  Future<bool> showAlertbuttonone(
    BuildContext context, {
    required String title,
    String? body,
    String? cancelButtonText,
    String? okButtonText,
    void Function()? onOKPressed,
  }) async {
    assert(
      !(okButtonText != null && cancelButtonText != null),
      '####Cannot provide both okButtonText and cancelButtonText.#####',
    );

    return await showDialog(
          barrierDismissible: false,
          context: context,
          builder: (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15.r),
            ),
            elevation: 0,
            backgroundColor: Colors.transparent,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colors.ScaffoldGradient1, colors.ScaffoldGradient2],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(15.r),
              ),
              padding: EdgeInsets.symmetric(vertical: 26.h, horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w900,
                      color: colors.white,
                    ),
                  ),
                  if (body != null) ...[
                    SizedBox(height: 4.h),
                    Text(
                      body,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: colors.white,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                  SizedBox(height: 15.h),
                  // Conditional button rendering based on what's provided
                  if (okButtonText != null) ...[
                    // Show only OK button (full width)
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed:
                            onOKPressed ?? () => Navigator.pop(context, true),
                        style: TextButton.styleFrom(
                          backgroundColor: colors.blueColor,
                          foregroundColor: colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                        ),
                        child: Text(
                          okButtonText,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12.sp,
                          ),
                        ),
                      ),
                    ),
                  ] else if (cancelButtonText != null) ...[
                    // Show only Cancel button (full width)
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        style: TextButton.styleFrom(
                          backgroundColor: colors.transparent,
                          foregroundColor: colors.white,
                          side: BorderSide(color: colors.white),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                        ),
                        child: Text(
                          cancelButtonText,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12.sp,
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    // Default: Show only OK button with default text (full width)
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed:
                            onOKPressed ?? () => Navigator.pop(context, true),
                        style: TextButton.styleFrom(
                          backgroundColor: colors.blueColor,
                          foregroundColor: colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                        ),
                        child: Text(
                          "OK",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12.sp,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ) ??
        false;
  }

  Future<bool> emailshowAlert(
    BuildContext context, {
    required String title,
    String? body,
    void Function()? onOKPressed,
    String? cancelText,
    String? continueText,
  }) async {
    return await showDialog(
          barrierDismissible: false,
          context: context,
          builder: (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15.r),
            ),
            elevation: 0,
            backgroundColor: Colors.transparent,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colors.ScaffoldGradient1, colors.ScaffoldGradient2],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(15.r),
              ),
              padding: EdgeInsets.symmetric(vertical: 26.h, horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w900,
                      color: colors.white,
                    ),
                  ),
                  if (body != null) ...[
                    SizedBox(height: 4.h),
                    Text(
                      body,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: colors.white,
                        fontWeight: FontWeight.w400,
                      ),
                      // textAlign: TextAlign.center,
                    ),
                  ],
                  SizedBox(height: 15.h),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          style: TextButton.styleFrom(
                            backgroundColor: colors.transparent,
                            foregroundColor: colors.white,
                            side: BorderSide(color: colors.white),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),
                          child: Text(
                            cancelText ?? "Cancel",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12.sp,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: TextButton(
                          onPressed:
                              onOKPressed ?? () => Navigator.pop(context, true),
                          style: TextButton.styleFrom(
                            backgroundColor: colors.blueColor,
                            foregroundColor: colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),
                          child: Text(
                            continueText ?? "Continue",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12.sp,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ) ??
        false;
  }

  Widget deleteAccountDialog({
    required TextEditingController reasonController,
    required VoidCallback onCancel,
    required VoidCallback onDelete,
    bool isSubmitting = false,
  }) {
    final RxBool isDeleteEnabled = false.obs;

    void textListener() {
      isDeleteEnabled.value = reasonController.text.trim().isNotEmpty;
    }

    reasonController.removeListener(textListener);
    reasonController.addListener(textListener);

    return WillPopScope(
      onWillPop: () async {
        reasonController.removeListener(textListener);
        return true;
      },
      child: GestureDetector(
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
          elevation: 0,
          backgroundColor: colors.ScaffoldGradient1,
          child: SingleChildScrollView(
            child: Obx(() {
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      colors.ScaffoldGradient1,
                      colors.ScaffoldGradient2
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(15.r),
                ),
                padding: EdgeInsets.symmetric(vertical: 26.h, horizontal: 20.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'requestToDeleteAccount'.tr,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: colors.white,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'deleteDescription'.tr,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: colors.white.withOpacity(0.9),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'reason'.tr,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: colors.white,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    TextField(
                      controller: reasonController,
                      maxLines: 4,
                      maxLength: 2000,
                      style: TextStyle(
                        color: colors.white,
                        fontSize: 12.sp,
                        height: 1.4,
                      ),
                      decoration: InputDecoration(
                        counterText: "",
                        hintText:
                            'describeYourReason'.tr == 'describeYourReason'
                                ? 'Describe your reason deleting your account'
                                : 'describeYourReason'.tr,
                        hintStyle: TextStyle(
                          color: colors.white.withOpacity(0.6),
                          fontSize: 12.sp,
                        ),
                        filled: true,
                        fillColor: colors.transparent,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 12.h,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide(
                            color: colors.white.withOpacity(0.4),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide(
                            color: colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 18.h),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: onCancel,
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              foregroundColor: colors.white,
                              side: BorderSide(color: colors.white),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                            ),
                            child: Text(
                              ("cancel".tr == "cancel") ? "No".tr : "cancel".tr,
                              style: TextStyle(
                                fontSize: 12.sp,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: TextButton(
                            onPressed: isDeleteEnabled.value ? onDelete : null,
                            style: TextButton.styleFrom(
                              backgroundColor: isDeleteEnabled.value
                                  ? colors.redColor
                                  : colors.redColor.withOpacity(0.3),
                              foregroundColor: colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                            ),
                            child: isSubmitting
                                ? SizedBox(
                                    height: 16.h,
                                    width: 16.w,
                                    child: CircularProgressIndicator(
                                      color: colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    // Use localized delete text
                                    "delete".tr == "delete"
                                        ? "Delete"
                                        : "delete".tr,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Future<bool> deleteshowAlert(
    BuildContext context, {
    required String title,
    String? body,
    void Function()? onOKPressed,
  }) async {
    return await showDialog(
          barrierDismissible: false,
          context: context,
          builder: (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            elevation: 0,
            backgroundColor: Colors.transparent,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colors.ScaffoldGradient1, colors.ScaffoldGradient2],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(15),
              ),
              padding: EdgeInsets.symmetric(vertical: 26.h, horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w900,
                      color: colors.white,
                    ),
                  ),
                  if (body != null) ...[
                    SizedBox(height: 4.h),
                    Text(
                      body,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: colors.white,
                        fontWeight: FontWeight.w400,
                      ),
                      // textAlign: TextAlign.center,
                    ),
                  ],
                  SizedBox(height: 15.h),
                  Row(
                    children: [
                      // Cancel Button - Outlined
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            foregroundColor: colors.white,
                            side: BorderSide(color: colors.white),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),
                          child: Text(
                            "cancel".tr,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12.sp,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),

                      Expanded(
                        child: TextButton(
                          onPressed:
                              onOKPressed ?? () => Navigator.pop(context, true),
                          style: TextButton.styleFrom(
                            backgroundColor: colors.redColor,
                            foregroundColor: colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),
                          child: Text(
                            "delete".tr,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12.sp,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ) ??
        false;
  }

  PreferredSizeWidget tradingAppBar({
    required String title,
    required VoidCallback onBackTap,
  }) {
    return PreferredSize(
      preferredSize: Size.fromHeight(70.h),
      child: AppBar(
        backgroundColor: colors.appbar,
        elevation: 0,
        automaticallyImplyLeading: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
          ),
        ),
        leading: Padding(
          padding: EdgeInsets.all(8.r),
          child: GestureDetector(
            onTap: onBackTap,
            child: Container(
              padding: EdgeInsets.all(8.r),
              decoration: BoxDecoration(
                color: colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_back,
                color: colors.black,
              ),
            ),
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  void showCustomToast(
    BuildContext context, {
    required String message,
    required Widget icon,
    Color? backgroundColor,
    Color? textColor,
    Color iconBackgroundColor = Colors.white,
    double iconContainerSize = 18, // Circle size
    double iconSize = 16, // Icon size
    Duration duration = const Duration(seconds: 2),
    ToastGravity gravity = ToastGravity.BOTTOM,
  }) {
    FToast fToast = FToast();
    fToast.init(context);

    backgroundColor ??= colors.white;
    textColor ??= colors.accountingCatcolor;

    fToast.showToast(
      gravity: gravity,
      toastDuration: duration,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 20.w),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: colors.black.withOpacity(0.1),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: iconContainerSize,
              width: iconContainerSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: iconBackgroundColor,
              ),
              alignment: Alignment.center,
              child: IconTheme(
                data: IconThemeData(size: iconSize),
                child: icon,
              ),
            ),
            SizedBox(width: 8.w),
            Flexible(
              child: Text(
                message,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w400,
                  fontSize: 14.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showUtilityNoDueToast(BuildContext context) {
    final overlay = Overlay.of(context);
    OverlayEntry? overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        bottom: 50.h,
        left: 10.h,
        right: 10.h,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: colors.utilityToastColor,
              borderRadius: BorderRadius.circular(13.r),
            ),
            child: Row(
              children: [
                const Icon(Icons.info, color: Colors.blue),
                SizedBox(width: 5.h),
                Expanded(
                  child: Text(
                    'There are currently no outstanding bills.',
                    style: TextStyle(fontSize: 12.sp, color: Colors.black),
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    maxLines: 1,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    if (overlayEntry != null && overlayEntry!.mounted) {
                      overlayEntry!.remove();
                    }
                  },
                  child: const Icon(Icons.close, color: Colors.black),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    overlay.insert(overlayEntry);
    Future.delayed(const Duration(seconds: 5), () {
      if (overlayEntry != null && overlayEntry!.mounted) {
        overlayEntry!.remove();
      }
    });
  }

  String formatMaskedAccountLabel(String? label) {
    if (label == null || !label.contains("-")) return label ?? "";

    List<String> parts = label.split("-");
    if (parts.length < 2) return label;

    String title = parts.sublist(0, parts.length - 1).join("-").trim();
    String accountPart = parts.last.trim();

    if (accountPart.length < 3) return "$title - XXXX";

    final int digitsToShow = accountPart.length >= 4 ? 4 : 3;
    String last = accountPart.substring(accountPart.length - digitsToShow);
    return "$title -  $last";
  }

  String formatMaskedSubAccountName(String? subCategoryName) {
    if (subCategoryName == null || !subCategoryName.contains("-")) {
      return subCategoryName ?? '';
    }

    List<String> parts = subCategoryName.split("-");
    if (parts.length < 2) return subCategoryName;

    String title = parts.sublist(0, parts.length - 1).join("-").trim();
    String accountPart = parts.last.trim();

    if (accountPart.length < 3) {
      return "$title - XXXX";
    }

    final int digitsToShow = accountPart.length >= 4 ? 4 : 3;
    String last = accountPart.substring(accountPart.length - digitsToShow);
    return "$title - XXXX $last";
  }

  String formatSubAccountNameWithoutMask(String? subCategoryName) {
    if (subCategoryName == null || !subCategoryName.contains("-")) {
      return subCategoryName ?? '';
    }

    List<String> parts = subCategoryName.split("-");
    if (parts.length < 2) return subCategoryName;

    String title = parts.sublist(0, parts.length - 1).join("-").trim();
    String accountPart = parts.last.trim();

    //  Show only last 4 digits
    if (accountPart.length >= 4) {
      String last4 = accountPart.substring(accountPart.length - 4);
      return "$title - $last4";
    }
    return "$title - $accountPart";
  }

//Used for highlighting the items
  InputDecoration dropdownDecoration(String label, {bool isActive = false}) {
    final double inactiveOpacity = 0.3;

    final borderColor =
        isActive ? Colors.white : Colors.white.withOpacity(inactiveOpacity);

    final labelColor = isActive
        ? Colors.white
        : Colors.white.withOpacity(inactiveOpacity + 0.1);

    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: labelColor),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(color: borderColor, width: 1.0),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: const BorderSide(color: Colors.white, width: 1.0),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(color: borderColor, width: 1.0),
      ),
      filled: true,
      fillColor: Colors.transparent,
    );
  }

//When no data is present - show this
  Widget noDataWidget({
    required double height,
    String message = "noDataFound",
  }) {
    return Container(
      height: height.h,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            "assets/images/no_stats.png",
            height: 97.0.h,
            width: 107.0.w,
          ),
          Text(
            message.tr,
            style: GoogleFonts.roboto(
              fontWeight: FontWeight.w500,
              fontSize: 16.0.sp,
            ),
          ),
        ],
      ),
    );
  }

  String fileNameFromUrl(String url) {
    try {
      if (url.isEmpty) return "";
      final uri = Uri.parse(url);
      String path = uri.path;
      if (path.isEmpty) return url;
      final segments = path.split('/');
      String last = segments.isNotEmpty ? segments.last : path;
      return last.isNotEmpty ? last : url;
    } catch (e) {
      return url;
    }
  }

  showPermissionDialog(BuildContext context, String permissionName) async {
    await Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.r),
        ),
        elevation: 0,
        backgroundColor: colors.ScaffoldGradient1,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [colors.ScaffoldGradient1, colors.ScaffoldGradient2],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(15.r),
          ),
          padding: EdgeInsets.symmetric(vertical: 26.h, horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$permissionName Permission Required',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: colors.white,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                '$permissionName permission is required to capture photos. Please enable it in app settings to continue.',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: colors.white,
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: 15.h),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Get.back(),
                      style: TextButton.styleFrom(
                        backgroundColor: colors.transparent,
                        foregroundColor: colors.white,
                        side: BorderSide(color: colors.white),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        Get.back();
                        openAppSettings();
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: colors.blueColor,
                        foregroundColor: colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                      ),
                      child: Text(
                        'Open Settings',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }
}

class GradientUnderlineTabIndicator extends Decoration {
  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) {
    return _GradientUnderlinePainter();
  }
}

class _GradientUnderlinePainter extends BoxPainter {
  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final double indicatorWidth = configuration.size!.width + 40;
    final double leftOffset = offset.dx - 20;
    final Rect rect = Offset(leftOffset, configuration.size!.height - 4) &
        Size(indicatorWidth, 4);
    final Paint paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Color(0xFF003464).withValues(alpha: 0),
          Color(0xFF2885FF),
          Color(0xFF003464).withValues(alpha: 0),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
  }
}
