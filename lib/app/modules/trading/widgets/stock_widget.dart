import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../utilities/widgets/news_section_widget.dart';
import '../controllers/trading_controller.dart';
import 'top_loosers_widget.dart';
import 'top_gainer.dart';

class StocksScreen extends StatefulWidget {
  final TradingController tradingController;
  const StocksScreen({super.key, required this.tradingController});

  @override
  State<StocksScreen> createState() => _StocksScreenState();
}

class _StocksScreenState extends State<StocksScreen> {
  bool hasData = false;

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(height: 4.h),
            Container(
                color: isDark ? Colors.transparent : Colors.white,
                padding: EdgeInsets.only(
                    left: 16.w, right: 16.w, bottom: 16.h, top: 4.h),
                child: const GainingStockWidget()),
            SizedBox(height: 4.h),
            Container(
                color: isDark ? Colors.transparent : Colors.white,
                padding: EdgeInsets.only(
                    left: 16.w, right: 16.w, bottom: 16.h, top: 4.h),
                child: const LoserTrendingStockWidget()),
            SizedBox(height: 5.h),
            NewsSectionWidget(
              isDark: isDark,
              sourceScreen: "trading",
              searchKeyword: "nse+bse+stock+market+india",
            ),
          ],
        ),
      ),
    );
  }
}
