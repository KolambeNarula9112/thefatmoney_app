import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pagepilot/pagepilot.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:thefatmoney/app/modules/accounting/views/transactions/widgets/expense_transaction_widget.dart';
import 'package:thefatmoney/app/modules/accounting/views/transactions/widgets/filter_view.dart';

import '../../../../../di/di.dart';
import '../../../../../main.dart';
import '../../../../routes/app_pages.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../controllers/accounting_controller.dart';
import '../../controllers/accounting_dash_board_controller.dart';
import '../../controllers/new_transaction_controller.dart';
import 'widgets/all_transactions.dart';
import 'widgets/balance_income_expense_section.dart';
import 'widgets/budget.dart';
import 'widgets/income_transaction_widget.dart';
import 'widgets/suspense_transactions_widget.dart';
import 'widgets/transaction_tab_bar.dart';

class TransactionsView extends StatefulWidget {
  const TransactionsView({super.key});

  @override
  State<TransactionsView> createState() => _TransactionsViewState();
}

class _TransactionsViewState extends State<TransactionsView> with RouteAware {
  final accountingController = Get.find<AccountingController>();
  final dashboardController = Get.find<AccountingDashboardController>();

  final tController = Get.find<NewTransactionController>();
  final ScrollController _scrollController = ScrollController();

  int transactionTabIndex = 0;
  final RxBool _isScrollable = false.obs;
  final _pagepilotPlugin = Pagepilot();

  @override
  void initState() {
    fetch();
    super.initState();
    _pagepilotPlugin.show(
      keys: {"#addTransactionKey": addTransactionKey},
      context: context,
      screen: Routes.TRANSACTIONS,
    );

    // Watch for filter changes and check scrollability
    ever(tController.selectedFilters, (_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkScrollable();
      });
    });

    // Initial check after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScrollable();
    });
  }

  void _checkScrollable() {
    if (_scrollController.hasClients) {
      final isScrollable = _scrollController.position.maxScrollExtent > 0;
      if (_isScrollable.value != isScrollable) {
        _isScrollable.value = isScrollable;
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void didPopNext() {
    // _pagepilotPlugin.dispose();
  }

  @override
  void didPushNext() {
    _pagepilotPlugin.dispose();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      tController.filter.value = {
        'categoryIdentifiers': <String>[],
      };
      if (tController.isShowCalenderFirst) {
        tController.selectedTabValue.value = 2;
      } else {
        tController.selectedTabValue.value = 0;
      }
      tController.filter.refresh();
      tController.selectedTabValue.refresh();
    });
  }

  void fetch() async {
    // List<DateTime> dates =
    //     await accountingController.getSelectedGroupWiseDate();
    // tController.getTransactionReport(dates,
    //     accountingController: accountingController);
    // tController.getWalletReportForCalender(dates);
    // dashboardController.getCurrentBalance();
    if (Get.parameters['transactionTabIndex'] != null) {
      transactionTabIndex =
          int.parse(Get.parameters['transactionTabIndex'] ?? "0");
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        tController.selectedTabValue.value = transactionTabIndex;
        tController.selectedTabValue.refresh();
        Get.parameters.remove('transactionTabIndex');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TransactionTabBar(),
        TransactionBalanceIncomeExpenseSection(),
        Obx(
          () => Visibility(
            visible: (tController.isFilterApplied.value &&
                tController.selectedTabValue.value == 0),
            child: Row(
              key: ValueKey(Get.locale?.languageCode ?? 'en'),
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                tController.selectedFilters.isNotEmpty
                    ? Flexible(
                        child: Padding(
                          padding: EdgeInsets.only(left: 18.w, top: 10.h),
                          child: SizedBox(
                            height: 40.h,
                            child: SingleChildScrollView(
                              controller: _scrollController,
                              scrollDirection: Axis.horizontal,
                              physics: AlwaysScrollableScrollPhysics(),
                              child: Row(
                                children: List.generate(
                                    tController.selectedFilters.length,
                                    (index) {
                                  final name = tController
                                          .selectedFilters[index]['name'] ??
                                      '';
                                  final identifier =
                                      tController.selectedFilters[index]
                                              ['identifier'] ??
                                          '';
                                  return Padding(
                                    padding: EdgeInsets.only(
                                      right: 8.w,
                                    ),
                                    child: GestureDetector(
                                      onTap: () async {
                                        locator<UserTracing>().trace(
                                            "",
                                            ScreensTracing
                                                .transactionScreen.name,
                                            ScreensTracing
                                                .transactionScreen
                                                .action
                                                .transactionScreenFilterCrossButton,
                                            params: {"filter": name});
                                        if (identifier == "searchText") {
                                          tController.searchText.value = "";
                                          tController.searchText.refresh();
                                        }
                                        if (identifier == "Bookmark") {
                                          tController.transactionBookMarked
                                              .value = false;
                                          tController.transactionBookMarked
                                              .refresh();
                                        }
                                        if (identifier == "Flag") {
                                          tController.transactionFlagged.value =
                                              false;
                                          tController.transactionFlagged
                                              .refresh();
                                        }
                                        tController.tempSelectedFilters
                                            .removeAt(index);
                                        tController.tempSelectedFilters
                                            .refresh();

                                        tController.selectedFilters
                                            .removeAt(index);
                                        tController.categoryIdentifiers
                                            .removeWhere(
                                          (value) => value == identifier,
                                        );
                                        tController.productIds.removeWhere(
                                          (value) => value == identifier,
                                        );

                                        tController.selectedFilters.refresh();
                                        tController.categoryIdentifiers
                                            .refresh();

                                        // Check if this filter is the selected transaction type
                                        if (tController.selectedTransactionValue
                                                .value ==
                                            identifier.toString()) {
                                          tController.selectedTransactionValue
                                              .value = "";
                                          tController.selectedTransactionValue
                                              .refresh();
                                        }

                                        List<DateTime> dates =
                                            await accountingController
                                                .getSelectedGroupWiseDate();

                                        await tController.getTransactionReport(
                                          dates,
                                          accountingController:
                                              accountingController,
                                          force: true,
                                        );

                                        if (tController
                                                .selectedFilters.isEmpty &&
                                            tController.selectedTransactionValue
                                                    .value ==
                                                "") {
                                          tController.isFilterApplied.value =
                                              false;
                                          tController.isFilterApplied.refresh();
                                        }
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 10.w, vertical: 8.h),
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(18.0.r),
                                            border: Border.all(
                                                color: Colors.white
                                                    .withOpacity(0.5),
                                                width: 1.w)),
                                        child: Row(
                                          children: [
                                            Text(
                                              () {
                                                // display name with current locale
                                                final nameStr = name.toString();
                                                final identifierStr =
                                                    identifier.toString();

                                                if (identifier ==
                                                    "searchText") {
                                                  return nameStr;
                                                } else if (identifierStr ==
                                                    "Bookmark") {
                                                  return "bookmark".tr;
                                                } else if (identifierStr ==
                                                    "Flag") {
                                                  return "flag".tr;
                                                } else if (identifierStr ==
                                                    "income") {
                                                  return "income".tr;
                                                } else if (identifierStr ==
                                                    "expense") {
                                                  return "expense".tr;
                                                } else if (identifierStr ==
                                                        tController
                                                            .cashIdentifier
                                                            .value ||
                                                    nameStr.toLowerCase() ==
                                                        "cash") {
                                                  return "cash".tr;
                                                } else if (nameStr
                                                        .toLowerCase() ==
                                                    identifierStr
                                                        .toLowerCase()) {
                                                  return nameStr.tr;
                                                } else {
                                                  // Category names from API
                                                  return nameStr;
                                                }
                                              }(),
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.poppins(
                                                  fontSize: 10.sp),
                                            ),
                                            SizedBox(
                                              width: 8.0.w,
                                            ),
                                            Container(
                                              height: 15.0.h,
                                              width: 15.0.w,
                                              decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                      color: Colors.white,
                                                      width: 1.w)),
                                              child: Center(
                                                child: Icon(
                                                  Icons.close,
                                                  color: Colors.white,
                                                  size: 12.0.sp,
                                                ),
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ),
                        ),
                      )
                    : Container(),
                tController.selectedFilters.isEmpty
                    ? Container()
                    : Row(
                        children: [
                          _isScrollable.value
                              ? Padding(
                                  padding: EdgeInsets.only(left: 4.w),
                                  child: GestureDetector(
                                    onTap: () {
                                      locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.transactionScreen.name,
                                        ScreensTracing.transactionScreen.action
                                            .transactionScreenScrollButton,
                                      );
                                      if (_scrollController.hasClients) {
                                        _scrollController.animateTo(
                                          (_scrollController.offset + 100.w)
                                              .clamp(
                                            0.0,
                                            _scrollController
                                                .position.maxScrollExtent,
                                          ),
                                          duration: Duration(milliseconds: 400),
                                          curve: Curves.easeOut,
                                        );
                                      }
                                    },
                                    child: Image.asset(
                                      AssetUrl.arrow_icon,
                                      scale: 2.5,
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                          Padding(
                            padding: EdgeInsets.only(right: 10.0.w, left: 12.w),
                            child: GestureDetector(
                              onTap: () async {
                                locator<UserTracing>().trace(
                                  "",
                                  ScreensTracing.filterScreen.name,
                                  ScreensTracing.transactionScreen.action
                                      .transactionScreenFilterButton,
                                );
                                final result = await Get.to(() => FilterView());
                                if (result == true) {
                                  List<DateTime> dates =
                                      await accountingController
                                          .getSelectedGroupWiseDate();
                                  await tController.getTransactionReport(
                                    dates,
                                    accountingController: accountingController,
                                    force: true,
                                  );
                                }
                              },
                              child: Image.asset(
                                AssetUrl.filter_icon,
                                scale: 3,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () async {
                              locator<UserTracing>().trace(
                                "",
                                ScreensTracing.transactionScreen.name,
                                ScreensTracing.transactionScreen.action
                                    .transactionScreenClearFilterButton,
                              );
                              tController.isFilterApplied.value = false;
                              tController.selectedTransactionValue.value = "";
                              tController.searchText.value = "";
                              tController.categoryIdentifiers.clear();
                              tController.selectedFilters.clear();
                              tController.productIds.clear();
                              tController.categoryIdentifiers.refresh();
                              tController.productIds.refresh();
                              tController.isFilterApplied.refresh();
                              tController.searchText.refresh();
                              tController.selectedTransactionValue.refresh();
                              tController.selectedFilters.refresh();
                              tController.selectedTransactionValue.value = "";
                              tController.selectedTransactionValue.refresh();
                              tController.tempSelectedFilters.clear();
                              tController.tempSelectedFilters.refresh();
                              tController.transactionBookMarked.value = false;
                              tController.transactionFlagged.value = false;
                              tController.transactionBookMarked.refresh();
                              tController.transactionFlagged.refresh();
                              tController.tempSelectedTransactionValue.value =
                                  "";
                              tController.tempSelectedTransactionValue
                                  .refresh();
                              List<DateTime> dates = await accountingController
                                  .getSelectedGroupWiseDate();
                              await tController.getTransactionReport(dates,
                                  accountingController: accountingController,
                                  force: true);
                              Get.back(result: true);
                            },
                            child: Padding(
                                padding: EdgeInsets.only(right: 20.0.w),
                                child: Image.asset(
                                  AssetUrl.clear_icon,
                                  scale: 3,
                                )),
                          ),
                        ],
                      ),
              ],
            ),
          ),
        ),
        Expanded(
            child: Column(
          children: [
            Obx(() => Visibility(
                  visible: tController.selectedTabValue.value == 0,
                  child: Expanded(child: AllTransactions()),
                )),
            Obx(() => Visibility(
                  visible: tController.selectedTabValue.value == 1,
                  child: Expanded(child: BudgetWidget()),
                )),
            Obx(
              () => Visibility(
                  visible: tController.selectedTabValue.value == 2,
                  child: Expanded(child: IncomeTransactionWidget())),
            ),
            Obx(
              () => Visibility(
                  visible: tController.selectedTabValue.value == 4,
                  child: Expanded(child: ExpenseTransactionWidget())),
            ),
            Obx(() => Visibility(
                  visible: tController.selectedTabValue.value == 3,
                  child: Expanded(child: SuspenseTransactionsWidget()),
                )),
          ],
        )),
      ],
    );
  }
}
