import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/stats_controller.dart';

import '../../../../../../di/di.dart';
import '../../../../../core/constants/asset_url.dart';
import '../../../../../data/models/transaction/transaction_list_model.dart';
import '../../../../../data/models/users/user_model.dart';
import '../../../../../data/services/wallet_service.dart';
import 'package:thefatmoney/generated/locales.g.dart';
import '../../../../../theme/app_colors.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../utils/amount_util.dart';
import '../../../../../utils/common_widgets.dart';
import '../../../../../utils/constant/toasts.dart';
import '../../../../../utils/storage/prefs_key.dart';
import '../../../../../utils/tracing/user_tracing.dart';
import '../../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../../controllers/accounting_controller.dart';
import '../../../controllers/accounting_dash_board_controller.dart';
import '../../../controllers/add_entries_controller.dart';
import '../../../controllers/loading_controller.dart';
import '../../../controllers/new_transaction_controller.dart';
import '../add_entries_view.dart';

TransactionUtils transactionUtils = TransactionUtils();

class TransactionUtils {
  Future<void> showDeleteDialog(
      BuildContext context,
      String transactionId,
      AccountingController accountingController,
      NewTransactionController tController,
      AccountingDashboardController dashboardController,
      StatsController statsController,
      LoadingController loadingController,
      {bool isTransactionCategoryView = false,
      String? transactionView}) async {
    String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
    dynamic currentUserJson = jsonDecode(currentUserStr);
    UserModel currentUser = UserModel.fromJson(currentUserJson);

    List<TransactionModel> txns = await WalletService.getTransaction(filter: {
      'PartnerId': currentUser.id,
      'Currency': "INR",
      'TransactionId': transactionId,
      'isActive': "true",
    });

    if (txns.isEmpty) return;

    TransactionModel transaction = txns[0];

    await showDialog(
      context: context,
      barrierDismissible: false,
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
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                LocaleKeys.delete.tr,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w900,
                  color: colors.white,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                LocaleKeys.areYouSureDeleteTransaction.tr,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  color: colors.white,
                ),
              ),
              SizedBox(height: 18.h),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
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
                        LocaleKeys.cancel.tr,
                        style: TextStyle(
                          fontWeight: FontWeight.w400,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: TextButton(
                      onPressed: () async {
                        String? id =
                            transaction.baseTransaction ?? transaction.id;

                        final success = await tController.deleteTransaction(
                          id: id ?? '',
                          isSuspense: true,
                        );
                        if (success) {
                          Navigator.pop(context);
                          locator<UserTracing>().trace(
                              ScreensTracing.backButton,
                              ScreensTracing.backButton,
                              ScreensTracing.backButton);
                          Get.back();

                          if (transactionView == "categoryView") {
                            loadingController.loadCategoryDashboard(
                                transactionController: tController,
                                accountingController: accountingController,
                                dashboardController: dashboardController);
                            loadingController.loadDashboard(
                                transactionController: tController,
                                accountingController: accountingController,
                                dashboardController: dashboardController);
                            dashboardController.isLoading.value = true;
                            List<DateTime> dates = await accountingController
                                .getSelectedGroupWiseDate();
                            await dashboardController.getWalletReport(
                                dates, accountingController.selectedGroup.value,
                                accountingController: accountingController,
                                force: true);
                            dashboardController.isLoading.value = false;
                          }
                          tController.isLoading.value = true;
                          List<DateTime> dates = await accountingController
                              .getSelectedGroupWiseDate();
                          await dashboardController.getWalletReport(
                              dates, accountingController.selectedGroup.value,
                              accountingController: accountingController,
                              force: true);
                          loadingController.loadTransactionDashboard(
                              transactionController: tController,
                              accountingController: accountingController,
                              dashboardController: dashboardController);
                          tController.isLoading.value = false;

                          loadingController.loadDashboard(
                              transactionController: tController,
                              accountingController: accountingController,
                              dashboardController: dashboardController);
                        }
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: colors.redColor,
                        foregroundColor: colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                      ),
                      child: Text(
                        LocaleKeys.delete.tr,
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
    );
  }

  void showTransactionDetails(
      BuildContext context,
      NewTransactionController tController,
      dynamic element,
      int index,
      String? productName,
      AccountingDashboardController dashboardController,
      AccountingController accountingController,
      StatsController statsController,
      AddEntriesController controller,
      LoadingController loadingController,
      {bool isTransactionCategoryView = false,
      bool isStatsView = false,
      bool isCategoryView = false,
      String? transactionView}) {
    final transaction = isStatsView
        ? element
        : isCategoryView
            ? element
            : element['transactions'][index];

    showModalBottomSheet(
      context: context,
      backgroundColor: colors.ScaffoldGradient1,
      isScrollControlled: true,
      // useRootNavigator: true,
      useSafeArea: true,
      builder: (context) {
        bool isDescriptionExpanded = false;

        return StatefulBuilder(
          builder: (context, setState) {
            final description = transaction['description']?.toString() ?? '';
            final hasDescription = description.isNotEmpty;
            final hasRemark =
                transaction['remark']?.toString().isNotEmpty == true;
            final hasAttachment =
                tController.getTransactionDocumentUrl(transaction).isNotEmpty;
            bool descriptionExceeds2Lines = false;
            if (hasDescription) {
              final textPainter = TextPainter(
                text: TextSpan(
                  text: description,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                textDirection: Directionality.of(context),
                maxLines: 2,
              );
              textPainter.layout(maxWidth: Get.width - 20.r);
              descriptionExceeds2Lines = textPainter.didExceedMaxLines;
            }

            String displayCategoryName =
                transaction['transactionTypeDetail']['name'];
            final categoryIdentifier =
                transaction['transactionTypeDetail']['identifier'];

            final category = accountingController.categories.firstWhereOrNull(
              (ac) => ac.identifier == categoryIdentifier,
            );

            if (category != null &&
                category.displayName != null &&
                category.displayName!.isNotEmpty) {
              displayCategoryName = category.displayName!;
            }

            return SafeArea(
              top: false,
              left: false,
              right: false,
              bottom: true,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: Get.width,
                    padding: EdgeInsets.only(
                        top: 10.h, left: 10.w, right: 10.w, bottom: 20.0.h),
                    // margin: EdgeInsets.all(5.r),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          colors.ScaffoldGradient1,
                          colors.ScaffoldGradient2
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(8.r),
                        topRight: Radius.circular(8.r),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              SizedBox(
                                width: Get.width * 0.5,
                                child: commonWidgets.mediumText(
                                  text: displayCategoryName,
                                  Color: colors.white,
                                  OverFlow: TextOverflow.ellipsis,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Spacer(),
                              // Action buttons
                              isStatsView
                                  ? Container()
                                  : Row(
                                      children: [
                                        InkWell(
                                          onTap: () async {
                                              locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing
                                            .transactionScreen.name,
                                        ScreensTracing.detailTransactionScreen.action
                                            .deleteTransactionButton,
                                        params: {"transaction": element});
                                            transactionUtils.showDeleteDialog(
                                                context,
                                                transaction['id'],
                                                accountingController,
                                                tController,
                                                dashboardController,
                                                statsController,
                                                loadingController,
                                                isTransactionCategoryView:
                                                    isTransactionCategoryView,
                                                transactionView:
                                                    transactionView);
                                          },
                                          child: Padding(
                                            padding: EdgeInsets.all(6.r),
                                            child: Image.asset(
                                              AssetUrl.bin,
                                              scale: 4.5,
                                              color: AppTheme.getBrightness(
                                                  lightThemecolor:
                                                      colors.white),
                                            ),
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () {
                                            Get.back();
                                            if (transaction[
                                                        'transactionTypeIdentifier']
                                                    .toString()
                                                    .toLowerCase() !=
                                                "transfer") {
                                               locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing
                                            .transactionScreen.name,
                                        ScreensTracing.detailTransactionScreen.action
                                            .duplicateTransactionButton,
                                        params: {"transaction": element});
                                              Get.to(() => AddEntriesView(),
                                                  arguments: {
                                                    'title': "Add",
                                                    'record': transaction,
                                                    'action': "duplicate"
                                                  })?.then((value) async {
                                                if (value is Map &&
                                                    value["isRefresh"] ==
                                                        true) {}
                                              });
                                            } else {
                                              Toasty.showGeneralToast(
                                                  message:
                                                      'Transfer transactions cant be duplicated');
                                            }
                                          },
                                          child: Padding(
                                            padding: EdgeInsets.all(6),
                                            child: Image.asset(
                                              AssetUrl.duplicate,
                                              scale: 4.5,
                                              color: AppTheme.getBrightness(
                                                  lightThemecolor:
                                                      colors.liteGrayIcon),
                                            ),
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () async {
                                            locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing
                                            .transactionScreen.name,
                                        ScreensTracing.detailTransactionScreen.action
                                            .bookmarkTransactionButton,
                                        params: {"transaction": element});
                                            List<DateTime> dates =
                                                await accountingController
                                                    .getSelectedGroupWiseDate();
                                            tController
                                                .updateTransactionMetadataFlag(
                                                    metaData: {
                                                  "image":
                                                      transaction["metadata"]
                                                              ?["image"] ??
                                                          [],
                                                  "bookmark":
                                                      transaction["metadata"]
                                                          ["bookmark"],
                                                  "flag":
                                                      transaction["metadata"]
                                                          ["flag"],
                                                  "source":
                                                      transaction["metadata"]
                                                          ["source"]
                                                },
                                                    id: transaction["id"],
                                                    dates: dates,
                                                    bookmark: transaction[
                                                                "metadata"] !=
                                                            null
                                                        ? transaction["metadata"][
                                                                    "bookmark"] ==
                                                                null
                                                            ? true
                                                            : !transaction[
                                                                    "metadata"][
                                                                "bookmark"]
                                                        : false,
                                                    flag: transaction[
                                                                "metadata"] !=
                                                            null
                                                        ? transaction["metadata"]
                                                                    ["flag"] ==
                                                                null
                                                            ? false
                                                            : transaction[
                                                                    "metadata"]
                                                                ["flag"]
                                                        : false,
                                                    accountingController:
                                                        accountingController,
                                                    addEntriesController:
                                                        controller,
                                                    isTransactionCategoryView:
                                                        isTransactionCategoryView,
                                                    transactionView:
                                                        transactionView);
                                          },
                                          child: Padding(
                                            padding: EdgeInsets.all(3.r),
                                            child: Icon(
                                              tController
                                                      .isTransactionBookMarked(
                                                          transaction)
                                                  ? Icons.bookmark
                                                  : Icons.bookmark_border,
                                              color: tController
                                                      .isTransactionBookMarked(
                                                          transaction)
                                                  ? colors.blueColor
                                                  : AppTheme.getBrightness(
                                                      lightThemecolor:
                                                          colors.liteGrayIcon),
                                            ),
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () async {
                                              locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing
                                            .transactionScreen.name,
                                        ScreensTracing.detailTransactionScreen.action
                                            .flagTransactionButton,
                                        params: {"transaction": element});
                                            List<DateTime> dates =
                                                await accountingController
                                                    .getSelectedGroupWiseDate();
                                            tController
                                                .updateTransactionMetadataFlag(
                                                    metaData: {
                                                  "image":
                                                      transaction["metadata"]
                                                              ?["image"] ??
                                                          [],
                                                  "bookmark":
                                                      transaction["metadata"]
                                                          ["bookmark"],
                                                  "flag":
                                                      transaction["metadata"]
                                                          ["flag"],
                                                  "source":
                                                      transaction["metadata"]
                                                          ["source"]
                                                },
                                                    id: transaction["id"],
                                                    dates: dates,
                                                    bookmark: transaction[
                                                                "metadata"] !=
                                                            null
                                                        ? transaction["metadata"][
                                                                    "bookmark"] ==
                                                                null
                                                            ? false
                                                            : transaction[
                                                                    "metadata"][
                                                                "bookmark"]
                                                        : false,
                                                    flag: transaction[
                                                                "metadata"] !=
                                                            null
                                                        ? transaction["metadata"]
                                                                    ["flag"] ==
                                                                null
                                                            ? true
                                                            : !transaction[
                                                                    "metadata"]
                                                                ["flag"]
                                                        : false,
                                                    accountingController:
                                                        accountingController,
                                                    addEntriesController:
                                                        controller,
                                                    isTransactionCategoryView:
                                                        isTransactionCategoryView,
                                                    transactionView:
                                                        transactionView);
                                          },
                                          child: Padding(
                                            padding: EdgeInsets.symmetric(
                                                vertical: 6.h, horizontal: 3.w),
                                            child: Icon(
                                              tController.isTransactionFlagged(
                                                      transaction)
                                                  ? Icons.flag
                                                  : Icons.outlined_flag,
                                              color: tController
                                                      .isTransactionFlagged(
                                                          transaction)
                                                  ? colors.blueColor
                                                  : AppTheme.getBrightness(
                                                      lightThemecolor:
                                                          colors.liteGrayIcon),
                                            ),
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () async {
                                            // Close the transaction details bottom sheet before navigating
                                            Get.back();

                                            if (transaction[
                                                        'transactionTypeIdentifier']
                                                    .toString()
                                                    .toLowerCase() !=
                                                "transfer") {
                                              locator<UserTracing>().trace(
                                                  "",
                                                  ScreensTracing
                                                      .editTransactionScreen
                                                      .name,
                                                  ScreensTracing
                                                      .detailTransactionScreen
                                                      .action
                                                      .editTransactionButton, params: {"transaction" : transaction});
                                              Get.to(() => AddEntriesView(),
                                                  arguments: {
                                                    'record': transaction,
                                                    'action': "edit",
                                                    "view": transactionView
                                                  });
                                            }
                                          },
                                          child: Padding(
                                            padding: EdgeInsets.all(6.r),
                                            child: Image.asset(
                                              AssetUrl.notesIcon,
                                              height: 24.h,
                                              width: 24.h,
                                              color: AppTheme.getBrightness(
                                                  lightThemecolor:
                                                      colors.liteGrayIcon),
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                            ],
                          ),
                          Divider(color: colors.white.withOpacity(0.1)),
                          5.height,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    commonWidgets.semiBoldText(
                                      text: (productName
                                              ?.split('-')
                                              .first
                                              .trim()) ??
                                          '',
                                      Color: AppTheme.getBrightness(),
                                      fontSize: 14.sp,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                    if ((productName?.split('-').length ?? 0) >
                                        1) ...[
                                      SizedBox(height: 2.h),
                                      commonWidgets.semiBoldText(
                                        text: productName
                                                ?.split('-')
                                                .last
                                                .trim() ??
                                            '',
                                        Color: AppTheme.getBrightness(),
                                        fontSize: 14.sp,
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              15.width,
                              commonWidgets.mediumText(
                                text: formatAmount(transaction['amount']),
                                Color: transaction['isCredit']
                                    ? colors.greenFont
                                    : colors.redFont,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                OverFlow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                          5.height,
                          SizedBox(
                            width: Get.width * 0.6,
                            child: commonWidgets.mediumText(
                              text:
                                  "${transaction['isCredit'] ? LocaleKeys.received.tr : LocaleKeys.paid.tr} ${LocaleKeys.at.tr} ${DateFormat("dd MMM yyyy").format(DateTime.parse(transaction['transactionDate']))}",
                              fontWeight: FontWeight.w400,
                              fontSize: 12.sp,
                              Color: colors.white.withOpacity(0.5),
                            ),
                          ),
                          5.height,
                          if (hasDescription) ...[
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final textPainter = TextPainter(
                                  text: TextSpan(
                                    text: description,
                                    style: TextStyle(
                                      color: AppTheme.getBrightness(),
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  textDirection: Directionality.of(context),
                                  maxLines: 2,
                                );

                                textPainter.layout(
                                    maxWidth: constraints.maxWidth);
                                final bool textExceeds2Lines =
                                    textPainter.didExceedMaxLines;

                                return AnimatedSize(
                                  duration: Duration(milliseconds: 200),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        description,
                                        maxLines:
                                            isDescriptionExpanded ? null : 2,
                                        overflow: isDescriptionExpanded
                                            ? TextOverflow.visible
                                            : TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: AppTheme.getBrightness(),
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      4.height,
                                      if (textExceeds2Lines)
                                        GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              isDescriptionExpanded =
                                                  !isDescriptionExpanded;
                                            });
                                          },
                                          child: Text(
                                            isDescriptionExpanded
                                                ? 'showLess'.tr
                                                : 'showMore'.tr,
                                            style: TextStyle(
                                              color: colors.blueColor,
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      5.height,
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                          if (hasRemark) ...[
                            SizedBox(
                              width: Get.width * 0.8,
                              child: commonWidgets.mediumText(
                                text: transaction['remark'],
                                Color: AppTheme.getBrightness(),
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            10.height,
                          ],
                          if (hasAttachment) ...[
                            GestureDetector(
                              onTap: () {
                                if (!tController
                                    .getTransactionDocumentUrl(transaction)
                                    .endsWith("pdf")) {
                                  showDialog(
                                    context: context,
                                    builder: (context) => Dialog(
                                      backgroundColor: Colors.black,
                                      insetPadding: EdgeInsets.zero,
                                      child: Container(
                                        width: Get.width,
                                        height: Get.height * 0.8,
                                        color: Colors.black,
                                        child: Center(
                                          child: Image.network(
                                            tController
                                                .getTransactionDocumentUrl(
                                                    transaction),
                                            fit: BoxFit.fitHeight,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: Row(
                                children: [
                                  _buildFileIconSmall(
                                    tController
                                        .getTransactionDocumentUrl(transaction),
                                  ),
                                  8.width,
                                  Expanded(
                                    child: commonWidgets.mediumText(
                                      text: tController
                                          .getTransactionDocumentName(
                                              transaction),
                                      fontSize: 12.sp,
                                      Color: AppTheme.getBrightness(),
                                      fontWeight: FontWeight.w400,
                                      OverFlow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            10.height,
                          ],
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: -40, // place it outside
                    child: GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 6,
                              offset: Offset(0, 3),
                            )
                          ],
                        ),
                        padding: EdgeInsets.all(6),
                        child: Icon(
                          Icons.close,
                          color: Colors.black,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFileIconSmall(String documentUrl) {
    String extension = documentUrl.split('.').last.toLowerCase();
    String assetPath;

    switch (extension) {
      case 'pdf':
        assetPath = AssetUrl.pdfIcon;
        break;
      case 'xls':
      case 'xlsx':
        assetPath = AssetUrl.xlsIcon;
        break;
      case 'doc':
      case 'docx':
        assetPath = AssetUrl.docsIcon;
        break;
      case 'svg':
      case 'png':
      case 'jpg':
      case 'jpeg':
      default:
        assetPath = AssetUrl.imageIcon;
    }

    return Image.asset(
      assetPath,
      width: 24.w,
      height: 24.h,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Image.asset(
          AssetUrl.pdfIcon,
          width: 24.w,
          height: 24.h,
        );
      },
    );
  }

  bool isImageFile(String extension) {
    return ['jpg', 'jpeg', 'png', 'svg'].contains(extension);
  }

  Widget buildIconWidget(IconData icon, Color iconColor, String fileName) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 24.sp,
          color: iconColor,
        ),
        SizedBox(height: 4.h),
        Expanded(
          child: Padding(
            padding: EdgeInsets.all(4.r),
            child: Text(
              fileName,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 8.sp,
                fontWeight: FontWeight.w400,
                color: AppTheme.getBrightness(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget transactionContainer(
      {required BuildContext context,
      final Function()? onTap,
      final String? productName,
      final bool? isSuspense,
      final String? subCategoryName,
      final double? amount,
      final bool? isCredit,
      final String? categoryParentName,
      final String? description,
      final String? createdAt,
      final String? source,
      final bool showBorder = false,
      final bool showingBorder = false}) {
    return InkWell(
      onTap: onTap!,
      child: Padding(
        padding: (isSuspense ?? false)
            ? EdgeInsets.only(top: 3.h, bottom: 3.h)
            : EdgeInsets.zero,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: showingBorder
                  ? colors.white.withOpacity(0.20)
                  : showBorder
                      ? const Color(0xffECF5FF26).withOpacity(0.15)
                      : (isSuspense ?? false)
                          ? Colors.red
                          : Colors.transparent,
              width: showingBorder ? 1.w : 1.w,
            ),
            color: colors.transactionCard,
          ),
          padding: EdgeInsets.all(12.r),
          margin: (isSuspense ?? false)
              ? EdgeInsets.only(left: 10.w, right: 10.w, top: 5.h, bottom: 5.h)
              : EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  commonWidgets.mediumText(
                    text: subCategoryName ?? "",
                    Color:
                        (isSuspense ?? false) ? colors.redFont : colors.white,
                    fontSize: (isCredit ?? false) == true ? 12.sp : 11.sp,
                    fontWeight: (isCredit ?? false) == true
                        ? FontWeight.w700
                        : FontWeight.w400,
                  ),
                  Spacer(),
                  commonWidgets.mediumText(
                    text: "${formatAmount(amount ?? "")}",
                    Color: (isCredit ?? false) == true
                        ? colors.greenFont
                        : colors.redFont,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ],
              ),
              3.height,
              if ((categoryParentName ?? "").isNotEmpty)
                Row(
                  children: [
                    commonWidgets.mediumText(
                      text: categoryParentName,
                      Color: colors.white,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                    ),
                    // SizedBox(width: 10.w),
                    // Container(
                    //   padding: EdgeInsets.only(
                    //       left: 4.w, right: 4.w, top: 1.h, bottom: 1.h),
                    //   decoration: BoxDecoration(
                    //       borderRadius: BorderRadius.all(Radius.circular(6.r)),
                    //       color: colors.purpleContainer),
                    //   child: Text(
                    //     "C",
                    //     style: TextStyle(
                    //       fontSize: 11.sp,
                    //       color: colors.white,
                    //       fontWeight: FontWeight.w400,
                    //     ),
                    //   ),
                    // ),
                  ],
                ),
              2.height,
              if (productName != null && productName.isNotEmpty)
                commonWidgets.mediumText(
                  // for bank
                  text: commonWidgets.formatMaskedAccountLabel(productName),
                  Color: colors.white,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w400,
                ),
              3.height,
              if (description.toString().isNotEmpty)
                commonWidgets.mediumText(
                  text: description ?? "",
                  Color: colors.white.withOpacity(0.5),
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w400,
                  maxLines: 1,
                  OverFlow: TextOverflow.ellipsis,
                ),
              3.height,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  commonWidgets.mediumText(
                    text: DateFormat("EEE, dd MMM yyyy")
                        .format(DateTime.parse(createdAt.toString()))
                        .toString(),
                    Color: colors.white.withOpacity(0.5),
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w500,
                    maxLines: 1,
                    OverFlow: TextOverflow.ellipsis,
                  ),
                  if (source != null && source.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(left: 8.w),
                      child: Container(
                        height: 18.w,
                        width: 18.w,
                        decoration: BoxDecoration(
                          color: Color(0xFF204793),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Builder(
                          builder: (_) {
                            String src = source.toLowerCase();
                            String? imagePath;

                            if (src == "msg") {
                              imagePath = AssetUrl.sms_icon;
                            } else if (src == "mail") {
                              imagePath = AssetUrl.mail_icon;
                            } else if (src == "statement") {
                              imagePath = AssetUrl.bank_icon;
                            } else {
                              return commonWidgets.mediumText(
                                text: source.substring(0, 1).toUpperCase(),
                                Color: colors.white.withOpacity(0.9),
                                fontSize: 8.sp,
                                fontWeight: FontWeight.w500,
                                maxLines: 1,
                              );
                            }

                            return Image.asset(
                              imagePath,
                              height: 11.w,
                              width: 11.w,
                              fit: BoxFit.contain,
                              color: colors.white.withOpacity(
                                  0.9), // Optional: apply white tint
                            );
                          },
                        ),
                      ),
                    )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
