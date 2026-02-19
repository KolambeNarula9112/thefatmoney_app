import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import '../../../../di/di.dart';
import '../../../data/models/loan/installment_list_model.dart';
import '../../../data/models/loan/loan_application_model.dart';
import '../../../data/services/common_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/loan_controller.dart';

class LoanPlanDetailsScreen extends StatefulWidget {
  final LoanApplicationRow loanApplication;

  LoanPlanDetailsScreen({
    Key? key,
    required this.loanApplication,
  }) : super(key: key);

  @override
  State<LoanPlanDetailsScreen> createState() => _LoanPlanDetailsScreenState();
}

class _LoanPlanDetailsScreenState extends State<LoanPlanDetailsScreen> {
  final LoanController loanController = Get.find<LoanController>();

  // State variables for installments
  List<InstallmentListRow> installments = [];
  bool isLoadingInstallments = false;
  bool hasInstallmentError = false;
  String errorMessage = "";

  @override
  void initState() {
    super.initState();
    // Load installments when the screen loads if application is granted
    if (widget.loanApplication.status?.toLowerCase() == "granted") {
      _loadInstallments();
    }
  }

  Future<void> _loadInstallments() async {
    setState(() {
      isLoadingInstallments = true;
      hasInstallmentError = false;
      errorMessage = "";
    });

    try {
      print(
          "🔍 Loading installments for application: ${widget.loanApplication.id}");

      final result = await CommonService.getInstallmentListApi(
        applicationId: widget.loanApplication.id ?? "",
      );

      setState(() {
        installments = result;
        isLoadingInstallments = false;
        hasInstallmentError = false;
      });

      print("✅ Loaded ${installments.length} installments successfully");
    } catch (e) {
      setState(() {
        isLoadingInstallments = false;
        hasInstallmentError = true;
        errorMessage = e.toString();
        installments = [];
      });

      print("❌ Error loading installments: $e");
    }
  }

  Future<void> _loadInstallmentsForGrantedApplication() async {
    // Log the granted application and refresh the UI installments
    print("🎯 Loading installments for granted application:");
    print("📋 Application ID: ${widget.loanApplication.id}");
    print("📋 Application Number: ${widget.loanApplication.applicationNumber}");
    print("📋 Status: ${widget.loanApplication.status}");

    // Refresh the UI installments
    await _loadInstallments();
  }

  @override
  Widget build(BuildContext context) {
    // double months = widget.period.toDouble() / 30;

    // // Parse the ISO 8601 date string
    // DateTime dateTime = DateTime.parse(widget.date);

    // // Create a DateFormat object with the desired format
    // DateFormat dateFormat = DateFormat('dd, MMM yyyy');

    // // Format the original date
    // String formattedDate = dateFormat.format(dateTime);
    // print(
    //     "The original formatted date is $formattedDate"); // Output: 03, Aug 2024

    // // Add days to the DateTime object
    // int daysToAdd = int.parse(widget.period);
    // DateTime updatedDate = dateTime.add(Duration(days: daysToAdd));

    // // Format the updated date
    // String updatedFormattedDate = dateFormat.format(updatedDate);
    // print(
    //     "The updated formatted date is $updatedFormattedDate"); // Output: 08, Aug 2024 (if period is 5 days)

    // // print("loanApplicaton $applicationId");
    // Get.put(LoanPlanDetailsController()); // Register LoanPlanDetailsController
    // await loanController.getLoanApplicationDetails(id: widget.applicationId);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.appbar,
        shadowColor: colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomRight: Radius.circular(10),
            bottomLeft: Radius.circular(10),
          ),
        ),
        titleSpacing: 0,
        centerTitle: false,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: Container(
            height: 30.h,
            width: 30.w,
            decoration: BoxDecoration(
              color: colors.white,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              iconSize: 20,
              icon: Icon(
                Icons.arrow_back,
                color: colors.black,
              ),
              onPressed: () {
                locator<UserTracing>().trace(ScreensTracing.backButton,
                    ScreensTracing.backButton, ScreensTracing.backButton);
                Get.back();
              },
            ),
          ),
        ),
        title: ListTile(
            subtitle: Text(
              "Loan ID- ${widget.loanApplication.applicationNumber}",
              style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  color: colors.white),
            ),
            title: Text(
              "${widget.loanApplication.purpose?.name} Detail",
              style: TextStyle(
                  fontSize: 14.sp,
                  color: colors.white,
                  fontWeight: FontWeight.w500),
            )),
      ),
      body: Container(
        decoration: AppTheme.maindashboardTheme,
        height: double.infinity,
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Container(
                    height: Get.size.height * 0.25,
                    width: Get.size.width,
                    decoration: BoxDecoration(
                        // color: colors.darkBlue, // Color of the outer container
                        gradient: LinearGradient(colors: [
                          Color(0xff15265C),
                          Color(0xff1E3683),
                          Color(0xff15265C),
                        ]),
                        borderRadius: BorderRadius.circular(20),
                        border:
                            Border.all(color: colors.white.withOpacity(0.2))),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Container(
                            height: Get.size.height *
                                0.10, // Adjusted height for red container
                            width: double.infinity,
                            decoration: BoxDecoration(
                              // color: colors.appbar,
                              borderRadius: BorderRadius.circular(15),
                              border: Border(
                                bottom: BorderSide(
                                  color: colors.white.withOpacity(0.2),
                                  width: 2, // Adjust thickness as needed
                                ),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Loan Amount',
                                        style: TextStyle(
                                          color: colors
                                              .white, // Adjusted text color for visibility
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      SizedBox(
                                        height: 5,
                                      ),
                                      RichText(
                                        text: TextSpan(
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.black,
                                          ),
                                          children: [
                                            TextSpan(
                                              text:
                                                  "₹${widget.loanApplication.amount}",
                                              style: TextStyle(
                                                  color: colors.white,
                                                  fontSize: 16.sp,
                                                  fontWeight: FontWeight
                                                      .w600), // Adjusted text color for visibility
                                            ),
                                            TextSpan(
                                              text: '.00',
                                              style: TextStyle(
                                                  color: colors.white,
                                                  fontSize: 12.sp,
                                                  fontWeight: FontWeight.w400),
                                            ),
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                  SizedBox(width: 117.w),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Tenure',
                                        style: TextStyle(
                                          color: colors
                                              .white, // Adjusted text color for visibility
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      SizedBox(
                                        height: 5,
                                      ),
                                      RichText(
                                        text: TextSpan(
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.black,
                                          ),
                                          children: [
                                            TextSpan(
                                              text:
                                                  '${widget.loanApplication.period}M',
                                              // text: "₹${controller.LoanDetailArray.value?.loanApplication?.period}",
                                              style: TextStyle(
                                                  color: colors.white,
                                                  fontSize: 16.sp,
                                                  fontWeight: FontWeight
                                                      .w500), // Adjusted text color for visibility
                                            ),
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'EMI Amount',
                                      style: TextStyle(
                                          color: colors.white,
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w400),
                                    ),
                                    SizedBox(
                                      height: 5,
                                    ),
                                    RichText(
                                      text: TextSpan(
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.black,
                                        ),
                                        children: [
                                          TextSpan(
                                            text:
                                                "₹${widget.loanApplication.emiAmount ?? 0}",
                                            style: TextStyle(
                                                color: colors.white,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 16.sp),
                                          ),
                                          // TextSpan(
                                          //   text: '00',
                                          //   style: TextStyle(color: Colors.grey),
                                          // ),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Total Returns',
                                      style: TextStyle(
                                          color: colors.white,
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w400),
                                    ),
                                    Text('+0%',
                                        style: TextStyle(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w600,
                                            color: colors.white))
                                  ],
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                  //installments display section
                  _buildInstallmentsSection(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Build installments section based on application status and data
  Widget _buildInstallmentsSection() {
    // If application is not granted, show message
    if (widget.loanApplication.status?.toLowerCase() != "granted") {
      return Container(
        height: Get.size.height * 0.5,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.info_outline,
              size: 79.h,
              color: colors.white.withOpacity(0.7),
            ),
            SizedBox(height: 16.h),
            Text(
              "Installments not available",
              style: TextStyle(
                color: Colors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              "Status: ${widget.loanApplication.status}",
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 12.sp,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      );
    }

    // If loading installments
    if (isLoadingInstallments) {
      return Container(
        height: Get.size.height * 0.5,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(colors.white),
            ),
            SizedBox(height: 16.h),
            Text(
              "Loading installments...",
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    // If error occurred
    if (hasInstallmentError) {
      return Container(
        height: Get.size.height * 0.5,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              AssetUrl.nobankaccount,
              height: 79.h,
              width: 87.w,
            ),
            SizedBox(height: 16.h),
            Text(
              "Failed to load installments!",
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              "Tap refresh to try again",
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 10.sp,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      );
    }

    // If no installments found
    if (installments.isEmpty) {
      return Container(
        height: Get.size.height * 0.5,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              AssetUrl.nobankaccount,
              height: 79.h,
              width: 87.w,
            ),
            SizedBox(height: 16.h),
            Text(
              "No installments found!",
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              "Application ID: ${widget.loanApplication.id}",
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 10.sp,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      );
    }

    // Display installments list
    return SizedBox(
      height: Get.size.height * 0.65,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(
                left: 16.0, right: 16.0, top: 8.0, bottom: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Text(
                //   "Installments (${installments.length})",
                //   style: TextStyle(
                //     color: Colors.white,
                //     fontSize: 16.sp,
                //     fontWeight: FontWeight.w600,
                //   ),
                // ),
                // Container(
                //   padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                //   decoration: BoxDecoration(
                //     color: colors.appbar.withOpacity(0.3),
                //     borderRadius: BorderRadius.circular(12),
                //   ),
                //   child: Text(
                //     widget.loanApplication.status?.toUpperCase() ?? "",
                //     style: TextStyle(
                //       color: Colors.white,
                //       fontSize: 10.sp,
                //       fontWeight: FontWeight.w500,
                //     ),
                //   ),
                // ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              displacement: 5.0,
              strokeWidth: 2.0,
              color: colors.blueColor,
              backgroundColor: colors.appbar.withOpacity(0.8),
              onRefresh: () async {
                if (widget.loanApplication.status?.toLowerCase() == "granted") {
                  print("🔄 Pull to refresh - Loading installments...");
                  await _loadInstallmentsForGrantedApplication();
                }
              },
              child: ListView.builder(
                physics: AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 5.0),
                itemCount: installments.length,
                itemBuilder: (context, index) {
                  final installment = installments[index];

                  // Parse due date
                  DateTime? dueDate;
                  String formattedDate = "Invalid Date";
                  try {
                    dueDate = DateTime.parse(installment.dueDate ?? "");
                    formattedDate = DateFormat('dd MMM, yyyy').format(dueDate);
                  } catch (e) {
                    print("Date parsing error: $e");
                  }

                  return LoanPlanContainer(
                    date: formattedDate,
                    amount: installment.emiAmount?.toString() ?? "0",
                    paidDate: formattedDate,
                    paymentType: "Standard (STD)",
                    status: installment.paymentStatus ?? "Unknown",
                    installmentNumber: index + 1,
                    isOverdue: _isOverdue(dueDate),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Check if installment is overdue
  bool _isOverdue(DateTime? dueDate) {
    if (dueDate == null) return false;
    return dueDate.isBefore(DateTime.now()) &&
        installments.any((i) => i.paymentStatus?.toLowerCase() == "pending");
  }
}

Widget LoanPlanContainer({
  required String date,
  required String amount,
  required String paidDate,
  required String paymentType,
  required String status,
  int installmentNumber = 1,
  bool isOverdue = false,
}) {
  Color statusColor = Colors.green;
  String displayStatus = "";

  if (status.toLowerCase() == "pending") {
    statusColor = AppColors().loanPending;
    displayStatus = "Pending";
  } else if (status.toLowerCase() == "paid" ||
      status.toLowerCase() == "success") {
    statusColor = AppColors().loanApproved;
    displayStatus = "Payment Complete";
  } else if (status.toLowerCase() == "failed") {
    statusColor = AppColors().loanExpired;
    displayStatus = "Payment Failed";
  } else {
    // Fallback for any unknown status
    statusColor = Colors.grey;
    displayStatus = status.toUpperCase();
  }

  return Column(
    children: [
      Container(
        padding: EdgeInsets.only(top: 12, bottom: 16, left: 2, right: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  date,
                  style: TextStyle(
                      color: colors.white,
                      fontWeight: FontWeight.w400,
                      fontSize: 12.sp),
                ),
                // Container(
                //   padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                //   decoration: BoxDecoration(
                //     color: statusColor.withOpacity(0.2),
                //     borderRadius: BorderRadius.circular(8),
                //   ),
                //   child: Text(
                //     "#$installmentNumber",
                //     style: TextStyle(
                //       color: statusColor,
                //       fontSize: 10.sp,
                //       fontWeight: FontWeight.w600,
                //     ),
                //   ),
                // ),
              ],
            ),
            SizedBox(height: 4.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Replace WidgetSpan with Container directly
                    Container(
                        // height: 28.h,
                        padding:
                            EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                        decoration: BoxDecoration(
                          color: colors.tenture.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Center(
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: '₹ $amount',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontFamily: 'Poppins',
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                if (!amount.contains('.'))
                                  TextSpan(
                                    text: '.00',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        )),
                    SizedBox(height: 5.h),
                    if (status.toLowerCase() == "success")
                      Text(
                        'Paid Date: $paidDate',
                        style: TextStyle(
                          // color: Colors.green.withOpacity(0.8),
                          color: colors.white,
                          fontSize: 10.sp,
                        ),
                      )
                    else if (status.toLowerCase() == "failed")
                      Text(
                        'Due Date: $paidDate',
                        style: TextStyle(
                          color: colors.white,
                          fontSize: 10.sp,
                        ),
                      )
                    else
                      Text(
                        'Due Date: $date',
                        style: TextStyle(
                          color: colors.white,
                          fontSize: 10.sp,
                        ),
                      ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      paymentType,
                      style: TextStyle(color: Colors.white, fontSize: 12.sp),
                    ),
                    SizedBox(height: 14.h),
                    Container(
                      width: 125.w, // Fixed width for consistent alignment
                      child: Text(
                        displayStatus,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w400,
                        ),
                        textAlign: TextAlign
                            .left, // Left-align text within the container
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
      Divider(
        height: 1,
        color: Colors.white.withOpacity(0.2),
      ),
    ],
  );
}

final List<Map<String, dynamic>> notifications = [
  {
    'title': 'New Message',
    'subtitle': 'You have received a new message',
    'iconData': Icons.mail,
    'date': "Feb 13,2024, 12:48"
  },
  {
    'title': 'Reminder',
    'subtitle': 'Don\'t forget to attend the meeting at 2 PM',
    'iconData': Icons.event,
    'date': "Feb 13,2024, 12:48"
  },
  {
    'title': 'Payment Received',
    'subtitle': 'You received a payment of \$100 from John Doe',
    'iconData': Icons.attach_money,
    'date': "Feb 13,2024, 12:48"
  },
  {
    'title': 'New Message',
    'subtitle': 'You have received a new message',
    'iconData': Icons.mail,
    'date': "Feb 13,2024, 12:48"
  },
  {
    'title': 'Reminder',
    'subtitle': 'Don\'t forget to attend the meeting at 2 PM',
    'iconData': Icons.event,
    'date': "Feb 13,2024, 12:48"
  },
  {
    'title': 'Payment Received',
    'subtitle': 'You received a payment of \$100 from John Doe',
    'iconData': Icons.attach_money,
    'date': "Feb 13,2024, 12:48"
  },
  // Add more notification items as needed
];
