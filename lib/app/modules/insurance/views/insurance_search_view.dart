import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';

class InsuranceSearchView extends StatefulWidget {
  @override
  State<InsuranceSearchView> createState() => _InsuranceSearchViewState();
}

class _InsuranceSearchViewState extends State<InsuranceSearchView> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(62.0.h),
        child: commonWidgets.searchComponentAppBar(
          controller: _searchController,
          hintText: "Search Insurance...",
        ),
      ),
      body: Container(
        width: Get.width,
        height: Get.height,
        decoration: AppTheme.maindashboardTheme,
        child: const SizedBox(), // Blank body as per your request
      ),
    );
  }
}
