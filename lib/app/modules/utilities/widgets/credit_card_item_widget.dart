import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thefatmoney/di/di.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/utility_controller.dart';
import '../../../data/models/utilities/operator_model.dart';
import '../view/credit_details_view.dart';

class CreditCardItemWidget extends StatelessWidget {
  final dynamic biller;
  final OperatorData matchedOperator;
  final bool showDeleteOption;
  final VoidCallback? onDeleted;

  const CreditCardItemWidget({
    super.key,
    required this.biller,
    required this.matchedOperator,
    this.showDeleteOption = true,
    this.onDeleted,
  });

  Color generateColorFromString(String input) {
    final hash = input.codeUnits
        .fold(0, (prev, char) => (prev * 31 + char) & 0x7FFFFFFF);
    final hue = (hash % 360).toDouble();
    return HSLColor.fromAHSL(1.0, hue, 0.65, 0.88).toColor();
  }

  Color darkenColor(Color color, [double amount = 0.2]) {
    final hsl = HSLColor.fromColor(color);
    final darkened =
        hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return darkened.toColor();
  }

  @override
  Widget build(BuildContext context) {
    final UtilityController utilityController = Get.find<UtilityController>();

    final operatorName = matchedOperator.operatorName?.isNotEmpty == true
        ? matchedOperator.operatorName!
        : 'Unknown Bank';
    final firstLetter =
        operatorName.isNotEmpty ? operatorName[0].toUpperCase() : '?';

    final cardNumber =
        biller.accountId.isNotEmpty ? biller.accountId : '************';
    final maskedCard = cardNumber.length >= 4
        ? 'XXXX${cardNumber.substring(cardNumber.length - 4)}'
        : cardNumber;

    final hasDue = biller.amount != null && biller.amount! > 0;

    return GestureDetector(
      onTap: () async {
        if (!hasDue) {
          commonWidgets.showUtilityNoDueToast(context);
          return;
        }

        try {
          await utilityController.getBillerInfo(
              operatorCode: biller.operatorCode);
          final requestList = utilityController.billerInfoFeilds.map((field) {
            final savedVal = field.key.toLowerCase().contains("card")
                ? biller.accountId
                : field.key.toLowerCase().contains("mobile")
                    ? (biller.metaData?['mobileNumber'] ?? '')
                    : "";
            field.controller.text = savedVal;
            return {
              "Key": field.key,
              "Value": savedVal,
              "isOptional": field.isOptional,
            };
          }).toList();

          final requestBody = {"Request": requestList};
          final billData = await utilityController.getBillDetail(data: {
            "operatorCode": biller.operatorCode,
            "requestData": requestBody,
          });

          final statusCode = utilityController
                  .billDetailsModel.value?.statuscode
                  ?.toUpperCase() ??
              "";
          if (statusCode == "ERR" ||
              (billData.dueAmount == null || billData.dueAmount!.isEmpty)) {
            commonWidgets.showUtilityNoDueToast(context);
            return;
          }

          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => Dialog(
              backgroundColor: Colors.transparent,
              insetPadding:
                  EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
              child: GestureDetector(
                child: CreditDetails(
                  billData: billData,
                  operatorCode: biller.operatorCode,
                  data: {
                    "creditCardNumber": biller.accountId,
                    "mobileNumber": biller.metaData?['mobileNumber'] ?? "",
                    "billFetchReq": requestBody,
                  },
                ),
              ),
            ),
          );
        } catch (e) {
          commonWidgets.showUtilityNoDueToast(context);
        }
      },
      child: Opacity(
        opacity: hasDue ? 1.0 : 1.0,
        child: Container(
          margin: EdgeInsets.only(bottom: 2.h),
          padding: EdgeInsets.symmetric(vertical: 8.0.h, horizontal: 8.0.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            gradient: AppTheme.getBackgroundDecoration().gradient,
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22.r,
                backgroundColor: generateColorFromString(operatorName),
                child: Text(
                  firstLetter,
                  style: GoogleFonts.poppins(
                    color: darkenColor(generateColorFromString(operatorName)),
                    fontWeight: FontWeight.w600,
                    fontSize: 16.sp,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      operatorName,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w400,
                        fontSize: 14.0.sp,
                      ),
                    ),
                    SizedBox(height: 6.0.h),
                    Text(
                      maskedCard,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14.0.sp,
                      ),
                    ),
                    if (hasDue)
                      Padding(
                        padding: EdgeInsets.only(top: 5.0.h),
                        child: Text(
                          "₹ ${biller.amount!.toStringAsFixed(2)} due on ${biller.dueDate ?? ''}",
                          style: GoogleFonts.poppins(
                            color: Colors.red,
                            fontWeight: FontWeight.w500,
                            fontSize: 12.0.sp,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (showDeleteOption)
                GestureDetector(
                  onTap: () async {
                    await commonWidgets.deleteshowAlert(
                      context,
                      title: "Remove Card",
                      body:
                          "Are you sure, you want to remove card from FatMoney?",
                      onOKPressed: () async {
                        locator<UserTracing>().trace(
                            ScreensTracing.backButton,
                            ScreensTracing.backButton,
                            ScreensTracing.backButton);
                        Get.back();
                        try {
                          Get.dialog(
                            Center(
                              child: CircularProgressIndicator(
                                color: colors.mediumBlue,
                              ),
                            ),
                            barrierDismissible: false,
                          );

                          final success = await utilityController.deleteBiller(
                            billerId: biller.id ?? "",
                          );
                          locator<UserTracing>().trace(
                              ScreensTracing.backButton,
                              ScreensTracing.backButton,
                              ScreensTracing.backButton);
                          Get.back();
                          if (success) {
                            commonWidgets.showCustomToast(
                              context,
                              message: "Card removed successfully!",
                              icon: Icon(Icons.check_circle_outline,
                                  color: colors.white),
                              iconBackgroundColor: Colors.green,
                              backgroundColor: colors.utilityToastColor,
                              duration: const Duration(seconds: 3),
                            );
                            if (onDeleted != null) {
                              onDeleted!();
                            }
                          } else {
                            commonWidgets.showCustomToast(
                              context,
                              message:
                                  "Failed to remove card. Please try again.",
                              icon: Icon(Icons.error_outline,
                                  color: colors.white),
                              iconBackgroundColor: Colors.red,
                              backgroundColor: colors.utilityToastColor,
                              duration: const Duration(seconds: 4),
                            );
                          }
                        } catch (e) {
                          locator<UserTracing>().trace(
                              ScreensTracing.backButton,
                              ScreensTracing.backButton,
                              ScreensTracing.backButton);
                          Get.back();
                          commonWidgets.showCustomToast(
                            context,
                            message: "Failed to remove card. Please try again.",
                            icon:
                                Icon(Icons.error_outline, color: colors.white),
                            iconBackgroundColor: Colors.red,
                            backgroundColor: colors.utilityToastColor,
                            duration: const Duration(seconds: 4),
                          );
                        }
                      },
                    );
                  },
                  child: Padding(
                    padding: EdgeInsets.only(left: 8.0.w),
                    child: SizedBox(
                      width: 23.0.w,
                      height: 33.0.h,
                      child: Icon(
                        Icons.more_vert,
                        color: Colors.white,
                        size: 20.sp,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
