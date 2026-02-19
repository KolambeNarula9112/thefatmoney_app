import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../theme/app_colors.dart';

class LoanPlanCard extends StatelessWidget {
  final String? title;
  final int? minLendingRange;
  final int? maxLendingRange;

  final String? interestRate;
  final String? imageUrl;
  final String? mindays;
  final String? maxdays;
  final String? id;
  final String? status;
  final void Function()? onTap;

  const LoanPlanCard({
    Key? key,
    required this.title,
    required this.minLendingRange,
    this.maxLendingRange,
    this.interestRate,
    this.imageUrl,
    this.mindays,
    this.maxdays,
    this.id,
    this.status,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String formatAmount(int amount) {
      if (amount >= 1000000) {
        double amountInLakhs = amount / 100000;
        return '${amountInLakhs.toStringAsFixed(0)}L';
      } else if (amount >= 1000) {
        double amountInThousands = amount / 1000;
        return '${amountInThousands.toStringAsFixed(0)}K';
      } else {
        return amount.toString();
      }
    }

    final maxLend = formatAmount(maxLendingRange ?? 0);
    final minLend = formatAmount(minLendingRange ?? 0);

    return GestureDetector(
      onTap: onTap, // Always allow tap when onTap is provided
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors().dividerColor.withOpacity(0.2), // Border color
            width: 1.w, // Border width
          ),
          borderRadius: BorderRadius.circular(
              9.r), // Rounded corners for the outer container
        ),
        child: Padding(
          padding: EdgeInsets.all(16.h),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title ?? "",
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      color: colors.white,
                      fontSize: 14.sp,
                    ),
                  ),
                  Container(
                    height: 26.h,
                    // width: 85.w,
                    padding:
                        EdgeInsets.symmetric(vertical: 4.h, horizontal: 6.w),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4.r),
                      color: status != null
                          ? (status == "Approved"
                              ? colors.loanApproved
                              : status == "Draft"
                                  ? colors.loanDraft
                                  : status == "Cancelled"
                                      ? colors.loanCancelled
                                      : status == "Rejected"
                                          ? colors.redFont
                                          : status == "Pending"
                                              ? colors.loanPending
                                              : status == "Accepted"
                                                  ? colors.loanAccepted
                                                  : status == "Granted"
                                                      ? colors.loanGranted
                                                      : status == "Signed"
                                                          ? colors.loanSigned
                                                          : status == "Expired"
                                                              ? colors
                                                                  .loanExpired
                                                              : colors.redFont
                                                                  .withOpacity(
                                                                      0.2))
                          : null,
                      gradient: status == null
                          ? LinearGradient(colors: [
                              colors.buttonGradient1,
                              colors.buttonGradient2
                            ])
                          : null,
                    ),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          status ?? "Apply",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Poppins',
                            color: status == "Approved"
                                ? Colors.white
                                : status == "Draft"
                                    ? Colors.white
                                    : status == "Pending"
                                        ? colors.iconDarkColor
                                        : status == "Rejected"
                                            ? Colors.white
                                            : status == "Accepted"
                                                ? Colors.white
                                                : status == "Granted"
                                                    ? Colors.white
                                                    : status == "Signed"
                                                        ? colors.iconDarkColor
                                                        : status == "Expired"
                                                            ? Colors.white
                                                            : colors.white,
                            fontSize: 12.sp,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Divider(color: colors.loanDivider.withOpacity(0.2)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildRichText(
                            'Amount: ',
                            maxLendingRange != null
                                ? '${"₹" + minLend + " - " + maxLend}'
                                : "${"₹" + minLend}"),
                        SizedBox(
                          height: 5.h,
                        ),
                        _buildRichText(
                            'Tenure: ',
                            maxdays != null
                                ? "${mindays}M - ${maxdays}M"
                                : "${mindays}M"),
                        SizedBox(
                          height: 5.h,
                        ),
                        id != null
                            ? FittedBox(
                                fit: BoxFit.scaleDown,
                                child: _buildRichText(
                                    'Application ID- ', id ?? ''),
                              )
                            : Container(),
                      ],
                    ),
                  ),
                  Flexible(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            "${interestRate ?? 0}%",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 19.sp,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                        Text(
                          'Interest rate',
                          style: TextStyle(
                            fontSize: 8.sp,
                          ),
                        ),
                      ],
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

  Widget _buildRichText(String prefix, String text) {
    return RichText(
      text: TextSpan(
        style: TextStyle(
            color: Colors.white, fontSize: 12.sp, fontWeight: FontWeight.w500),
        children: [
          TextSpan(
            text: prefix,
          ),
          TextSpan(
            text: text,
          ),
        ],
      ),
    );
  }
}
