import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:skeletons/skeletons.dart';
import '../controllers/utility_controller.dart';
import '../../../data/models/utilities/operator_model.dart';
import 'credit_card_item_widget.dart';
import '../../../core/constants/asset_url.dart';

class CreditCardListWidget extends StatelessWidget {
  final int? maxItems; 
  final bool showDeleteOption;
  final VoidCallback? onItemDeleted;

  const CreditCardListWidget({
    super.key,
    this.maxItems,
    this.showDeleteOption = true,
    this.onItemDeleted,
  });

  @override
  Widget build(BuildContext context) {
    final UtilityController utilityController = Get.find<UtilityController>();

    return Obx(() {
      final billers = utilityController.billers;
      final operators = utilityController.operators;
      final isLoading = operators.isEmpty;

      if (isLoading) {
        return Column(
          children: List.generate(maxItems ?? 8, (index) {
            return Padding(
              padding: EdgeInsets.only(top: 8.0.h),
              child: SkeletonAvatar(
                style: SkeletonAvatarStyle(
                  height: 56.0.h,
                  width: double.infinity,
                  borderRadius: BorderRadius.circular(12.0.r),
                ),
              ),
            );
          }),
        );
      }

      if (billers.isEmpty) {
        return Column(
          children: [
            SizedBox(height: 8.0.h),
            Center(
              child: Image.asset(
                AssetUrl.nobankaccount,
                height: 79.h,
                width: 87.w,
              ),
            ),
            SizedBox(height: 2.0.h),
            Text(
              "No recent card!",
              style: TextStyle(
                color: Colors.white,
                fontSize: 10.0.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        );
      }

      final itemCount = maxItems != null 
          ? (billers.length > maxItems! ? maxItems! : billers.length)
          : billers.length;

      return ListView.builder(
        itemCount: itemCount,
        shrinkWrap: true,
        physics: maxItems != null ? NeverScrollableScrollPhysics() : null,
        itemBuilder: (context, index) {
          final biller = billers[index];
          final matchedOperator = operators.firstWhere(
            (op) => op.operatorCode == biller.operatorCode,
            orElse: () => OperatorData(operatorCode: '', operatorName: ''),
          );

          return CreditCardItemWidget(
            biller: biller,
            matchedOperator: matchedOperator,
            showDeleteOption: showDeleteOption,
            onDeleted: onItemDeleted,
          );
        },
      );
    });
  }
}
