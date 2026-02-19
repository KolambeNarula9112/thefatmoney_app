import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../../../utils/amount_util.dart';

class TradingSummaryWidget extends StatefulWidget {
  final num investedAmount;
  final num currentAmount;
  final num profitAndLossAmount;
  final num profitAndLossPercentage;
  const TradingSummaryWidget(
      {super.key,
      required this.investedAmount,
      required this.currentAmount,
      required this.profitAndLossAmount,
      required this.profitAndLossPercentage});

  @override
  State<TradingSummaryWidget> createState() => _TradingSummaryWidgetState();
}

class _TradingSummaryWidgetState extends State<TradingSummaryWidget> {
  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.only(top: 16, bottom: 16, left: 16, right: 16),
      child: GestureDetector(
        onTap: () {},
        child: Container(
            height: 84,
            decoration: AppTheme.getBackgroundDecoration().copyWith(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Invested"),
                    Text(
                      formatAmount(widget.investedAmount),
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Current"),
                    Text(
                      formatAmount(widget.currentAmount),
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("P&L"),
                    Text(
                      formatAmount(widget.profitAndLossAmount),
                      style: TextStyle(
                          color: widget.profitAndLossAmount > 0
                              ? Color(0xFF0FBA00)
                              : Colors.red,
                          fontWeight: FontWeight.w500),
                    ),
                    Text(
                      "${widget.profitAndLossPercentage}%",
                      style: TextStyle(
                          color: widget.profitAndLossAmount > 0
                              ? Color(0xFF0FBA00)
                              : Colors.red,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            )),
      ),
    );
  }
}
