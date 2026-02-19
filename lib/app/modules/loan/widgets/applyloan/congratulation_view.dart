import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../../../di/di.dart';
import '../../../../core/constants/asset_url.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../controllers/loan_controller.dart';
import '../digio_kyc.dart';

class CongratulationView extends StatefulWidget {
  const CongratulationView({Key? key}) : super(key: key);

  @override
  _CongratulationViewState createState() => _CongratulationViewState();
}

class _CongratulationViewState extends State<CongratulationView> {
  final LoanController loanController = Get.find<LoanController>();
  Map<String, dynamic>? loanDetails;
  bool isLoading = true;
  String errorMessage = '';
  String? loanId;

  @override
  void initState() {
    super.initState();
    loanId = Get.parameters['loanId'];
    _loadCurrentLoanDetails();
  }

  Future<void> _loadCurrentLoanDetails() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });
    final result =
        await loanController.fetchAndSetLoanApplicationDetails(loanId: loanId);
    if (result == null) {
      setState(() {
        isLoading = false;
        errorMessage = 'No application ID found';
      });
    } else if (result.containsKey('error')) {
      setState(() {
        isLoading = false;
        errorMessage = result['error'];
      });
    } else {
      setState(() {
        loanDetails = result;
        isLoading = false;
      });
    }
  }

  bool _isLoanApproved() {
    if (loanDetails == null) return false;
    String status = (loanDetails?['status']?.toString() ?? '').toLowerCase();
    return status == 'approved';
  }

  String _getCurrentStatus() {
    if (loanDetails == null) return 'Unknown';
    return _formatStatus(loanDetails?['status']);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: commonWidgets.customAppBarWithBack(
        title: _isLoanApproved() ? "Loan Approved" : "Loan Status",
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
            decoration: AppTheme.maindashboardTheme,
          ),
          SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 30.h),
                  _buildStatusIcon(),
                  SizedBox(height: 10.h),
                  _buildStatusTitle(),
                  SizedBox(height: 10.h),
                  _buildStatusSubtitle(),
                  SizedBox(height: 20.h),
                  Container(
                    decoration: BoxDecoration(
                      color: colors.blueColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    width: 219.w,
                    height: 29.h,
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (isLoading)
                            Padding(
                              padding: EdgeInsets.only(right: 8.w),
                              child: SizedBox(
                                width: 12.w,
                                height: 12.h,
                                child: CircularProgressIndicator(
                                  color: colors.white,
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          Flexible(
                            child: Builder(
                              builder: (context) {
                                String appNumber =
                                    loanDetails?['applicationNumber']
                                            ?.toString() ??
                                        "N/A";
                                return Text(
                                  "Application Number: $appNumber",
                                  style: TextStyle(
                                    color: colors.white,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w400,
                                  ),
                                  textAlign: TextAlign.center,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 30.h),
                  if (isLoading)
                    Container(
                      height: 100.h,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: colors.gradientColor,
                        ),
                      ),
                    )
                  else if (errorMessage.isNotEmpty)
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red),
                      ),
                      child: Column(
                        children: [
                          Text(
                            errorMessage,
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 14.sp,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          ElevatedButton(
                            onPressed: _loadCurrentLoanDetails,
                            child: Text("Retry"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colors.blueColor,
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (loanDetails != null)
                    _isLoanApproved()
                        ? _buildLoanDetailsCard()
                        : _buildStatusCard()
                  else
                    Container(
                      padding: EdgeInsets.all(16.w),
                      child: Text(
                        "No loan application details found",
                        style: TextStyle(
                          color: colors.white,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  SizedBox(height: 70.h),
                ],
              ),
            ),
          ),
          if (_isLoanApproved() && !isLoading && errorMessage.isEmpty)
            Positioned(
              bottom: 16.h,
              left: 16.w,
              right: 16.w,
              child: SizedBox(
                width: double.infinity,
                height: 48.h,
                child: commonWidgets.primaryButton(
                  true,
                  eventName: "Accept",
                  onTap: () async {
                    setState(() => isLoading = true);

                    try {
                      final acceptResult =
                          await loanController.acceptLoanApplicationData(
                        loanId: loanId,
                      );

                      if (acceptResult != null && acceptResult == true) {
                        final loanAmount = loanDetails?['amount']?.toString();
                        final digioResult = await loanController.digioEsign(
                          amount: loanAmount,
                          loanId: loanId,
                        );

                        if (digioResult.isNotEmpty) {
                          setState(() => isLoading = false);
                          String documentId = digioResult['documentId'] ?? '';
                          String identifier = digioResult['identifier'] ?? '';

                          if (documentId.isNotEmpty && identifier.isNotEmpty) {
                            await Digio.startDigioKyc(
                              documentId: documentId,
                              identifier: identifier,
                              accessToken: digioResult['accessToken']['id'],
                            );
                          } else {
                            Get.snackbar(
                                "Error", "Missing document details for e-sign",
                                backgroundColor: Colors.orange,
                                colorText: Colors.white);
                          }
                        } else {
                          // digioEsign failed
                          setState(() => isLoading = false);
                          Get.snackbar("Error",
                              "Loan accepted but e-sign failed. Please try again.",
                              backgroundColor: Colors.orange,
                              colorText: Colors.white);
                        }
                      } else {
                        // Accept failed
                        setState(() => isLoading = false);
                        Get.snackbar(
                            "Error", "Failed to accept loan application",
                            backgroundColor: Colors.red,
                            colorText: Colors.white);
                      }
                    } catch (e) {
                      setState(() => isLoading = false);
                      Get.snackbar(
                          "Error", "An error occurred: ${e.toString()}",
                          backgroundColor: Colors.red, colorText: Colors.white);
                    }
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusIcon() {
    if (isLoading || loanDetails == null) {
      return SvgPicture.asset(
        AssetUrl.check,
        width: 56.w,
        height: 56.h,
      );
    }

    if (_isLoanApproved()) {
      return SvgPicture.asset(
        AssetUrl.check,
        width: 56.w,
        height: 56.h,
      );
    } else {
      return Image.asset(
        AssetUrl.loanstatus_clock,
        width: 56.w,
        height: 56.h,
        color: colors.gradientColor,
      );
    }
  }

  Widget _buildStatusTitle() {
    if (isLoading || loanDetails == null) {
      return Text(
        "Loan Status",
        style: TextStyle(
          color: colors.gradientColor,
          fontSize: 20.sp,
          fontWeight: FontWeight.w500,
        ),
      );
    }

    if (_isLoanApproved()) {
      return Text(
        "Congratulations",
        style: TextStyle(
          color: colors.gradientColor,
          fontFamily: 'poppins',
          fontSize: 20.sp,
          fontWeight: FontWeight.w500,
        ),
      );
    } else {
      return Text(
        _getCurrentStatus(),
        style: TextStyle(
          color: colors.gradientColor,
          fontSize: 20.sp,
          fontWeight: FontWeight.w500,
        ),
      );
    }
  }

  Widget _buildStatusSubtitle() {
    if (isLoading || loanDetails == null) {
      return Text(
        "Loading loan status...",
        style: TextStyle(
          color: colors.white,
          fontSize: 16.sp,
          fontWeight: FontWeight.w400,
        ),
      );
    }

    if (_isLoanApproved()) {
      return Text(
        "Your loan is approved",
        style: TextStyle(
          color: colors.white,
          fontSize: 16.sp,
          fontWeight: FontWeight.w400,
        ),
      );
    }
    if (_getCurrentStatus().toLowerCase() == "accepted") {
      return Column(
        children: [
          SizedBox(height: 8.h),
          Text(
            _getStatusMessage(),
            style: TextStyle(
              color: colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }
    return Text(
      "Your loan status is ${_getCurrentStatus().toLowerCase()}",
      style: TextStyle(
        color: colors.white,
        fontSize: 16.sp,
        fontWeight: FontWeight.w400,
      ),
    );
  }

  Widget _buildStatusCard() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      margin: EdgeInsets.symmetric(vertical: 0.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Text(
              //   "Current Status",
              //   style: TextStyle(
              //     color: colors.white,
              //     fontSize: 14.sp,
              //     fontWeight: FontWeight.w400,
              //   ),
              // ),
              // Container(
              //   height: 28.h,
              //   width: 85.w,
              //   padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 6.w),
              //   decoration: BoxDecoration(
              //     borderRadius: BorderRadius.circular(4.r),
              //     color: statusColor,
              //   ),
              //   child: Center(
              //     child: FittedBox(
              //       fit: BoxFit.scaleDown,
              //       child: Text(
              //         status,
              //         maxLines: 1,
              //         overflow: TextOverflow.ellipsis,
              //         style: TextStyle(
              //           fontWeight: FontWeight.w500,
              //           fontFamily: 'Poppins',
              //           color: statusTextColor,
              //           fontSize: 14.sp,
              //         ),
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),
          SizedBox(height: 12.h),
          // Divider(color: colors.loanDivider.withOpacity(0.2)),
          if (loanId != null && loanId!.isNotEmpty) ...[
            SizedBox(height: 12.h),
            // _buildDetailRow("Loan ID", loanId!),
            // SizedBox(height: 12.h),
            // _buildDetailRow("Application No.",
            //     loanDetails?['applicationNumber']?.toString()),
          ],
        ],
      ),
    );
  }

  String _getStatusMessage() {
    String status = (loanDetails?['status']?.toString() ?? '').toLowerCase();
    switch (status) {
      case 'pending':
        return "Your loan application is under review. We'll notify you once there's an update.";
      case 'rejected':
        return "Unfortunately, your loan application was not approved. Please contact support for more details.";
      case 'processing':
        return "Your loan application is being processed. This may take some time.";
      case 'accepted':
        return "Your loan application is accepted and application status will be updated soon.";
      default:
        return "Your loan application status will be updated soon.";
    }
  }

  Widget _buildLoanDetailsCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (loanId != null && loanId!.isNotEmpty) ...[
          _buildDetailRow("Loan ID", loanId!),
        ],
        _buildDetailRow("Loan Name",
            loanDetails?['purpose']['name'].toString() ?? "Not specified"),
        _buildDetailRow("Application Number",
            loanDetails?['applicationNumber']?.toString()),
        _buildDetailRow("Loan Amount", _formatCurrency(loanDetails?['amount'])),
        _buildDetailRow("Period (Months)", loanDetails?['period']?.toString()),
        _buildDetailRow("Number of Installments",
            loanDetails?['numberOfInstallments']?.toString()),
        _buildDetailRow("Status", _formatStatus(loanDetails?['status'])),
        SizedBox(height: 16.h),
      ],
    );
  }

  String _formatStatus(dynamic status) {
    if (status == null || status.toString().isEmpty) return "Not specified";
    String value = status.toString();
    return value[0].toUpperCase() + value.substring(1);
  }

  Widget _buildDetailRow(String label, String? value) {
    if (value == null || value.isEmpty || value == 'null') {
      return SizedBox.shrink();
    }
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: 12.h, left: 5.w, right: 5.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 4,
                child: Text(
                  "$label:",
                  style: TextStyle(
                    color: colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'poppins',
                  ),
                ),
              ),
              Spacer(
                flex: 2,
              ),
              Expanded(
                flex: 4,
                child: Text(
                  value,
                  style: TextStyle(
                    color: colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'poppins',
                  ),
                ),
              ),
            ],
          ),
        ),
        Divider(
          color: colors.white.withOpacity(0.2),
          thickness: 0.5,
          height: 1,
        ),
        SizedBox(height: 12.h),
      ],
    );
  }

  String _formatCurrency(dynamic amount) {
    if (amount == null) return "Not specified";
    if (amount.toString() == "null") return "Not specified";

    try {
      double value = double.parse(amount.toString());
      return "₹${value.toStringAsFixed(2)}";
    } catch (e) {
      return amount.toString();
    }
  }
}
