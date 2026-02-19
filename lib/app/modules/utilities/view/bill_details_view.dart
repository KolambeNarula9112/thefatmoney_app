import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:thefatmoney/app/modules/utilities/controllers/utility_controller.dart';
import 'package:uuid/uuid.dart';
import '../../../../di/di.dart';
import '../../../data/models/utilities/bill_details_model.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/constant/toasts.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import 'pay_bills.dart';
import '../../../utils/common_widgets.dart';

class BillDetails extends StatefulWidget {
  final BillDetailData billData;
  final String? operatorCode;
  final String? serviceType;
  final Map<String, dynamic>? data;
  final String? nickname;

  const BillDetails({
    super.key,
    required this.billData,
    this.operatorCode,
    this.serviceType,
    this.data,
    this.nickname,
  });

  @override
  State<BillDetails> createState() => _BillDetailsState();
}

class _BillDetailsState extends State<BillDetails> {
  // Helper method to extract consumer number and other values from the request data
  Map<String, dynamic> _extractPaymentData() {
    String consumerNumber = "";
    List<String> otherValues = [];

    if (widget.data != null && widget.data!['Request'] != null) {
      List<dynamic> requestList = widget.data!['Request'];

      // First field goes to consumerNumber
      if (requestList.isNotEmpty) {
        consumerNumber = requestList[0]['Value']?.toString() ?? "";
      }

      // Remaining fields go to otherValues
      for (int i = 1; i < requestList.length; i++) {
        String value = requestList[i]['Value']?.toString() ?? "";
        if (value.isNotEmpty) {
          otherValues.add(value);
        }
      }
    }

    return {
      'consumerNumber': consumerNumber,
      'otherValues': otherValues,
    };
  }

  @override
  Widget build(BuildContext context) {
    int dueAmount = _parseDueAmount();
    UtilityController controller = Get.find<UtilityController>();

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: Get.height * 0.85,
          minHeight: 0,
        ),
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
                if (widget.billData.billNumber != null &&
                    widget.billData.billNumber!.toUpperCase() != "NA" &&
                    widget.billData.billNumber!.trim().isNotEmpty) ...[
                  _buildConsumerNameRow(),
                  SizedBox(height: 15.0.h),
                ],
                if (widget.billData.customerName != null &&
                    widget.billData.customerName!.trim().isNotEmpty &&
                    widget.billData.customerName!.toUpperCase() != "N/A" &&
                    widget.billData.customerName!.toUpperCase() != "NA") ...[
                  _buildCustomerNameRow(),
                  SizedBox(height: 15.0.h),
                ],
                if (widget.nickname != null && widget.nickname!.isNotEmpty) ...[
                  _buildNicknameRow(),
                  SizedBox(height: 15.0.h),
                ],
                _buildDueAmountRow(),
                SizedBox(height: 15.0.h),
                if (widget.billData.dueDate != null &&
                    widget.billData.dueDate.toString().toUpperCase() != "N/A" &&
                    widget.billData.dueDate.toString().trim().isNotEmpty) ...[
                  _buildDueDateRow(),
                  SizedBox(height: 20.0.h),
                ],
                _buildPayButton(dueAmount),
              ],
            ),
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
    UtilityController controller = Get.find<UtilityController>();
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
            if (int.parse(widget.billData.dueAmount.toString()) > 0) {
              try {
                await controller.AddBillers(
                  operatorCode: widget.operatorCode ?? '',
                  serviceType: widget.serviceType ?? '',
                  billFetchReq: widget.data ?? {},
                  billFetchRes: widget.billData.toJson(),
                );

                final paymentData = _extractPaymentData();
                final consumerNumber = paymentData['consumerNumber'];
                final otherValues = paymentData['otherValues'] as List<String>;

                print("Consumer Number: $consumerNumber");
                print("Other Values: $otherValues");
                double amountDouble = 0.0;
                try {
                  amountDouble = double.tryParse(
                          widget.billData.dueAmount?.toString() ?? "0") ??
                      0.0;
                } catch (e) {
                  amountDouble = 0.0;
                }

                final data = {
                  "data": {
                    "amount": amountDouble.toString(),
                    "currency": "INR",
                    "transactionPayload": {
                      "operatorCode": widget.operatorCode ?? "",
                      "consumerNumber": consumerNumber ?? "",
                      "amount": amountDouble,
                      "serviceType":
                          widget.serviceType ?? "", // Ensure this is not empty
                      "key": Uuid().v4().toString(),
                      "billPaymentFor":
                          widget.billData.customerName?.toString() ?? "",
                      "billerInfoResponse": widget.data ?? {},
                      "otherValues":
                          otherValues.isNotEmpty ? otherValues : null,
                    }
                  }
                };

                controller.payUtilityBills(
                  amount: amountDouble.toString(),
                  name: widget.billData.customerName?.toString() ??
                      "Bill Payment",
                  data: data,
                  context: context,
                );
              } catch (e) {
                commonWidgets.showCustomToast(
                  context,
                  message: "Bill payment failed. Please try again.",
                  icon: Icon(Icons.error_outline, color: colors.white),
                  iconBackgroundColor: Colors.red,
                  backgroundColor: colors.utilityToastColor,
                  duration: const Duration(seconds: 4),
                );
              }
            } else {
              commonWidgets.showUtilityNoDueToast(context);
            }
          },
          child: Center(
            child: Text(
              "Pay ₹ ${widget.billData.dueAmount ?? "0"}",
              style: TextStyle(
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
}
