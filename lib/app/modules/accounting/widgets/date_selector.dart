import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/accounting_controller.dart';
import '../../../../di/di.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import 'package:thefatmoney/generated/locales.g.dart';

import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';

class CustomDateSelectorDialog extends StatelessWidget {
  final Function(List<DateTime>, String) onValuesChanged;
  static const int minYear = 2025;

  CustomDateSelectorDialog({
    required this.onValuesChanged,
  });

  // final RxInt currentYear = DateTime.now().year.obs;
  final RxInt selectedWeekIndex = DateTime.now().weekday.obs;

  final List<String> quarters = [
    "Q1 Jan-Mar",
    "Q2 Apr-Jun",
    "Q3 Jul-Sep",
    "Q4 Oct-Dec"
  ];

  final AccountingController controller = Get.find<AccountingController>();
  bool isSelectedQuar = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF222731),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Important for dynamic height
          children: [
            Obx(() => _buildTabs()),
            SizedBox(height: 16.h),
            Obx(() {
              switch (controller.tabIndex.value) {
                // case 0:
                //   return _buildWeekSelector();
                case 0:
                  return _buildMonthSelector();
                case 1:
                  return _buildQuarterSelector();
                case 2:
                  return _buildYearSelector();
                default:
                  return SizedBox();
              }
            })
          ],
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children:
              ["monthly", "quarterly", "yearly"].asMap().entries.map((entry) {
            int index = entry.key;
            String title = entry.value;
            return GestureDetector(
              onTap: () {
                // controller.selectedMonth.value = "";
                controller.tabIndex.value = index;
                controller.selectedGroup.value = entry.value;
                // controller.hasUserSelectedYear.value = false;
                // controller.hasUserSelectedMonth.value = false;
                // controller.hasUserSelectedQuarter.value = false;
              },
              child: Column(
                children: [
                  Text(
                    title.tr,
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w500,
                        fontSize: 12.0.sp,
                        color: controller.tabIndex.value == index
                            ? colors.blueColor
                            : AppTheme.isLightTheme.value
                                ? Colors.black
                                : Colors.white),
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    height: 2.h,
                    width: 60.w,
                    color: controller.tabIndex.value == index
                        ? colors.blueColor
                        : Colors.transparent,
                  )
                ],
              ),
            );
          }).toList(),
        ),
        // SizedBox(height: 0.h),
        Container(
          height: 1.h,
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.10)),
        ),
      ],
    );
  }

  Widget _buildMonthSelector() {
    final now = DateTime.now();
    final currentSystemYear = now.year;
    final currentSystemMonth = now.month;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: controller.currentYear.value > minYear
                  ? () {
                      controller.updateYear(controller.currentYear.value - 1);
                    }
                  : null,
              icon: Icon(
                Icons.arrow_back_ios,
                color: controller.currentYear.value > minYear
                    ? colors.blueColor
                    : Colors.grey,
                size: 18,
              ),
            ),
            Obx(() => Text(
                  controller.currentYear.value.toString(),
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 12.0.sp,
                    color: Colors.white,
                  ),
                )),
            IconButton(
              onPressed: controller.currentYear.value < currentSystemYear
                  ? () {
                      controller.updateYear(controller.currentYear.value + 1);
                    }
                  : null,
              icon: Icon(
                Icons.arrow_forward_ios,
                color: controller.currentYear.value < currentSystemYear
                    ? colors.blueColor
                    : Colors.grey,
                size: 18,
              ),
            ),
          ],
        ),
        Obx(() => GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              padding: EdgeInsets.symmetric(horizontal: 4),
              childAspectRatio: 1.8,
              children: controller.months.asMap().entries.map((entry) {
                final index = entry.key;
                final month = entry.value;
                final monthNumber = index + 1;
                final monthAbbr = month.substring(0, 3);

                final year = controller.currentYear.value;

                final isSelected = controller.hasUserSelectedMonth.value &&
                    controller.selectedMonth.value == "$month $year";

                final isFutureMonth = year == currentSystemYear &&
                    monthNumber > currentSystemMonth;

                return GestureDetector(
                  onTap: () async {
                    if (!isFutureMonth) {
                      controller.hasUserSelectedMonth.value = true;
                      controller.hasUserSelectedYear.value = false;
                      controller.hasUserSelectedQuarter.value = false;
                      controller.selectedMonth.value =
                          "$month ${controller.currentYear.value}";
                      controller.selectedDateString.value =
                          controller.selectedMonth.value;
                      controller.selectedDateString.refresh();
                      controller.updateYear(
                          controller.currentYear.value); // sync year
                      final data = await controller.getSelectedGroupWiseDate();
                      onValuesChanged(data, controller.selectedGroup.value);
                      locator<UserTracing>().trace(ScreensTracing.backButton,
                          ScreensTracing.backButton, ScreensTracing.backButton);

                      Get.back();
                    }
                  },
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? colors.blueColor : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      monthAbbr,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w500,
                        fontSize: 12.0.sp,
                        color: isFutureMonth
                            ? Colors.grey
                            : isSelected
                                ? Colors.white
                                : null,
                      ),
                    ),
                  ),
                );
              }).toList(),
            )),
        SizedBox(height: 10.0.h),
        Container(
          height: 1.h,
          decoration: BoxDecoration(color: colors.white.withOpacity(0.10)),
        ),
        SizedBox(height: 10.0.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Selected : ",
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w500,
                      fontSize: 12.0.sp,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ),
                  Obx(() => Text(
                        controller.selectedDateString.value.isEmpty
                            ? controller.selectedMonth.value
                            : controller.selectedDateString.value,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                          fontSize: 12.0.sp,
                          color: Colors.white,
                        ),
                      )),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuarterSelector() {
    final currentSystemYear = DateTime.now().year;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: controller.currentYear.value > minYear
                  ? () {
                      controller.updateYear(controller.currentYear.value - 1);
                    }
                  : null,
              icon: Icon(
                Icons.arrow_back_ios,
                color: controller.currentYear.value > minYear
                    ? colors.blueColor
                    : Colors.grey,
                size: 18,
              ),
            ),
            Obx(() => Text(
                  controller.currentYear.value.toString(),
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    fontSize: 12.0.sp,
                    color: Colors.white,
                  ),
                )),
            IconButton(
              onPressed: controller.currentYear.value < currentSystemYear
                  ? () {
                      controller.updateYear(controller.currentYear.value + 1);
                    }
                  : null,
              icon: Icon(
                Icons.arrow_forward_ios,
                color: controller.currentYear.value < currentSystemYear
                    ? colors.blueColor
                    : Colors.grey,
                size: 18,
              ),
            ),
          ],
        ),
        Obx(() => GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              padding: EdgeInsets.symmetric(horizontal: 8),
              childAspectRatio: 2.2,
              children: quarters.map((quarter) {
                final qLabel = quarter.split(" ")[0];
                final year = controller.currentYear.value;

                String range;
                int quarterStartMonth = 1;
                int quarterEndMonth = 3;
                switch (qLabel) {
                  case 'Q1':
                    range = "Jan - Mar $year";
                    quarterStartMonth = 1;
                    quarterEndMonth = 3;
                    break;
                  case 'Q2':
                    range = "Apr - Jun $year";
                    quarterStartMonth = 4;
                    quarterEndMonth = 6;
                    break;
                  case 'Q3':
                    range = "Jul - Sep $year";
                    quarterStartMonth = 7;
                    quarterEndMonth = 9;
                    break;
                  case 'Q4':
                    range = "Oct - Dec $year";
                    quarterStartMonth = 10;
                    quarterEndMonth = 12;
                    break;
                  default:
                    range = "$qLabel $year";
                }

                final isSelected = controller.hasUserSelectedQuarter.value &&
                    controller.selectedQuarter.value == range;

                // ✅ Correct future check: disable if quarter START is after today
                final now = DateTime.now();
                final quarterStartDate = DateTime(year, quarterStartMonth, 1);
                final isFutureQuarter = quarterStartDate.isAfter(now);

                return GestureDetector(
                  onTap: isFutureQuarter
                      ? null
                      : () async {
                          controller.hasUserSelectedQuarter.value = true;
                          controller.hasUserSelectedMonth.value = false;
                          controller.hasUserSelectedYear.value = false;
                          controller.selectedQuarter.value = range;
                          controller.selectQuarterLabel.value =
                              "$qLabel ${controller.currentYear.value}";
                          controller.selectedDateString.value =
                              controller.selectQuarterLabel.value;
                          controller.selectedDateString.refresh();
                          controller.updateYear(controller.currentYear.value);
                          final data =
                              await controller.getSelectedGroupWiseDate();
                          onValuesChanged(data, controller.selectedGroup.value);
                          locator<UserTracing>().trace(
                              ScreensTracing.backButton,
                              ScreensTracing.backButton,
                              ScreensTracing.backButton);
                          Get.back();
                        },
                  child: Container(
                    padding: EdgeInsets.all(5.r),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: isSelected ? colors.blueColor : Colors.transparent,
                      border: Border.all(
                        color: isFutureQuarter
                            ? Colors.grey.withOpacity(0.3)
                            : Colors.white.withOpacity(0.2),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          qLabel,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 12.0.sp,
                            color: isSelected
                                ? Colors.white
                                : isFutureQuarter
                                    ? Colors.grey
                                    : Colors.white,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          range.replaceAll(" $year", ""),
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w400,
                            fontSize: 12.0.sp,
                            color: isSelected
                                ? Colors.white
                                : isFutureQuarter
                                    ? Colors.grey
                                    : Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            )),
        SizedBox(height: 10.0.h),
        Container(
          height: 1.h,
          decoration: BoxDecoration(color: colors.white.withOpacity(0.10)),
        ),
        SizedBox(height: 10.0.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Selected : ",
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w500,
                      fontSize: 12.0.sp,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ),
                  Obx(() => Text(
                        controller.selectedDateString.value.isEmpty
                            ? controller.selectedMonth.value
                            : controller.selectedDateString.value,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                          fontSize: 12.0.sp,
                          color: Colors.white,
                        ),
                      )),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildYearSelector() {
    int startYear = minYear;
    int endYear = minYear + 2; // 2025, 2026, 2027
    int currentSystemYear = DateTime.now().year;

    List<int> visibleYears =
        List.generate(endYear - startYear + 1, (i) => startYear + i);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: null,
              icon: Icon(
                Icons.arrow_back_ios,
                color: Colors.grey,
                size: 18,
              ),
            ),
            Obx(() => Text(
                  controller.currentYear.value.toString(),
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 12.0.sp,
                    color: Colors.white,
                  ),
                )),
            IconButton(
              onPressed: null,
              icon: Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey,
                size: 18,
              ),
            ),
          ],
        ),

        // observe the controller flags and selectedYear
        Obx(() => Wrap(
              spacing: 10,
              runSpacing: 10,
              children: visibleYears.map((year) {
                final isSelected = controller.hasUserSelectedYear.value &&
                    controller.selectedYear.value == year.toString();
                final isFutureYear = year > DateTime.now().year;

                return GestureDetector(
                  onTap: isFutureYear
                      ? null
                      : () async {
                          controller.hasUserSelectedYear.value = true;
                          controller.hasUserSelectedMonth.value = false;
                          controller.hasUserSelectedQuarter.value = false;
                          controller.updateYear(year);
                          controller.selectedDateString.value = year.toString();
                          controller.selectedDateString.refresh();
                          final data =
                              await controller.getSelectedGroupWiseDate();
                          onValuesChanged(data, controller.selectedGroup.value);
                          locator<UserTracing>().trace(
                              ScreensTracing.backButton,
                              ScreensTracing.backButton,
                              ScreensTracing.backButton);
                          Get.back();
                        },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: isSelected ? colors.blueColor : Colors.transparent,
                    ),
                    child: Text(
                      year.toString(),
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w500,
                        fontSize: 12.0.sp,
                        color: isSelected
                            ? Colors.white
                            : isFutureYear
                                ? Colors.grey.withOpacity(0.5)
                                : Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ),
                );
              }).toList(),
            )),

        SizedBox(height: 10.0.h),
        Container(
          height: 1.h,
          decoration: BoxDecoration(color: colors.white.withOpacity(0.10)),
        ),
        SizedBox(height: 10.0.h),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Selected : ",
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w500,
                        fontSize: 12.0.sp,
                        color: Colors.white.withOpacity(0.5))),
                Obx(() => Text(
                      controller.selectedDateString.value.isEmpty
                          ? controller.selectedMonth.value
                          : controller.selectedDateString.value,
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                          fontSize: 12.0.sp,
                          color: Colors.white),
                    ))
              ],
            ),
          ],
        )
      ],
    );
  }

  int getWeekNumber(DateTime date) {
    final firstDayOfYear = DateTime(date.year, 1, 1);
    final daysOffset = firstDayOfYear.weekday - 1;
    final startOfFirstWeek =
        firstDayOfYear.subtract(Duration(days: daysOffset));
    final difference = date.difference(startOfFirstWeek).inDays;
    return (difference / 7).ceil();
  }

  Widget _buildWeekSelector() {
    return Obx(() {
      final startOfWeek = controller.currentWeekStart.value;
      final days =
          List.generate(7, (index) => startOfWeek.add(Duration(days: index)));

      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(
                  Icons.arrow_back_ios,
                  color: startOfWeek.year > minYear
                      ? colors.blueColor
                      : Colors.grey,
                  size: 18,
                ),
                onPressed: startOfWeek.year > minYear
                    ? () {
                        controller.currentWeekStart.value = controller
                            .currentWeekStart.value
                            .subtract(Duration(days: 7));
                      }
                    : null,
              ),
              Text(
                "Week ${getWeekNumber(startOfWeek)}",
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 12.0.sp,
                    color: Colors.white),
              ),
              IconButton(
                icon: Icon(Icons.arrow_forward_ios,
                    color: colors.blueColor, size: 18),
                onPressed: () {
                  controller.currentWeekStart.value =
                      controller.currentWeekStart.value.add(Duration(days: 7));
                },
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: days.map((day) {
              final isSelected =
                  controller.selectedDate.value.year == day.year &&
                      controller.selectedDate.value.month == day.month &&
                      controller.selectedDate.value.day == day.day;

              return GestureDetector(
                onTap: () async {
                  final data = await controller.getSelectedGroupWiseDate();
                  onValuesChanged(data, controller.selectedGroup.value);
                  locator<UserTracing>().trace(ScreensTracing.backButton,
                      ScreensTracing.backButton, ScreensTracing.backButton);
                  Get.back();
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                  decoration: BoxDecoration(
                      color: isSelected ? colors.blueColor : Colors.transparent,
                      borderRadius: BorderRadius.circular(10.0.r)),
                  child: Column(
                    children: [
                      Text(
                        DateFormat('E').format(day),
                        style: TextStyle(fontSize: 12, color: Colors.white),
                      ),
                      Text(
                        day.day.toString(),
                        style: TextStyle(fontSize: 12, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          SizedBox(
            height: 10.0.h,
          ),
          Container(
            height: 1.0.h,
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.50)),
          ),
          SizedBox(
            height: 10.0.h,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Selected : ",
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w500,
                        fontSize: 12.0.sp,
                        color: Colors.white.withOpacity(0.5)),
                  ),
                  Obx(() => Text(
                        "${controller.selectedWeek.value}",
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w500,
                            fontSize: 12.0.sp,
                            color: Colors.white),
                      ))
                ],
              ),
              // TextButton(
              //   onPressed: () async {
              //     final data = await controller.getSelectedGroupWiseDate();
              //     onValuesChanged(data, controller.selectedGroup.value);
              //     Get.back();
              //   },
              //   child: Text(
              //     "Apply",
              //     style: GoogleFonts.poppins(
              //         fontWeight: FontWeight.w500,
              //         fontSize: 12.0.sp,
              //         color: Color(0xFF2885FF)),
              //   ),
              // ),
            ],
          )
        ],
      );
    });
  }
}
