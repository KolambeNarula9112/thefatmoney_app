import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:thefatmoney/app/utils/common_widgets.dart';
import 'package:uuid/uuid.dart';

import '../../../../di/di.dart';
import '../../../data/models/utilities/bill_details_model.dart';
import '../../../data/models/utilities/mobile_plan_model.dart';
import '../../../data/models/utilities/transactionById_model.dart';
import '../../../data/models/utilities/recent_transaction_model.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/utility_controller.dart';
import 'bill_details_view.dart';
import 'pay_bills.dart';
import 'package:skeletons/skeletons.dart';
import 'package:thefatmoney/app/modules/bottomBar/controller/bottom_bar_controller.dart';

class BillDetailScreen extends StatefulWidget {
  final String transactionId;

  const BillDetailScreen({super.key, required this.transactionId});

  @override
  State<BillDetailScreen> createState() => _BillDetailScreenState();
}

class _BillDetailScreenState extends State<BillDetailScreen> {
  late String transactionId;
  final UtilityController utilityController = Get.find<UtilityController>();
  TransactionByID? transactionByid;
  final UtilityController controller = Get.find<UtilityController>();
  bool isLoading = true;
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
  void initState() {
    super.initState();
    transactionId = widget.transactionId;
    fetchTransaction();
  }

  String formatTransactionDate(String rawDate) {
    try {
      DateTime parsedDate = DateFormat('M/d/yyyy h:mm:ss a').parse(rawDate);
      return DateFormat('d MMM, h:mma').format(parsedDate);
    } catch (e) {
      return "-";
    }
  }

  Future<void> fetchTransaction() async {
    print("Fetching transaction...");
    //issue
    final fetchedTransaction =
        await utilityController.getTransactionByID(id: transactionId);
    if (mounted) {
      setState(() {
        transactionByid = fetchedTransaction;
        isLoading = false;
      });
    }
    print("Transaction fetched");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      appBar: commonWidgets.customAppBarWithBack(
        title: (transactionByid?.status ?? "").toUpperCase() == "SUCCESS"
            ? "Payment Successful"
            : "Payment Failed",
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
            decoration: AppTheme.updatedTheme,
          ),
          SafeArea(
            child: isLoading
                ? Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
                    child: Column(
                      children: [
                        SkeletonAvatar(
                          style: SkeletonAvatarStyle(
                            height: 300.0.h,
                            width: double.infinity,
                            borderRadius: BorderRadius.circular(12.0.r),
                          ),
                        ),
                        SizedBox(height: 24.h),
                        SkeletonAvatar(
                          style: SkeletonAvatarStyle(
                            height: 48.0.h,
                            width: double.infinity,
                            borderRadius: BorderRadius.circular(8.0.r),
                          ),
                        ),
                      ],
                    ),
                  )
                : Container(
                    width: double.infinity,
                    padding:
                        EdgeInsets.only(top: 18.h, left: 16.w, right: 16.w),
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Color(0x33ECF5FF)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  if (transactionByid?.status.toUpperCase() ==
                                      "SUCCESS") ...[
                                    Text(
                                      "Your bill was paid successfully",
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        color: colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14.sp,
                                      ),
                                    ),
                                    SizedBox(width: 6.w),
                                    Icon(Icons.verified,
                                        color: Colors.greenAccent, size: 24.r),
                                  ] else ...[
                                    Text(
                                      "Oops! Payment Failed",
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        color: Color(0xFFFF2121),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14.sp,
                                      ),
                                    ),
                                    SizedBox(width: 6.w),
                                    Icon(Icons.error,
                                        color: Color(0xFFFF2121), size: 24.r),
                                  ]
                                ],
                              ),
                              if (transactionByid?.status.toUpperCase() !=
                                  "SUCCESS") ...[
                                SizedBox(height: 4.h),
                                Text(
                                  "Payment for ref id ${transactionByid?.reqTransactionId ?? ""} \ncould not be processed. Try again.",
                                  style: TextStyle(
                                      color: Color(0xFFFFFFFF),
                                      fontSize: 14.sp),
                                ),
                              ],
                              Text(
                                transactionByid?.responseObj?.transactionDate !=
                                        null
                                    ? formatTransactionDate(transactionByid!
                                        .responseObj!.transactionDate)
                                    : "-",
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  color: colors.white,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w400,
                                  shadows: [
                                    Shadow(
                                        color: Colors.black38,
                                        offset: Offset(0.5, 0.5),
                                        blurRadius: 2),
                                  ],
                                ),
                              ),
                              SizedBox(height: 8.h),

                              // Operator, Consumer No, Amount (Handle Prepaid Differently)
                              Builder(builder: (_) {
                                String? operatorCode;
                                String? consumerNumber;
                                String? amount;
                                String serviceType =
                                    transactionByid?.serviceType ?? "";

                                if (serviceType
                                        .toLowerCase()
                                        .contains('prepaid') ||
                                    serviceType
                                        .toLowerCase()
                                        .contains('mobile')) {
                                  final req = transactionByid?.requestObj;
                                  if (req is PrepaidMobileRequest) {
                                    operatorCode = req.operatorCode ?? "-";
                                    consumerNumber = req.rechargeFor.mobileNo;
                                    amount = req.rechargePlan.rechargeAmount;
                                  } else if (req is Map<String, dynamic>) {
                                    try {
                                      final parsedReq =
                                          PrepaidMobileRequest.fromJson(req);
                                      operatorCode =
                                          parsedReq.operatorCode ?? "-";
                                      consumerNumber =
                                          parsedReq.rechargeFor.mobileNo;
                                      amount =
                                          parsedReq.rechargePlan.rechargeAmount;
                                    } catch (e) {
                                      print(
                                          "Error parsing prepaid request: $e");
                                      operatorCode = "-";
                                      consumerNumber = "-";
                                      amount = "0";
                                    }
                                  }
                                } else {
                                  final req = transactionByid?.requestObj;
                                  if (req is OtherServiceRequest) {
                                    operatorCode = req.operatorCode ?? "-";
                                    consumerNumber = req.consumerNumber ?? "-";
                                    amount = req.amount.toString();
                                  } else if (req is Map<String, dynamic>) {
                                    operatorCode =
                                        req['operatorCode']?.toString() ?? "-";
                                    consumerNumber =
                                        req['consumerNumber']?.toString() ??
                                            "-";
                                    amount = req['amount']?.toString() ?? "-";
                                  }
                                }

                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (operatorCode != null &&
                                        operatorCode.isNotEmpty) ...[
                                      CircleAvatar(
                                        radius: 22.r,
                                        backgroundColor:
                                            generateColorFromString(
                                                operatorCode),
                                        child: Text(
                                          operatorCode[0].toUpperCase(),
                                          style: TextStyle(
                                            color: darkenColor(
                                                generateColorFromString(
                                                    operatorCode)),
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16.sp,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                    ],
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            operatorCode ?? "-",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          if (consumerNumber != null) ...[
                                            SizedBox(height: 4.h),
                                            Text(
                                              consumerNumber,
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 12.sp,
                                              ),
                                            ),
                                          ],
                                          if (amount != null) ...[
                                            SizedBox(height: 4.h),
                                            Text(
                                              transactionByid?.status
                                                          .toUpperCase() ==
                                                      "SUCCESS"
                                                  ? "Paid ₹$amount"
                                                  : "₹$amount",
                                              style: TextStyle(
                                                color: transactionByid?.status
                                                            .toUpperCase() ==
                                                        "SUCCESS"
                                                    ? Colors.green
                                                    : Colors.red,
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              }),

                              SizedBox(height: 6.h),
                              SizedBox(height: 16.h),
                              Row(
                                children: List.generate(
                                  97,
                                  (index) => Expanded(
                                    child: Container(
                                      height: 1,
                                      margin:
                                          EdgeInsets.symmetric(horizontal: .5),
                                      color: index % 2 == 0
                                          ? Colors.white
                                          : Colors.transparent,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 8.h),
                              if (transactionByid?.responseObj != null) ...[
                                SizedBox(height: 12.h),
                                Text(
                                  transactionByid?.status.toUpperCase() ==
                                          "SUCCESS"
                                      ? "Payment Details:"
                                      : "Details:",
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    color: colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.sp,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Row(
                                  children: [
                                    Expanded(
                                      flex: 1,
                                      child: Text(
                                        "Ref ID:",
                                        style: TextStyle(
                                          color: colors.white,
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        (transactionByid?.responseObj
                                                        ?.apiTransID !=
                                                    null &&
                                                transactionByid!.responseObj!
                                                    .apiTransID.isNotEmpty)
                                            ? transactionByid!
                                                .responseObj!.apiTransID
                                            : (transactionByid?.status
                                                        .toUpperCase() ==
                                                    "PENDING"
                                                ? "Couldn't be generated yet"
                                                : "-"),
                                        style: TextStyle(
                                          color: colors.white,
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        textAlign: TextAlign.right,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 2.h),
                                if (transactionByid?.status.toUpperCase() !=
                                    "SUCCESS") ...[
                                  // SizedBox(height: 8.h),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Status:",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        "Failed",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                SizedBox(height: 2.h),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      transactionByid?.status.toUpperCase() ==
                                              "SUCCESS"
                                          ? "Amount Paid:"
                                          : "Amount to be Paid:",
                                      style: TextStyle(
                                        color: colors.white,
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      "₹${_getAmountFromTransaction()}",
                                      style: TextStyle(
                                        color: transactionByid?.status
                                                    .toUpperCase() ==
                                                "SUCCESS"
                                            ? Colors.white
                                            : colors.white,
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(height: 24.h),
                        if (transactionByid?.status?.toUpperCase() ==
                            "SUCCESS") ...[
                          SizedBox(height: 12.h),
                          _goBackButton(),
                        ] else ...[
                          _payNowButton(),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _goBackButton() {
    return SizedBox(
      width: double.infinity,
      height: 48.h,
      child: ElevatedButton(
        onPressed: () {
          Get.until((route) =>
              Get.currentRoute == '/utilities' ||
              route.settings.name == '/utilities');
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.lightBlueAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        child: Text("Go to main Dashboard",
            style: TextStyle(color: colors.white, fontSize: 14.sp)),
      ),
    );
  }

  Widget _payNowButton() {
    return SizedBox(
      width: double.infinity,
      height: 48.h,
      child: ElevatedButton(
        onPressed: () async {
          try {
            String serviceType = transactionByid?.serviceType ?? "";
            final String randomKey = const Uuid().v4();

            String operatorCode = serviceType == "prepaidMobile"
                ? (transactionByid?.requestObj as PrepaidMobileRequest)
                    .operatorCode
                : (transactionByid?.requestObj as OtherServiceRequest)
                    .operatorCode;

            if (serviceType == "prepaidMobile") {
              final plan = (transactionByid?.requestObj as PrepaidMobileRequest)
                  .rechargePlan;
              final rechargeFor =
                  (transactionByid?.requestObj as PrepaidMobileRequest)
                      .rechargeFor;
              final circleCode =
                  (transactionByid?.requestObj as PrepaidMobileRequest)
                      .circleCode;

              PlanDescription planDescription = PlanDescription(
                id: plan.id,
                operatorId: plan.operatorId,
                circleId: plan.circleId,
                rechargeAmount: plan.rechargeAmount,
                rechargeTalktime: plan.rechargeTalktime,
                rechargeValidity: plan.rechargeValidity,
                rechargeShortDesc: plan.rechargeShortDesc,
                rechargeLongDesc: plan.rechargeLongDesc,
                rechargeType: rechargeTypeValues.map[plan.rechargeType],
              );

              bool isSuccess = await utilityController.performRecharge(
                rechargePlan: planDescription,
                operatorCode: operatorCode,
                circleCode: circleCode,
                key: randomKey,
                rechargeMode: "1",
                rechargeFor: RechargeUserInfo(
                  name: rechargeFor.name,
                  mobileNo: rechargeFor.mobileNo,
                ),
                context: context,
              );

              if (isSuccess) {
                showDialog(
                  context: context,
                  barrierColor: Colors.black54,
                  builder: (_) => _buildSuccessDialog(),
                );
              }
            } else {
              final transactionPayload = transactionByid?.requestObj;

              if (transactionPayload == null) {
                throw Exception("Invalid Request Data");
              }

              List<Map<String, dynamic>> requestList = [];

              // Get biller info from the transaction's billerInfoResponse
              if (transactionByid?.billerInfoResponse?.request != null) {
                final billerFields =
                    transactionByid!.billerInfoResponse!.request;

                // First field gets consumerNumber value
                if (billerFields.isNotEmpty) {
                  String consumerNumber = "";
                  if (transactionPayload is OtherServiceRequest) {
                    consumerNumber = transactionPayload.consumerNumber;
                  } else if (transactionPayload is Map<String, dynamic>) {
                    consumerNumber =
                        transactionPayload['consumerNumber']?.toString() ?? "";
                  }

                  requestList.add({
                    "Key": billerFields[0].key,
                    "Value": consumerNumber,
                    "isOptional":
                        billerFields[0].isOptional?.toString() ?? "False",
                  });
                }

                // Remaining fields get values from otherValues array
                List<String> otherValues = [];
                if (transactionPayload is OtherServiceRequest) {
                  otherValues = transactionPayload.otherValues ?? [];
                } else if (transactionPayload is Map<String, dynamic>) {
                  otherValues = (transactionPayload['otherValues'] as List?)
                          ?.map((e) => e.toString())
                          .toList() ??
                      [];
                }

                // Map remaining fields to otherValues (starting from index 1 for fields, index 0 for otherValues)
                for (int i = 1; i < billerFields.length; i++) {
                  final value =
                      (i - 1 < otherValues.length) ? otherValues[i - 1] : "";
                  requestList.add({
                    "Key": billerFields[i].key,
                    "Value": value,
                    "isOptional":
                        billerFields[i].isOptional?.toString() ?? "False",
                  });
                }
              }

              Map<String, dynamic> requestData = {
                "Request": requestList,
              };

              print("Reconstructed request data: $requestData");
              print("Service Type being passed: $serviceType"); // Debug log

              // Call getBillDetail with the reconstructed data
              BillDetailData billData = await controller.getBillDetail(data: {
                "operatorCode": operatorCode,
                "requestData": requestData,
              });

              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => Dialog(
                  backgroundColor: Colors.transparent,
                  insetPadding:
                      EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 400.w,
                      maxHeight: Get.height * 0.85,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BillDetails(
                          billData: billData,
                          operatorCode: operatorCode,
                          serviceType: serviceType,
                          data: requestData,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
          } catch (e) {
            final errorMessage =
                e.toString().replaceAll("Exception:", "").trim();

            if (errorMessage.toLowerCase().contains("payment received") ||
                errorMessage.toLowerCase().contains("no bill due")) {
              commonWidgets.showUtilityNoDueToast(context);
              return;
            }
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Error: $errorMessage"),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.lightBlueAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        child: Text("Pay Now",
            style: TextStyle(color: colors.white, fontSize: 14.sp)),
      ),
    );
  }

  Widget _buildSuccessDialog() {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Container(
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 64.r),
            SizedBox(height: 16.h),
            Text(
              "Payment Successful",
              style: TextStyle(
                color: Colors.black,
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              "Your payment was completed successfully.",
              style: TextStyle(
                color: Colors.black54,
                fontSize: 14.sp,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  locator<UserTracing>().trace(ScreensTracing.backButton,
                      ScreensTracing.backButton, ScreensTracing.backButton);
                  Get.back();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightBlueAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                child: Text(
                  "Go Back",
                  style: TextStyle(color: colors.white, fontSize: 14.sp),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getAmountFromTransaction() {
    if (transactionByid == null) return "0";

    String serviceType = transactionByid!.serviceType ?? "";

    if (serviceType.toLowerCase().contains('prepaid') ||
        serviceType.toLowerCase().contains('mobile')) {
      final req = transactionByid!.requestObj;
      if (req is PrepaidMobileRequest) {
        return req.rechargePlan.rechargeAmount ?? "0";
      } else if (req is Map<String, dynamic>) {
        try {
          final parsedReq = PrepaidMobileRequest.fromJson(req);
          return parsedReq.rechargePlan.rechargeAmount ?? "0";
        } catch (e) {
          print("Error parsing prepaid request for amount: $e");
          return "0";
        }
      }
    } else {
      final req = transactionByid!.requestObj;
      if (req is OtherServiceRequest) {
        return req.amount.toString();
      } else if (req is Map<String, dynamic>) {
        return req['amount']?.toString() ?? "0";
      }
    }
    return "0";
  }
}
