import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:thefatmoney/di/di.dart';
import '../../../data/models/trading/watchlist_model.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/trading_controller.dart';

class EditWatchlistPage extends StatefulWidget {
  final List<Instrument> initialWatchlist;
  final String watchlistName;
  final int watchlistIndex;
  final String WatchListId;
  final Function(int, String, List<String>)? onUpdateWatchlist;

  const EditWatchlistPage(
      {Key? key,
      required this.initialWatchlist,
      required this.watchlistName,
      required this.watchlistIndex,
      this.onUpdateWatchlist,
      required this.WatchListId})
      : super(key: key);

  @override
  _EditWatchlistPageState createState() => _EditWatchlistPageState();
}

class _EditWatchlistPageState extends State<EditWatchlistPage> {
  late List<Instrument> watchlistItems;
  TextEditingController watchlistNameController = TextEditingController();
  TextEditingController newStockController = TextEditingController();
  CommonWidgets commonWidgets = CommonWidgets();
  TradingController controller = Get.find<TradingController>();
  bool hasChanges = false;
  String? errorText;

  @override
  void initState() {
    super.initState();
    watchlistItems = List.from(widget.initialWatchlist);
    watchlistNameController.text = widget.watchlistName;
    watchlistNameController.addListener(() {
      setState(() {
        final name = watchlistNameController.text.trim();
        hasChanges = name != widget.watchlistName ||
            watchlistItems.length != widget.initialWatchlist.length;
        
        if (name.isNotEmpty && name != widget.watchlistName) {
          final existingNames = controller.watchList
              .where((w) => w.id != widget.WatchListId)
              .map((w) => (w.name ?? '').trim().toLowerCase())
              .toList();
          errorText = existingNames.contains(name.toLowerCase())
              ? 'Watchlist name already exists.'
              : null;
        } else {
          errorText = null;
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.maindashboardTheme,
      child: Scaffold(
        // backgroundColor: isDark
        //     ? const Color.fromARGB(0, 195, 28, 28)
        //     : const Color(0xFFECF5FF),
        backgroundColor: const Color(0xFF0B1831),
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(85.h),
          child: ClipRRect(
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20.r),
              bottomRight: Radius.circular(20.r),
            ),
            child: Container(
              color: colors.appbar,
              padding: EdgeInsets.only(top: 5.h, bottom: 5.h),
              // padding: const EdgeInsets.only(
              //   top: 38.0, // Status bar padding
              //   bottom: 20.0, // Added bottom padding to increase height
              // ),
              child: SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Top row with back button and title
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () {
                            locator<UserTracing>().trace(
                                ScreensTracing.backButton,
                                ScreensTracing.backButton,
                                ScreensTracing.backButton);
                            Get.back();
                          },
                          child: Padding(
                            padding: EdgeInsets.only(left: 8.w),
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
                        ),
                        // Padding(
                        //   padding: const EdgeInsets.only(left: 8.0),
                        //   child: Container(
                        //     decoration: const BoxDecoration(
                        //       shape: BoxShape.circle,
                        //       color: Color(0xFFE7EDF8),
                        //     ),
                        //     child: IconButton(
                        //       icon: const Icon(Icons.arrow_back,
                        //           color: Colors.black),
                        //       onPressed: () => Get.back(),
                        //     ),
                        //   ),
                        // ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'editWatchlist'.tr,
                            style: GoogleFonts.poppins(
                              fontSize: 16.0.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            _showDeleteConfirmationDialog(controller);
                          },
                          child: Container(
                            height: 30.h,
                            width: 30.w,
                            margin: EdgeInsets.only(right: 8.w),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.blueColor,
                            ),
                            child: UnconstrainedBox(
                              child: Image.asset(
                                AssetUrl.bin,
                                height: 20.h,
                                width: 16.w,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                    // Added empty space at the bottom
                    const SizedBox(height: 20),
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
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Watchlist name field
                    // Padding(
                    //   padding: const EdgeInsets.only(top: 16.0),
                    //   child: commonWidgets.textFieldWatchlist(
                    //     controller: watchlistNameController,
                    //     hintTextStyle: TextStyle(
                    //       color: Colors.white,
                    //       fontSize: 20,
                    //       fontWeight: FontWeight.bold,
                    //     ),
                    //     hintColor: Colors.white.withOpacity(0.6),
                    //     floatingLabelStyle: TextStyle(
                    //       color: Colors.white,
                    //       fontSize: 20,
                    //       fontWeight: FontWeight.bold,
                    //     ),
                    //   ),
                    // ),
                    Padding(
                      padding: EdgeInsets.only(top: 25.0.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 41.0.h,
                            width: 333.0.w,
                            decoration: BoxDecoration(
                                border: Border.all(
                                    width: 1.0.w,
                                    color: errorText != null
                                        ? Colors.red
                                        : Colors.white),
                                borderRadius: BorderRadius.circular(8.0.r)),
                            child: Center(
                              child: TextFormField(
                                controller: watchlistNameController,
                                style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14.0.sp,
                                    color: Colors.white),
                                decoration: InputDecoration(
                                    contentPadding: EdgeInsets.only(
                                        left: 14.0.w,
                                        right: 14.0.w,
                                        bottom: 5.0.h),
                                    border: InputBorder.none),
                              ),
                            ),
                          ),
                          if (errorText != null)
                            Padding(
                              padding: EdgeInsets.only(top: 8.h, left: 4.w),
                              child: Text(errorText!,
                                  style: TextStyle(
                                      color: Colors.red, fontSize: 12.sp)),
                            ),
                        ],
                      ),
                    ),

                    // const SizedBox(height: 24),
                    //
                    // // Divider line
                    // Container(
                    //   height: 1,
                    //   color: Colors.white.withOpacity(0.2),
                    // ),
                    //
                    SizedBox(height: 22.27.h),

                    // Reorderable stocks list
                    Expanded(
                      child: ReorderableListView.builder(
                        onReorder: (oldIndex, newIndex) {
                          setState(() {
                            if (newIndex > oldIndex) {
                              newIndex -= 1;
                            }
                            final item = watchlistItems.removeAt(oldIndex);
                            watchlistItems.insert(newIndex, item);
                            hasChanges = true;
                          });
                        },
                        itemCount: watchlistItems.length,
                        itemBuilder: (context, index) {
                          return StockListItem(
                            key: ValueKey(watchlistItems[index]),
                            stockName: watchlistItems[index].name ?? "",
                            isLastItem: index == watchlistItems.length - 1,
                            onDelete: () {
                              setState(() {
                                watchlistItems.removeAt(index);
                                hasChanges = true;
                              });
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Save button
            // Replace the existing save button code with this:

// Save button
            SafeArea(
              top: false,
              left: false,
              right: false,
              bottom: true,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Opacity(
                opacity: hasChanges && errorText == null ? 1.0 : 0.5,
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: hasChanges && errorText == null
                        ? () async {
                            // Validate watchlist name - check if it's empty or contains only spaces
                            String trimmedName =
                                watchlistNameController.text.trim();

                            if (trimmedName.isEmpty) return;

                            List<Instrument> stocks = [];
                            stocks.addAll(watchlistItems);
                            await controller.addStockToWatchList(data: {
                              "data": {
                                "name": trimmedName,
                                "instruments": stocks
                              }
                            }, watchListId: widget.WatchListId);
                            Navigator.of(context).pop();
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00C8FF),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'saveEvent'.tr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          )
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmationDialog(TradingController controller) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.all(20.w),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF2C51AD),
              Color(0xFF0E0837),
            ],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.center,
              child: Container(
                width: 44.05.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              'deleteWatchlist'.tr,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w500,
                fontSize: 14.0.sp,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              'deleteWatchlistConfirmation'.tr,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w500,
                fontSize: 12.0.sp,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 24.h),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 40.h,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        side: BorderSide(color: Colors.white),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => Get.back(),
                      child: Text(
                        'no'.tr,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w400,
                          fontSize: 14.0.sp,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: SizedBox(
                    height: 40.h,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                      ).copyWith(
                        backgroundColor:
                            MaterialStateProperty.all(Colors.transparent),
                        shadowColor:
                            MaterialStateProperty.all(Colors.transparent),
                      ),
                      onPressed: () async {
                        bool isSuccess = await controller.deleteUserWatchList(
                          watchListIds: [widget.WatchListId],
                        );
                        if (isSuccess) Get.back();
                      },
                      child: Ink(
                        decoration: BoxDecoration(
                          color: colors.redColor,
                          // gradient: const LinearGradient(
                          //   begin: Alignment.topLeft,
                          //   end: Alignment.bottomRight,
                          //   colors: [
                          //     Color(0xFF20FFFD),
                          //     Color(0xFF0098E8),
                          //   ],
                          // ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          child: Text(
                            'yes'.tr,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w400,
                              fontSize: 14.0.sp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}

class StockListItem extends StatelessWidget {
  final String stockName;
  final VoidCallback onDelete;
  final bool isLastItem;

  const StockListItem({
    Key? key,
    required this.stockName,
    required this.onDelete,
    required this.isLastItem,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Column(
        children: [
          Container(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.0),
              child: Row(
                children: [
                  // Drag handle icon
                  ReorderableDragStartListener(
                    index:
                        0, // This is just a placeholder, actual index is managed by ReorderableListView
                    child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12.0, vertical: 8.0),
                        child: Image.asset(
                          AssetUrl.menu,
                          height: 24.h,
                          width: 24.h,
                        )),
                  ),

                  // Stock name
                  Expanded(
                    child: Text(
                      stockName,
                      style: GoogleFonts.roboto(
                        color: Colors.white,
                        fontSize: 14.0.sp,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  // Delete button
                  IconButton(
                    icon: Icon(Icons.close, color: Colors.white, size: 18.r),
                    onPressed: onDelete,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 4.h),
          if (!isLastItem)
            Container(
              height: 1,
              margin: EdgeInsets.symmetric(horizontal: 12.w),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Colors.white.withOpacity(0.1),
                    width: 1,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
