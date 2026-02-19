import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../di/di.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../dashboard/controller/main_dashboard_controller.dart';
import '../../trading/controllers/trading_controller.dart';
import 'news_widget.dart';

class NewsSectionWidget extends StatefulWidget {
  final bool isDark;
  final String sourceScreen;
  final String? searchKeyword;
  final VoidCallback? onViewAll;

  const NewsSectionWidget(
      {Key? key,
      required this.isDark,
      this.sourceScreen = "default",
      this.searchKeyword,
      this.onViewAll})
      : super(key: key);

  @override
  State<NewsSectionWidget> createState() => _NewsSectionWidgetState();
}

class _NewsSectionWidgetState extends State<NewsSectionWidget> {
  final MainDashBoardController mainDashBoardController =
      Get.find<MainDashBoardController>();
  final ScrollController scrollController = ScrollController();
  final TradingController tradingController = Get.find<TradingController>();
  String? currentSearchKeyword;
  bool _isFirstLoad = true;

  @override
  void initState() {
    super.initState();
    currentSearchKeyword = widget.searchKeyword;
    _fetchInitialNews();
  }

  @override
  void didUpdateWidget(NewsSectionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchKeyword != oldWidget.searchKeyword) {
      currentSearchKeyword = widget.searchKeyword;
      _fetchInitialNews();
    }
  }

  Future<void> _fetchInitialNews() async {
    final shouldReset =
        _isFirstLoad && mainDashBoardController.newsList.isEmpty;

    await mainDashBoardController.getNews(
        searchKey: currentSearchKeyword ?? "", reset: shouldReset);

    if (mounted) {
      setState(() {
        _isFirstLoad = false;
      });
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(left: 16.h, right: 16.h, bottom: 16.h),
      child: Column(
        children: [
          // Header with View All button
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {},
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  widget.sourceScreen == "loan"
                      ? "news".tr
                      : widget.sourceScreen == "insurance"
                          ? "news".tr
                          : widget.sourceScreen == "trading"
                              ? "news".tr
                              : widget.sourceScreen == "accounting"
                                  ? "news".tr
                                  : "news".tr,
                  style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      color: AppTheme.isLightTheme.value
                          ? colors.darkGreyFont
                          : colors.white,
                      fontWeight: FontWeight.w700),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.onViewAll ?? () {
                    locator<UserTracing>().trace("",
                        ScreensTracing.allNewsScreen, "View All Button Tapped");
                    tradingController.selectedIndex.value = 3;
                    tradingController.selectedIndex.refresh();
                  },
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(vertical: 6.h, horizontal: 9.w),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6.r),
                      color: colors.mediumBlue,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "viewAll".tr,
                          style: TextStyle(
                              color: colors.white,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500),
                        ),
                        Icon(
                          Icons.keyboard_arrow_right_rounded,
                          color: widget.isDark
                              ? Colors.white
                              : const Color(0xFF0069CA),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 15.h),
          // News list
          NewsWidget(),
        ],
      ),
    );
  }
}
