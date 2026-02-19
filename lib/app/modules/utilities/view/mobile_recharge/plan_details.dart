import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../../../../data/models/utilities/mobile_operator_detail_model.dart';
import '../../../../data/models/utilities/mobile_plan_model.dart';
import '../../controllers/utility_controller.dart';

class PlanDetailScreen extends StatefulWidget {
  final MobileOperatorDetail? operatorDetail;
  final PlanDescription plan;
  final String mobileNo;
  final String contactName;
  final String operatorCode;
  final String serviceType;

  const PlanDetailScreen({
    this.operatorDetail,
    super.key,
    required this.plan,
    required this.mobileNo,
    required this.contactName,
    required this.operatorCode,
    required this.serviceType,
  });

  @override
  State<PlanDetailScreen> createState() => _PlanDetailScreenState();
}

class _PlanDetailScreenState extends State<PlanDetailScreen> {
  Map<String, String>? _details;

  String cleanMobileNumber(String rawNumber) {
    return rawNumber.replaceAll(RegExp(r'\D'), '');
  }

  final UtilityController utilityController = Get.find<UtilityController>();

  Map<String, String> parseRechargeShortDesc(String? desc) {
    final Map<String, String> result = {};

    final parts = desc?.split('|');

    for (var part in parts!) {
      final keyValue = part.split(':');

      if (keyValue.length >= 2) {
        final key = keyValue[0].trim();
        final value = keyValue.sublist(1).join(':').trim();

        result[key] = value;
      }
    }

    return result;
  }

  late Map<String, String> userMap;
  late RechargeUserInfo userInfo;

  @override
  void initState() {
    super.initState();

    _details = parseRechargeShortDesc(widget.plan.rechargeShortDesc);

    userMap = {
      "mobileNo": cleanMobileNumber(widget.mobileNo),
      "name": widget.contactName,
    };
    userInfo = RechargeUserInfo.fromJson(userMap);

    print("YASH$_details");
  }

  @override
  Widget build(BuildContext context) {
    // String circleID = widget.operatorDetail?.operatorCode ?? "";
    final String randomKey = const Uuid().v4();

    return Center(
      child: Container(
        width: 320.w,
        padding: EdgeInsets.all(16.w),
        // decoration: AppTheme.getBackgroundDecoration(),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [
            Color(0xff15265C),
            Color(0xff1E3683),
            Color(0xff15265C),
          ]),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.only(bottom: 12.h),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '₹${widget.plan.rechargeAmount} Plan Details',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, color: Colors.white),
                )
              ],
            ),
            SizedBox(height: 12.h),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: double.infinity,
                height: 1,
                color: Colors.white24,
              ),
            ),
            SizedBox(height: 12.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Validity",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                // Text(
                //   "Data",
                //   style: TextStyle(
                //     color: Colors.white70,
                //     fontSize: 13.sp,
                //     fontWeight: FontWeight.w500,
                //   ),
                // ),
              ],
            ),
            SizedBox(height: 4.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(widget.plan.rechargeValidity ?? '-',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    )),
                // Text(_details?["Data"] ?? '-',
                //     style: TextStyle(
                //       color: Colors.white,
                //       fontSize: 14.sp,
                //       fontWeight: FontWeight.bold,
                //     )),
              ],
            ),
            Divider(color: Colors.white24, height: 24.h),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Plan Details :",
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14.sp),
              ),
            ),
            SizedBox(height: 8.h),
            // _detailLine("Calls", _details?["Calls"] ?? "N/A"),
            // _detailLine("Data", _details?["Data"] ?? "N/A"),
            // _detailLine("SMS", _details?["SMS"] ?? "N/A"),
            _detailLine("Details",
                widget.plan.rechargeShortDesc ?? "No description available"),
            SizedBox(height: 20.h),
            SizedBox(
              width: double.infinity,
              height: 45.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00BFFF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                onPressed: () async {
                  MobileOperatorDetail operatorDetail =
                      await utilityController.getMobileOperatorDetail(
                    mobileNo: cleanMobileNumber(widget.mobileNo),
                  );

                  String circlecode = operatorDetail.circleCode?.trim() ?? "";
                  if (circlecode.isEmpty) {
                    circlecode = widget.operatorDetail?.circleCode ?? '';
                  }

                  try {
                    bool isSuccess = await utilityController.performRecharge(
                      operatorCode: widget.operatorCode,
                      circleCode: circlecode,
                      key: randomKey,
                      rechargePlan: widget.plan,
                      rechargeMode: "1",
                      rechargeFor: userInfo,
                      context: context,
                    );
                    final billFetchReq = {
                      "Request": [
                        {
                          "Key": "Mobile Number",
                          "Value": cleanMobileNumber(widget.mobileNo),
                          "isOptional": false
                        },
                        {
                          "Key": "Amount",
                          "Value": widget.plan.rechargeAmount.toString(),
                          "isOptional": false
                        },
                      ]
                    };

                    final billFetchRes = {
                      "desc": widget.plan.rechargeShortDesc ?? '',
                      "validity": widget.plan.rechargeValidity ?? '',
                      "amount": widget.plan.rechargeAmount.toString(),
                    };

                    await utilityController.AddBillers(
                      operatorCode: widget.operatorCode,
                      serviceType: widget.serviceType ?? '',
                      billFetchReq: billFetchReq,
                      billFetchRes: billFetchRes,
                    );
                    if (isSuccess) {
                      showDialog(
                        context: context,
                        barrierColor: Colors.black54,
                        builder: (_) => Dialog(
                          backgroundColor: Colors.transparent,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [
                                Color(0xff15265C),
                                Color(0xff1E3683),
                                Color(0xff15265C),
                              ]),
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            padding: EdgeInsets.all(20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "Recharge Successful",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 10),
                                Text(
                                  "Your mobile has been recharged successfully.",
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 20),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          Theme.of(context).primaryColor,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                    child: Text("OK"),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                  } catch (e) {
                    Get.snackbar("Error", "Recharge failed: $e");
                  }
                },
                child: Text(
                  "Proceed with ₹${widget.plan.rechargeAmount}",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
    ;
  }

  Widget _detailLine(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("$label : ",
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 13.sp)),
          Expanded(
            child: Text(value,
                style: TextStyle(
                    color: Colors.white.withOpacity(0.9), fontSize: 13.sp)),
          ),
        ],
      ),
    );
  }
}
