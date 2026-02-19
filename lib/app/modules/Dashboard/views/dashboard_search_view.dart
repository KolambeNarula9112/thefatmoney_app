import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../di/di.dart';
import '../../../core/constants/asset_url.dart';
import '../../../utils/common_widgets.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';

class DashboardSearchView extends StatelessWidget {
  DashboardSearchView({super.key});

  final TextEditingController searchController = TextEditingController();

  final List<Map<String, dynamic>> popularSearches = [
    {
      'title': 'Accounting',
      'icon': AssetUrl.accountingicon,
      'tabIndex': "5",
    },
    {
      'title': 'Loan',
      'icon': AssetUrl.loanicon,
      'tabIndex': "1",
    },
    {
      'title': 'Trading',
      'icon': AssetUrl.tradingicon,
      'tabIndex': "3",
    },
    {
      'title': 'Insurance',
      'icon': AssetUrl.insuranceicon,
      'tabIndex': "4",
    },
    {
      'title': 'Utilities',
      'icon': AssetUrl.utilitiesicon,
    },
  ];

  void _navigateToTab(Map<String, dynamic> item) {
    if (item['title'] == 'Utilities') {
      locator<UserTracing>()
          .trace("", ScreensTracing.utilitiesScreen, "Utilities Button Tapped");
      Get.toNamed(Routes.UTILITIES);
    } else {
      if (item['tabIndex'] != null) {
        Get.offAllNamed(Routes.BOTTOM_BAR,
            parameters: {"tabIndex": item['tabIndex']});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(62.0.h),
        child: commonWidgets.searchComponentAppBar(
          controller: searchController,
          hintText: "What are you looking for?",
        ),
      ),
      body: Container(
        height: Get.height,
        width: Get.width,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.8, 1.0),
            radius: 1.2,
            colors: [
              colors.ScaffoldGradient1,
              colors.ScaffoldGradient2,
            ],
            stops: [0.2, 1.0],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(12.0.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 8.h,
              ),
              Text(
                "Popular Searches",
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: colors.white,
                ),
              ),
              SizedBox(height: 15.h),
              Expanded(
                child: ListView.builder(
                  itemCount: popularSearches.length,
                  itemBuilder: (context, index) {
                    final item = popularSearches[index];
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _navigateToTab(item),
                        splashColor: colors.white.withOpacity(0.1),
                        highlightColor: colors.transparent,
                        child: Container(
                          margin: EdgeInsets.only(bottom: 8.h),
                          padding: EdgeInsets.symmetric(
                              horizontal: 12.w, vertical: 10.h),
                          decoration: BoxDecoration(
                              border: Border.all(
                                color:
                                    colors.circleshadowColor.withOpacity(0.2),
                                width: 1.w,
                              ),
                              borderRadius: BorderRadius.circular(10.r),
                              color: colors.transparent),
                          child: Row(
                            children: [
                              Container(
                                height: 40.h,
                                width: 40.w,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: colors.mediumBlue,
                                ),
                                padding: EdgeInsets.all(9.r),
                                child: Image.asset(
                                  item['icon'],
                                  width: 24.w,
                                  height: 24.h,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: Text(
                                  item['title'],
                                  style: TextStyle(
                                    color: colors.white,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => _navigateToTab(item),
                                  splashColor: colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  child: Row(
                                    children: [
                                      SizedBox(width: 6.w),
                                      Container(
                                        height: 22.h,
                                        width: 22.w,
                                        child: Icon(
                                          Icons.arrow_forward_ios,
                                          size: 12.h,
                                          color: colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
