import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:thefatmoney/app/modules/new_acc_dashboard/controller/acc_bottom_bar_controller.dart';
import 'package:thefatmoney/generated/locales.g.dart';

import '../../../../../../di/di.dart';
import '../../../../../data/models/wallet/categories_model.dart';
import '../../../../../theme/app_colors.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../utils/common_widgets.dart';
import '../../../../../utils/tracing/user_tracing.dart';
import '../../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../../../trading/views/search_stock_screen.dart';
import '../../../controllers/accounting_controller.dart';
import '../../../controllers/accounting_dash_board_controller.dart';
import '../../../controllers/new_transaction_controller.dart';

class FilterView extends StatefulWidget {
  FilterView({super.key});

  @override
  State<FilterView> createState() => _FilterViewState();
}

class _FilterViewState extends State<FilterView> {
  final transactionsController = Get.find<NewTransactionController>();
  final controller = Get.find<AccBottomBarController>();
  final accountingController = Get.find<AccountingController>();
  final dashboardController = Get.find<AccountingDashboardController>();
  List<String> categoryIdentifiers = [];
  List<String> productIds = [];
  List<CategoryRow>? catogories;
  List<CategoryRow>? filteredCategories;
  Set<String> selected = {};
  bool get hasFiltersApplied => selected.isNotEmpty;

  final TextEditingController _searchController = TextEditingController();
  String? selectedGroup;
  String? selectedBank;
  String? selectedCard;
  bool isCashSelected = false;

  handleSearch(String text) {
    if (text.isNotEmpty) {
      filteredCategories = catogories!
          .where((c) =>
              c.name.toString().toLowerCase().contains(text.toLowerCase()))
          .toList();
      setState(() {});
    } else {
      filteredCategories = catogories;
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();

    // Initialize tempSelectedFilters from selectedFilters
    transactionsController.tempSelectedFilters.clear();
    transactionsController.tempSelectedFilters
        .addAll(transactionsController.selectedFilters);
    transactionsController.tempSelectedFilters.refresh();

    transactionsController.tempSelectedTransactionValue.value =
        transactionsController.selectedTransactionValue.value;
    transactionsController.isBookmarkSelected.value =
        transactionsController.transactionBookMarked.value;
    transactionsController.isFlagSelected.value =
        transactionsController.transactionFlagged.value;

    try {
      CategoryRow? cashCategory;
      final cashTranslated = "cash".tr.toLowerCase();

      cashCategory =
          accountingController.subAccountsCategories.firstWhereOrNull((acc) {
        final displayName = acc.displayName.toString().toLowerCase();
        return displayName == "cash" || displayName == cashTranslated;
      });

      if (cashCategory == null) {
        cashCategory =
            accountingController.accountsCategories.firstWhereOrNull((acc) {
          final displayName = acc.displayName.toString().toLowerCase();
          return displayName == "cash" || displayName == cashTranslated;
        });
      }

      transactionsController.cashIdentifier.value =
          cashCategory?.identifier?.toString() ?? '';
    } catch (e) {
      print('Cash category not found: $e');
      // transactionsController.cashIdentifier.value = '';
    }

    _searchController.text = transactionsController.searchText.value;
  }

  @override
  void dispose() {
    super.dispose();
  }

  Widget _buildCustomButton({
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
    double fontSize = 12.0,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF1E88E5)
              : const Color(0xFF1A237E).withOpacity(0.3),
          border: Border.all(
            color: isSelected ? colors.white.withOpacity(0.5) : colors.white,
            width: 0.5,
          ),
          borderRadius: BorderRadius.circular(6.r),
        ),
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w500,
            fontSize: fontSize.sp,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Column(
      children: [
        Container(
          height: 1.w,
          color: colors.white.withOpacity(0.2),
        ),
        SizedBox(height: 14.0.h),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: ValueKey(Get.locale?.languageCode ?? 'en'),
      resizeToAvoidBottomInset: true,
      extendBodyBehindAppBar: true,
      backgroundColor:
          AppTheme.isLightTheme.value ? colors.white : colors.ScaffoldGradient2,
      appBar: PreferredSize(
          preferredSize: Size.fromHeight(75.h),
          child: Container(
            decoration: BoxDecoration(
              color: colors.appbar,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(12.r),
                bottomRight: Radius.circular(12.r),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding:
                            EdgeInsets.only(left: 12.w, top: 8.h, bottom: 8.h),
                        child: CircleAvatar(
                          backgroundColor: colors.white,
                          child: IconButton(
                            onPressed: () {
                              transactionsController.tempSelectedFilters
                                  .clear();
                              transactionsController.tempSelectedFilters
                                  .refresh();
                              if (!transactionsController
                                  .isFilterApplied.value) {
                                transactionsController.searchText.value = "";
                                _searchController.text = "";
                              }

                              transactionsController.tempSelectedFilters.addAll(
                                  transactionsController.selectedFilters);
                              transactionsController.tempSelectedFilters
                                  .refresh();
                              locator<UserTracing>().trace(
                                  ScreensTracing.backButton,
                                  ScreensTracing.backButton,
                                  ScreensTracing.backButton);

                              Get.back();
                            },
                            icon: Icon(Icons.arrow_back, color: colors.black),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(left: 8.w),
                        child: Text(
                          LocaleKeys.filters.tr,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w500,
                            fontSize: 14.sp,
                            color: colors.white,
                          ),
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                              right: 16.w, top: 8.h, bottom: 7.h),
                          child: Container(
                            height: 44.h,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8.0.r),
                              border: Border.all(
                                color: const Color(0xffD1E8FD).withOpacity(0.2),
                                width: 1.0.w,
                              ),
                            ),
                            child: ValueListenableBuilder(
                                valueListenable: _searchController,
                                builder: (context, value, child) {
                                  return TextFormField(
                                    style: TextStyle(
                                      fontSize: 12.0.sp,
                                      fontWeight: FontWeight.w400,
                                      color: colors.white,
                                    ),
                                    cursorColor: colors.blueColor,
                                    controller: _searchController,
                                    decoration: InputDecoration(
                                      suffixIcon: value.text.isNotEmpty
                                          ? GestureDetector(
                                              onTap: () {
                                                  locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.filterScreen.name,
                                        ScreensTracing.filterScreen.action
                                            .filterScreenSearchCrossButton,
                                      );
                                                _searchController.clear();
                                                transactionsController
                                                    .searchText.value = "";
                                                transactionsController
                                                    .searchText
                                                    .refresh();
                                              },
                                              child: Icon(Icons.close,
                                                  color: Colors.white,
                                                  size: 18.0.sp),
                                            )
                                          : null,
                                      prefixIcon: Padding(
                                        padding: EdgeInsets.only(
                                            left: 8.w, right: 5.w),
                                        child: Icon(
                                          Icons.search,
                                          color: colors.blueColor,
                                          size: 20.r,
                                        ),
                                      ),
                                      prefixIconConstraints: BoxConstraints(
                                        minWidth: 30.w,
                                        minHeight: 40.h,
                                      ),
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: 13.h,
                                        horizontal: 5.w,
                                      ),
                                      hintText: LocaleKeys.searchHint.tr,
                                      hintStyle: TextStyle(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 12.0.sp,
                                        color: colors.white.withOpacity(0.7),
                                      ),
                                      border: InputBorder.none,
                                    ),
                                    onTapOutside: (event) {
                                      FocusManager.instance.primaryFocus
                                          ?.unfocus();
                                    },
                                    onChanged: (value) async {
                                      final _debouncer = Debouncer(
                                          delay: Duration(milliseconds: 500));
                                      _debouncer(() async {
                                        if (_searchController.text.isNotEmpty &&
                                            _searchController.text.length > 2) {
                                          transactionsController.searchText
                                              .value = _searchController.text;
                                          transactionsController.searchText
                                              .refresh();
                                        } else {
                                          transactionsController
                                              .searchedTransactionReport
                                              .clear();
                                          transactionsController
                                              .searchText.value = "";
                                          transactionsController.searchText
                                              .refresh();
                                        }
                                      });
                                    },
                                  );
                                }),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )),
      body: SafeArea(
        child: Container(
            width: Get.width,
            height: Get.height,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(AssetUrl.dashboard),
                fit: BoxFit.cover,
              ),
            ),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                SingleChildScrollView(
                  child: Column(
                    children: [
                      Obx(
                        () => Padding(
                          padding: EdgeInsets.only(top: 5.0.h, bottom: 70.0.h),
                          child: Align(
                            alignment: Alignment.center,
                            child: Container(
                              child: SingleChildScrollView(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(height: 2.0.h),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Spacer(),
                                          Obx(() => transactionsController
                                                      .isFilterApplied.value ||
                                                  transactionsController
                                                      .tempSelectedFilters
                                                      .isNotEmpty ||
                                                  transactionsController
                                                      .selectedFilters
                                                      .isNotEmpty
                                              ? GestureDetector(
                                                  onTap: () async {
                                                    locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.filterScreen.name,
                                        ScreensTracing.filterScreen.action
                                            .filterScreenClearAllButton,
                                      );
                                                    transactionsController
                                                        .isFilterApplied
                                                        .value = false;
                                                    transactionsController
                                                        .categoryIdentifiers
                                                        .clear();
                                                    transactionsController
                                                        .productIds
                                                        .clear();
                                                    transactionsController
                                                        .categoryIdentifiers
                                                        .refresh();
                                                    transactionsController
                                                        .productIds
                                                        .refresh();
                                                    transactionsController
                                                        .isFilterApplied
                                                        .refresh();
                                                    transactionsController
                                                        .selectedTransactionValue
                                                        .value = "";
                                                    transactionsController
                                                        .selectedTransactionValue
                                                        .refresh();
                                                    _searchController.clear();
                                                    transactionsController
                                                        .searchText.value = "";
                                                    transactionsController
                                                        .searchText
                                                        .refresh();
                                                    transactionsController
                                                        .selectedFilters
                                                        .clear();
                                                    transactionsController
                                                        .selectedFilters
                                                        .refresh();
                                                    transactionsController
                                                        .transactionBookMarked
                                                        .value = false;
                                                    transactionsController
                                                        .transactionBookMarked
                                                        .refresh();
                                                    transactionsController
                                                        .transactionFlagged
                                                        .value = false;
                                                    transactionsController
                                                        .transactionFlagged
                                                        .refresh();
                                                    transactionsController
                                                        .tempSelectedFilters
                                                        .clear();
                                                    transactionsController
                                                        .tempSelectedFilters
                                                        .refresh();
                                                    transactionsController
                                                        .tempSelectedTransactionValue
                                                        .value = "";
                                                    transactionsController
                                                        .tempSelectedTransactionValue
                                                        .refresh();
                                                    transactionsController
                                                        .isFlagSelected
                                                        .value = false;
                                                    transactionsController
                                                        .isBookmarkSelected
                                                        .value = false;
                                                    transactionsController
                                                        .isFlagSelected
                                                        .refresh();
                                                    transactionsController
                                                        .isBookmarkSelected
                                                        .refresh();
                                                    List<DateTime> dates =
                                                        await accountingController
                                                            .getSelectedGroupWiseDate();
                                                    await transactionsController
                                                        .getTransactionReport(dates,
                                                            accountingController:
                                                                accountingController,
                                                            force: true);
                                                  },
                                                  child: Text(
                                                    LocaleKeys.clearAll.tr,
                                                    style: GoogleFonts.poppins(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontSize: 14.0.sp,
                                                        color:
                                                            Color(0xFF2885FF)),
                                                  ),
                                                )
                                              : SizedBox.shrink()),
                                        ],
                                      ),
                                      Obx(() => (transactionsController
                                                  .isFilterApplied.value ||
                                              transactionsController
                                                  .tempSelectedFilters
                                                  .isNotEmpty ||
                                              transactionsController
                                                  .selectedFilters.isNotEmpty)
                                          ? SizedBox(height: 14.0.h)
                                          : SizedBox.shrink()),
                                      Text(
                                        LocaleKeys.selectTransactionType.tr,
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12.0.sp,
                                          color: colors.white,
                                        ),
                                      ),
                                      SizedBox(
                                        height: 14.0.h,
                                      ),
                                      Wrap(
                                        spacing: 8.0.w,
                                        runSpacing: 8.0.h,
                                        children: <Widget>[
                                          for (var category
                                              in transactionsController
                                                  .transactions)
                                            Obx(
                                              () => _buildCustomButton(
                                                  text: category.tr,
                                                  isSelected:
                                                      transactionsController
                                                          .tempSelectedFilters
                                                          .any((element) =>
                                                              element["name"] ==
                                                              category),
                                                  onTap: () {
                                                    final currentlySelected =
                                                        transactionsController
                                                            .tempSelectedTransactionValue
                                                            .value;

                                                    if (currentlySelected ==
                                                        category) {
                                                           locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.filterScreen.name,
                                        ScreensTracing.filterScreen.action
                                            .filterScreenUnSelectFilter, params: {"filter": category}
                                      );
                                                      // ✅ Unselect if tapped again
                                                      transactionsController
                                                          .tempSelectedTransactionValue
                                                          .value = "";
                                                      transactionsController
                                                          .tempSelectedTransactionValue
                                                          .refresh();

                                                      transactionsController
                                                          .tempSelectedFilters
                                                          .removeWhere(
                                                              (element) =>
                                                                  element[
                                                                      "name"] ==
                                                                  category);
                                                      transactionsController
                                                          .tempSelectedFilters
                                                          .refresh();
                                                    } else {
                                                      if (category ==
                                                              "income" ||
                                                          category ==
                                                              "expense") {
                                                                locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.filterScreen.name,
                                        ScreensTracing.filterScreen.action
                                            .filterScreenSelectFilter, params: {"filter": category}
                                      );
                                                        // ✅ Exclusive logic for Inflow/Outflow
                                                        final filtersToRemove =
                                                            [];
                                                        transactionsController
                                                            .tempSelectedFilters
                                                            .removeWhere((filter) =>
                                                                filter[
                                                                    "identifier"] ==
                                                                (category ==
                                                                        "income"
                                                                    ? "expense"
                                                                    : "income"));

                                                        for (var filter
                                                            in transactionsController
                                                                .tempSelectedFilters) {
                                                          String identifier =
                                                              filter[
                                                                  "identifier"];

                                                          // Check if identifier exists in expense or income categories
                                                          bool isExpense =
                                                              accountingController
                                                                  .expenseCategories
                                                                  .any((e) =>
                                                                      e.identifier ==
                                                                      identifier);
                                                          bool isIncome =
                                                              accountingController
                                                                  .incomeCategories
                                                                  .any((e) =>
                                                                      e.identifier ==
                                                                      identifier);

                                                          if (isExpense ||
                                                              isIncome) {
                                                            filtersToRemove
                                                                .add(filter);
                                                          }
                                                        }

                                                        // transactionsController
                                                        //     .tempSelectedFilters
                                                        //     .removeWhere(
                                                        //   (filter) =>
                                                        //       filtersToRemove
                                                        //           .contains(
                                                        //               filter),
                                                        // );

                                                        transactionsController
                                                            .tempSelectedFilters
                                                            .refresh();

                                                        // Remove existing bookmark/flag before adding
                                                        transactionsController
                                                            .tempSelectedFilters
                                                            .removeWhere(
                                                                (element) =>
                                                                    element[
                                                                        "identifier"] ==
                                                                    "Bookmark");
                                                        transactionsController
                                                            .tempSelectedFilters
                                                            .removeWhere(
                                                                (element) =>
                                                                    element[
                                                                        "identifier"] ==
                                                                    "Flag");

                                                        if (transactionsController
                                                            .isBookmarkSelected
                                                            .value) {
                                                          transactionsController
                                                              .tempSelectedFilters
                                                              .add({
                                                            "name": LocaleKeys
                                                                .bookmark.tr,
                                                            "identifier":
                                                                "Bookmark"
                                                          });
                                                        }

                                                        if (transactionsController
                                                            .isFlagSelected
                                                            .value) {
                                                          transactionsController
                                                              .tempSelectedFilters
                                                              .add({
                                                            "name": LocaleKeys
                                                                .flag.tr,
                                                            "identifier": "Flag"
                                                          });
                                                        }

                                                        transactionsController
                                                            .tempSelectedTransactionValue
                                                            .value = category;
                                                        transactionsController
                                                            .tempSelectedTransactionValue
                                                            .refresh();

                                                        // Inflow/Outflow cleanup
                                                        if (category ==
                                                            "income") {
                                                          final expenseIds =
                                                              accountingController
                                                                  .expenseCategories
                                                                  .map((e) => e
                                                                      .identifier)
                                                                  .whereType<
                                                                      String>()
                                                                  .toSet();

                                                          transactionsController
                                                              .tempSelectedFilters
                                                              .removeWhere((filter) =>
                                                                  expenseIds
                                                                      .contains(
                                                                          filter[
                                                                              "identifier"]));

                                                          transactionsController
                                                              .tempSelectedFilters
                                                              .refresh();
                                                        } else if (category ==
                                                            "expense") {
                                                          final incomeIds =
                                                              accountingController
                                                                  .incomeCategories
                                                                  .map((e) => e
                                                                      .identifier)
                                                                  .whereType<
                                                                      String>()
                                                                  .toSet();
                                                          transactionsController
                                                              .tempSelectedFilters
                                                              .removeWhere((filter) =>
                                                                  incomeIds.contains(
                                                                      filter[
                                                                          "identifier"]));
                                                          transactionsController
                                                              .tempSelectedFilters
                                                              .refresh();
                                                        }

                                                        // Remove existing income/expense filter before adding
                                                        transactionsController
                                                            .tempSelectedFilters
                                                            .removeWhere((filter) =>
                                                                filter["identifier"] ==
                                                                    "income" ||
                                                                filter["identifier"] ==
                                                                    "expense");

                                                        // Add only the selected inflow/outflow
                                                        transactionsController
                                                            .tempSelectedFilters
                                                            .add({
                                                          "name": category
                                                              .toString(),
                                                          "identifier": category
                                                              .toString(),
                                                        });
                                                        transactionsController
                                                            .tempSelectedFilters
                                                            .refresh();
                                                      } else {
                                                        // ✅ Normal categories (exclusive selection as well)
                                                        transactionsController
                                                            .tempSelectedFilters
                                                            .clear();
                                                        transactionsController
                                                            .tempSelectedFilters
                                                            .refresh();

                                                        transactionsController
                                                            .tempSelectedTransactionValue
                                                            .value = category;
                                                        transactionsController
                                                            .tempSelectedTransactionValue
                                                            .refresh();

                                                        transactionsController
                                                            .tempSelectedFilters
                                                            .add({
                                                          "name": category
                                                              .toString(),
                                                          "identifier": category
                                                              .toString(),
                                                        });
                                                        transactionsController
                                                            .tempSelectedFilters
                                                            .refresh();
                                                      }
                                                    }
                                                  }),
                                            )
                                        ],
                                      ),
                                      SizedBox(
                                        height: 14.0.h,
                                      ),
                                      _buildDivider(),
                                      Text(
                                        LocaleKeys.selectSavedImportant.tr,
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12.0.sp,
                                          color: colors.white,
                                        ),
                                      ),
                                      SizedBox(
                                        height: 14.0.h,
                                      ),
                                      Row(
                                        children: [
                                          _buildCustomButton(
                                            text: LocaleKeys.bookmark.tr,
                                            isSelected: transactionsController
                                                .tempSelectedFilters
                                                .any((element) =>
                                                    element["identifier"] ==
                                                    "Bookmark"),
                                            onTap: () {
                                              transactionsController
                                                      .isBookmarkSelected
                                                      .value =
                                                  !transactionsController
                                                      .isBookmarkSelected.value;
                                                         locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.filterScreen.name,
                                        ScreensTracing.filterScreen.action
                                            .filterScreenUnSelectFilter, params: {"filter": "bookmark"}
                                      );

                                              transactionsController
                                                  .isBookmarkSelected
                                                  .refresh();
                                              transactionsController
                                                  .tempSelectedFilters
                                                  .removeWhere((element) =>
                                                      element["identifier"] ==
                                                      "Bookmark");
                                              if (transactionsController
                                                  .isBookmarkSelected.value) {
                                                    locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.filterScreen.name,
                                        ScreensTracing.filterScreen.action
                                            .filterScreenSelectFilter, params: {"filter": "bookmark"}
                                      );
                                                transactionsController
                                                    .tempSelectedFilters
                                                    .add({
                                                  "name":
                                                      LocaleKeys.bookmark.tr,
                                                  "identifier": "Bookmark"
                                                });
                                              }
                                            },
                                          ),
                                          SizedBox(
                                            width: 12.0.w,
                                          ),
                                          _buildCustomButton(
                                            text: LocaleKeys.flag.tr,
                                            isSelected: transactionsController
                                                .tempSelectedFilters
                                                .any((element) =>
                                                    element["identifier"] ==
                                                    "Flag"),
                                            onTap: () {
                                               locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.filterScreen.name,
                                        ScreensTracing.filterScreen.action
                                            .filterScreenUnSelectFilter, params: {"filter": "flag"}
                                      );
                                              transactionsController
                                                      .isFlagSelected.value =
                                                  !transactionsController
                                                      .isFlagSelected.value;
                                              transactionsController
                                                  .transactionFlagged
                                                  .refresh();
                                              transactionsController
                                                  .tempSelectedFilters
                                                  .removeWhere((element) =>
                                                      element["identifier"] ==
                                                      "Flag");
                                              if (transactionsController
                                                  .isFlagSelected.value) {
                                                     locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.filterScreen.name,
                                        ScreensTracing.filterScreen.action
                                            .filterScreenSelectFilter, params: {"filter": "flag"}
                                      );
                                                transactionsController
                                                    .tempSelectedFilters
                                                    .add({
                                                  "name": LocaleKeys.flag.tr,
                                                  "identifier": "Flag"
                                                });
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                      SizedBox(
                                        height: 14.0.h,
                                      ),
                                      _buildDivider(),
                                      Text(
                                        LocaleKeys.selectOutflowCategory.tr,
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12.0.sp,
                                          color: colors.white,
                                        ),
                                      ),
                                      SizedBox(
                                        height: 14.0.h,
                                      ),
                                      Obx(() => Wrap(
                                            key: ValueKey(
                                                'expense_${Get.locale?.languageCode ?? 'en'}_${accountingController.expenseCategories.length}'),
                                            spacing: 8.0.w,
                                            runSpacing: 8.0.h,
                                            children: <Widget>[
                                              for (var category
                                                  in accountingController
                                                      .expenseCategories)
                                                Obx(
                                                  () => (transactionsController
                                                              .tempSelectedTransactionValue
                                                              .value ==
                                                          "income")
                                                      ? Opacity(
                                                          opacity: 0.5,
                                                          child:
                                                              _buildCustomButton(
                                                            text: category
                                                                    .displayName ??
                                                                '',
                                                            isSelected: transactionsController
                                                                .tempSelectedFilters
                                                                .any((element) =>
                                                                    element[
                                                                        "identifier"] ==
                                                                    category
                                                                        .identifier),
                                                            onTap: () {
                                                              //  button is disabled
                                                            },
                                                          ),
                                                        )
                                                      : _buildCustomButton(
                                                          text: category
                                                                  .displayName ??
                                                              '',
                                                          isSelected: transactionsController
                                                              .tempSelectedFilters
                                                              .any((element) =>
                                                                  element[
                                                                      "identifier"] ==
                                                                  category
                                                                      .identifier),
                                                          onTap: () {
                                                            
                                                            // Only allow selection if "expense" is selected or nothing is selected
                                                            if (transactionsController
                                                                        .tempSelectedTransactionValue
                                                                        .value ==
                                                                    "expense" ||
                                                                transactionsController
                                                                    .tempSelectedTransactionValue
                                                                    .value
                                                                    .isEmpty) {
                                                              if (transactionsController
                                                                  .tempSelectedFilters
                                                                  .any((element) =>
                                                                      element[
                                                                          "identifier"] ==
                                                                      category
                                                                          .identifier)) {
                                                                             locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.filterScreen.name,
                                        ScreensTracing.filterScreen.action
                                            .filterScreenUnSelectFilter, params: {"filter": category
                                                                  .displayName}
                                      );
                                                                transactionsController
                                                                    .tempSelectedFilters
                                                                    .removeWhere((element) =>
                                                                        element[
                                                                            "identifier"] ==
                                                                        category
                                                                            .identifier);

                                                                transactionsController
                                                                    .tempSelectedFilters
                                                                    .refresh();
                                                              } else {
                                                                 locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.filterScreen.name,
                                        ScreensTracing.filterScreen.action
                                            .filterScreenSelectFilter, params: {"filter": category
                                                                  .displayName}
                                      );
                                                                transactionsController
                                                                    .tempSelectedFilters
                                                                    .add({
                                                                  "name": category
                                                                      .displayName,
                                                                  "identifier":
                                                                      category
                                                                          .identifier,
                                                                });
                                                              }
                                                            }
                                                          },
                                                        ),
                                                )
                                            ],
                                          )),
                                      SizedBox(
                                        height: 14.0.h,
                                      ),
                                      _buildDivider(),
                                      Text(
                                        LocaleKeys.selectInflowCategory.tr,
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12.0.sp,
                                          color: colors.white,
                                        ),
                                      ),
                                      SizedBox(
                                        height: 14.0.h,
                                      ),
                                      Obx(() => Wrap(
                                            key: ValueKey(
                                                'income_${Get.locale?.languageCode ?? 'en'}_${accountingController.incomeCategories.length}'),
                                            spacing: 8.0.w,
                                            runSpacing: 8.0.h,
                                            children: <Widget>[
                                              for (var category
                                                  in accountingController
                                                      .incomeCategories)
                                                Obx(
                                                  () => (transactionsController
                                                              .tempSelectedTransactionValue
                                                              .value ==
                                                          "expense")
                                                      ? Opacity(
                                                          opacity: 0.5,
                                                          child:
                                                              _buildCustomButton(
                                                            text: category
                                                                    .displayName ??
                                                                '',
                                                            isSelected: transactionsController
                                                                .tempSelectedFilters
                                                                .any((element) =>
                                                                    element[
                                                                        "identifier"] ==
                                                                    category
                                                                        .identifier),
                                                            onTap: () {
                                                              //  button is disabled
                                                            },
                                                          ),
                                                        )
                                                      : _buildCustomButton(
                                                          text: category
                                                                  .displayName ??
                                                              '',
                                                          isSelected: transactionsController
                                                              .tempSelectedFilters
                                                              .any((element) =>
                                                                  element[
                                                                      "identifier"] ==
                                                                  category
                                                                      .identifier),
                                                          onTap: () {
                                                            // Only allow selection if "income" is selected or nothing is selected
                                                            if (transactionsController
                                                                        .tempSelectedTransactionValue
                                                                        .value ==
                                                                    "income" ||
                                                                transactionsController
                                                                    .tempSelectedTransactionValue
                                                                    .value
                                                                    .isEmpty) {
                                                              if (transactionsController
                                                                  .tempSelectedFilters
                                                                  .any((element) =>
                                                                      element[
                                                                          "identifier"] ==
                                                                      category
                                                                          .identifier)) {
                                                                             locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.filterScreen.name,
                                        ScreensTracing.filterScreen.action
                                            .filterScreenUnSelectFilter, params: {"filter": category
                                                                  .displayName}
                                      );
                                                                transactionsController
                                                                    .tempSelectedFilters
                                                                    .removeWhere((element) =>
                                                                        element[
                                                                            "identifier"] ==
                                                                        category
                                                                            .identifier);

                                                                transactionsController
                                                                    .tempSelectedFilters
                                                                    .refresh();
                                                              } else {
                                                                 locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.filterScreen.name,
                                        ScreensTracing.filterScreen.action
                                            .filterScreenSelectFilter, params: {"filter": category
                                                                  .displayName}
                                      );
                                                                transactionsController
                                                                    .tempSelectedFilters
                                                                    .add({
                                                                  "name": category
                                                                      .displayName,
                                                                  "identifier":
                                                                      category
                                                                          .identifier,
                                                                });
                                                              }
                                                            }
                                                          },
                                                        ),
                                                )
                                            ],
                                          )),
                                      SizedBox(
                                        height: 14.0.h,
                                      ),
                                      if (dashboardController
                                              .bankSubCategories.isNotEmpty ||
                                          dashboardController
                                              .creditCardSubCategories
                                              .isNotEmpty)
                                        _buildDivider(),
                                      if (dashboardController
                                          .bankSubCategories.isNotEmpty)
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              LocaleKeys.selectBank.tr,
                                              style: GoogleFonts.poppins(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12.0.sp,
                                                color: colors.white,
                                              ),
                                            ),
                                            SizedBox(
                                              height: 14.0.h,
                                            ),
                                            Obx(() => Wrap(
                                                  key: ValueKey(
                                                      'banks_${Get.locale?.languageCode ?? 'en'}_${dashboardController.bankSubCategories.length}'),
                                                  spacing: 8.0.w,
                                                  runSpacing: 8.0.h,
                                                  children: <Widget>[
                                                    for (var bank
                                                        in dashboardController
                                                            .bankSubCategories)
                                                      Obx(
                                                        () =>
                                                            _buildCustomButton(
                                                          text: bank.displayName
                                                              .toString(),
                                                          isSelected: transactionsController
                                                              .tempSelectedFilters
                                                              .any((element) =>
                                                                  element[
                                                                      "identifier"] ==
                                                                  bank.identifier),
                                                          onTap: () {
                                                            if (transactionsController
                                                                .tempSelectedFilters
                                                                .any((element) =>
                                                                    element[
                                                                        "identifier"] ==
                                                                    bank.identifier)) {
                                                                       locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.filterScreen.name,
                                        ScreensTracing.filterScreen.action
                                            .filterScreenUnSelectFilter, params: {"filter": bank
                                                                  .displayName}
                                      );
                                                              transactionsController
                                                                  .tempSelectedFilters
                                                                  .removeWhere((element) =>
                                                                      element[
                                                                          "identifier"] ==
                                                                      bank.identifier);

                                                              transactionsController
                                                                  .tempSelectedFilters
                                                                  .refresh();
                                                            } else {
                                                               locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.filterScreen.name,
                                        ScreensTracing.filterScreen.action
                                            .filterScreenSelectFilter, params: {"filter": bank
                                                                  .displayName}
                                      );
                                                              transactionsController
                                                                  .tempSelectedFilters
                                                                  .add({
                                                                "name": bank
                                                                    .displayName
                                                                    .toString(),
                                                                "identifier": bank
                                                                    .identifier,
                                                              });
                                                            }
                                                          },
                                                        ),
                                                      )
                                                  ],
                                                )),
                                            SizedBox(height: 14.0.h),
                                          ],
                                        ),
                                      if (dashboardController
                                              .bankSubCategories.isNotEmpty &&
                                          dashboardController
                                              .creditCardSubCategories
                                              .isNotEmpty)
                                        _buildDivider(),
                                      if (dashboardController
                                          .creditCardSubCategories.isNotEmpty)
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              LocaleKeys.selectCreditCards.tr,
                                              style: GoogleFonts.poppins(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12.0.sp,
                                                color: colors.white,
                                              ),
                                            ),
                                            SizedBox(
                                              height: 14.0.h,
                                            ),
                                            Obx(() => Wrap(
                                                  key: ValueKey(
                                                      'cards_${Get.locale?.languageCode ?? 'en'}_${dashboardController.creditCardSubCategories.length}'),
                                                  spacing: 8.0.w,
                                                  runSpacing: 8.0.h,
                                                  children: <Widget>[
                                                    for (var card
                                                        in dashboardController
                                                            .creditCardSubCategories)
                                                      Obx(
                                                        () =>
                                                            _buildCustomButton(
                                                          text: card.displayName
                                                              .toString(),
                                                          isSelected: transactionsController
                                                              .tempSelectedFilters
                                                              .any((element) =>
                                                                  element[
                                                                      "identifier"] ==
                                                                  card.identifier),
                                                          onTap: () {
                                                            if (transactionsController
                                                                .tempSelectedFilters
                                                                .any((element) =>
                                                                    element[
                                                                        "identifier"] ==
                                                                    card.identifier)) {
                                                                       locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.filterScreen.name,
                                        ScreensTracing.filterScreen.action
                                            .filterScreenUnSelectFilter, params: {"filter": card
                                                                  .displayName}
                                      );
                                                              transactionsController
                                                                  .tempSelectedFilters
                                                                  .removeWhere((element) =>
                                                                      element[
                                                                          "identifier"] ==
                                                                      card.identifier);

                                                              transactionsController
                                                                  .tempSelectedFilters
                                                                  .refresh();
                                                            } else {
                                                               locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.filterScreen.name,
                                        ScreensTracing.filterScreen.action
                                            .filterScreenSelectFilter, params: {"filter": card
                                                                  .displayName}
                                      );
                                                              transactionsController
                                                                  .tempSelectedFilters
                                                                  .add({
                                                                "name": card
                                                                    .displayName
                                                                    .toString(),
                                                                "identifier": card
                                                                    .identifier,
                                                              });
                                                            }
                                                          },
                                                        ),
                                                      )
                                                  ],
                                                )),
                                            SizedBox(
                                              height: 14.0.h,
                                            ),
                                          ],
                                        ),
                                      _buildDivider(),
                                      Text(
                                        LocaleKeys.selectAccountType.tr,
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12.0.sp,
                                          color: colors.white,
                                        ),
                                      ),
                                      SizedBox(
                                        height: 14.0.h,
                                      ),
                                      Obx(
                                        () {
                                          final isSelected =
                                              transactionsController
                                                  .tempSelectedFilters
                                                  .any((element) {
                                            // Check if identifier matches current cashIdentifier
                                            if (element["identifier"] ==
                                                transactionsController
                                                    .cashIdentifier.value) {
                                              return true;
                                            }
                                            final name = element["name"]
                                                    ?.toString()
                                                    .toLowerCase() ??
                                                "";
                                            final cashTranslated =
                                                "cash".tr.toLowerCase();
                                            if (name == "cash" ||
                                                name == cashTranslated) {
                                              return true;
                                            }
                                            final identifier =
                                                element["identifier"];
                                            return accountingController
                                                    .accountsCategories
                                                    .any((acc) =>
                                                        acc.identifier ==
                                                            identifier &&
                                                        (acc.displayName
                                                                    ?.toLowerCase() ==
                                                                "cash" ||
                                                            acc.displayName
                                                                    ?.toLowerCase() ==
                                                                cashTranslated)) ||
                                                accountingController
                                                    .subAccountsCategories
                                                    .any((acc) =>
                                                        acc.identifier ==
                                                            identifier &&
                                                        (acc.displayName
                                                                    ?.toLowerCase() ==
                                                                "cash" ||
                                                            acc.displayName
                                                                    ?.toLowerCase() ==
                                                                cashTranslated));
                                          });
                                          return _buildCustomButton(
                                            text: "cash".tr,
                                            isSelected: isSelected,
                                            onTap: () async {
                                              // Check if any cash filter exists
                                              final cashTranslated =
                                                  "cash".tr.toLowerCase();
                                              bool hasCashFilter =
                                                  transactionsController
                                                      .tempSelectedFilters
                                                      .any((element) {
                                                final identifier =
                                                    element["identifier"];
                                                // Check current cashIdentifier
                                                if (identifier ==
                                                    transactionsController
                                                        .cashIdentifier.value) {
                                                  return true;
                                                }
                                                final name = element["name"]
                                                        ?.toString()
                                                        .toLowerCase() ??
                                                    "";
                                                if (name == "cash" ||
                                                    name == cashTranslated) {
                                                  return true;
                                                }

                                                // Check if it's a cash category
                                                return accountingController
                                                        .accountsCategories
                                                        .any((acc) =>
                                                            acc.identifier ==
                                                                identifier &&
                                                            (acc.displayName
                                                                        ?.toLowerCase() ==
                                                                    "cash" ||
                                                                acc.displayName
                                                                        ?.toLowerCase() ==
                                                                    cashTranslated)) ||
                                                    accountingController
                                                        .subAccountsCategories
                                                        .any((acc) =>
                                                            acc.identifier ==
                                                                identifier &&
                                                            (acc.displayName
                                                                        ?.toLowerCase() ==
                                                                    "cash" ||
                                                                acc.displayName
                                                                        ?.toLowerCase() ==
                                                                    cashTranslated));
                                              });

                                              if (hasCashFilter) {
                                                 locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.filterScreen.name,
                                        ScreensTracing.filterScreen.action
                                            .filterScreenUnSelectFilter, params: {"filter": 
                                                                  "cash"}
                                      );
                                                // Remove cash filters
                                                transactionsController
                                                    .tempSelectedFilters
                                                    .removeWhere((element) {
                                                  final identifier =
                                                      element["identifier"];
                                                  // Remove current cash
                                                  if (identifier ==
                                                      transactionsController
                                                          .cashIdentifier
                                                          .value) {
                                                    return true;
                                                  }
                                                  final name = element["name"]
                                                          ?.toString()
                                                          .toLowerCase() ??
                                                      "";
                                                  if (name == "cash" ||
                                                      name == cashTranslated) {
                                                    return true;
                                                  }

                                                  // Remove any filter that points to a cash category
                                                  return accountingController
                                                          .accountsCategories
                                                          .any((acc) =>
                                                              acc.identifier ==
                                                                  identifier &&
                                                              (acc.displayName?.toLowerCase() ==
                                                                      "cash" ||
                                                                  acc.displayName
                                                                          ?.toLowerCase() ==
                                                                      cashTranslated)) ||
                                                      accountingController
                                                          .subAccountsCategories
                                                          .any((acc) =>
                                                              acc.identifier ==
                                                                  identifier &&
                                                              (acc.displayName
                                                                          ?.toLowerCase() ==
                                                                      "cash" ||
                                                                  acc.displayName
                                                                          ?.toLowerCase() ==
                                                                      cashTranslated));
                                                });

                                                transactionsController
                                                    .tempSelectedFilters
                                                    .refresh();
                                              } else {
                                                 locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.filterScreen.name,
                                        ScreensTracing.filterScreen.action
                                            .filterScreenSelectFilter, params: {"filter": 
                                                                  "cash"}
                                      );
                                                transactionsController
                                                    .tempSelectedFilters
                                                    .add({
                                                  "name": "cash",
                                                  "identifier":
                                                      transactionsController
                                                          .cashIdentifier.value,
                                                });
                                              }
                                            },
                                          );
                                        },
                                      ),
                                      SizedBox(
                                        height: 14.0.h,
                                      ),
                                    ]),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Obx(
                  () {
                    final bool isButtonEnabled = transactionsController
                            .searchText.isNotEmpty ||
                        // transactionsController.selectedTransactionValue != "" ||
                        // transactionsController.transactionBookMarked.value ||
                        // transactionsController.transactionFlagged.value ||
                        transactionsController.isFilterApplied.value ||
                        transactionsController.tempSelectedFilters.isNotEmpty;

                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: commonWidgets.primaryButton(
                        (hasFiltersApplied ||
                            transactionsController.isPeriodSelected.value ||
                            isCashSelected),
                        decoration: BoxDecoration(
                          gradient: isButtonEnabled
                              ? LinearGradient(
                                  colors: [
                                    colors.buttonGradient1,
                                    colors.buttonGradient2
                                  ],
                                )
                              : LinearGradient(
                                  colors: [
                                    colors.disabledButton1,
                                    colors.disabledButton2
                                  ],
                                ),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        textColor: isButtonEnabled
                            ? colors.white
                            : colors.white.withOpacity(0.5),
                        onTap: isButtonEnabled
                            ? () async {
                               locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.backButton,
                                        ScreensTracing.filterScreen.action
                                            .filterScreenApplyFilterButton, 
                                      );
                                transactionsController.categoryIdentifiers
                                    .clear();
                                transactionsController.productIds.clear();

                                for (var filter in transactionsController
                                    .tempSelectedFilters) {
                                  String identifier = filter[
                                      "identifier"]; // assuming identifier key is "identifier"

                                  // Check in expense categories
                                  if (accountingController.expenseCategories
                                      .any((e) => e.identifier == identifier)) {
                                    transactionsController.categoryIdentifiers
                                        .add(identifier);
                                    transactionsController.categoryIdentifiers
                                        .refresh();
                                    continue;
                                  }

                                  // Check in income categories
                                  if (accountingController.incomeCategories
                                      .any((e) => e.identifier == identifier)) {
                                    transactionsController.categoryIdentifiers
                                        .add(identifier);
                                    transactionsController.categoryIdentifiers
                                        .refresh();
                                    continue;
                                  }

                                  // Check in bank categories
                                  if (dashboardController.bankSubCategories
                                      .any((e) => e.identifier == identifier)) {
                                    transactionsController.productIds
                                        .add(identifier);
                                    transactionsController.productIds.refresh();
                                    continue;
                                  }

                                  if (dashboardController
                                      .creditCardSubCategories
                                      .any((e) => e.identifier == identifier)) {
                                    transactionsController.productIds
                                        .add(identifier);
                                    transactionsController.productIds.refresh();
                                    continue;
                                  }

                                  if (identifier ==
                                      transactionsController
                                          .cashIdentifier.value) {
                                    transactionsController.productIds
                                        .add(identifier);
                                    transactionsController.productIds.refresh();
                                  }

                                  if (identifier == "Bookmark") {
                                    transactionsController
                                            .transactionBookMarked.value =
                                        transactionsController
                                            .isBookmarkSelected.value;
                                    transactionsController.transactionBookMarked
                                        .refresh();
                                  }

                                  if (identifier == "Flag") {
                                    transactionsController
                                            .transactionFlagged.value =
                                        transactionsController
                                            .isFlagSelected.value;
                                    transactionsController.transactionFlagged
                                        .refresh();
                                  }

                                  if (identifier == "expense") {
                                    transactionsController
                                            .selectedTransactionValue.value =
                                        transactionsController
                                            .tempSelectedTransactionValue.value;
                                    transactionsController
                                        .selectedTransactionValue
                                        .refresh();
                                  }

                                  if (identifier == "income") {
                                    transactionsController
                                            .selectedTransactionValue.value =
                                        transactionsController
                                            .tempSelectedTransactionValue.value;
                                    transactionsController
                                        .selectedTransactionValue
                                        .refresh();
                                  }
                                }

                                transactionsController.tempSelectedFilters
                                    .removeWhere((filter) =>
                                        filter["identifier"] == "searchText");
                                if (transactionsController
                                    .searchText.value.isNotEmpty) {
                                  transactionsController.tempSelectedFilters
                                      .add({
                                    "name":
                                        transactionsController.searchText.value,
                                    "identifier": "searchText"
                                  });
                                }
                                if (transactionsController
                                    .tempSelectedFilters.isEmpty) {
                                  transactionsController
                                      .transactionBookMarked.value = false;
                                  transactionsController
                                      .transactionFlagged.value = false;
                                  transactionsController.transactionBookMarked
                                      .refresh();
                                  transactionsController.transactionFlagged
                                      .refresh();
                                }
                                if (transactionsController
                                        .tempSelectedTransactionValue.value ==
                                    "") {
                                  transactionsController
                                      .selectedTransactionValue.value = "";
                                  transactionsController
                                      .selectedTransactionValue
                                      .refresh();
                                }

                                transactionsController.selectedFilters.clear();
                                transactionsController.selectedFilters.addAll(
                                    transactionsController.tempSelectedFilters);
                                transactionsController.selectedFilters
                                    .refresh();

                                transactionsController.isFilterApplied.value =
                                    true;
                                accountingController.selectedGroup.refresh();

                                transactionsController.filter.refresh();
                                if (transactionsController
                                        .tempSelectedFilters.isEmpty ||
                                    transactionsController
                                        .selectedFilters.isEmpty) {
                                  transactionsController.isFilterApplied.value =
                                      false;
                                  transactionsController.isFilterApplied
                                      .refresh();
                                }
                                transactionsController.selectedTabValue.value =
                                    0;
                                Future.delayed(
                                  Duration(milliseconds: 100),
                                  () {
                                    controller.changeSelectedIndex(0);
                                    transactionsController
                                        .selectedTabValue.value = 0;
                                    Get.back(result: true);
                                  },
                                );
                              }
                            : () {},
                        eventName: LocaleKeys.apply.tr,
                      ),
                    );
                  },
                )
              ],
            )),
      ),
    );
  }
}
