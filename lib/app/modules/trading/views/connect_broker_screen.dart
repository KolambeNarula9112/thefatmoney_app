import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';

import '../../../../di/di.dart';
import '../../../data/models/broker/broker_model.dart';
import '../../../data/models/broker/user_broker_account_model.dart';
import '../../../data/models/users/user_model.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/trading_controller.dart';
// import 'package:thefatmoney/app/modules/portfolio/controllers/portfolio_controller.dart'; // Update path as needed

class ConnectBrokerScreen extends StatefulWidget {
  const ConnectBrokerScreen({Key? key}) : super(key: key);

  @override
  State<ConnectBrokerScreen> createState() => _ConnectBrokerScreenState();
}

class _ConnectBrokerScreenState extends State<ConnectBrokerScreen> {
  final TradingController tradingController = Get.find<TradingController>();

  final CommonWidgets commonWidgets = CommonWidgets();
  String? direction;
  String? instrumentId;
  String? exchange;
  num? amount;
  int? quantity;
  String? orderType;
  String? broker;
  String? url = "";
  late UserModel currentUser;

  @override
  void initState() {
    super.initState();
    getUser();
    direction = Get.parameters["direction"];
    instrumentId = Get.parameters["instrumentId"];
    exchange = Get.parameters["exchange"];
    amount = num.parse(Get.parameters["amount"] ?? "0");
    quantity = int.parse(Get.parameters["quantity"] ?? "0");
    orderType = Get.parameters["orderType"];
    broker = Get.parameters["broker"];
    url = Get.parameters["url"];

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await tradingController.fetchAvailableBroker();
      if (broker != null) {
        Broker brokerData = tradingController.availableBroker
            .firstWhere((element) => element.broker == broker);
        if (brokerData.isActive ?? false) {
          if (direction?.toUpperCase() == "BUY" ||
              direction?.toUpperCase() == "SELL") {
            Get.offNamed(Routes.PLACE_ORDER_SCREEN,
                arguments: {"broker": broker, "url": url});
          } else {
            loginBroker(brokerData, isDirect: true);
          }
        }
      }
    });
  }

  UserBrokerAccountModelRow? findBroker(String brokerName) {
    UserBrokerAccountModelRow? broker =
        tradingController.userBrokers.firstWhereOrNull(
      (element) => element.broker == brokerName,
    );
    return broker;
  }

  getUser() {
    String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
    dynamic currentUserJson = jsonDecode(currentUserStr);
    currentUser = UserModel.fromJson(currentUserJson);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.maindashboardTheme,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B1831),
        appBar: commonWidgets.tradingAppBar(
          title: "linkBrokerageAccount".tr,
          onBackTap: () {
            locator<UserTracing>().trace(ScreensTracing.backButton,
                ScreensTracing.backButton, ScreensTracing.backButton);
            Get.back();
          },
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.h),
              Obx(() => tradingController.availableBroker.isNotEmpty
                  ? Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'chooseYourBroker'.tr,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  : SizedBox.shrink()),
              SizedBox(height: 8),
              // Container(
              //   padding: EdgeInsets.only(top: 38.h, bottom: 42.h),
              //   decoration: BoxDecoration(
              //       color: Color(0xFF1A2668),
              //       borderRadius: BorderRadius.only(
              //         bottomLeft: Radius.circular(12.r),
              //         bottomRight: Radius.circular(12.r),
              //       )),
              //   child: Row(
              //     crossAxisAlignment: CrossAxisAlignment.center,
              //     children: [
              //       Padding(
              //         padding: const EdgeInsets.only(left: 8.0),
              //         child: Container(
              //           decoration: const BoxDecoration(
              //             shape: BoxShape.circle,
              //             color: Color(0xFFE7EDF8),
              //           ),
              //           child: IconButton(
              //             icon:
              //                 const Icon(Icons.arrow_back, color: Colors.black),
              //             onPressed: () => Get.back(),
              //           ),
              //         ),
              //       ),
              //       const SizedBox(width: 12),
              //       const Expanded(
              //         child: Text(
              //           'Select your Broker',
              //           style: TextStyle(
              //             fontSize: 20,
              //             fontWeight: FontWeight.w700,
              //             color: Colors.white,
              //           ),
              //         ),
              //       ),
              //       const SizedBox(width: 8),
              //     ],
              //   ),
              // ),
              SizedBox(height: 18.h),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  child: Obx(() {
                    if (tradingController.availableBroker.isEmpty) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: colors.mediumBlue,
                        ),
                      );
                    }

                    return Column(
                      children: tradingController.availableBroker.map((broker) {
                        if (!(broker.isActive ?? false)) {
                          return SizedBox();
                        }
                        return GestureDetector(
                          onTap: () async {
                            try {
                              if (broker.isActive ??
                                  false || currentUser.userType == "TESTER") {
                                if (direction?.toUpperCase() == "BUY" ||
                                    direction?.toUpperCase() == "SELL") {
                                  if (broker.broker?.toUpperCase() ==
                                      "ANGELONE") {
                                    await tradingController.placeOrder(
                                      broker: broker,
                                      instrumentId: instrumentId ?? "",
                                      direction: direction?.toUpperCase() ?? "",
                                      quantity: quantity ?? 0,
                                      exchange: exchange ?? "",
                                      orderType: orderType ?? "",
                                    );
                                  } else {
                                    await tradingController
                                        .singleStockOrderPlancement(
                                      direction: direction?.toUpperCase(),
                                      instrumentId: instrumentId,
                                      exchange: exchange,
                                      quantity: quantity,
                                      orderType: orderType,
                                      broker: broker,
                                      price: (amount ?? 0).toString(),
                                    );
                                  }
                                } else {
                                  locator<UserTracing>().trace(
                                      "",
                                      ScreensTracing.brokerScreen.name,
                                      ScreensTracing.brokerScreen.action
                                          .brokerScreenButton,
                                      params: {"broker": broker});
                                  loginBroker(broker);
                                }
                              }
                            } catch (e, st) {
                              debugPrint("Broker tap error: $e\n$st");
                              Get.snackbar("Error",
                                  "Something went wrong. Please try again.");
                            }
                          },
                          child: Opacity(
                            opacity: (broker.isActive ?? false) ? 1 : 0.5,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: (broker.isActive ?? false)
                                    ? Border.all(color: Colors.grey.shade400)
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    height: 30.h,
                                    width: 30.w,
                                    child: Image.network(
                                      broker.icon ?? '',
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Text(
                                    broker.displayName ?? '',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    findBroker(broker.broker ?? "")
                                                ?.accountIdentifier
                                                ?.isNotEmpty ??
                                            false
                                        ? "ID-${findBroker(broker.broker ?? "")?.accountIdentifier ?? ''}"
                                        : "",
                                    style: TextStyle(
                                      color: Color(0xFF2885FF),
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  loginBroker(Broker broker, {bool isDirect = false}) {
    UserBrokerAccountModelRow? userSubscribedBroker =
        findBroker(broker.broker ?? "");
    // if (userSubscribedBroker == null ||
    //     userSubscribedBroker.accountIdentifier == "") {
    if (broker.isActive!) {
      if (broker.broker == "ANGELONE") {
        if (isDirect) {
          Get.offNamed(Routes.ANGELONE_CONNECTION, parameters: {
            "apiUrl": broker.appUrl ?? "",
            "broker": broker.broker ?? "",
            "action": "link",
            "accountId": userSubscribedBroker != null
                ? userSubscribedBroker.accountIdentifier ?? ""
                : "",
            "id": userSubscribedBroker != null
                ? userSubscribedBroker.id ?? ""
                : "",
          });
        } else {
          Get.toNamed(Routes.ANGELONE_CONNECTION, parameters: {
            "apiUrl": broker.appUrl ?? "",
            "broker": broker.broker ?? "",
            "action": "link",
            "accountId": userSubscribedBroker != null
                ? userSubscribedBroker.accountIdentifier ?? ""
                : "",
            "id": userSubscribedBroker != null
                ? userSubscribedBroker.id ?? ""
                : "",
          });
        }
      } else if (broker.broker == "ZERODHA") {
        if (isDirect) {
          Get.offNamed(Routes.ZERODHA_CONNECTION, parameters: {
            "apiUrl": broker.appUrl ?? "",
            "broker": broker.broker ?? "",
            "action": "link",
            "accountId": userSubscribedBroker != null
                ? userSubscribedBroker.accountIdentifier ?? ""
                : "",
            "id": userSubscribedBroker != null
                ? userSubscribedBroker.id ?? ""
                : "",
          });
        } else {
          Get.toNamed(Routes.ZERODHA_CONNECTION, parameters: {
            "apiUrl": broker.appUrl ?? "",
            "broker": broker.broker ?? "",
            "action": "link",
            "accountId": userSubscribedBroker != null
                ? userSubscribedBroker.accountIdentifier ?? ""
                : "",
            "id": userSubscribedBroker != null
                ? userSubscribedBroker.id ?? ""
                : "",
          });
        }
      } else if (broker.broker == "UPSTOX") {
        if (isDirect) {
          Get.offNamed(Routes.UPSTOX_CONNECTION, parameters: {
            "apiUrl": broker.appUrl ?? "",
            "broker": broker.broker ?? "",
            "action": "link",
            "accountId": userSubscribedBroker != null
                ? userSubscribedBroker.accountIdentifier ?? ""
                : "",
            "id": userSubscribedBroker != null
                ? userSubscribedBroker.id ?? ""
                : "",
          });
        } else {
          Get.toNamed(Routes.UPSTOX_CONNECTION, parameters: {
            "apiUrl": broker.appUrl ?? "",
            "broker": broker.broker ?? "",
            "action": "link",
            "accountId": userSubscribedBroker != null
                ? userSubscribedBroker.accountIdentifier ?? ""
                : "",
            "id": userSubscribedBroker != null
                ? userSubscribedBroker.id ?? ""
                : "",
          });
        }
      } else if (broker.broker == "ALICEBLUE") {
        if (isDirect) {
          Get.offNamed(Routes.ALICEBLUE_CONNECTION, parameters: {
            "apiUrl": broker.appUrl ?? "",
            "broker": broker.broker ?? "",
            "action": "link",
            "accountId": userSubscribedBroker != null
                ? userSubscribedBroker.accountIdentifier ?? ""
                : "",
            "id": userSubscribedBroker != null
                ? userSubscribedBroker.id ?? ""
                : "",
          });
        } else {
          Get.toNamed(Routes.ALICEBLUE_CONNECTION, parameters: {
            "apiUrl": broker.appUrl ?? "",
            "broker": broker.broker ?? "",
            "action": "link",
            "accountId": userSubscribedBroker != null
                ? userSubscribedBroker.accountIdentifier ?? ""
                : "",
            "id": userSubscribedBroker != null
                ? userSubscribedBroker.id ?? ""
                : "",
          });
        }
      }
    }
    // }
  }
}
