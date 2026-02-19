// import 'package:flutter/material.dart';

// class WatchlistTabContent extends StatelessWidget {
//   final String watchlistName;

//   const WatchlistTabContent({
//     Key? key,
//     required this.watchlistName,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     final List<Map<String, String>> stocks = [
//       {'symbol': 'SBI', 'price': '₹28.34', 'change': '-7.74%'},
//       {'symbol': 'AADIIND', 'price': '₹28.34', 'change': '+77.74%'},
//       {'symbol': 'SBI', 'price': '₹28.34', 'change': '+7.74%'},
//       {'symbol': 'AADIIND', 'price': '₹48.34', 'change': '+77.74%'},
//       {'symbol': 'SBI', 'price': '₹28.34', 'change': '-5.12%'},
//       {'symbol': 'AADIIND', 'price': '₹48.34', 'change': '+77.74%'},
//     ];

//     return ListView.separated(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       itemCount: stocks.length,
//       separatorBuilder: (context, index) => const Divider(height: 1),
//       itemBuilder: (context, index) {
//         final stock = stocks[index];
//         final isPositive = stock['change']!.startsWith('+');
//         final color = isPositive ? Colors.green : Colors.red;

//         return Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
//           child: Row(
//             children: [
//               // First letter indicator
//               Container(
//                 width: 24,
//                 height: 24,
//                 alignment: Alignment.center,
//                 decoration: BoxDecoration(
//                   color: Colors.grey.withOpacity(0.2),
//                   shape: BoxShape.circle,
//                 ),
//                 child: Text(
//                   stock['symbol']!.substring(0, 1),
//                   style: const TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 12),

//               // Stock symbol - takes 40% of available space
//               Expanded(
//                 flex: 4,
//                 child: Text(
//                   stock['symbol']!,
//                   style: const TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ),

//               // Stock price - takes 30% of available space
//               Expanded(
//                 flex: 3,
//                 child: Text(
//                   stock['price']!,
//                   style: const TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w500,
//                   ),
//                   textAlign: TextAlign.right,
//                 ),
//               ),

//               // Percentage change - takes 30% of available space
//               Expanded(
//                 flex: 3,
//                 child: Text(
//                   stock['change']!,
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w500,
//                     color: color,
//                   ),
//                   textAlign: TextAlign.right,
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:skeletons/skeletons.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../di/di.dart';
import '../../../data/models/trading/watchlist_model.dart';
import '../../../routes/app_pages.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/trading_controller.dart';
import '../../../core/constants/asset_url.dart';

class WatchlistTabContent extends StatefulWidget {
  final String watchlistName;
  final List<Instrument> stocks;

  const WatchlistTabContent({
    Key? key,
    required this.watchlistName,
    required this.stocks,
  }) : super(key: key);

  @override
  State<WatchlistTabContent> createState() => _WatchlistTabContentState();
}

class _WatchlistTabContentState extends State<WatchlistTabContent> {
  final List<Color> backgroundColors = [
    Color(0xffFADBB6),
    Color(0xffB6FAD9),
    Color(0xffB6E0FA),
    Color(0xffF0E5FF),
    Color(0xffFFE6EE),
    Color(0xffF7E0FF),
    Color(0xffB6E0FA),
    Color(0xffD8FFEC),
  ];
  final List<Color> fontColorsColors = [
    Color(0xffA07035),
    Color(0xff3D8964),
    Color(0xff4C7086),
    Color(0xff82709C),
    Color(0xffB5758B),
    Color(0xffF7E0FF),
    Color(0xffB6E0FA),
    Color(0xffD8FFEC),
  ];
  final TradingController controller = Get.find<TradingController>();
  @override
  Widget build(BuildContext context) {
    return widget.stocks.isEmpty
        ? Container(
            height: Get.height * 0.5,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 40),
                    child: SvgPicture.asset(
                      AssetUrl.emptyWatchlist,
                      height: 59.h,
                      width: 87.w,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Padding(
                    padding: EdgeInsets.only(left: 18.w, right: 18.w),
                    child: Text(
                      "No stocks have been added to this watchlist.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        : ListView.builder(
         padding: EdgeInsets.zero,
            shrinkWrap: true, // Add this to prevent overflow
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: widget.stocks.length,
            itemBuilder: (context, index) {
              return controller.isLoading.value
                  ? Padding(
                      padding: EdgeInsets.only(left: 12.0.w, right: 12.0.w),
                      child: SkeletonAvatar(
                        style: SkeletonAvatarStyle(
                            borderRadius: BorderRadius.circular(8.r),
                            width: double.maxFinite,
                            height: 100.h),
                      ),
                    )
                  : GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        locator<UserTracing>().trace(
                            "",
                            ScreensTracing.stockAnalysisScreen.name,
                            ScreensTracing.stockAnalysisScreen.action
                                .stockAnalysisScreenStockButton,
                            params: {
                              "stock_name": widget.stocks[index].name.toString()
                            });
                        Get.toNamed(Routes.STOCK_ANALYSIS, parameters: {
                          "instrumentId": widget.stocks[index].instrumentId?.toString() ?? widget.stocks[index].symbol.toString()
                        });
                      },
                      child: Padding(
                        padding: EdgeInsets.only(
                            right: 12.0.w, top: 20.0.h, left: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 32.0.h,
                              height: 32.0.w,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: backgroundColors[
                                    (widget.stocks[index].symbol?.hashCode ?? 0)
                                            .abs() %
                                        backgroundColors.length],
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  widget.stocks[index].name
                                      .toString()
                                      .substring(0, 1)
                                      .toUpperCase(),
                                  style: GoogleFonts.poppins(
                                      fontSize: 14.0.sp,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 4,
                              child: Text(
                                widget.stocks[index].symbol ?? "",
                                style: GoogleFonts.roboto(
                                  fontSize: 14.0.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow
                                    .ellipsis, // Prevent text overflow
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                "₹${(widget.stocks[index].currentPrice ?? 0.00)}",
                                style: GoogleFonts.roboto(
                                  fontSize: 14.0.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.right,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                "${(widget.stocks[index].changePct ?? 0.00)}%",
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color:
                                      (widget.stocks[index].changePct ?? 0.00) >
                                              0
                                          ? Colors.green
                                          : Colors.red,
                                ),
                                textAlign: TextAlign.right,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
            },
          );
  }
}
