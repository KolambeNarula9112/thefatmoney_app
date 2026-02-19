import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:network_info_plus/network_info_plus.dart';
import '../../../../di/di.dart';
import '../../../core/network/api_service.dart';
import '../../../core/network/app_url.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../../utils/utils.dart';
import '../../Settings/controllers/settings_controller.dart';
import '../controllers/loan_controller.dart';
import 'application_submit_view.dart';

class ConfirmLoanDetailsView extends StatefulWidget {
  @override
  State<ConfirmLoanDetailsView> createState() => _ConfirmLoanDetailsViewState();
}

class _ConfirmLoanDetailsViewState extends State<ConfirmLoanDetailsView> {
  final LoanController loanController =
      Get.find<LoanController>(); // Moved out of StatefulBuilder
  final settingsController = Get.find<SettingsController>();
  bool isTnCChecked = false;
  bool isConsentChecked = false;

  @override
  void initState() {
    super.initState();
    // loanController.getLoanApplicationDetails();
    () async {
      await loanController.getUserDetails();
    }();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reset the retry flag when the user returns to the screen
    loanController.retriedOnce.value = false; // Reset the flag
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,

      // appBar: commonWidgets.settingAppbar(
      //   title: 'Confirm Details',
      // ),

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
              "Review your loan application",
              style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  color: colors.white),
            ),
            title: Text(
              "Confirm Details",
              style: TextStyle(
                  fontSize: 14.sp,
                  color: colors.white,
                  fontWeight: FontWeight.w500),
            )),
      ),

      body: Stack(
        children: [
          Container(
            height: Get.height,
            width: Get.width,
            decoration: AppTheme.maindashboardTheme,
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Text("Review your loan application",
                  //     style: _textStyle(color: Colors.white70)),
                  const SizedBox(height: 15),
                  _buildLoanDetailsCard(),
                  const Spacer(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Theme(
                        data: Theme.of(context).copyWith(
                          checkboxTheme: CheckboxThemeData(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            side: WidgetStateBorderSide.resolveWith((states) {
                              return BorderSide(
                                  color: colors.ScaffoldGradient1);
                            }),
                          ),
                        ),
                        child: Checkbox(
                          value: isTnCChecked,
                          activeColor: Theme.of(context).primaryColor,
                          checkColor: Colors.white,
                          onChanged: (bool? value) {
                            setState(() {
                              isTnCChecked = value ?? false;
                            });
                          },
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'By clicking Confirm I authorize the platform to arrange funds to the tune of ₹ ${loanController.loanApplicationDetails.value?.amount?.toString() ?? "0"}/-, based on my credibility, selected preferences and complete the loan agreement.',
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w400,
                            color: AppTheme.isLightTheme.value
                                ? colors.black
                                : colors.white,
                          ),
                          softWrap: true,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 5.h,
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Theme(
                        data: Theme.of(context).copyWith(
                          checkboxTheme: CheckboxThemeData(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            side: WidgetStateBorderSide.resolveWith((states) {
                              return BorderSide(
                                  color: colors.ScaffoldGradient1);
                            }),
                          ),
                        ),
                        child: Checkbox(
                          value: isConsentChecked,
                          activeColor: Theme.of(context).primaryColor,
                          checkColor: Colors.white,
                          onChanged: (bool? value) {
                            setState(() {
                              isConsentChecked = value ?? false;
                            });
                          },
                        ),
                      ),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: "By Continuing, I agree to the ",
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w400,
                            ),
                            children: [
                              TextSpan(
                                text: "Terms and Conditions",
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w400,
                                  color: AppTheme.isLightTheme.value
                                      ? colors.blueColor
                                      : Color(0xFF00BAEC),
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    settingsController.getTerms(
                                      isBottomSheet: true,
                                      context: context,
                                    );
                                  },
                              ),
                              TextSpan(text: " and "),
                              TextSpan(
                                text: "Privacy Policy",
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w400,
                                  fontFamily: "regular",
                                  color: AppTheme.isLightTheme.value
                                      ? colors.blueColor
                                      : Color(0xFF00BAEC),
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    settingsController.getPrivacyPolicies(
                                      isBottomSheet: true,
                                      context: context,
                                    );
                                  },
                              ),
                              TextSpan(text: "."),
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 10),
                  commonWidgets.primaryButton(
                    true,
                    eventName: "Confirm",
                    onTap: () async {
                      if (!isTnCChecked || !isConsentChecked) {
                        toast(
                            "Please check the agreement consent box to continue.");
                        return;
                      }

                      // Directly call confirmLoanApplicationData without showing TnC widget
                      await loanController
                          .confirmLoanApplicationData()
                          .then((value) async {
                        Position position =
                            await Utils().determinePosition(context);

                        print(
                            'Latitude: ${position.latitude}, Longitude: ${position.longitude}');
                        String ipAddress =
                            await NetworkInfo().getWifiIP() ?? "";

                        await ApiService.put(
                          AppUrl.updateUser,
                          isAuthRequest: true,
                          data: {
                            "data": {
                              "iPAddress": ipAddress,
                              "location": {
                                "lat": position.latitude,
                                "lng": position.longitude
                              }
                            }
                          },
                          quiet: true,
                        );
                        if (value == true) {
                          await _getLocationAndProceed();
                        }
                      });
                    },
                  ),
                  // commonWidgets.primaryButton(
                  //   true,
                  //   eventName: "Confirm",
                  //   onTap: () async {
                  //     if (!isTnCChecked || !isConsentChecked) {
                  //       toast(
                  //           "Please check the agreement consent box to continue.");
                  //       return;
                  //     }

                  //     final data = await settingsAPI.getTermsAndCondition();
                  //     bool? consent = await showModalBottomSheet(
                  //       context: context,
                  //       isScrollControlled: true,
                  //       backgroundColor: colors.whitebgColor,
                  //       barrierColor: Colors.black.withOpacity(0.25),
                  //       shape: RoundedRectangleBorder(
                  //         borderRadius: BorderRadius.only(
                  //           topRight: Radius.circular(10.r),
                  //           topLeft: Radius.circular(10.r),
                  //         ),
                  //       ),
                  //       builder: (context) => Container(
                  //           decoration: BoxDecoration(
                  //             borderRadius: BorderRadius.only(
                  //               topRight: Radius.circular(10.r),
                  //               topLeft: Radius.circular(10.r),
                  //             ),
                  //           ),
                  //           child: TncWidget(
                  //             data: data['sections'][0]["content"],
                  //           )),
                  //     );

                  //     if (consent == true) {
                  //       await loanController
                  //           .confirmLoanApplicationData()
                  //           .then((value) {
                  //         if (value == true) {
                  //           showDialog(
                  //             context: context,
                  //             barrierDismissible: false,
                  //             builder: (context) => Dialog(
                  //               backgroundColor: Colors.transparent,
                  //               insetPadding: EdgeInsets.symmetric(
                  //                   horizontal: 24.w, vertical: 24.h),
                  //               child: LoanApplicationBannerContent(), //banner
                  //             ),
                  //           );
                  //         }
                  //       });
                  //     }
                  //   },
                  // ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _getLocationAndProceed() async {
    try {
      // First, check service status
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        toast("Location services are disabled. Please enable them.");
        await Geolocator.openLocationSettings();
        return;
      }

      // Then, check permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          toast("Location permission denied.");
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        toast(
            "Location permission permanently denied. Please enable it from settings.");
        await Geolocator.openAppSettings(); // Open app settings,
        return;
      }

      // Now it's safe to get the location
      Position position = await Geolocator.getCurrentPosition();

      String ipAddress = await NetworkInfo().getWifiIP() ?? "";

      await ApiService.put(
        AppUrl.updateUser,
        isAuthRequest: true,
        data: {
          "data": {
            "iPAddress": ipAddress,
            "location": {"lat": position.latitude, "lng": position.longitude}
          }
        },
        quiet: true,
      );

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
          child: LoanApplicationBannerContent(),
        ),
      );
    } catch (e) {
      toast(
          "Failed to fetch location: ${e.toString().replaceAll('Exception: ', '')}");
    }
  }

  Widget _buildLoanDetailsCard() {
    final details = loanController.userDetailsModel.value;
    final loanInfo = loanController.loanApplicationDetails.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              Color(0xff15265C),
              Color(0xff1E3683),
              Color(0xff15265C),
            ]),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.white.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(color: Colors.black12, blurRadius: 5, spreadRadius: 2),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Total Loan",
                  style: _textStyle(color: Colors.white, fontSize: 14.sp)),
              SizedBox(height: 20.h),
              Text(
                "₹ ${loanInfo?.amount?.toString() ?? "0"}",
                style: _textStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          // decoration: BoxDecoration(
          //   gradient: LinearGradient(
          //     colors: [
          //       Color(0xff15265C),
          //       Color(0xff1E3683),
          //       Color(0xff15265C),
          //     ],
          //   ),
          //   // borderRadius: BorderRadius.circular(12),
          //   // border:
          //   //     Border.all(color: colors.circleshadowColor.withOpacity(0.2)),
          //   // boxShadow: [
          //   //   BoxShadow(color: Colors.black12, blurRadius: 5, spreadRadius: 2),
          //   // ],
          // ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Loan Details",
                  style: _textStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
              const SizedBox(height: 15),
              _buildLoanDetailRow("Loan Period",
                  "${loanInfo?.period?.toString() ?? "0"} months"),
              Divider(
                  height: 20,
                  thickness: 1,
                  color: Colors.white.withOpacity(0.2)),
              _buildLoanDetailRow(
                  "PAN No.", details?.personalDetails?.pan ?? "N/A"),
              Divider(
                  height: 20,
                  thickness: 1,
                  color: Colors.white.withOpacity(0.2)),
              _buildLoanDetailRow("Borrower Type",
                  details?.employmentDetails?.employmentType ?? "N/A"),
              Divider(
                  height: 20,
                  thickness: 1,
                  color: Colors.white.withOpacity(0.2)),
              _buildLoanDetailRow(
                  "Loan", loanInfo?.purpose?.name?.toString() ?? "N/A"),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLoanDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style:
                  _textStyle(color: Colors.white, fontWeight: FontWeight.w400)),
          Text(value,
              style:
                  _textStyle(fontWeight: FontWeight.w500, color: Colors.white)),
        ],
      ),
    );
  }

  TextStyle _textStyle(
      {double fontSize = 14,
      FontWeight fontWeight = FontWeight.normal,
      Color color = Colors.black}) {
    return TextStyle(fontSize: fontSize, fontWeight: fontWeight, color: color);
  }
}
