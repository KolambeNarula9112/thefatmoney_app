import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../data/models/users/user_model.dart';
import '../../../theme/app_colors.dart';
import '../../subscription/controllers/subscription_controller.dart';
import '../controllers/loan_controller.dart';

class LoanFloatingButton extends StatefulWidget {
  final UserModel currentUser;
  const LoanFloatingButton({super.key, required this.currentUser});

  @override
  State<LoanFloatingButton> createState() => _NewLoanFloatingAction();
}

class _NewLoanFloatingAction extends State<LoanFloatingButton> {
  final LoanController loanController = Get.find<LoanController>();
  final SubscriptionController subscriptionController =
      Get.find<SubscriptionController>();
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Obx(
          () => Positioned(
            bottom: subscriptionController
                        .userSubscriptionPlanModel.value?.status !=
                    "active"
                ? 140.h
                : 80.h,
            right: 10.w,
            child: GestureDetector(
              onTap: () => loanController.clickHandler(
                  currentUser: widget.currentUser, index: 0),
              child: Container(
                height: 55,
                width: 55,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [colors.buttonGradient1, colors.buttonGradient2],
                  ),
                ),
                child: InkWell(
                  child: Icon(Icons.add, color: colors.white, size: 30),
                ),
              ),
            ),
          ),
        )
      ],
    );
  }
}
