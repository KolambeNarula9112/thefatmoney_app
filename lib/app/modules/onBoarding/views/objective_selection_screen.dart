// Screen 3: Objective Selection
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import '../../../data/network/api_repo/auth_api/auth_api.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/common_widgets/loader.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/constant/padding_side.dart';

class ObjectiveSelectionScreen extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;
  final bool? back;

  const ObjectiveSelectionScreen(
      {super.key,
      required this.onNext,
      required this.onBack,
      this.back = true});

  @override
  State<ObjectiveSelectionScreen> createState() =>
      _ObjectiveSelectionScreenState();
}

class _ObjectiveSelectionScreenState extends State<ObjectiveSelectionScreen> {
  Set<String> selectedServices = {};
  final List<String> allServices = [
    "Accounting",
    "Insurance",
    "Trading",
    "Loan Services",
    "Others"
  ];
  AuthServiceCall authServiceCall = AuthServiceCall();
  updateProfile() async {
    if (selectedServices.isEmpty) {
      toast("Please select at least one objective.");
      return;
    }

    customLoader.showLoader();
    bool isSuccess = await authServiceCall.updateUser(data: {
      "data": {
        "personas": selectedServices.toList(),
      }
    });

    if (isSuccess) {
      await authServiceCall.getUserDetails();
      widget.onNext();
    }
    customLoader.stopLoader();
  }

  @override
  void initState() {
    super.initState();
    selectedServices = allServices.toSet(); // select all by default
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Container(
          decoration: AppTheme.getBackgroundDecoration(),
          child: Padding(
            padding: EdgeInsets.only(
              left: Get.width * commonSize.paddingWidth,
              right: Get.width * commonSize.paddingWidth,
              top: Get.height * commonSize.paddingHeight,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Back button and time
                //  if (Get.arguments != null && Get.arguments['back'] != false)

                if (widget.back! != false)
                  commonWidgets.basicAppBar(
                    onTap: widget.onBack,
                  ),
                const SizedBox(height: 24),
                // Header text
                Text(
                  "Set your objective",
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                1.verticalSpace,
                Text(
                  "Select your financial goal below",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w400,
                    fontSize: 15.sp,
                  ),
                ),
                23.verticalSpace,
                // Progress bar
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.r),
                          color: Color(0xFFD9D9D9).withOpacity(0.15),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Container(
                                height: 10.h,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12.r),
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFF20FFFD),
                                      Color(0xFF0098E8)
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    5.horizontalSpace,
                    // Progress text
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        "3/3",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                  ],
                ),
                15.verticalSpace,
                 Divider(
                  color:colors.white.withOpacity(0.2),
                ),
                20.verticalSpace,

                // Service selection options
                _buildServiceOption("Accounting"),
                const SizedBox(height: 12),
                _buildServiceOption("Loan Services"),
                const SizedBox(height: 12),
                _buildServiceOption("Trading"),

                const SizedBox(height: 12),
                _buildServiceOption("Insurance"),

                const SizedBox(height: 12),
                _buildServiceOption("Others"),

                const Spacer(),

                // Next button
                Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [colors.buttonGradient1, colors.buttonGradient2],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => updateProfile(),
                      child: Center(
                        child: Text(
                          "Next",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                16.verticalSpace,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildServiceOption(String service) {
    final isSelected = selectedServices.contains(service);

    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            selectedServices.remove(service);
          } else {
            selectedServices.add(service);
          }
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: Colors.white.withOpacity(0.2),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              service,
              style: TextStyle(
                color: isSelected ? Colors.black : Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            IgnorePointer(
              child: SizedBox(
                width: 22.w,
                height: 22.h,
                child: Checkbox(
                  value: isSelected,
                  onChanged: (bool? value) {
                    setState(() {
                      if (value == true) {
                        selectedServices.add(service);
                      } else {
                        selectedServices.remove(service);
                      }
                    });
                  },
                  checkColor: Colors.white,
                  activeColor: Color(0xFF0098E8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  side: BorderSide(
                      color: Colors.white.withOpacity(0.5), width: 1.w),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
