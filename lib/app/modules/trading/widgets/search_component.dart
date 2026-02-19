import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../di/di.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../accounting/controllers/accounting_controller.dart';
import '../../accounting/views/transactions/widgets/filter_view.dart';
import '../../dashboard/views/dashboard_search_view.dart';
import '../../insurance/views/insurance_search_view.dart';
import '../../loan/controllers/loan_controller.dart';
import '../../loan/views/loan_search_view.dart';

class SearchComponent extends StatefulWidget {
  final String toScreen;
  final double width;
  final String? hintText;
  final TextEditingController? controller;
  final bool? enabled;
  final Function(String)? onChange;
  final void Function(List<DateTime>, String)? onTap;
  final Widget? suffixIcon;

  const SearchComponent(
      {Key? key,
      required this.toScreen,
      required this.width,
      this.hintText = "Search...",
      this.controller,
      this.onChange,
      this.enabled,
      this.onTap,
      this.suffixIcon})
      : super(key: key);

  @override
  State<SearchComponent> createState() => _SearchComponentState();
}

class _SearchComponentState extends State<SearchComponent> {
  final accountingController = Get.find<AccountingController>();
  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        // Get.toNamed(WatchListManagerScreen.routeName);
        if (widget.toScreen.isNotEmpty) {
          switch (widget.toScreen) {
            case 'LoanScreen':
              // Clear any existing autocomplete results before navigating
              try {
                final loanController = Get.find<LoanController>();
                loanController.autoCompleteList.clear();
              } catch (e) {
                print("LoanController not found: $e");
              }
              locator<UserTracing>().trace(
                  "", ScreensTracing.loanSearchScreen, "Search Button Tapped");
              Get.to(() => LoanSearchView());
              break;
            case 'InsuranceView':
              {
                locator<UserTracing>().trace(
                    "",
                    ScreensTracing.insuranceSearchScreen,
                    "Search Button Tapped");
                Get.to(() => InsuranceSearchView());
              }
              break;
            case 'DashboardView':
              Get.to(() => DashboardSearchView());
              break;
            case 'Account Screen':
              locator<UserTracing>().trace(
                  "", ScreensTracing.filterScreen.name, "Search Button Tapped");
              var result = await Get.to(() => FilterView());

              if (result == true) {
                List<DateTime> dates =
                    await accountingController.getSelectedGroupWiseDate();
                widget.onTap!(
                    dates, accountingController.selectedGroup.value.toString());
              }
              break;
            default:
              print("Unknown screen: ${widget.toScreen}");
          }
        }
      },
      child: Container(
        // padding: const EdgeInsets.only(right: 17, left: 0, top: 10, bottom: 10),
        width: widget.width,
        child: TextField(
          controller: widget.controller,
          onChanged: (value) {
            if (widget.onChange != null) {
              widget.onChange!(value);
            }

            if (widget.toScreen == 'LoanScreen' && value.isNotEmpty) {
              try {
                final loanController = Get.find<LoanController>();
                loanController.searchLoanPlans(value);
              } catch (e) {
                print("LoanController not found: $e");
              }
            }
          },
          enabled: widget.enabled ?? false,
          cursorColor: colors.buttonGradient2,
          decoration: InputDecoration(
            suffixIconConstraints:
                const BoxConstraints(minWidth: 0, minHeight: 0),
            suffixIconColor: Colors.transparent,
            contentPadding: const EdgeInsets.fromLTRB(10, 0, 0, 40),
            hintText: widget.hintText, // Using the optional hintText
            hintStyle: GoogleFonts.poppins(
                fontSize: 12.sp,
                fontWeight: FontWeight.w400,
                color: isDark ? Colors.white : Colors.grey),
            prefixIcon: Padding(
              padding: EdgeInsets.only(left: 10.w, right: 2.w),
              child: Icon(
                Icons.search,
                size: 20.sp,
                color: colors.mediumBlue,
              ),
            ),
            suffixIcon: widget.suffixIcon,
            prefixIconColor: colors.blueColor,
            prefixIconConstraints: BoxConstraints(maxWidth: 40),
            filled: true,
            fillColor: isDark ? colors.appbar : Colors.white,
            border: OutlineInputBorder(
              borderSide: BorderSide(
                  color: colors.searchborder.withOpacity(0.2), width: 1.sp),
              borderRadius: BorderRadius.circular(6.r),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6.r),
              borderSide: BorderSide(
                  color: colors.searchborder.withOpacity(0.2), width: 1.sp),
            ),
          ),
        ),
      ),
    );
  }
}
