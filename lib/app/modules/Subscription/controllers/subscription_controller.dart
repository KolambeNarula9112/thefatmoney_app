import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../../../../di/di.dart';
import '../../../data/models/subscription/subscription_plan_model.dart';
import '../../../data/models/subscription/user_subscription_model.dart';
import '../../../data/models/users/user_model.dart';
import '../../../data/network/api_repo/auth_api/auth_api.dart';
import '../../../data/network/api_repo/subscription_api/subscription_api.dart';
import '../../../routes/app_pages.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';

class SubscriptionController extends GetxController {
  RxList<SubscriptionPlanRow> subscriptionPlans = <SubscriptionPlanRow>[].obs;
  RxBool isLoading = false.obs;
  Rx<UserSubscriptionPlanModel?> userSubscriptionPlanModel =
      Rx<UserSubscriptionPlanModel?>(null);

  getSubscriptionPlans({bool force = false}) async {
    if (force || subscriptionPlans.isEmpty) {
      subscriptionPlans.clear();
      isLoading(true);
      final result = await authServiceCall.getSubscriptionPlans();
      isLoading(false);
      if (result != null) {
        subscriptionPlans.value = result.rows ?? [];
      }
      subscriptionPlans.refresh();
    }
  }

  getUserSubscriptionPlans() async {
    final result = await authServiceCall.getUserSubscriptionPlan();
    if (result != null) {
      userSubscriptionPlanModel.value = result;
    }
    userSubscriptionPlanModel.refresh();
  }

  /// Create Subscription
  Future<void> createSubscription({
    required String planId,
    required String billingCycle,
    required String subscriptionPlanId,
    required num amount,
  }) async {
    try {
      String currentUserStr = box.read(PrefsKey.currentUser);
      dynamic currentUserJson = jsonDecode(currentUserStr);
      UserModel currentUser = UserModel.fromJson(currentUserJson);
      isLoading.value = true;
      var data = await subscriptionApi.createSubscription(
        planId: planId,
        billingCycle: billingCycle,
        subscriptionPlanId: subscriptionPlanId,
      );
      dynamic rpReceipt = data;

      Razorpay? _razorpay = Razorpay();
      _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, handlePaymentSuccess);
      _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
      _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
      var options = {
        'key': rpReceipt["rpKey"],
        'name': "The FAT Money",
        'description': 'Subscription',
        'retry': {'enabled': true, 'max_count': 1},
        'send_sms_hash': true,
        'prefill': {
          'contact': currentUser.phoneNumber.toString(),
          'email': (currentUser.email ?? "").toString()
        },
        'external': {
          'wallets': ['paytm']
        }
      };

      if (rpReceipt["entity"] == "subscription") {
        options["subscription_id"] = rpReceipt["id"];
      }
      try {
        _razorpay.open(options);
      } catch (e) {
        print(e.toString());
      }
      if (data != null) {
      } else {
        Get.snackbar("Error", "Failed to create subscription.");
      }
    } catch (e) {
      debugPrint('Something went wrong: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Cancel Subscription
  Future<void> cancelSubscription() async {
    try {
      isLoading.value = true;
      bool success = await subscriptionApi.cancelSubscription();
      if (success) {
        Get.snackbar("Success", "Subscription cancelled successfully!");
        await getUserSubscriptionPlans();
      } else {
        Get.snackbar("Error", "Failed to cancel subscription.");
      }
    } catch (e) {
     // Get.snackbar("Error", "Something went wrong: $e");
       debugPrint('Something went wrong: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void handlePaymentSuccess(PaymentSuccessResponse response) async {
    toast("Payment Successfully");
    await getUserSubscriptionPlans();
     locator<UserTracing>()
              .trace("", ScreensTracing.accDashboardScreen.name, "Success Subscription Payment");
    Get.offAllNamed(Routes.BOTTOM_BAR, parameters: {"tabIndex": "0"});
  }

  Future<void> _handlePaymentError(PaymentFailureResponse response) async {
    toast("Payment Failed");
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    toast("Payment Successfully");
  }
}
