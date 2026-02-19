import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:get/get.dart';
import '../../../../di/di.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';

class SingleStockBuySell extends StatefulWidget {
  final String stock;
  final String instrumentId;
  final num price;
  final String direction;
  final String? exchange;
  final String? modelPortfolioName;
  final String? referenceId;
  final String? broker;
  final num? quantity;
  final String? strategyId;
  final String? type;
  const SingleStockBuySell({
    Key? key,
    required this.stock,
    required this.price,
    required this.direction,
    required this.instrumentId,
    this.exchange,
    this.strategyId,
    this.modelPortfolioName,
    this.referenceId,
    this.broker,
    this.quantity,
    this.type,
  }) : super(key: key);

  @override
  State<SingleStockBuySell> createState() => _SingleStockBuySellState();
}

class _SingleStockBuySellState extends State<SingleStockBuySell> {
  // final ProfileController profileController = Get.find<ProfileController>();
  // final OverviewController overviewController = Get.find<OverviewController>();
  TextEditingController quantityController = TextEditingController(text: "1");
  TextEditingController priceController = TextEditingController();
  dynamic quantity = 1;
  bool validQuantity = true;
  bool validPrice = true;
  num price = 0.0;
  ValueNotifier<bool> isMarketSelected = ValueNotifier(true);

  @override
  void initState() {
    if (widget.quantity != null) {
      quantity = int.parse((widget.quantity ?? 1).toString());
    }
    price = widget.price;
    quantityController.text = quantity.toString();
    priceController.text = price.toStringAsFixed(2);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: MediaQuery.of(context).size.height * 0.66,
      padding:
          EdgeInsets.only(top: 16.h, right: 18.w, left: 18.w, bottom: 20.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2C51AD), Color(0xFF0E0837)],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16.r),
          topRight: Radius.circular(16.r),
        ),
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
                height: 0,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      width: 4,
                      color: Colors.white.withOpacity(0.1),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  widget.stock.toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  style:
                      TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
                ),
              ),
              GestureDetector(
                onTap: () {
                  locator<UserTracing>().trace(ScreensTracing.backButton,
                      ScreensTracing.backButton, ScreensTracing.backButton);
                  Get.back();
                },
                child: const Icon(
                  Icons.close,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(
            height: 5.h,
          ),
          Divider(
            thickness: 1,
            color: isDark ? Colors.white.withOpacity(0.2) : Colors.white,
          ),
          SizedBox(
            height: 5.h,
          ),
          Column(
            children: [
              ValueListenableBuilder(
                valueListenable: isMarketSelected,
                builder: (context, bool isMarketSelectedValue, child) =>
                    ReusableList(
                  title: "type".tr,
                  value: isMarketSelectedValue ? "market".tr : "limit".tr,
                  trailing: FlutterSwitch(
                    activeColor: AppColors().buttonGradient2,
                    inactiveColor: const Color(0xFFEBEBFB),
                    inactiveToggleColor: AppColors().buttonGradient2,
                    width: 36.w,
                    height: 20.h,
                    toggleSize: 16.h,
                    value: isMarketSelectedValue,
                    onToggle: (val) async {
                      isMarketSelected.value = val;
                    },
                  ),
                ),
              ),
              Divider(
                thickness: 1,
                color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey,
              ),
              ReusableList(
                title: "direction".tr,
                value: widget.direction.capitalize ?? "",
                color: widget.direction.toLowerCase() == "sell"
                    ? Colors.red
                    : Colors.green,
              ),
              Divider(
                thickness: 1,
                color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey,
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 8.h),
                child: Row(
                  children: [
                    Expanded(
                        flex: 2,
                        child: RichText(
                          text: TextSpan(
                              text: "price".tr,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w400,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                              children: [
                                TextSpan(
                                    text: " *",
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w500))
                              ]),
                        )),
                    Expanded(
                      flex: 3,
                      child: ValueListenableBuilder(
                        valueListenable: isMarketSelected,
                        builder: (context, bool isMarketSelectedValue, child) =>
                            !isMarketSelectedValue
                                ? Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                        height: 30.h,
                                        width: 100.w,
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(4.r),
                                            border: Border.all(
                                                color: validPrice
                                                    ? isDark
                                                        ? Colors.white
                                                            .withOpacity(0.4)
                                                        : Colors.grey
                                                    : Colors.red)),
                                        child: TextFormField(
                                          controller: priceController,
                                          textAlign: TextAlign.center,
                                          keyboardType: Platform.isIOS
                                              ? const TextInputType
                                                  .numberWithOptions(
                                                  decimal: true)
                                              : TextInputType.number,
                                          inputFormatters: <TextInputFormatter>[
                                            FilteringTextInputFormatter.allow(
                                                RegExp(r'^\d+\.?\d{0,2}')),
                                          ],
                                          autovalidateMode: AutovalidateMode
                                              .onUserInteraction,
                                          onChanged: (value) {
                                            if (value.isEmpty) {
                                              value = "0";
                                            }
                                            setState(() {
                                              price = num.parse(value);
                                              validPrice = true;
                                            });
                                          },
                                          onFieldSubmitted: (value) {
                                            if (value.isEmpty) {
                                              value = "0";
                                            }
                                            setState(() {
                                              price = num.parse(value);
                                              validPrice = true;
                                            });
                                          },
                                          style: TextStyle(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w600),
                                          decoration: InputDecoration(
                                            contentPadding: EdgeInsets.only(
                                                left: 10.w, bottom: 10.h),
                                            border: InputBorder.none,
                                            prefix: Text(
                                              "₹",
                                              style: TextStyle(
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w600),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : Text(
                                    "₹${price.toStringAsFixed(2)}",
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: isDark
                                            ? Colors.white
                                            : Colors.black),
                                  ),
                      ),
                    ),
                  ],
                ),
              ),
              Divider(
                thickness: 1,
                color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey,
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 8.h),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        "quantity".tr,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w400,
                            color: Colors.white),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Row(
                        children: [
                          if (widget.quantity == null)
                            InkWell(
                              onTap: () {
                                if (quantity > 1) {
                                  setState(() {
                                    quantity--;
                                    quantityController.text =
                                        quantity.toString();
                                    validQuantity = true;
                                  });
                                }
                              },
                              child: Container(
                                height: 26.h,
                                width: 27.w,
                                decoration: BoxDecoration(
                                    color: quantity > 1
                                        ? Color(0xFF2885FF)
                                        : Color(0xFF2885FF).withOpacity(0.5),
                                    borderRadius: BorderRadius.circular(4.r)),
                                child: Center(
                                    child: Text(
                                  "-",
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                )),
                              ),
                            ),
                          if (widget.quantity == null)
                            SizedBox(
                              width: 5.w,
                            ),
                          Container(
                            height: 26.h,
                            width: 62.w,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4.r),
                                border: Border.all(
                                    color: validQuantity
                                        ? isDark
                                            ? Colors.white.withOpacity(0.4)
                                            : Colors.grey
                                        : Colors.red)),
                            child: TextFormField(
                              // readOnly: widget.quantity != null,
                              controller: quantityController,
                              textAlign: TextAlign.center,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              style: TextStyle(
                                  fontSize: 16.sp, fontWeight: FontWeight.w500),
                              onChanged: (value) {
                                if (value.isEmpty) {
                                  value = "0";
                                }
                                setState(() {
                                  quantity = int.parse(value);
                                  validQuantity = true;
                                  if (quantity <= 0) {
                                    quantityController.text = "1";
                                    quantity = 1;
                                  }
                                });
                              },
                              onFieldSubmitted: (value) {
                                if (value.isEmpty) {
                                  value = "0";
                                }
                                setState(() {
                                  quantity = int.parse(value);
                                  validQuantity = true;
                                  if (quantity <= 0) {
                                    quantityController.text = "1";
                                    quantity = 1;
                                  }
                                });
                              },
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Color(0xFF2885FF).withOpacity(0.2),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.only(bottom: 0.h),
                                isCollapsed: true,
                              ),
                            ),
                          ),
                          if (widget.quantity == null)
                            SizedBox(
                              width: 5.w,
                            ),
                          if (widget.quantity == null)
                            InkWell(
                              onTap: () {
                                setState(() {
                                  quantity++;
                                  quantityController.text = quantity.toString();
                                  validQuantity = true;
                                });
                              },
                              child: Container(
                                height: 26.h,
                                width: 27.w,
                                decoration: BoxDecoration(
                                    color: Color(0xFF2885FF),
                                    borderRadius: BorderRadius.circular(4.r)),
                                child: Center(
                                    child: Text(
                                  "+",
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                )),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Divider(
                thickness: 1,
                color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey,
              ),
              ReusableList(
                title: "amount".tr,
                value: "₹${(price * quantity).toStringAsFixed(2)}",
              ),
            ],
          ),
          SizedBox(
            height: 20.h,
          ),
          Container(
            width: 325.w,
            height: 59.h,
            padding: EdgeInsets.all(10.h),
            decoration: BoxDecoration(
              color: const Color(0xFF5367FF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(4.r),
            ),
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: isDark ? Colors.white.withOpacity(0.75) : Colors.black,
                ),
                children: [
                  TextSpan(
                    text: "* ",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextSpan(
                    text: "price".tr,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextSpan(
                    text: " ${"priceChangeWarning".tr}",
                  ),
                ],
              ),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: isMarketSelected,
            builder: (context, bool isMarketSelectedValue, child) => Padding(
              padding: EdgeInsets.only(top: 20.h),
              child: commonWidgets.primaryButton(
                height: context.height * 0.07,
                true,
                onTap: () async {
                  // locator<UserTracing>().trace(
                  //     "stock_sell",
                  //     ScreensTracing.linkBrokerageAccount.name,
                  //     ScreensTracing.stockAnalysisScreen.action
                  //         .stockAnalysisScreenBuySellPopUpProceedButton,
                  //     params: {
                  //       "type": widget.flag,
                  //       "stockId": widget.stockId,
                  //     });
                  locator<UserTracing>().trace(
                      "",
                      ScreensTracing.addBrokerScreen.name,
                      ScreensTracing.addBrokerScreen.action.buySellStockButton,
                      params: {"instrumentId": widget.instrumentId});
                  Get.toNamed(Routes.CONNECT_BROKER, parameters: {
                    "direction": widget.direction,
                    "instrumentId": widget.instrumentId,
                    "amount": (price).toStringAsFixed(2),
                    "quantity": quantity.toString(),
                    "exchange": widget.exchange ?? "",
                    "orderType": isMarketSelectedValue ? "MARKET" : "LIMIT",
                  });
                },
                eventName: "proceed".tr,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ReusableList extends StatelessWidget {
  final String title;
  final String value;
  final Color? color;
  final Widget? trailing;
  const ReusableList(
      {Key? key,
      required this.title,
      required this.value,
      this.color,
      this.trailing})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: isDark ? Colors.white : Colors.black),
            ),
          ),
          Expanded(
            flex: 3,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: color ?? (isDark ? Colors.white : Colors.black),
                  ),
                ),
                trailing ?? const SizedBox.shrink(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
