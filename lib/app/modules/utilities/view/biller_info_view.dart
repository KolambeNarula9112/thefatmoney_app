import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../di/di.dart';
import '../../../data/models/utilities/bill_details_model.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/utility_controller.dart';
import 'bill_details_view.dart';
import '../../../utils/gradient_text.dart';
import 'particularbillTransaction_screen.dart';
import '../../../data/models/utilities/biller_info_model.dart';

class BillerInfoView extends StatefulWidget {
  final String operatorName;
  final String operatorCode;
  final String serviceType;
  const BillerInfoView({
    super.key,
    required this.operatorCode,
    required this.operatorName,
    required this.serviceType,
  });

  @override
  State<BillerInfoView> createState() => _BillerInfoViewState();
}

class _BillerInfoViewState extends State<BillerInfoView> {
  final TextEditingController consumerNumberController =
      TextEditingController();
  final TextEditingController nicknameController = TextEditingController();
  final UtilityController controller = Get.find<UtilityController>();
  final UtilityController utilityController = Get.find<UtilityController>();
  final _formKey = GlobalKey<FormState>();
  static final _allowedCharsRegex = RegExp(r'^[a-zA-Z0-9\-/]+$');
  Map<String, dynamic> requestBody = {};

  @override
  void initState() {
    controller.getBillerInfo(operatorCode: widget.operatorCode);
    controller.getRecentTransactions(
      serviceType: widget.serviceType,
      operatorCode: widget.operatorCode,
    );
    print("Fetching bills for operatorCode: ${widget.operatorCode}");
    super.initState();
  }

  void sendDataToApi() {
    List<Map<String, dynamic>> requestList =
        controller.billerInfoFeilds.map((field) {
      String fieldValue;

      if (field.options != null && field.selectedValue != null) {
        fieldValue = field.selectedValue!;
      } else {
        fieldValue = field.controller.text.trim();
      }

      return {
        "Key": field.key,
        "Value": fieldValue,
        "isOptional": field.isOptional
      };
    }).toList();

    requestBody = {
      "Request": requestList,
    };
    print("Sending data: $requestBody");
  }

  Widget _buildContinueButton() {
    return Obx(() {
      bool allFieldsFilled = controller.billerInfoFeilds.every((field) {
        if (field.options != null) {
          return field.isOptional || field.selectedValue != null;
        } else {
          return field.isOptional || field.controller.text.trim().isNotEmpty;
        }
      });

      return Align(
        alignment: Alignment.bottomCenter,
        child: Opacity(
          opacity: allFieldsFilled ? 1.0 : 0.3,
          child: commonWidgets.primaryButton(
            allFieldsFilled,
            eventName: 'Continue',
            onTap: () async {
              if (_formKey.currentState!.validate()) {
                sendDataToApi();

                try {
                  BillDetailData billData = await controller.getBillDetail(
                      data: {
                        "operatorCode": widget.operatorCode,
                        "requestData": requestBody
                      });
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => Dialog(
                      backgroundColor: Colors.transparent,
                      insetPadding: EdgeInsets.symmetric(
                          horizontal: 24.w, vertical: 24.h),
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
                              operatorCode: widget.operatorCode,
                              serviceType: widget.serviceType,
                              data: requestBody,
                              nickname:
                                  nicknameController.text.trim().isNotEmpty
                                      ? nicknameController.text.trim()
                                      : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                } catch (e) {
                  final errorMessage =
                      e.toString().replaceAll("Exception:", "").trim();
                  if (errorMessage.toLowerCase().contains("payment received") ||
                      errorMessage.toLowerCase().contains("no bill due")) {
                    commonWidgets.showUtilityNoDueToast(context);
                    return;
                  }
                  bool assigned = false;
                  for (var field in controller.billerInfoFeilds) {
                    if (!assigned &&
                        errorMessage
                            .toLowerCase()
                            .contains(field.key.toLowerCase())) {
                      field.errorMessage = errorMessage;
                      assigned = true;
                    } else {
                      field.errorMessage = null;
                    }
                  }
                  if (!assigned) {
                    final firstRequired = controller.billerInfoFeilds
                        .firstWhereOrNull((f) => !f.isOptional);
                    if (firstRequired != null) {
                      firstRequired.errorMessage = errorMessage;
                    }
                  }
                  _formKey.currentState!.validate();
                  setState(() {});
                }
              }
            },
          ),
        ),
      );
    });
  }

  Widget _buildRecentTransactions() {
    return Obx(() {
      final transactions = controller.recentTransactions
          .where((tx) =>
              (tx.requestObj?['operatorCode'] ?? '') == widget.operatorCode &&
              (tx.status ?? "FAILURE") == "SUCCESS")
          .toList();

      if (transactions.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 18.0.h),
          ...transactions.map((transaction) {
            final operatorCode =
                transaction.requestObj?['operatorCode'] ?? "N/A";
            final consumerNumber =
                transaction.requestObj?['consumerNumber']?.toString() ?? "N/A";
            final amount =
                transaction.requestObj?['amount']?.toString() ?? "N/A";
            final date = transaction.createdAt != null
                ? transaction.createdAt.toString().substring(0, 10)
                : "N/A";

            return Padding(
              padding: EdgeInsets.only(top: 7.0.h),
              child: Container(
                height: 56.0.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.0.r),
                  border: Border.all(
                    width: 1.0.w,
                    color: Color(0xffECF5FF).withOpacity(0.20),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 11.0.w),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        height: 30.0.h,
                        width: 30.0.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xffF7E0FF),
                        ),
                        child: Center(
                          child: Text(
                            operatorCode.isNotEmpty ? operatorCode[0] : "T",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                              fontSize: 16.0.sp,
                              color: Color(0xff92709E),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10.0.w),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(top: 11.0.h),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "$operatorCode - $consumerNumber",
                                style: GoogleFonts.poppins(
                                  fontSize: 14.0.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                "₹$amount • Paid on $date",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 12.0.sp,
                                  color: Colors.white,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: 10.0.w),
                      GestureDetector(
                        onTap: () {
                          locator<UserTracing>().trace("",
                              ScreensTracing.billDetailScreen, "Details Button Tapped");
                          Get.to(() => BillDetailScreen(
                                transactionId: transaction.id ?? "",
                              ));
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GradientText(
                              "View Details",
                              colors: [Color(0xff20FFFD), Color(0xff0098E8)],
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w400,
                                fontSize: 12.0.sp,
                              ),
                            ),
                            SizedBox(width: 7.0.w),
                            Container(
                              height: 18.0.h,
                              width: 18.0.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xff20FFFD),
                                    Color(0xff0098E8)
                                  ],
                                ),
                              ),
                              child: Icon(
                                Icons.arrow_forward_ios,
                                size: 8.0.h,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ],
      );
    });
  }

  Widget _buildTextField(DynamicField field) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        cursorColor: colors.buttonGradient2,
        controller: field.controller,
        onChanged: (value) {
          field.errorMessage = null;
          setState(() {});
        },
        decoration: InputDecoration(
          focusColor: Colors.white,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0.r),
            borderSide:
                BorderSide(color: Colors.white.withOpacity(0.5), width: 1.0.w),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0.r),
            borderSide: BorderSide(color: Colors.white, width: 1.0.w),
          ),
          labelText: field.key,
          labelStyle: GoogleFonts.poppins(
            fontSize: 12.0.sp,
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
          hintText: field.value,
          hintStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w400,
            fontSize: 14.0.sp,
            color: Colors.white.withOpacity(0.5),
          ),
          errorStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w400,
            fontSize: 12.0.sp,
            color: Colors.red,
          ),
          errorMaxLines: 3,
          filled: true,
          fillColor: Colors.transparent,
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0.r),
            borderSide: BorderSide(color: Colors.red, width: 1.0.w),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0.r),
            borderSide: BorderSide(color: Colors.red, width: 1.0.w),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0.r),
            borderSide: BorderSide(color: Colors.white, width: 1.0.w),
          ),
        ),
        validator: (val) {
          if (field.errorMessage != null) return field.errorMessage;
          if (!field.isOptional && (val == null || val.trim().isEmpty)) {
            return '${field.key} is required';
          }

          if (field.key.toLowerCase().contains('pack') &&
              field.key.toLowerCase().contains('name')) {
            if (val != null && val.trim().length < 80) {
              return 'Pack Name must be at least 80 characters long (currently ${val.trim().length})';
            }
          }

          return null;
        },
      ),
    );
  }

  Widget _buildDropdownField(DynamicField field) {
    final focusNode = FocusNode();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Container(
        constraints: BoxConstraints(
          minWidth: MediaQuery.of(context).size.width * 0.9,
          maxWidth: MediaQuery.of(context).size.width * 0.98,
        ),
        child: commonWidgets.commonDropdown<String>(
          value: field.selectedValue,
          items: field.options!
              .map((String value) => DropdownMenuItem<String>(
                    value: value,
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.85,
                      child: Text(
                        value,
                        style: GoogleFonts.poppins(
                          fontSize: 14.0.sp,
                          fontWeight: FontWeight.w400,
                          color: Colors.white,
                        ),
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                        softWrap: true,
                      ),
                    ),
                  ))
              .toList(),
          onChanged: (String? newValue) {
            setState(() {
              field.selectedValue = newValue;
              field.errorMessage = null;
              field.controller.text = newValue ?? '';
            });
          },
          focusNode: focusNode,
          labelText: field.key,
          dropdownBackgroundColor: colors.blueColor,
          hintText: "Select a value",
          floatingLabelBehavior: FloatingLabelBehavior.auto,
          // dropdownMaxHeight: 300.0,
        ),
      ),
    );
  }

  Widget _buildField(DynamicField field) {
    bool shouldShowDropdown =
        field.options != null && field.options!.isNotEmpty;

    if (!shouldShowDropdown &&
        field.value.contains('/-') &&
        field.value.contains(',')) {
      final options = field.value.split(',').map((e) => e.trim()).toList();
      if (options.length > 1) {
        field.options = options;
        field.selectedValue = options.first;
        shouldShowDropdown = true;
      }
    }

    if (shouldShowDropdown) {
      return _buildDropdownField(field);
    } else {
      return _buildTextField(field);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
          preferredSize: Size.fromHeight(80.0.h),
          child: commonWidgets.electricityProviderDetailAppBar(
              title: widget.operatorName)),
      body: Stack(
        children: [
          Container(
            height: Get.height,
            width: Get.width,
            decoration: AppTheme.updatedTheme,
          ),
          SafeArea(
            child: Padding(
              padding:
                  EdgeInsets.only(top: 16.0.h, left: 12.0.w, right: 12.0.w),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Enter Account Details",
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500, fontSize: 16.0.sp),
                    ),
                    Form(
                      key: _formKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      child: Obx(() {
                        return Column(
                          children: [
                            ...controller.billerInfoFeilds.map((field) {
                              return _buildField(field);
                            }).toList(),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 8.0),
                              child: TextFormField(
                                cursorColor: colors.buttonGradient2,
                                controller: nicknameController,
                                decoration: InputDecoration(
                                    focusColor: Colors.white,
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(8.0.r),
                                        borderSide: BorderSide(
                                            color:
                                                Colors.white.withOpacity(0.5),
                                            width: 1.0.w)),
                                    focusedBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(8.0.r),
                                        borderSide: BorderSide(
                                            color: Colors.white, width: 1.0.w)),
                                    labelText: "Nickname",
                                    labelStyle: GoogleFonts.poppins(
                                        fontSize: 12.0.sp,
                                        fontWeight: FontWeight.w400,
                                        color: Colors.white),
                                    hintText: "E.g., Home",
                                    hintStyle: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 14.0.sp,
                                        color: Colors.white.withOpacity(0.5)),
                                    filled: true,
                                    fillColor: Colors.transparent,
                                    border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(8.0.r),
                                        borderSide: BorderSide(
                                            color: Colors.white,
                                            width: 1.0.w))),
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                    SizedBox(
                      height: 10.0.h,
                    ),
                    Text(
                      "This allows The FAT Money to fetch your current and future bill so that you can view and pay to them.",
                      style: GoogleFonts.poppins(
                          fontSize: 12.0.sp,
                          fontWeight: FontWeight.w400,
                          color: Colors.white),
                    ),
                    SizedBox(
                      height: 18.0.h,
                    ),
                    _buildContinueButton(),
                    _buildRecentTransactions(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
