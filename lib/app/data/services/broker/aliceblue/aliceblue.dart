import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../../di/di.dart';
import '../../../../modules/Settings/controllers/profile_controller.dart';
import '../../../../modules/trading/controllers/trading_controller.dart';
import '../../../../modules/trading/views/broker_connect_success_view.dart';
import '../../../../routes/app_pages.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/common_widgets/loader.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../auth_service.dart';

class AliceblueConnection extends StatefulWidget {
  const AliceblueConnection({Key? key}) : super(key: key);

  @override
  State<AliceblueConnection> createState() => _AliceblueConnectionState();
}

class _AliceblueConnectionState extends State<AliceblueConnection> {
  final ProfileController profileController = Get.find<ProfileController>();
  final TradingController tradingController = Get.find<TradingController>();
  // final SubscriptionController subscriptionController =
  //     Get.find<SubscriptionController>();
  late WebViewController controller;
  bool loaded = false;
  Size get screenSize => MediaQuery.of(context).size;
  String apiUrl = Get.parameters["apiUrl"] ?? "";
  String broker = Get.parameters["broker"] ?? "ALICEBLUE";
  String accountId = Get.parameters["accountId"] ?? "";
  String id = Get.parameters["id"] ?? "";
  String brokerAccUpdated = "";
  String forBalanceCheck = Get.parameters["forBalanceCheck"] ?? "false";
  String type = Get.parameters["type"] ?? "";
  String? stockId = Get.parameters["stockId"];
  String? amount = Get.parameters["amount"];
  String? quantity = Get.parameters["quantity"];
  String? exchange = Get.parameters["exchange"];
  String? tradingSymbol = Get.parameters["tradingSymbol"];
  String syncAccount = Get.parameters["syncAccount"] ?? "";
  String strategyId = Get.parameters["strategyId"] ?? "";
  String? action = Get.parameters["action"] ?? "";
  String? userEmail = Get.parameters["userEmail"] ?? "";
  String? isOrderPlacement = Get.parameters["isOrderPlacement"] ?? "";
  String? userPortfolioName = Get.parameters["userPortfolioName"] ?? "";
  String? pendingOrderStrategyId =
      Get.parameters["pendingOrderStrategyId"] ?? "";
  String subscribed = "";
  String authCode = Get.parameters["authCode"] ?? "";
  String userId = Get.parameters["userId"] ?? "";

  initWebviewController() async {
    controller = WebViewController()
      ..enableZoom(false)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // Update loading bar.
          },
          onPageStarted: (String url) {},
          onPageFinished: (String url) {},
          onWebResourceError: (WebResourceError error) async {
            debugPrint(error.toString());
          },
          onNavigationRequest: (NavigationRequest request) async {
            // if (request.url.startsWith('https://my.redirect.url.com')) {
            //   print('blocking navigation to $request}');
            //   _launchURL('https://my.redirect.url.com');
            //   return NavigationDecision.prevent;
            // }

            //  http://localhost:5000/fetchdata?authCode=TZD0C51KAJN8SWH6XUHM&userId=638090
            if (request.url
                .toString()
                .contains("https://thefatmoney.com/provider/aliceblue/login")) {
              var uri = Uri.dataFromString(request.url);
              customLoader.showLoader(); // show loading indicator.
              //  print('allowing navigation to $request');
              Map<String, String> params = uri
                  .queryParameters; // query parameters automatically populated
              String authCode = params['authCode'] ??
                  ""; // return value of parameter "param1" from uri
              if (request.url.toString().contains("userId")) {
                debugPrint("authCode$authCode");
                String userId = params['userId'] ?? "";

                brokerAccUpdated =
                    await tradingController.updateUserBrokerAccount(
                        broker,
                        userId,
                        authCode,
                        true,
                        profileController.currentUser.value.id);
              } else if (authCode != "") {
                brokerAccUpdated =
                    await tradingController.updateUserBrokerAccount(
                        broker,
                        (accountId == "")
                            ? profileController.currentUser.value.id
                            : accountId,
                        authCode,
                        true,
                        profileController.currentUser.value.id);
              }
              await Future.wait([
                tradingController.fetchUserBrokerAccount(true, true),
                AuthService.getUserDetails(),
                tradingController.getUserPortFolioSummary(),
              ]);
              customLoader.stopLoader();
              if (brokerAccUpdated != "OK" && brokerAccUpdated != "") {
                if (mounted) {
                  customLoader.stopLoader();
                  commonWidgets.showAlert(
                    context,
                    title: "Alert",
                    body: brokerAccUpdated,
                    onOKPressed: () {
                      locator<UserTracing>().trace(ScreensTracing.backButton,
                          ScreensTracing.backButton, ScreensTracing.backButton);
                      Get.back();
                      Get.back(result: false);
                    },
                  );
                }
              } else if (brokerAccUpdated == "OK") {
                if (action == "link") {
                  // Get.back(result: true);
                  locator<UserTracing>().trace(
                      "",
                      ScreensTracing.brokerConnectionSuccessScreen,
                      "Broker Connection Process");
                  Get.off(() => BrokerConnectSuccessScreen());
                } else if (action == "refresh") {
                  Get.back(result: true);
                } else if (action == "order") {
                  Get.back(result: true);
                }

                // // Single Buy Sell Flow
                // else if (type != "") {
                //   Get.back();
                //   customLoader.showLoader();
                //   dynamic subscribed =
                //       await tradingController.placeSingleStockOrderAliceblue(
                //           stockId!,
                //           type.toUpperCase(),
                //           num.parse(quantity!),
                //           num.parse(amount!),
                //           exchange!,
                //           tradingSymbol!);
                //   customLoader.stopLoader();
                //   if (subscribed is bool) {
                //     // locator<UserTracing>().trace(
                //     //     ScreensTracing.aliceblue.name,
                //     //     ScreensTracing.successScreen.name,
                //     //     ScreensTracing.aliceblue.action
                //     //         .aliceblueScreenSingleOrderPlacement);
                //     //TODO:
                //     // Get.offNamed(
                //     //   AliceblueSuccess.routeName,
                //     //   parameters: {"type": type},
                //     // );
                //   } else if (subscribed is String) {
                //     //TODO:
                //     // Future.delayed(Duration.zero).then((value) => showDialog(
                //     //       context: context,
                //     //       builder: (context) => ShowAlert(
                //     //         dialogTitle: const Text("Alert"),
                //     //         dialogContent: Text(subscribed),
                //     //         textOK: 'Ok',
                //     //         onOKPressed: () {
                //     //           Get.back();
                //     //         },
                //     //       ),
                //     //     ));
                //   }
                // }
                // Sync Holding Flow
                else if (syncAccount != "" && strategyId != "") {
                  locator<UserTracing>().trace(ScreensTracing.backButton,
                      ScreensTracing.backButton, ScreensTracing.backButton);
                  Get.back();
                  customLoader.showLoader();
                  // String synced =
                  //     await tradingController.syncBrokerAccount(strategyId);
                  // if (synced == "OK") {
                  await tradingController.getUserPortFolioSummary();
                  customLoader.stopLoader();
                  // } else {
                  //   customLoader.stopLoader();
                  //   //TODO:
                  //   // Future.delayed(Duration.zero).then((value) => showDialog(
                  //   //       context: context,
                  //   //       builder: (context) => ShowAlert(
                  //   //         dialogTitle: const Text("Alert"),
                  //   //         dialogContent: Text(synced),
                  //   //         textOK: 'Ok',
                  //   //         onOKPressed: () {
                  //   //           Get.back();
                  //   //         },
                  //   //       ),
                  //   //     ));
                  // }
                }
                // // Validate Pending Order Flow

                // else if (isOrderPlacement != null && isOrderPlacement != "") {
                //   // Get.back();
                //   await profileController.fetchUserBrokerAccount(true);
                //   // locator<UserTracing>().trace(
                //   //     ScreensTracing.aliceblue.name,
                //   //     ScreensTracing.pendingOrderPerStrategyScreen.name,
                //   //     ScreensTracing
                //   //         .aliceblue.action.aliceblueScreenPendingOrderPlacement,
                //   //     params: {
                //   //       "strategyId": pendingOrderStrategyId ?? "",
                //   //       "userPortfolioName": userPortfolioName ?? "",
                //   //       "selectedBroker": broker,
                //   //     });
                //   Get.offNamed("/order_approval_screen_per_strategy",
                //       parameters: {
                //         "strategyId": pendingOrderStrategyId ?? "",
                //         "userPortfolioName": userPortfolioName ?? "",
                //         "autoValidate": "true",
                //         "selectedBroker": broker,
                //       });
                // }
                else {
                  TradingController tradingController =
                      Get.find<TradingController>();
                  tradingController.selectedIndex.value = 0;
                  Get.offAllNamed(Routes.TRADING_SCREEN);
                }
              }
              // Navigator.pushNamedAndRemoveUntil(
              //     context,
              //     AliceblueSuccess.routeName,
              //     // RiskPortfolioDetails.routeName,
              //     ModalRoute.withName(AnnonymousOverview.routeName));
              // Navigator.popUntil(
              //     context,ModalRoute.withName(RiskPortfolioDetails.routeName) );
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(apiUrl));

    setState(() {
      controller = controller;
      loaded = true;
    });
  }

  @override
  void initState() {
    super.initState();
    if (Platform.isAndroid) {
      initWebviewController();
    } else {
      if (authCode == "") {
        Get.back();
        launchUrl(Uri.parse(apiUrl), mode: LaunchMode.externalApplication);
      } else {
        afterCallback(authCode, userId);
      }
    }
  }

  afterCallback(String authCode, String userId) async {
    customLoader.showLoader(); // show loading indicator.
    if (userId != "") {
      debugPrint("authCode$authCode");

      brokerAccUpdated = await tradingController.updateUserBrokerAccount(broker,
          userId, authCode, true, profileController.currentUser.value.id);
    } else if (authCode != "") {
      brokerAccUpdated = await tradingController.updateUserBrokerAccount(
          broker,
          (accountId == "")
              ? profileController.currentUser.value.id
              : accountId,
          authCode,
          true,
          profileController.currentUser.value.id);
    }
    await Future.wait([
      tradingController.fetchUserBrokerAccount(true, true),
      AuthService.getUserDetails(),
      tradingController.getUserPortFolioSummary(),
    ]);
    customLoader.stopLoader();
    if (brokerAccUpdated != "OK" && brokerAccUpdated != "") {
      if (mounted) {
        customLoader.stopLoader();
        commonWidgets.showAlert(
          context,
          title: "Alert",
          body: brokerAccUpdated,
          onOKPressed: () {
            locator<UserTracing>().trace(ScreensTracing.backButton,
                ScreensTracing.backButton, ScreensTracing.backButton);
            Get.back();
            Get.back(result: false);
          },
        );
      }
    } else if (brokerAccUpdated == "OK") {
      if (action == "link") {
        // Get.back(result: true);
        locator<UserTracing>().trace(
            "",
            ScreensTracing.brokerConnectionSuccessScreen,
            "Broker Connection Process");
        Get.off(() => BrokerConnectSuccessScreen());
      } else if (action == "refresh") {
        Get.back(result: true);
      } else if (action == "order") {
        Get.back(result: true);
      }

      // // Single Buy Sell Flow
      // else if (type != "") {
      //   Get.back();
      //   customLoader.showLoader();
      //   dynamic subscribed =
      //       await tradingController.placeSingleStockOrderAliceblue(
      //           stockId!,
      //           type.toUpperCase(),
      //           num.parse(quantity!),
      //           num.parse(amount!),
      //           exchange!,
      //           tradingSymbol!);
      //   customLoader.stopLoader();
      //   if (subscribed is bool) {
      //     // locator<UserTracing>().trace(
      //     //     ScreensTracing.aliceblue.name,
      //     //     ScreensTracing.successScreen.name,
      //     //     ScreensTracing.aliceblue.action
      //     //         .aliceblueScreenSingleOrderPlacement);
      //     //TODO:
      //     // Get.offNamed(
      //     //   AliceblueSuccess.routeName,
      //     //   parameters: {"type": type},
      //     // );
      //   } else if (subscribed is String) {
      //     //TODO:
      //     // Future.delayed(Duration.zero).then((value) => showDialog(
      //     //       context: context,
      //     //       builder: (context) => ShowAlert(
      //     //         dialogTitle: const Text("Alert"),
      //     //         dialogContent: Text(subscribed),
      //     //         textOK: 'Ok',
      //     //         onOKPressed: () {
      //     //           Get.back();
      //     //         },
      //     //       ),
      //     //     ));
      //   }
      // }
      // Sync Holding Flow
      else if (syncAccount != "" && strategyId != "") {
        locator<UserTracing>().trace(ScreensTracing.backButton,
            ScreensTracing.backButton, ScreensTracing.backButton);
        Get.back();
        customLoader.showLoader();
        // String synced =
        //     await tradingController.syncBrokerAccount(strategyId);
        // if (synced == "OK") {
        await tradingController.getUserPortFolioSummary();
        customLoader.stopLoader();
        // } else {
        //   customLoader.stopLoader();
        //   //TODO:
        //   // Future.delayed(Duration.zero).then((value) => showDialog(
        //   //       context: context,
        //   //       builder: (context) => ShowAlert(
        //   //         dialogTitle: const Text("Alert"),
        //   //         dialogContent: Text(synced),
        //   //         textOK: 'Ok',
        //   //         onOKPressed: () {
        //   //           Get.back();
        //   //         },
        //   //       ),
        //   //     ));
        // }
      }
      // // Validate Pending Order Flow

      // else if (isOrderPlacement != null && isOrderPlacement != "") {
      //   // Get.back();
      //   await profileController.fetchUserBrokerAccount(true);
      //   // locator<UserTracing>().trace(
      //   //     ScreensTracing.aliceblue.name,
      //   //     ScreensTracing.pendingOrderPerStrategyScreen.name,
      //   //     ScreensTracing
      //   //         .aliceblue.action.aliceblueScreenPendingOrderPlacement,
      //   //     params: {
      //   //       "strategyId": pendingOrderStrategyId ?? "",
      //   //       "userPortfolioName": userPortfolioName ?? "",
      //   //       "selectedBroker": broker,
      //   //     });
      //   Get.offNamed("/order_approval_screen_per_strategy",
      //       parameters: {
      //         "strategyId": pendingOrderStrategyId ?? "",
      //         "userPortfolioName": userPortfolioName ?? "",
      //         "autoValidate": "true",
      //         "selectedBroker": broker,
      //       });
      // }
      else {
        TradingController tradingController = Get.find<TradingController>();
        tradingController.selectedIndex.value = 0;
        Get.offAllNamed(Routes.TRADING_SCREEN);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.getBackgroundDecoration(),
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          title: Text(broker,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
              )),
        ),
        body: loaded
            ? Container(
                decoration: AppTheme.getBackgroundDecoration(),
                child: WebViewWidget(controller: controller))
            : const Text(""),
      ),
    );
  }
}
