import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../di/di.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/trading_controller.dart';

class PlaceOrderScreen extends StatefulWidget {
  const PlaceOrderScreen({Key? key}) : super(key: key);
  @override
  State<PlaceOrderScreen> createState() => _PlaceOrderScreenState();
}

class _PlaceOrderScreenState extends State<PlaceOrderScreen> {
  late WebViewController controller;
  bool loaded = false;
  Size get screenSize => MediaQuery.of(context).size;
  String url = Get.arguments["url"] ?? "";
  String broker = Get.arguments["broker"] ?? "";

  Future<void> _onShowUserAgent() {
    // Send a message with the user agent string to the Toaster JavaScript channel we registered
    // with the WebView.
    return controller.runJavaScript(
      'console.log("fff")',
    );
  }

  initWebviewController() async {
    controller = WebViewController()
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
          onNavigationRequest: (NavigationRequest request) {
            if (request.url.startsWith(
                'https://thefatmoney.com/provider/${broker.toLowerCase()}/login')) {
              debugPrint("TIME TO EXIT");
              TradingController tradingController =
                  Get.find<TradingController>();
              tradingController.selectedIndex.value = 4;
               locator<UserTracing>()
              .trace("", ScreensTracing.tradingScreen, "Place Order Success");
              Get.offAllNamed(Routes.TRADING_SCREEN);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..addJavaScriptChannel(
        'Toaster',
        onMessageReceived: (JavaScriptMessage message) {
          // ScaffoldMessenger.of(context).showSnackBar(
          //   SnackBar(content: Text(message.message)),
          // );
          _onShowUserAgent();
        },
      )
      ..loadRequest(Uri.parse(url));

    setState(() {
      controller = controller;
      loaded = true;
    });
  }

  @override
  void initState() {
    super.initState();
    initWebviewController();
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
            : const Text("Loading..."),
      ),
    );
  }
}
