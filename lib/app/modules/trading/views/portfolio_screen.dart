// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pagepilot/pagepilot.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../../di/di.dart';
import '../../../../main.dart';
import '../../../data/models/trading/portfolio_summary_model.dart';
import '../../../routes/app_pages.dart';
import '../../../utils/amount_util.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../accounting/controllers/accounting_dash_board_controller.dart';
import '../controllers/trading_controller.dart';
import '../widgets/helper.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  final dashboardController = Get.find<AccountingDashboardController>();
  CommonWidgets commonWidgets = CommonWidgets();
  final TradingController tradingController = Get.find<TradingController>();

  final Pagepilot _pagepilotPlugin = Pagepilot();

  @override
  void initState() {
    super.initState();
    _pagepilotPlugin.show(
      keys: {"#addPortfolioKey": addPortfolioKey},
      context: context,
      screen: Routes.PORTFOLIO,
    );
    () async {
      await tradingController.fetchUserBrokerAccount(true, true);
    }();
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Obx(
      () => (tradingController.userPortfolioSummary.value.portfolios ?? [])
              .isEmpty
          ? buildConnectBrokerCard(commonWidgets)
          : buildPortfolioSummaryWithHoldings(isDark: isDark),
    );
  }

  Widget buildPortfolioSummaryWithHoldings({
    required bool isDark,
  }) {
    return Container(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: GestureDetector(
              onTap: () {
                // Add your onTap logic here
              },
              child: Container(
                padding: EdgeInsets.only(
                    left: 16.w, right: 16.w, top: 16.h, bottom: 8.h),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Color(0xFFECF5FF).withOpacity(0.15),
                    width: 1,
                  ),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF15265C),
                      Color(0xFF1E3683),
                      Color(0xFF15265C),
                    ],
                    stops: [0.0, 0.536, 1.0],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Invested",
                            style: TextStyle(
                                fontSize: 12.sp, color: Colors.white)),
                        SizedBox(height: 4),
                        Text(
                          formatAmount(tradingController
                                  .userPortfolioSummary.value.invested ??
                              0.00),
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Current",
                            style: TextStyle(
                                fontSize: 12.sp, color: Colors.white)),
                        SizedBox(height: 4),
                        Text(
                          formatAmount(tradingController
                                  .userPortfolioSummary.value.current ??
                              0.00),
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "P&L",
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          formatAmount(tradingController
                                  .userPortfolioSummary.value.pnl ??
                              0.00),
                          style: TextStyle(
                              color: (tradingController
                                              .userPortfolioSummary.value.pnl ??
                                          0.00) >=
                                      0
                                  ? Color(0xFF0FBA00)
                                  : Colors.red,
                              fontWeight: FontWeight.w500,
                              fontSize: 14.sp),
                        ),
                        Text(
                          (tradingController
                                          .userPortfolioSummary.value.pnlPct ??
                                      0.00)
                                  .toString() +
                              "%",
                          style: TextStyle(
                              color: (tradingController.userPortfolioSummary
                                              .value.pnlPct ??
                                          0.00) >=
                                      0
                                  ? Color(0xFF0FBA00)
                                  : Colors.red,
                              fontWeight: FontWeight.w600,
                              fontSize: 12.sp),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: tradingController
                  .userPortfolioSummary.value.portfolios?.length,
              shrinkWrap: true,
              itemBuilder: (context, index) {
                return ExternalHoldingsWidget(
                  tradingController: tradingController,
                  holdingModel: tradingController
                      .userPortfolioSummary.value.portfolios?[index],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget buildConnectBrokerCard(CommonWidgets commonWidgets) {
    return SingleChildScrollView(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 30.h),
        decoration: BoxDecoration(
          border: Border.all(
            color: colors.lightBlueShade.withOpacity(0.15),
            width: 1,
          ),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colors.linearGradient1,
              colors.linearGradient2,
              colors.linearGradient1
            ],
          ),
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(
              'assets/icons/streamline-emojis_briefcase.png',
              height: 60.h,
            ),
            SizedBox(height: 16.h),
            Text(
              "startInvestmentJourney".tr,
              style: TextStyle(
                color: colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10.h),
            Text(
              "portfolioDescription".tr,
              style: TextStyle(
                color: colors.white.withOpacity(0.85),
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            commonWidgets.primaryButton(
              true,
              eventName: "selectBroker".tr,
              icon: const Icon(Icons.add, size: 16, color: Colors.white),
              onTap: () {
                locator<UserTracing>().trace(
                    "",
                    ScreensTracing.addBrokerScreen.name,
                    ScreensTracing
                        .addBrokerScreen.action.connectBrokerScreenButton);
                Get.toNamed(Routes.CONNECT_BROKER);
              },
              width: 240.w,
              height: 50.h,
              fontSize: 16.sp,
            )
          ],
        ),
      ),
    );
  }
}

class ExternalHoldingsWidget extends StatefulWidget {
  final Portfolio? holdingModel;
  final TradingController tradingController;
  const ExternalHoldingsWidget({
    Key? key,
    this.holdingModel,
    required this.tradingController,
  }) : super(key: key);

  @override
  State<ExternalHoldingsWidget> createState() => _ExternalHoldingsWidgetState();
}

class _ExternalHoldingsWidgetState extends State<ExternalHoldingsWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 14.h, left: 18.w, right: 18.w),
      padding: EdgeInsets.symmetric(vertical: 15.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: Color(0xFFECF5FF).withOpacity(0.15),
          width: 1,
        ),
        gradient: LinearGradient(
          colors: [
            colors.linearGradient1,
            colors.linearGradient2,
            colors.linearGradient1
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.536, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: Offset(0, 2),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.holdingModel?.broker?.displayName ?? "",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(
                  height: 30.h,
                  width: 30.w,
                  child: Image.network(
                    widget.holdingModel?.broker?.icon ?? '',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ExternalCardHighlighted(
            invested: widget.holdingModel?.invested,
            current: widget.holdingModel?.current,
            pnl: widget.holdingModel?.pnl,
            pnlPerc: widget.holdingModel?.pnlPct,
            isDarkMode: true, // pass explicitly for clarity
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    locator<UserTracing>().trace(
                        "",
                        ScreensTracing.portfolioDetailScreen,
                        "Details Button Tapped");
                    Get.toNamed(Routes.PORTFOLIO_DETAILS_SCREEN, parameters: {
                      "broker": widget.holdingModel?.broker?.broker ?? ""
                    });
                  },
                  child: Text(
                    "View Details",
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF00D6D0),
                    ),
                  ),
                ),
                SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          widget.tradingController
                              .refreshHoldings(widget.holdingModel?.broker);
                        },
                        child: Row(
                          children: [
                            Icon(Icons.refresh,
                                size: 14, color: Color(0xFF00D6D0)),
                            SizedBox(width: 5.w),
                            Flexible(
                              child: Text(
                                "Refresh Holding",
                                style: TextStyle(
                                  color: Color(0xFF00D6D0),
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: RichText(
                          text: TextSpan(
                            children: [
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Icon(Icons.circle,
                                    size: 5, color: Color(0xFF3E8BFF)),
                              ),
                              WidgetSpan(child: SizedBox(width: 6.w)),
                              TextSpan(
                                text:
                                    "Updated ${DateTime.now().difference(DateTime.parse(widget.holdingModel?.updatedAt ?? DateTime.now().toIso8601String())).inHours > 24 ? DateFormat("d MMM yyyy").format(DateTime.parse(widget.holdingModel?.updatedAt ?? DateTime.now().toIso8601String())) : timeago.format(DateTime.parse(widget.holdingModel?.updatedAt ?? DateTime.now().toIso8601String()))}",
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.white.withOpacity(0.6),
                                ),
                              ),
                            ],
                          ),
                          softWrap: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ExternalCardHighlighted extends StatelessWidget {
  final num? invested;
  final num? current;
  final num? pnl;
  final num? pnlPerc;
  final bool isDarkMode;

  const ExternalCardHighlighted({
    Key? key,
    this.invested = 0.0,
    this.current = 0.0,
    this.pnl = 0.0,
    this.pnlPerc = 0.0,
    this.isDarkMode = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Row(
        children: [
          _buildColumn("Invested", invested),
          _buildColumn("Current", current),
        ],
      ),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Colors.white.withOpacity(0.15)),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text(
                'Profit & Loss',
                style: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                pnl != null
                    ? (pnl! >= 0
                        ? "₹${formatNumericCurrency(pnl)}"
                        : "- ₹${formatNumericCurrency(pnl).replaceAll('-', '')}")
                    : "₹0.00",
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 16.sp,
                  color: pnl! >= 0 ? Colors.green : Colors.red,
                ),
              )
            ]),
            if (pnlPerc != null)
              Text(
                (pnlPerc! > 0
                    ? "+ ${formatNumericCurrency(pnlPerc)}%"
                    : "${formatNumericCurrency(pnlPerc)}%"),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: pnlPerc! >= 0 ? Colors.green : Colors.red,
                ),
              ),
          ],
        ),
      ),
    ]);
  }

  Widget _buildColumn(String label, num? value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.only(left: 18, top: 8, bottom: 8),
        decoration: BoxDecoration(
          border: Border.all(
            color: Color(0xFFECF5FF).withOpacity(0.15),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.w400,
                )),
            const SizedBox(height: 3),
            Text(
              "₹${formatNumericCurrency(value)}",
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
