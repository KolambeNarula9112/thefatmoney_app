import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../utils/common_widgets.dart';

Widget _buildSortBottomSheet(
    BuildContext context, Function(String? key) onApplySort, String? currentSortKey) {
  String? selectedKey = currentSortKey;

  return StatefulBuilder(
    builder: (context, setState) {
      Widget _buildSortOption(String title, String label, String key) {
        final bool isSelected = selectedKey == key;

        return GestureDetector(
          onTap: () {
            setState(() {
              selectedKey = key;
            });
          },
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Color(0xFF20FFFD) : Colors.white,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? Color(0xFF20FFFD) : Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }

      return Container(
        padding: const EdgeInsets.all(16),
        width: double.maxFinite,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2C51AD), Color(0xFF0E0837)],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Filter',
                    style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
                GestureDetector(
                  onTap: () {
                    onApplySort(null);
                    Navigator.pop(context);
                  },
                  child: Text('Clear',
                      style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF20FFFD))),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Divider(color: Colors.white.withOpacity(0.1)),
            SizedBox(height: 10.h),
            Text('sortBy'.tr,
                style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
                    SizedBox(height: 5.h,),
            _buildSortOption("A-Z", "alphabetically".tr, "symbol"),
            _buildSortOption("%", "change".tr, "change"),
            _buildSortOption("LTP", "lastTradePrice".tr, "price"),
            _buildSortOption("P&L", "profitLossAbsolute".tr, "pnl"),
            _buildSortOption("%", "profitLossPercent".tr, "pnlPct"),
            _buildSortOption("₹", "invested".tr, "invested"),
            Padding(
              padding: EdgeInsets.only(top: 10.h),
              child: commonWidgets.primaryButton(
                true,
                eventName: "apply".tr,
                onTap: () {
                  onApplySort(selectedKey);
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}

// 2. Function to show the bottom sheet
void showSortBottomSheet(
    BuildContext context, Function(String? key) onApplySort, {String? currentSortKey}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _buildSortBottomSheet(
      context,
      onApplySort,
      currentSortKey,
    ),
  );
}
