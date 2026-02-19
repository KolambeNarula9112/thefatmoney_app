import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pagepilot/pagepilot.dart';
import 'package:thefatmoney/app/utils/common_widgets/common_extension.dart';

import '../../../../../main.dart';
import '../../../../routes/app_pages.dart';
import '../../../../utils/storage/prefs_key.dart';
import '../../controllers/accounting_controller.dart';
import '../../controllers/accounting_dash_board_controller.dart';
import '../../controllers/new_transaction_controller.dart';
import '../../controllers/stats_controller.dart';
import '../../widgets/loader_utils.dart';
import '../transactions/widgets/balance_income_expense_section.dart';
import 'inflow_stats.dart';
import 'outflow_stats.dart';

class StatsView extends StatefulWidget {
  const StatsView({super.key});

  @override
  State<StatsView> createState() => _StatsViewState();
}

class _StatsViewState extends State<StatsView> with RouteAware {
  final controller = Get.find<StatsController>();
  final accountingController = Get.find<AccountingController>();
  final dashboardController = Get.find<AccountingDashboardController>();
  final tController = Get.find<NewTransactionController>();
  final setting = box.read(PrefsKey.settings);
  final NewTransactionController transactionsController =
      Get.find<NewTransactionController>();
  List<DateTime> dates = [];
  int lastSelectedExpenseSlice = -1;
  int lastSelectedIncomeSlice = -1;
  int statsTabIndex = 0;
  final _pagepilotPlugin = Pagepilot();

  @override
  void initState() {
    _pagepilotPlugin.show(
      keys: {"#addStatsKey": addStatsKey},
      context: context,
      screen: Routes.STATS,
    );
    fetch();
    super.initState();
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
    super.dispose();
  }

  fetch() async {
    controller.isLoading.value = true;

    dates = await accountingController.getSelectedGroupWiseDate();

    controller.getSettingsConfig();

    controller.isLoading.value = false;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        dashboardController.isLoading.value = true;
        dates = await accountingController.getSelectedGroupWiseDate();
        await dashboardController.getWalletReport(
            dates, accountingController.selectedGroup.value,
            accountingController: accountingController, force: true);

        dashboardController.isLoading.value = false;
      },
      child: Column(
        children: [
          Obx(() {
            return dashboardController.isLoading.value
                ? Padding(
                    padding: EdgeInsets.only(
                        left: 16.0.w,
                        right: 16.0.w,
                        bottom: 10.0.h,
                        top: 20.0.h),
                    child: loaderUtils.balanceLoader(),
                  )
                : TransactionBalanceIncomeExpenseSection();
          }),
          16.height,
          Expanded(
            child: SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                        left: 16.0.w,
                        right: 16.0.w,
                        bottom: 10.0.h,
                        top: 1.0.h),
                    child: OutflowStats(),
                  ),
                  SizedBox(
                    height: 8.h,
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                        left: 16.0.w, right: 16.0.w, bottom: 80.0.h),
                    child: InflowStats(
                      isDashBoardView: false,
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 60.0.h),
          // Padding(
          //   padding: EdgeInsets.only(bottom: 150.0.h),
          //   child: Obx(
          //     () => controller.isLoading.value
          //         ? Padding(
          //             padding: EdgeInsets.only(left: 12.0.w, right: 12.0.w),
          //             child: SkeletonAvatar(
          //               style: SkeletonAvatarStyle(
          //                 borderRadius: BorderRadius.circular(8.r),
          //                 width: double.maxFinite,
          //                 height: 100.h,
          //               ),
          //             ),
          //           )
          //         : Container(
          //             margin: EdgeInsets.only(left: 16.w, right: 16.w),
          //             decoration: BoxDecoration(
          //               gradient: (dashboardController.incomeData.isEmpty &&
          //                       dashboardController.expenseData.isEmpty)
          //                   ? LinearGradient(
          //                       colors: [
          //                         Color(0xff15265C),
          //                         Color(0xff1E3683),
          //                         Color(0xff15265C),
          //                       ],
          //                     )
          //                   : null,
          //               color: (dashboardController.incomeData.isEmpty &&
          //                       dashboardController.expenseData.isEmpty)
          //                   ? null
          //                   : colors.accountingCardColor,
          //               border: Border.all(
          //                 color: Color(0xffECF5FF).withOpacity(0.15),
          //                 width: 1.w,
          //               ),
          //               borderRadius: BorderRadius.circular(9.r),
          //             ),
          //             child: Column(
          //               children: [
          //                 Padding(
          //                   padding: EdgeInsets.all(8.0.h),
          //                   child: IncomeExpenseBarHeader(),
          //                 ),
          //                 10.height,
          //                 IncomeExpenseBarGraph(),
          //                 15.height,
          //               ],
          //             ),
          //           ),
          //   ),
          // ),
        ],
      ),
    );
  }
}
