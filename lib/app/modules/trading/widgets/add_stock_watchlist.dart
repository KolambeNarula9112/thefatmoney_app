import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

// Replace with your actual SearchComponent import
import '../../../../di/di.dart';
import '../../../data/models/trading/watchlist_model.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/trading_controller.dart';
import 'search_component.dart';
import 'dart:async';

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

class AddStockScreen extends StatefulWidget {
  final String watchListId;
  final String watchListName;
  final List<Instrument> selectedStocks;
  @override
  State<AddStockScreen> createState() => _AddStockScreenState();

  AddStockScreen(
      {required this.watchListId,
      required this.watchListName,
      required this.selectedStocks});
}

class _AddStockScreenState extends State<AddStockScreen> {
  TradingController controller = Get.find<TradingController>();
  final ScrollController scrollController = ScrollController();
  ValueNotifier<List<String>> watchlistNames = ValueNotifier([]);
  final List<Instrument> selectedStocks = [];
  final List<Instrument> tempSelectedStocks = [];
  final TextEditingController searchController = TextEditingController();
  final ValueNotifier<bool> isSearching = ValueNotifier(false);
  final ValueNotifier<int> selectedCount = ValueNotifier(0);

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      selectedStocks.addAll(widget.selectedStocks);
      watchlistNames.value = widget.selectedStocks
          .map((instrument) => instrument.name?.toLowerCase() ?? '')
          .toList();

      print("kyyaaaaaaaa===>${watchlistNames.value}");
    });
    // scrollController.addListener(() {
    //   if (scrollController.position.pixels >=
    //           scrollController.position.maxScrollExtent - 100 && // 100px buffer
    //       controller.instruments.length <
    //           int.parse(controller.instrumentsData.value.count.toString())) {
    //     offset = offset + 1;
    //     controller.getUserInstruments(offset: offset);
    //   }
    // });

    super.initState();
  }

  void toggleStockSelection(Instrument stock, bool isInWatchlist) {
    final stockName = stock.name?.toLowerCase() ?? '';

    if (isInWatchlist) {
      // REMOVE
      tempSelectedStocks.removeWhere(
        (e) => e.instrumentId == stock.instrumentId,
      );
      watchlistNames.value =
          watchlistNames.value.where((e) => e != stockName).toList();

      if (selectedCount.value > 0) {
        selectedCount.value--;
      }
    } else {
      // ADD
      tempSelectedStocks.add(
        Instrument(
          symbol: stock.symbol,
          exchange: stock.exchange,
          name: stock.name,
          instrumentId: stock.instrumentId,
        ),
      );
      watchlistNames.value = [...watchlistNames.value, stockName];
      selectedCount.value++;
    }

    // Refresh UI
    // watchlistNames.notifyListeners();
    controller.instruments.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (value, _) => controller.instruments.clear(),
      child: Scaffold(
          backgroundColor: const Color(0xFF0B1831),
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(80.h),
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20.r),
                bottomRight: Radius.circular(20.r),
              ),
              child: Container(
                color: colors.appbar,
                padding: EdgeInsets.only(top: 5.h, bottom: 5.h),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(width: 8.w),
                          GestureDetector(
                            onTap: () {
                              locator<UserTracing>().trace(
                                  ScreensTracing.backButton,
                                  ScreensTracing.backButton,
                                  ScreensTracing.backButton);
                              searchController.clear();
                              controller.instruments.clear();
                              Get.back();
                            },
                            child: Container(
                              padding: EdgeInsets.all(8.r),
                              decoration: BoxDecoration(
                                color: colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.arrow_back,
                                color: colors.black,
                              ),
                            ),
                          ),
                          // Container(
                          //   decoration: const BoxDecoration(
                          //     shape: BoxShape.circle,
                          //     color: Color(0xFFE7EDF8),
                          //   ),
                          //   child: IconButton(
                          //     icon: const Icon(Icons.arrow_back,
                          //         color: Colors.black),
                          //     onPressed: () => Get.back(),
                          //   ),
                          // ),
                          SizedBox(width: 12.w),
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
                          const SizedBox(width: 8),
                        ],
                      ),
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: 9.0.h),
                  child: Container(
                    child: ValueListenableBuilder(
                      valueListenable: isSearching,
                      builder: (context, bool searching, child) =>
                          ValueListenableBuilder(
                        valueListenable: watchlistNames,
                        builder: (context, List<String> watchlistNamesValue,
                                child) =>
                            Obx(
                          () => searching
                              ? Center(
                                  child: CircularProgressIndicator(
                                    color: colors.mediumBlue,
                                  ),
                                )
                              : controller.instruments.isEmpty
                                  ? Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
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
                                                color: Colors.white
                                                    .withOpacity(0.7),
                                              ),
                                            ),
                                          ),
                                          if (searchController.text.length >= 3)
                                            Padding(
                                              padding:
                                                  EdgeInsets.only(top: 8.h),
                                              child: Text(
                                                'Try a different search term',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12.sp,
                                                  fontWeight: FontWeight.w400,
                                                  color: Colors.white
                                                      .withOpacity(0.5),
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
                                        final stock =
                                            controller.instruments[index];
                                        final isInWatchlist =
                                            watchlistNamesValue.contains(
                                                stock.name?.toLowerCase() ??
                                                    '');
                                        return GestureDetector(
                                          onTap: () {
                                            final instrument = Instrument(
                                              symbol: stock.symbol,
                                              exchange: stock.exchange,
                                              name: stock.name,
                                              instrumentId:
                                                  stock.instrumentDataId,
                                            );

                                            toggleStockSelection(
                                                instrument, isInWatchlist);
                                            // if (!(isInWatchlist)) {
                                            //   tempSelectedStocks.add(Instrument(
                                            //     symbol: stock.symbol,
                                            //     exchange: stock.exchange,
                                            //     name: stock.name,
                                            //     instrumentId:
                                            //         stock.instrumentDataId,
                                            //   ));
                                            //   watchlistNames.value.add(
                                            //       stock.name?.toLowerCase() ??
                                            //           '');
                                            //   selectedCount.value++;
                                            //   controller.instruments.refresh();
                                            // }
                                          },
                                          child: Container(
                                              padding: EdgeInsets.only(
                                                  left: 12.w,
                                                  right: 16.w,
                                                  top: 16.h,
                                                  bottom: 13.h),
                                              margin: EdgeInsets.symmetric(
                                                  vertical: 6.h,
                                                  horizontal: 10.w),
                                              decoration: BoxDecoration(
                                                gradient: !isInWatchlist
                                                    ? const LinearGradient(
                                                        begin:
                                                            Alignment.topCenter,
                                                        end: Alignment
                                                            .bottomCenter,
                                                        colors: [
                                                          Color(0xFF15265C),
                                                          Color(0xFF1E3683),
                                                          Color(0xFF15265C),
                                                        ],
                                                      )
                                                    : null,
                                                color: isInWatchlist
                                                    ? const Color(0xFF1E5FB5)
                                                    : null,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        10.0.r),
                                                border: Border.all(
                                                  width: 1.0.w,
                                                  color: Color(0xffECF5FF26)
                                                      .withOpacity(0.15),
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        SizedBox(
                                                          width:
                                                              Get.width * 0.6,
                                                          child: Text(
                                                            stock.name ?? "",
                                                            overflow:
                                                                TextOverflow
                                                                    .fade,
                                                            style: GoogleFonts
                                                                .poppins(
                                                                    color: Colors
                                                                        .white,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w500,
                                                                    fontSize:
                                                                        12.0.sp),
                                                          ),
                                                        ),
                                                        SizedBox(height: 6.h),
                                                        Text(
                                                          stock.industry ?? "",
                                                          style: GoogleFonts
                                                              .poppins(
                                                            fontWeight:
                                                                FontWeight.w400,
                                                            fontSize: 12.0.sp,
                                                            color: Colors.white
                                                                .withOpacity(
                                                                    0.50),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Image.asset(
                                                    isInWatchlist
                                                        ? 'assets/icons/added_watchlist_stock.png'
                                                        : 'assets/icons/add_watchlist_stock.png',
                                                    width: 24.w,
                                                    height: 24.h,
                                                    color: isInWatchlist
                                                        ? Colors.white
                                                        : Colors.white
                                                            .withOpacity(0.50),
                                                  )
                                                ],
                                              )),
                                        );
                                      },
                                    ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              ValueListenableBuilder<int>(
                valueListenable: selectedCount,
                builder: (context, count, child) {
                  if (count == 0) return const SizedBox.shrink();
                  return Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                    decoration: BoxDecoration(
                      color: colors.appbar,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      top: false,
                      child: commonWidgets.primaryButton(
                        true,
                        eventName:
                            'Continue ($count stock${count > 1 ? 's' : ''} added)',
                        onTap: () async {
                          controller.addStockToWatchList(data: {
                            "data": {
                              "name": widget.watchListName,
                              "instruments": [
                                ...selectedStocks.map((e) => e.toJson()),
                                ...tempSelectedStocks.map((e) => e.toJson()),
                              ]
                            }
                          }, watchListId: widget.watchListId);

                          locator<UserTracing>().trace(
                              ScreensTracing.backButton,
                              ScreensTracing.backButton,
                              ScreensTracing.backButton);
                          searchController.clear();
                          controller.instruments.clear();
                          Get.back();
                        },
                        width: double.infinity,
                        height: 50.h,
                        fontSize: 16.sp,
                      ),
                    ),
                  );
                },
              ),
            ],
          )),
    );
  }
}
