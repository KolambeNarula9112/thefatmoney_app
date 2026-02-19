import 'dart:async';
import 'dart:collection';

import 'package:get/get.dart';
import 'package:kyc_workflow/digio_config.dart';
import 'package:kyc_workflow/environment.dart';
import 'package:kyc_workflow/gateway_event.dart';
import 'package:kyc_workflow/kyc_workflow.dart';
import 'package:kyc_workflow/service_mode.dart';

import '../../../../di/di.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import 'loan_requirement_view.dart';

class Digio {
  static Future<void> startDigioKyc(
      {required String documentId,
      required String identifier,
      required String accessToken}) async {
    HashMap<String, String> additionalData = HashMap<String, String>();
    additionalData["dg_disable_upi_collect_flow"] =
        "false"; // optional for mandate

    var digioConfig = DigioConfig();
    digioConfig.theme.primaryColor = "#32a83a";
    digioConfig.logo = "https://your_logo_url";
    digioConfig.environment = Environment.SANDBOX;
    digioConfig.serviceMode = ServiceMode.OTP; // FP/FACE/IRIS/OTP

    final _kycWorkflowPlugin = KycWorkflow(digioConfig);
    _kycWorkflowPlugin.setGatewayEventListener((GatewayEvent? gatewayEvent) {
      print("gateway event : " + gatewayEvent.toString());
    });
    final workflowResult = await _kycWorkflowPlugin.start(
        documentId, identifier, accessToken, additionalData);
    print('workflowResult : ' + workflowResult.toString());
    if (workflowResult.message == "Signed Successfully") {
      locator<UserTracing>()
          .trace("", ScreensTracing.loanRequirementScreen, "KYC Verified");
      Get.to(() => LoanRequirementsView(identifier: identifier));

      // await loanController.confirmLoanApplicationData().then((value) {
      //   if (value == true) {
      //     Get.to(() => LoanApplicationBanner());
      //   }
      // });
    } else {
      locator<UserTracing>().trace(ScreensTracing.backButton,
          ScreensTracing.backButton, ScreensTracing.backButton);
      Get.back();
    }
  }
}
