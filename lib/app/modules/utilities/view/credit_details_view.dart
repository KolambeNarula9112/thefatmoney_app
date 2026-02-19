import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:thefatmoney/app/modules/utilities/controllers/utility_controller.dart';
import 'package:uuid/uuid.dart';
import '../../../../di/di.dart';
import '../../../data/models/utilities/bill_details_model.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/constant/toasts.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import 'pay_bills.dart';
import '../../../utils/common_widgets.dart';

class CreditDetails extends StatefulWidget {
  final BillDetailData billData;
  final String operatorCode;
  final Map<String, dynamic>? data;
  final String? nickname;

  const CreditDetails(
      {super.key,
      required this.billData,
      required this.operatorCode,
      this.data,
      this.nickname});

  @override
  State<CreditDetails> createState() => _CreditDetailsState();
}

class _CreditDetailsState extends State<CreditDetails> {
  @override
  Widget build(BuildContext context) {
    int dueAmount = _parseDueAmount();
    UtilityController controller = Get.find<UtilityController>();

    bool hasValidConsumerNumber = widget.billData.billNumber != null &&
        widget.billData.billNumber!.isNotEmpty &&
        widget.billData.billNumber!.toLowerCase() != 'na';

    bool hasCustomerName = widget.billData.customerName != null &&
        widget.billData.customerName!.isNotEmpty;

    return Center(
      child: SingleChildScrollView(
        child: Container(
          width: 320.0.w,
          padding: EdgeInsets.all(16.r),
          decoration: _boxDecoration(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildCloseButton(),
              _buildBillIcon(),
              SizedBox(height: 20.0.h),
              _buildTitle(),
              SizedBox(height: 15.0.h),
              if (hasValidConsumerNumber) ...[
                _buildConsumerNameRow(),
                SizedBox(height: 15.0.h),
              ],
              if (hasCustomerName) ...[
                _buildCustomerNameRow(),
                SizedBox(height: 15.0.h),
              ],
              if (widget.nickname != null && widget.nickname!.isNotEmpty) ...[
                SizedBox(height: 15.0.h),
                _buildNicknameRow(),
              ],
              _buildDueAmountRow(),
              SizedBox(height: 15.0.h),
              _buildDueDateRow(),
              SizedBox(height: 20.0.h),
              _buildPayButton(dueAmount),
            ],
          ),
        ),
      ),
    );
  }

  int _parseDueAmount() {
    int dueAmount = 0;
    try {
      if (widget.billData.dueAmount != null &&
          widget.billData.dueAmount!.isNotEmpty) {
        dueAmount = int.tryParse(widget.billData.dueAmount!) ?? 0;
      }
    } catch (e) {
      print("Error parsing dueAmount: $e");
      dueAmount = 0;
    }
    return dueAmount;
  }

  Widget _buildCloseButton() {
    return Align(
      alignment: Alignment.topRight,
      child: IconButton(
        icon: const Icon(Icons.close, color: Colors.white),
        onPressed: () {
          locator<UserTracing>().trace(ScreensTracing.backButton,
              ScreensTracing.backButton, ScreensTracing.backButton);
          Get.back();
        },
      ),
    );
  }

  Widget _buildBillIcon() {
    return Image.asset(
      "assets/images/application_submit.png",
      height: 58.0.h,
      width: 58.0.w,
    );
  }

  Widget _buildTitle() {
    return Text(
      "Bill Detail",
      style: GoogleFonts.poppins(
        fontWeight: FontWeight.w500,
        fontSize: 20.0.sp,
      ),
    );
  }

  Widget _buildConsumerNameRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Consumer No.",
          style: GoogleFonts.poppins(
            fontSize: 12.0.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
        Flexible(
          child: Text(
            widget.billData.billNumber ?? "",
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            textAlign: TextAlign.right,
            style: GoogleFonts.poppins(
              fontSize: 13.0.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        )
      ],
    );
  }

  Widget _buildCustomerNameRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Consumer Name",
          style: GoogleFonts.poppins(
            fontSize: 12.0.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
        Flexible(
          child: Text(
            widget.billData.customerName ?? "",
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            textAlign: TextAlign.right,
            style: GoogleFonts.poppins(
              fontSize: 13.0.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        )
      ],
    );
  }

  Widget _buildNicknameRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Nickname",
          style: GoogleFonts.poppins(
            fontSize: 12.0.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
        Flexible(
          child: Text(
            widget.nickname ?? "",
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            textAlign: TextAlign.right,
            style: GoogleFonts.poppins(
              fontSize: 13.0.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        )
      ],
    );
  }

  Widget _buildDueAmountRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Due Amount",
          style: GoogleFonts.poppins(
            fontSize: 12.0.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
        Flexible(
          child: Text(
            "₹ ${widget.billData.dueAmount ?? "0"}",
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            textAlign: TextAlign.right,
            style: GoogleFonts.poppins(
              fontSize: 13.0.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        )
      ],
    );
  }

  Widget _buildDueDateRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Due Date",
          style: GoogleFonts.poppins(
            fontSize: 12.0.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
        Flexible(
          child: Text(
            widget.billData.dueDate != null
                ? DateFormat("dd MMM yyyy").format(widget.billData.dueDate!)
                : "N/A",
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            textAlign: TextAlign.right,
            style: GoogleFonts.poppins(
              fontSize: 13.0.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        )
      ],
    );
  }

  Widget _buildPayButton(int dueAmount) {
    final UtilityController controller = Get.find<UtilityController>();

    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.blueColor, colors.lightBlueColor],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () async {
            if ((int.tryParse(widget.billData.dueAmount.toString()) ?? 0) > 0) {
              try {
                final operatorCode = widget.operatorCode;
                final controller = Get.find<UtilityController>();

                // Get current user ID
                String? userId;
                try {
                  String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
                  if (currentUserStr.isNotEmpty) {
                    dynamic currentUserJson = jsonDecode(currentUserStr);
                    userId = currentUserJson['_id'];
                  }
                } catch (e) {
                  print("Error getting user ID: $e");
                }

                await controller.getBillers(
                    serviceType: "creditCard", userId: userId);
                final selectedBiller = controller.billers.firstWhereOrNull(
                  (biller) => biller.operatorCode == operatorCode,
                );

                if (selectedBiller == null) {
                  Toasty.showGeneralToast(message: "Biller not found.");
                  return;
                }

                final last4Digits =
                    widget.data?["creditCardNumber"]?.toString() ?? "";
                final mobileNumber =
                    widget.data?["mobileNumber"]?.toString() ?? "";
                final billFetchReqRaw = widget.data?["billFetchReq"];
                final billFetchReq = {
                  "Request": [
                    {
                      "Key": "Last 4 digits of Credit Card Number",
                      "Value": last4Digits,
                      "isOptional": "False"
                    }
                  ]
                };
                final billFetchRes = <String, dynamic>{
                  "DueAmount": widget.billData.dueAmount ?? "",
                  "DueDate": widget.billData.dueDate != null
                      ? DateFormat("yyyy-MM-dd")
                          .format(widget.billData.dueDate!)
                      : "",
                  "CustomerName": widget.billData.customerName ?? "",
                  "BillNumber": widget.billData.billNumber ?? "",
                  "BillPeriod": widget.billData.billPeriod ?? "",
                  "BillDate": widget.billData.billDate != null
                      ? DateFormat("yyyy-MM-dd")
                          .format(widget.billData.billDate!)
                      : "",
                };
                controller.postCreditCardBillFull(
                  operatorCode: operatorCode,
                  creditCardNumber: last4Digits,
                  mobileNumber: mobileNumber,
                  billFetchReq: billFetchReq,
                  billFetchRes: billFetchRes,
                );
                final data = {
                  "data": {
                    "amount": widget.billData.dueAmount.toString(),
                    "currency": "INR",
                    "transactionPayload": {
                      "operatorCode": operatorCode,
                      "consumerNumber": widget.billData.billNumber ?? "00000",
                      "amount":
                          ((int.tryParse(widget.billData.dueAmount ?? "0") ??
                                      0) *
                                  100)
                              .toString(),
                      "serviceType": "creditCard",
                      "key": Uuid().v4().toString(),
                      "billPaymentFor": widget.billData.customerName.toString(),
                      "billerInfoResponse": widget.data,
                    }
                  }
                };
                controller.payUtilityBills(
                  amount: widget.billData.dueAmount.toString(),
                  name: widget.billData.customerName.toString(),
                  data: data,
                  context: context,
                );
              } catch (e) {
                Toasty.showGeneralToast(message: "Error: $e");
                print("Error while posting bill: $e");
              }
            } else {
              commonWidgets.showUtilityNoDueToast(context);
            }
          },
          child: Center(
            child: Text(
              "Pay ₹ ${widget.billData.dueAmount ?? "0"}",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _boxDecoration() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(16.0.r),
      gradient: LinearGradient(
        colors: [
          Color(0xff2C51AD),
          Color(0xff0E0837),
        ],
      ),
    );
  }

  void _modalBottomSheetMenu() {
    showModalBottomSheet(
      isScrollControlled: true,
      context: Get.context!,
      builder: (builder) {
        return Container(
          height: Get.height * 0.85,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xff2B4FA9), Color(0xff0E0837)],
            ),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(10.0.r),
              topRight: Radius.circular(10.0.r),
            ),
          ),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: Icon(
                          Icons.close,
                          size: 13.18.sp,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 17.0.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Total Amount",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 16.0.sp,
                            ),
                          ),
                          Text(
                            "₹ ${widget.billData.dueAmount ?? "0"}",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 16.0.sp,
                            ),
                          )
                        ],
                      ),
                      SizedBox(height: 25.0.h),
                      Container(
                        height: 1.0.h,
                        width: 322.0.w,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.20),
                        ),
                      ),
                      SizedBox(height: 12.0.h),
                      Text(
                        "Select Payment Method",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 16.0.sp,
                        ),
                      ),
                      SizedBox(height: 16.0.h),
                      Row(
                        children: [
                          SvgPicture.asset(
                            "assets/icons/visa_card.svg",
                            height: 30.0.h,
                            width: 37.5.w,
                          ),
                          SizedBox(width: 11.75.w),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    "Card",
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16.0.sp,
                                    ),
                                  ),
                                  SizedBox(width: 8.0.w),
                                  Image.asset(
                                      "assets/images/visa_mastercard.png")
                                ],
                              ),
                              Text(
                                "Visa . Mastercard, Rupay & more",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 16.0.sp,
                                ),
                              )
                            ],
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 15.0.h,
                            color: Colors.white,
                          )
                        ],
                      ),
                      SizedBox(height: 16.0.h),
                      Container(
                        height: 1.0.h,
                        width: 322.0.w,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.20),
                        ),
                      ),
                      SizedBox(height: 16.0.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              SvgPicture.asset(
                                "assets/icons/upi.svg",
                                height: 30.0.h,
                                width: 37.5.w,
                              ),
                              SizedBox(width: 11.75.w),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        "UPI",
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16.0.sp,
                                        ),
                                      ),
                                      SizedBox(width: 8.0.w),
                                      Image.asset(
                                          "assets/images/visa_mastercard.png")
                                    ],
                                  ),
                                  Text(
                                    "Google Pay, Paytm & more",
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w400,
                                      fontSize: 16.0.sp,
                                    ),
                                  )
                                ],
                              ),
                            ],
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 15.0.h,
                            color: Colors.white,
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
