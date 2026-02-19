import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:skeletons/skeletons.dart';

import '../../../../di/di.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/trading_controller.dart';
import '../views/top_stocks_expanded_screen.dart';
import 'individual_stock_widget.dart';

class LoserTrendingStockWidget extends StatefulWidget {
  const LoserTrendingStockWidget({super.key});

  @override
  State<LoserTrendingStockWidget> createState() =>
      _LoserTrendingStockWidgetState();
}

class _LoserTrendingStockWidgetState extends State<LoserTrendingStockWidget> {
  final ScrollController _scrollController = ScrollController();
  final TradingController tradingController = Get.find<TradingController>();
  fetchTrendingStocList() async {
    await tradingController.getInstrumentTopLooser();
  }

  scrollToFirst() {
    _scrollController.animateTo(0.0,
        duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => fetchTrendingStocList());
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        children: [
          if (tradingController.topLooserStocks.isNotEmpty &&
              !tradingController.isTopLooserLoading.value)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'loosers'.tr,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    locator<UserTracing>().trace(
                        "",
                        ScreensTracing.topLooserScreen,
                        "View All Button Tapped");
                    Get.to(
                        () => TopStocksExpandedScreen(isGainerStocks: false));
                  },
                  child: Container(
                    width: 36.sp,
                    height: 28.sp,
                    decoration: BoxDecoration(
                        color: colors.textButtonColor,
                        borderRadius: BorderRadius.circular(6.r)),
                    child: Icon(
                      Icons.keyboard_arrow_right_rounded,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          SizedBox(height: 10.h),
          SizedBox(
            height: 104.h,
            child: tradingController.topLooserStocks.isEmpty &&
                    tradingController.isTopLooserLoading.value
                ? ListView.builder(
                    controller: _scrollController,
                    shrinkWrap: false,
                    scrollDirection: Axis.horizontal,
                    itemCount: 5,
                    itemBuilder: (BuildContext context, int index) {
                      return Container(
                        margin: EdgeInsets.only(right: 12.w),
                        child: SkeletonAvatar(
                          style: SkeletonAvatarStyle(
                            borderRadius: BorderRadius.circular(12.r),
                            width: 100.w,
                          ),
                        ),
                      );
                    })
                : ListView.builder(
                    controller: _scrollController,
                    shrinkWrap: false,
                    scrollDirection: Axis.horizontal,
                    itemCount: tradingController.topLooserStocks.length > 10
                        ? 10
                        : tradingController.topLooserStocks.length,
                    itemBuilder: (BuildContext context, int index) {
                      return IndividualStockWidget(
                          stockData: tradingController.topLooserStocks[index]);
                    }),
          ),
        ],
      ),
    );
  }
}
