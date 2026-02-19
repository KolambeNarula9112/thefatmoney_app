import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../di/di.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/utility_controller.dart';
import 'credit_details_view.dart';
import 'particularbillTransaction_screen.dart';
import '../widgets/credit_card_list_widget.dart';

class AddCreditCardView extends StatefulWidget {
  final String operatorName;
  final String operatorCode;

  const AddCreditCardView({
    super.key,
    required this.operatorCode,
    required this.operatorName,
  });

  @override
  State<AddCreditCardView> createState() => _AddCreditCardViewState();
}

class _AddCreditCardViewState extends State<AddCreditCardView> {
  final UtilityController controller = Get.find<UtilityController>();
  final TextEditingController nicknameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  static final _allowedCharsRegex = RegExp(r'^[a-zA-Z0-9\-/]+$');
  Map<String, dynamic> requestBody = {};
  List<Map<String, dynamic>> requestList = [];
  bool _isInitialLoadComplete = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    try {
      await controller.getBillerInfo(operatorCode: widget.operatorCode);
      setState(() {
        _isInitialLoadComplete = true;
      });
    } catch (e) {
      setState(() {
        _isInitialLoadComplete = true;
      });
    }
  }

  String getFieldValue(String key) {
    final match = controller.billerInfoFeilds.firstWhereOrNull(
      (field) => field.key.toLowerCase().contains(key.toLowerCase()),
    );
    return match?.controller.text.trim() ?? "";
  }

  void sendDataToApi() async {
    requestList = controller.billerInfoFeilds.map((field) {
      return {
        "Key": field.key,
        "Value": field.controller.text.trim(),
        "isOptional": field.isOptional,
      };
    }).toList();

    requestBody = {
      "Request": requestList,
    };

    final creditCardNumber = getFieldValue("credit card");
    final mobileNumber = getFieldValue("mobile");
    var billData;
    bool hasDue = false;

    try {
      billData = await controller.getBillDetail(data: {
        "operatorCode": widget.operatorCode,
        "requestData": requestBody,
      });

      final statusCode =
          controller.billDetailsModel.value?.statuscode?.toUpperCase() ?? "";
      
      if ((statusCode == "SUCCESS" || statusCode == "TXN") &&
          billData.dueAmount != null &&
          billData.dueAmount!.isNotEmpty &&
          (int.tryParse(billData.dueAmount!) ?? 0) > 0) {
        hasDue = true;
      } else {
      }
    } catch (e) {}

    try {
      await controller.postCreditCardBill(
        operatorCode: widget.operatorCode,
        creditCardNumber: creditCardNumber,
        mobileNumber: mobileNumber,
      );
    } catch (e) {}

    if (!hasDue) {
      commonWidgets.showUtilityNoDueToast(context);
      return;
    }
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
        child: GestureDetector(
          onTap: () {
            Get.back();
            locator<UserTracing>().trace(
                      "", ScreensTracing.creditCardDetailScreen, "Get Details Button Tapped");
            Get.to(() => BillDetailScreen(
                  transactionId: billData.billNumber ?? "",
                ));
          },
          child: CreditDetails(
            billData: billData,
            operatorCode: widget.operatorCode,
            data: {
              "creditCardNumber": creditCardNumber,
              "mobileNumber": mobileNumber,
              "billFetchReq": requestBody,
            },
            nickname: nicknameController.text.trim().isNotEmpty
                ? nicknameController.text.trim()
                : null,
          ),
        ),
      ),
    );
  }

  Widget _buildContinueButton() {
    bool allFieldsFilled = controller.billerInfoFeilds.every(
      (field) => field.isOptional || field.controller.text.trim().isNotEmpty,
    );

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: allFieldsFilled ? 1.0 : 0.3,
      child: commonWidgets.primaryButton(
        allFieldsFilled,
        eventName: 'Proceed',
        onTap: allFieldsFilled
            ? () async {
                if (_formKey.currentState!.validate()) {
                  sendDataToApi();
                }
              }
            : null,
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(80.0.h),
        child: commonWidgets.electricityProviderDetailAppBar(
          title: widget.operatorName,
        ),
      ),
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
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.only(bottom: 280.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Enter Card Details",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                              fontSize: 16.0.sp,
                            ),
                          ),
                          SizedBox(height: 16.0.h),
                          Form(
                            key: _formKey,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            child: Column(
                              children: [
                                ...controller.billerInfoFeilds.map((field) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8.0),
                                    child: TextFormField(
                                      cursorColor: colors.buttonGradient2,
                                      controller: field.controller,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                            _allowedCharsRegex),
                                      ],
                                      onChanged: (value) {
                                        field.errorMessage = null;
                                        setState(() {});
                                      },
                                      decoration: InputDecoration(
                                          focusColor: Colors.white,
                                          enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8.0.r),
                                              borderSide: BorderSide(
                                                  color: Colors.white
                                                      .withOpacity(0.5),
                                                  width: 1.0.w)),
                                          focusedBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8.0.r),
                                              borderSide: BorderSide(
                                                  color: Colors.white,
                                                  width: 1.0.w)),
                                          labelText: field.key,
                                          labelStyle: GoogleFonts.poppins(
                                              fontSize: 12.0.sp,
                                              fontWeight: FontWeight.w400,
                                              color: Colors.white),
                                          hintText: field.value,
                                          hintStyle: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w400,
                                              fontSize: 14.0.sp,
                                              color: Colors.white
                                                  .withOpacity(0.5)),
                                          errorStyle: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w400,
                                              fontSize: 12.0.sp,
                                              color: Colors.red),
                                          errorMaxLines: 3,
                                          filled: true,
                                          fillColor: Colors.transparent,
                                          errorBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(8.0.r),
                                            borderSide: BorderSide(
                                                color: Colors.red,
                                                width: 1.0.w),
                                          ),
                                          focusedErrorBorder:
                                              OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(8.0.r),
                                            borderSide: BorderSide(
                                                color: Colors.red,
                                                width: 1.0.w),
                                          ),
                                          border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8.0.r),
                                              borderSide:
                                                  BorderSide(color: Colors.white, width: 1.0.w))),
                                      validator: (val) {
                                        if (field.errorMessage != null)
                                          return field.errorMessage;
                                        if (!field.isOptional &&
                                            (val == null ||
                                                val.trim().isEmpty)) {
                                          return '${field.key} is required';
                                        }
                                        return null;
                                      },
                                    ),
                                  );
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
                                                color: Colors.white
                                                    .withOpacity(0.5),
                                                width: 1.0.w)),
                                        focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(8.0.r),
                                            borderSide: BorderSide(
                                                color: Colors.white,
                                                width: 1.0.w)),
                                        labelText: "Nickname",
                                        labelStyle: GoogleFonts.poppins(
                                            fontSize: 12.0.sp,
                                            fontWeight: FontWeight.w400,
                                            color: Colors.white),
                                        hintText: "E.g., Home",
                                        hintStyle: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w400,
                                            fontSize: 14.0.sp,
                                            color:
                                                Colors.white.withOpacity(0.5)),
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
                            ),
                          ),
                          SizedBox(height: 32.h),
                          _buildContinueButton(),
                          SizedBox(height: 24.h),
                          Obx(() {
                            if (controller.billers.isEmpty) {
                              return SizedBox.shrink();
                            }                       
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 24.h),
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Your Recent Card",
                                        style: TextStyle(
                                          fontSize: 16.0.sp,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 12.h),
                                CreditCardListWidget(
                                  maxItems: 2,
                                  showDeleteOption: true,
                                  onItemDeleted: () {
                                    controller.getBillers(serviceType: "creditCard");
                                  },
                                ),
                              ],
                            );
                          }),
                        ],
                      ),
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
}
