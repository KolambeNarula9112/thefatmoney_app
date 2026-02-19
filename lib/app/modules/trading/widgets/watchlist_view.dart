import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pagepilot/pagepilot.dart';
import 'package:skeletons/skeletons.dart';

import '../../../../di/di.dart';
import '../../../../main.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/trading_controller.dart';
import '../model/watchlist_model.dart';
import '../../../data/models/trading/watchlist_model.dart';
import 'add_stock_watchlist.dart';
import 'edit_watchlist_page.dart';
import 'empty_watchlist_container.dart';
import 'watchlist_controller.dart';
import 'watchlist_tab_content.dart';

class WatchListView extends StatefulWidget {
  const WatchListView({Key? key}) : super(key: key);

  @override
  State<WatchListView> createState() => _WatchListViewState();
}

class _WatchListViewState extends State<WatchListView> {
  WatchListModel? selectedStock;
  TradingController tradingController = Get.find<TradingController>();
  int offset = 0;

  final Pagepilot _pagepilotPlugin = Pagepilot();

  @override
  void initState() {
    _pagepilotPlugin.show(
      keys: {"#addWatchlistKey": addWatchlistKey},
      context: context,
      screen: Routes.WATCHLIST,
    );
    fetchData();
    super.initState();
  }

  fetchData() async {
    // await controller.syncWatchList(true);
    await tradingController.getUserWatchList();
  }

  void clickHandler() {
    showWatchlistCreationSheet(context, tradingController);
  }

  List<String> moreOptions = ["Rename", "Remove"];

  @override
  Widget build(BuildContext context) {
    return Container(
      //  margin: EdgeInsets.only(left: 14.w),
      // padding: EdgeInsets.symmetric(vertical: 15.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        // gradient: const LinearGradient(
        //   colors: [
        //     Color(0xFF15265C),
        //     Color(0xFF1E3683),
        //     Color(0xFF15265C),
        //   ],
        //   begin: Alignment.topCenter,
        //   end: Alignment.bottomCenter,
        //   stops: [0.0, 0.536, 1.0],
        // ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: Offset(0, 2),
          )
        ],
      ),
      child: Obx(() {
        return tradingController.watchList.isEmpty
            ? EmptyWatchlistContainer(onButtonPressed: () {
                showWatchlistCreationSheet(context, tradingController);
                tradingController.watchList.refresh();
              })
            : Container(
                height: Get.height * 0.8,
                child: buildWatchlistTabs(tradingController, context, offset));
      }),
    );
  }
}

void showWatchlistCreationSheet(
    BuildContext context, TradingController controller) {
  final TextEditingController nameController = TextEditingController();
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        bool hasText = nameController.text.isNotEmpty;
        String? errorText;

        // Helper to check duplicate
        bool isDuplicate(String name) {
          final existingNames = controller.watchList
              .map((w) => (w.name ?? '').trim().toLowerCase())
              .toList();
          return existingNames.contains(name.trim().toLowerCase());
        }

        return StatefulBuilder(
          builder: (context, setState) {
            return SafeArea(
              top: false,
              left: false,
              right: false,
              bottom: true,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF2C51AD), Color(0xFF0E0837)],
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
                  top: 25.h,
                  left: 20.w,
                  right: 20.w,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.zero,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          margin: EdgeInsets.only(left: 140.74.w),
                          width: 44.05.w,
                          height: 0.h,
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                width: 4.w,
                                color: Colors.black.withOpacity(0.25),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 25.h),
                    TextField(
                      controller: nameController,
                      autofocus: true,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9 ]')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          hasText = value.isNotEmpty;
                          if (value.trim().isEmpty) {
                            errorText = null;
                          } else if (isDuplicate(value)) {
                            errorText = 'Watchlist name already exists.';
                          } else {
                            errorText = null;
                          }
                        });
                      },
                      decoration: InputDecoration(
                        labelText: 'watchlistLabel'.tr,
                        hintText: 'watchlistName'.tr,
                        labelStyle: TextStyle(
                          fontSize: 16.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w400,
                        ),
                        hintStyle: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.white.withOpacity(0.5),
                          fontWeight: FontWeight.w400,
                        ),
                        filled: true,
                        fillColor: Colors.transparent,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide(
                              color: errorText != null ? Colors.red : Colors.white.withOpacity(0.5), width: 1.w),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide(color: errorText != null ? Colors.red : Colors.white, width: 1.w),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide(
                              color: errorText != null ? Colors.red : Colors.white.withOpacity(0.5), width: 1.w),
                        ),
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                        errorText: null,
                      ),
                      keyboardType: TextInputType.text,
                      style: TextStyle(
                        color: AppTheme.getBrightness(
                            lightThemecolor: colors.blackFont5),
                      ),
                    ),
                    if (errorText != null)
                      Padding(
                        padding: EdgeInsets.only(top: 8.h, left: 4.w),
                        child: Text(
                          errorText!,
                          style: TextStyle(color: Colors.red, fontSize: 12.sp),
                        ),
                      ),
                    SizedBox(height: 24.h),
                    Opacity(
                      opacity: hasText && errorText == null ? 1.0 : 0.3,
                      child: SizedBox(
                        width: double.infinity,
                        child: commonWidgets.primaryButton(
                          hasText && errorText == null,
                          onTap: () {
                            final name = nameController.text.trim();
                            setState(() {
                              if (name.isEmpty) {
                                errorText = 'Please enter a watchlist name';
                                return;
                              }
                              if (isDuplicate(name)) {
                                errorText = 'Watchlist name already exists.';
                                return;
                              }
                              errorText = null;
                            });
                            if (name.isNotEmpty && !isDuplicate(name)) {
                              controller.createNewWatchList(name: nameController.text);
                              Navigator.of(context).pop();
                            }
                          },
                          eventName: 'createEvent'.tr,
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                  ],
                ),
              ),
            );
          },
        );
      },
    ),
  );
}

Widget buildWatchlistTabs(
    TradingController controller, BuildContext context, int offset) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: EdgeInsets.only(top: 10.h, left: 10.w, right: 10.w),
        child: SizedBox(
          height: 40.h,
          child: Obx(() {
            final selectedIndex = controller.selectedWatchlistTabIndex.value;

            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: ClampingScrollPhysics(),
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children:
                          List.generate(controller.watchList.length, (index) {
                        final isSelected = selectedIndex == index;
                        // if (index == controller.watchList.length - 1 &&
                        //     int.parse(
                        //             controller.watchListData.value.count.toString()) >
                        //         controller.watchList.length) {
                        //   offset = offset + 1;
                        //   controller.getUserWatchList(offset: offset);
                        // }
                        return InkWell(
                          onTap: () {
                            if (index >= 0 &&
                                index < controller.watchList.length) {
                              controller.selectedWatchlistTabIndex.value =
                                  index;
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 8.w, vertical: 4.h),
                            margin: EdgeInsets.only(right: 16.w),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  controller.watchList[index].name ?? "",
                                  style: GoogleFonts.poppins(
                                    color: isSelected
                                        ? Color(0xFF007BFF)
                                        : Colors.white,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14.sp,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                if (isSelected)
                                  Container(
                                    width: 40.w,
                                    height: 2.h,
                                    color: Color(0xFF007BFF),
                                  ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                GestureDetector(
                  onTap: () {
                    showWatchlistCreationSheet(context, controller);
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    children: [
                      Icon(Icons.add_circle_outline,
                          color: Colors.blue, size: 20.0.sp),
                      SizedBox(width: 4.w),
                      Text("addWatchlist".tr,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w400,
                            fontSize: 12.sp,
                          )),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
      ),

      SizedBox(height: 20.0.h),

      Obx(() {
        final currentIndex = controller.selectedWatchlistTabIndex.value;
        // Add checking to prevent RangeError
        if (currentIndex < 0 || currentIndex >= controller.watchList.length) {
          return SizedBox.shrink();
        }
        return Padding(
          padding: EdgeInsets.only(left: 10.0.w, right: 10.0.w),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Edit Watchlist Button
                  InkWell(
                    onTap: () {
                      Get.to(
                        () => EditWatchlistPage(
                          initialWatchlist:
                              controller.watchList[currentIndex].instruments ??
                                  [],
                          watchlistName:
                              controller.watchList[currentIndex].name ?? "",
                          watchlistIndex: currentIndex,
                          WatchListId:
                              controller.watchList[currentIndex].id ?? "",
                          // onDeleteWatchlist: (index) {
                          //   controller.removeWatchlist(index);
                          // },
                        ),
                      );
                      //     .then((updatedWatchlist) {
                      //   if (updatedWatchlist != null) {
                      //     controller.updateWatchlist(
                      //       currentIndex,
                      //       updatedWatchlist['name'],
                      //       List<String>.from(updatedWatchlist['stocks']),
                      //     );
                      //   }
                      // });
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          "assets/icons/edit_wl.svg",
                          height: 13.0.h,
                          width: 13.5.w,
                        ),
                        SizedBox(width: 8.25.w),
                        Text(
                          'editWatchlist'.tr,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w400,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Add Stocks Button
                  InkWell(
                    onTap: () {
                      locator<UserTracing>().trace(
                          "",
                          ScreensTracing.addStockToWatchListScreen,
                          "Add Button Tapped");
                      Get.to(
                        () => AddStockScreen(
                          watchListName: controller
                                  .watchList[controller
                                      .selectedWatchlistTabIndex.value]
                                  .name ??
                              "",
                          watchListId: controller
                                  .watchList[controller
                                      .selectedWatchlistTabIndex.value]
                                  .id ??
                              "",
                          selectedStocks: (controller
                                          .watchList[controller
                                              .selectedWatchlistTabIndex.value]
                                          .instruments ??
                                      [])
                                  .isNotEmpty
                              ? (controller
                                      .watchList[controller
                                          .selectedWatchlistTabIndex.value]
                                      .instruments ??
                                  [])
                              : [],
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Row(
                      children: [
                        Icon(Icons.add_circle_outline,
                            color: Color(0xff0069CA), size: 20.0.sp),
                        SizedBox(width: 8.25.w),
                        Text(
                          'addStocks'.tr,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w400,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (controller.watchList[currentIndex].instruments?.length !=
                      null &&
                  controller.watchList[currentIndex].instruments!.length >= 2)
                SizedBox(height: 15.h),
              if (controller.watchList[currentIndex].instruments?.length !=
                      null &&
                  controller.watchList[currentIndex].instruments!.length >= 2)
                Align(
                  alignment: Alignment.centerLeft,
                  child: InkWell(
                    onTap: () {
                      showWatchlistSortBottomSheet(context, (String sortKey) {
                        controller.currentWatchlistSortKey.value = sortKey;
                        final currentWatchlist =
                            controller.watchList[currentIndex];
                        List<Instrument> sortedInstruments = [
                          ...?currentWatchlist.instruments
                        ];

                        switch (sortKey) {
                          case "symbol":
                            sortedInstruments.sort((a, b) =>
                                (a.symbol ?? "").compareTo(b.symbol ?? ""));
                            break;
                          case "change":
                            sortedInstruments.sort((a, b) =>
                                (b.changePct ?? 0).compareTo(a.changePct ?? 0));
                            break;
                          case "price":
                            sortedInstruments.sort((a, b) =>
                                (b.currentPrice ?? 0)
                                    .compareTo(a.currentPrice ?? 0));
                            break;
                          default:
                            break;
                        }
                        final updatedWatchlist = WatchListData(
                          id: currentWatchlist.id,
                          name: currentWatchlist.name,
                          tenant: currentWatchlist.tenant,
                          createdBy: currentWatchlist.createdBy,
                          updatedBy: currentWatchlist.updatedBy,
                          createdAt: currentWatchlist.createdAt,
                          updatedAt: currentWatchlist.updatedAt,
                          v: currentWatchlist.v,
                          instruments: sortedInstruments,
                          rowId: currentWatchlist.rowId,
                        );

                        controller.watchList[currentIndex] = updatedWatchlist;
                        controller.watchList.refresh();
                      }, controller.currentWatchlistSortKey.value);
                    },
                    child: Padding(
                      padding: EdgeInsets.only(right: 20.w, bottom: 10.h),
                      child: SvgPicture.asset("assets/icons/sortwatchlist.svg"),
                    ),
                  ),
                ),
            ],
          ),
        );
      }),

      // const SizedBox(height: 10),

      // Stock List Header
      // Padding(
      //   padding: EdgeInsets.only(left: 18.0.w),
      //   child: Row(
      //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //     children: [
      //       IconButton(
      //         onPressed: () {
      //           showSortBottomSheet(context);
      //         },
      //         icon: Icon(Icons.sort, color: Colors.white, size: 24.0.sp),
      //         constraints: const BoxConstraints(),
      //         splashRadius: 20,
      //       ),
      //     ],
      //   ),
      // ),
      Expanded(
        child: Obx(() {
          final selectedIndex = controller.selectedWatchlistTabIndex.value;
          if (selectedIndex < 0 ||
              selectedIndex >= controller.watchList.length) {
            return Center(
              child: Text(
                'No watchlist selected',
                style: TextStyle(color: Colors.white),
              ),
            );
          }
          final selectedWatchlistName =
              controller.watchList[selectedIndex].name;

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
              : WatchlistTabContent(
                  watchlistName: selectedWatchlistName ?? "",
                  stocks: controller.watchList[selectedIndex].instruments ?? [],
                );
        }),
      ),
    ],
  );
}

void showSortBottomSheet(BuildContext context) {
  final controller = Get.find<WatchlistController>(); // Use find instead of put
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) => _buildSortBottomSheet(context, controller),
  );
}

Widget _buildSortBottomSheet(
    BuildContext context, WatchlistController controller) {
  return SafeArea(
    top: false,
    left: false,
    right: false,
    bottom: true,
    child: Padding(
      padding: const EdgeInsets.all(18.0),
      child: Container(
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF2A5BBF),
              Color(0xFF0A1F4D),
            ],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sort By',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 16.h),
            const Divider(color: Colors.white24, height: 1),
            _buildSortOption(context, 'Current Price', controller),
            const Divider(color: Colors.white24, height: 1),
            _buildSortOption(context, 'Day Change %', controller),
            const Divider(color: Colors.white24, height: 1),
            _buildSortOption(context, 'Company (A-Z)', controller),
          ],
        ),
      ),
    ),
  );
}

// Fixed sort option with Obx for reactive UI
Widget _buildSortOption(
    BuildContext context, String title, WatchlistController controller) {
  return Obx(
    () {
      final isSelected = controller.currentSortOption.value == title;
      return InkWell(
        onTap: () {
          controller.currentSortOption.value = title;
          Navigator.pop(context);
          //odering of watchlist will happen here
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.white,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              Container(
                width: 20.w,
                height: 20.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? Colors.blue : Colors.grey,
                    width: 2.w,
                  ),
                ),
                child: isSelected
                    ? Center(
                        child: Container(
                          width: 10.w,
                          height: 10.h,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.blue,
                          ),
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showWatchlistSortBottomSheet(
    BuildContext context, Function(String key) onApplySort, String currentSortKey) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _buildWatchlistSortBottomSheet(
      context,
      onApplySort,
      currentSortKey,
    ),
  );
}

Widget _buildWatchlistSortBottomSheet(
    BuildContext context, Function(String key) onApplySort, String currentSortKey) {
  String? selectedKey = currentSortKey.isNotEmpty ? currentSortKey : null;

  return SafeArea(
    top: false,
    left: false,
    right: false,
    bottom: true,
    child: StatefulBuilder(
      builder: (context, setState) {
        Widget _buildSortOption(String title, String label, String key) {
          final bool isSelected = selectedKey == key;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedKey = key;
              });
              onApplySort(key);
              Navigator.pop(context);
            },
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: isSelected ? Color(0xFF20FFFD) : Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Container(
                    width: 20.w,
                    height: 20.h,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 1.w,
                      ),
                    ),
                    child: isSelected
                        ? Center(
                            child: Container(
                              width: 10.w,
                              height: 10.h,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                              ),
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
          );
        }

        return Container(
          padding: EdgeInsets.all(16.w),
          width: double.maxFinite,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF2C51AD), Color(0xFF0E0837)],
            ),
            borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween),
              SizedBox(height: 12.h),
              Align(
                alignment: Alignment.center,
                child: Container(
                  width: 44.05.w,
                  height: 0.h,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        width: 5.w,
                        color: Colors.black.withOpacity(0.25),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 15.h),
              Text('sortBy'.tr,
                  style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
              SizedBox(height: 15.h),
              _buildSortOption("LTP", "currentPrice".tr, "price"),
              Divider(color: Colors.white.withOpacity(0.2)),
              _buildSortOption("%", "dayChangePercent".tr, "change"),
              Divider(color: Colors.white.withOpacity(0.2)),
              _buildSortOption("A-Z", "alphabetically".tr, "symbol"),
            ],
          ),
        );
      },
    ),
  );
}
