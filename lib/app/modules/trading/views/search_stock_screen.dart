import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../di/di.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/trading_controller.dart';
import '../widgets/search_component.dart';

class Debouncer {
  final Duration delay;
  Timer? _timer;

  Debouncer({required this.delay});

  void call(void Function() action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void dispose() {
    _timer?.cancel();
  }
}

class SearchStockScreen extends StatefulWidget {
  const SearchStockScreen({Key? key}) : super(key: key);

  @override
  State<SearchStockScreen> createState() => _SearchStockScreenState();
}

class _SearchStockScreenState extends State<SearchStockScreen> {
  TradingController controller = Get.find<TradingController>();
  final ScrollController scrollController = ScrollController();
  final TextEditingController searchController = TextEditingController();
  final ValueNotifier<bool> isSearching = ValueNotifier(false);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (value, _) => controller.instruments.clear(),
      child: Scaffold(
          backgroundColor: const Color(0xFF0B1831),
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(85.h),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              child: Container(
                color: colors.appbar,
                padding: EdgeInsets.only(top: 20.h, bottom: 14.h),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(width: 12.w),
                          Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFE7EDF8),
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.arrow_back,
                                  color: Colors.black),
                              onPressed: () {
                                searchController.clear();
                                controller.instruments.clear();
                                locator<UserTracing>().trace(
                                    ScreensTracing.backButton,
                                    ScreensTracing.backButton,
                                    ScreensTracing.backButton);
                                Get.back();
                              },
                            ),
                          ),
                          SizedBox(width: 15.w),
                          Expanded(
                            child: SizedBox(
                              height: 40.h,
                              child: SearchComponent(
                                enabled: true,
                                controller: searchController,
                                onChange: (value) async {
                                  final _debouncer = Debouncer(
                                      delay: Duration(milliseconds: 500));
                                  _debouncer(() async {
                                    if (searchController.text.isNotEmpty &&
                                        searchController.text.length > 2) {
                                      isSearching.value = true;
                                      await controller.getUserInstruments(
                                          filterName: searchController.text);
                                      isSearching.value = false;
                                    } else {
                                      controller.instruments.clear();
                                      isSearching.value = false;
                                    }
                                  });
                                },
                                toScreen: "home_screen",
                                width: MediaQuery.of(context).size.width * 0.65,
                                hintText: '${"search".tr}...',
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          body: Padding(
            padding: EdgeInsets.only(top: 9.0.h),
            child: Container(
              child: ValueListenableBuilder(
                valueListenable: isSearching,
                builder: (context, bool searching, child) => Obx(
                  () => searching
                      ? Center(
                          child: CircularProgressIndicator(
                            color: colors.mediumBlue,
                          ),
                        )
                      : controller.instruments.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    "assets/images/no_stats.png",
                                    height: 97.0.h,
                                    width: 107.0.w,
                                  ),
                                  SizedBox(height: 16.h),
                                  Padding(
                                    padding: EdgeInsets.only(
                                        left: 12.w, right: 12.w),
                                    child: Text(
                                      textAlign: TextAlign.center,
                                      searchController.text.length < 3
                                          ? 'Search for a stock to add to your watchlist.'
                                          : 'No stocks found',
                                      style: GoogleFonts.poppins(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white.withOpacity(0.7),
                                      ),
                                    ),
                                  ),
                                  if (searchController.text.length >= 3)
                                    Padding(
                                      padding: EdgeInsets.only(top: 8.h),
                                      child: Text(
                                        'Try a different search term',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w400,
                                          color: Colors.white.withOpacity(0.5),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              controller: scrollController,
                              itemCount: controller.instruments.length,
                              itemBuilder: (context, index) {
                                final stock = controller.instruments[index];
                                return GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () {
                                    locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.stockAnalysisScreen.name,
                                        ScreensTracing
                                            .stockAnalysisScreen
                                            .action
                                            .stockAnalysisScreenStockButton,
                                        params: {"stock_name": stock.name});
                                    Get.toNamed(Routes.STOCK_ANALYSIS,
                                        parameters: {
                                          "instrumentId":
                                              stock.symbol.toString()
                                        });
                                  },
                                  child: Container(
                                      padding: EdgeInsets.only(
                                          left: 12.w,
                                          right: 16.w,
                                          top: 16.h,
                                          bottom: 13.h),
                                      margin: EdgeInsets.symmetric(
                                          vertical: 4.h, horizontal: 10.w),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF0E0837),
                                        gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Color(0xFF15265C),
                                              Color(0xFF1E3683),
                                              Color(0xFF15265C),
                                            ]),
                                        borderRadius:
                                            BorderRadius.circular(8.r),
                                        border: Border.all(
                                          width: 1.0.w,
                                          color: Color(0xffECF5FF)
                                              .withOpacity(0.15),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  stock.name ?? "",
                                                  style: GoogleFonts.poppins(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      fontSize: 12.0.sp),
                                                ),
                                                SizedBox(height: 6.h),
                                                Text(
                                                  stock.symbol ?? "",
                                                  style: GoogleFonts.poppins(
                                                    fontWeight: FontWeight.w400,
                                                    fontSize: 12.0.sp,
                                                    color: Colors.white
                                                        .withOpacity(0.50),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      )),
                                );
                              },
                            ),
                ),
              ),
            ),
          )),
    );
  }
}
