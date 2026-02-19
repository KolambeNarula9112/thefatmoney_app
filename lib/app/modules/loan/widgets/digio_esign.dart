// import 'package:esign_plugin/esign_plugin.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter/widgets.dart';
// // Import all required classes from esign_plugin to avoid conflicts
// import 'package:esign_plugin/digio_config.dart' as esign;
// import 'package:esign_plugin/gateway_event.dart' as esign;
// import 'package:esign_plugin/environment.dart' as esign;
// import 'package:esign_plugin/service_mode.dart' as esign;
// import 'package:get/get.dart';
// import 'package:thefatmoney/new/app/modules/loan/controllers/loan_controller.dart';
// import 'package:thefatmoney/new/app/modules/loan/views/loan_screen.dart';
// import 'package:thefatmoney/new/app/modules/loan/widgets/application_submit_view.dart';
// import 'package:thefatmoney/utils/storage/prefs_key.dart';

// class DigioEsign extends StatefulWidget {
//   final String documentId;
//   final String identifier;
  
//   const DigioEsign({
//     Key? key, 
//     required this.documentId, 
//     required this.identifier
//   }) : super(key: key);
  
//   @override
//   State<DigioEsign> createState() => _DigioEsignState();
// }

// class _DigioEsignState extends State<DigioEsign> {
//   final LoanController loanController = Get.find<LoanController>();
  
//   @override
//   void initState() {
// //     // documentId = Get.arguments['documentId'];
// //     // identifier = Get.arguments['identifier'];
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       initSign();
//     });
//   }
//   void gatewayFunnelEventCallback(esign.GatewayEvent? event) {
//     debugPrint("gateway funnel event: $event");
//   }
  
//   // Platform messages are asynchronous, so we initialize in an async method.
//   Future<void> initSign() async {
//     var esignResult;
    
//     try {
//       String tokenId = box.read(PrefsKey.userId);
//       var digioConfig = esign.DigioConfig();
//       digioConfig.theme.primaryColor = "#32a83a";
//       digioConfig.logo = "assets/logo/app-logo.png"; // TODO: Add your logo path here
//       digioConfig.environment = esign.Environment.PRODUCTION;
//       digioConfig.serviceMode = esign.ServiceMode.OTP;
      
//       final esignPlugin = EsignPlugin(digioConfig);
//       esignPlugin.setGatewayEventListener(gatewayFunnelEventCallback);
      
//       esignResult = await esignPlugin.start(
//         widget.documentId, 
//         widget.identifier, 
//         tokenId, 
//         null
//       );
      
//       debugPrint('esignResult : $esignResult');
      
//       if (mounted) {
//         await loanController.confirmLoanApplicationData().then((value) {
//           if (value == true) {
//             Get.to(() => LoanView());
//           }
//         });
//       }
//     } on PlatformException catch (e) {
//       esignResult = 'Failed to get platform version: ${e.message}';
//       debugPrint('Platform exception: $e');
//     } catch (e) {
//       esignResult = 'Unexpected error: $e';
//       debugPrint('Unexpected error: $e');
//     }
    
//     // If the widget was removed from the tree while the asynchronous platform
//     // message was in flight, we want to discard the reply rather than calling
//     // setState to update our non-existent appearance.
//     if (!mounted) return;
//   }
  
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(),
//     );
//   }
// }