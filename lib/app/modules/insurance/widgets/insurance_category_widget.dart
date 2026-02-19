import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../controllers/insurance_controller.dart';
import 'insurance_company_widget.dart';

class InsuranceCategoryWidget extends StatelessWidget {
  final InsuranceController insuranceController;
  final bool isDark;
  final ScrollController scrollController;
  final VoidCallback onCategoryChanged;

  const InsuranceCategoryWidget({
    super.key,
    required this.insuranceController,
    required this.isDark,
    required this.scrollController,
    required this.onCategoryChanged,
  });

  Widget _buildRiskCategoryButton(
      String title, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 13),
        decoration: BoxDecoration(
          border: Border.all(
            color: isDark
                ? isSelected
                    ? colors.textButtonColor
                    : colors.lightGreyContainerColor
                : isSelected
                    ? const Color(0xFF0069CA)
                    : Colors.transparent,
          ),
          color: isSelected
              ? isDark
                  ? colors.white
                  : const Color(0xFFECF5FF)
              : (isDark
                  ? colors.lightGreyContainerColor
                  : const Color(0xFFF4F4F4)),
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: isSelected
                ? isDark
                    ? colors.textButtonColor
                    : const Color(0xFF0069CA)
                : isDark
                    ? colors.brownColor
                    : const Color(0xFF616161),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding:
               EdgeInsets.only(left: 16.w, bottom: 16.h, right: 16.w, top: 5.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Text('Choose from top best Insurers',
                      style:
                          TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w500)),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 5, horizontal: 9.5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: colors.mediumBlue,
                    ),
                    child: Row(
                      children: [
                        Text("View All",
                            style: TextStyle(
                                color: colors.white,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w500)),
                        Icon(Icons.keyboard_arrow_right_rounded,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF0069CA)),
                      ],
                    ),
                  ),
                ],
              ),
               SizedBox(height: 10.h),
              Obx(() => SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    controller: scrollController,
                    child: Row(
                      children: [
                        _buildRiskCategoryButton(
                            "General",
                            insuranceController.selectedGainType.value ==
                                "General", () {
                          insuranceController.selectedGainType.value =
                              "General";
                          onCategoryChanged();
                        }),
                        _buildRiskCategoryButton(
                            "Health",
                            insuranceController.selectedGainType.value ==
                                "Health", () {
                          insuranceController.selectedGainType.value = "Health";
                          onCategoryChanged();
                        }),
                        _buildRiskCategoryButton(
                            "Investment",
                            insuranceController.selectedGainType.value ==
                                "Investment", () {
                          insuranceController.selectedGainType.value =
                              "Investment";
                          onCategoryChanged();
                        }),
                        _buildRiskCategoryButton(
                            "Bike",
                            insuranceController.selectedGainType.value ==
                                "Bike", () {
                          insuranceController.selectedGainType.value = "Bike";
                          onCategoryChanged();
                        }),
                        _buildRiskCategoryButton(
                            "Family",
                            insuranceController.selectedGainType.value ==
                                "Family", () {
                          insuranceController.selectedGainType.value = "Family";
                          onCategoryChanged();
                        }),
                      ],
                    ),
                  )),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: InsuranceCompaniesWidget(isDark: isDark),
        ),
      ],
    );
  }
}
