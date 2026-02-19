import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/app/data/models/users/user_model.dart';
import 'package:thefatmoney/app/modules/utilities/widgets/news_section_widget.dart';
import 'package:thefatmoney/app/utils/storage/prefs_key.dart';

import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../controllers/utility_controller.dart';
import '../widgets/bill_recharges.dart';
import '../widgets/pay_bill_banner_widget.dart';

class PayBills extends StatefulWidget {
  const PayBills({super.key});
  @override
  State<PayBills> createState() => _PayBillsState();
}

class _PayBillsState extends State<PayBills> {
  UtilityController controller = Get.find<UtilityController>();
  UserModel? currentUser;

  @override
  void initState() {
    controller.getUtilityServiceType();
    super.initState();
    getUserDetails();
  }

  getUserDetails() {
    try {
      String currentUserStr = box.read(PrefsKey.currentUser);
      if (currentUserStr.isNotEmpty) {
        dynamic currentUserJson = jsonDecode(currentUserStr);
        currentUser = UserModel.fromJson(currentUserJson);
        setState(() {}); // Trigger rebuild after getting user data
      }
    } catch (e) {
      print('Error getting user details: $e');
      currentUser = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
          preferredSize: Size.fromHeight(80.0.h),
          child: commonWidgets.utilitiesAppBar(
            title: 'Pay Bills',
            currentUser: currentUser,
          )),
      body: Stack(
        children: [
          Container(
            height: Get.height * 1.05,
            width: Get.width * 1.05,
            decoration: AppTheme.updatedTheme,
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 12.h),
                  NewPayBillsWidget(),
                  BillRecharges(
                    isDark: isDark,
                    quickAcess: controller.quickAcess,
                  ),
                  SizedBox(height: 20.0.h),
                  NewsSectionWidget(
                    isDark: isDark,
                    searchKeyword: "utilities+bill+payments+news+india",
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
