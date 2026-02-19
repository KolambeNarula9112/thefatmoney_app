import 'package:dio/dio.dart';

import '../../../../core/network/api_service.dart';

SubscriptionApi subscriptionApi = SubscriptionApi();

class SubscriptionApi {
  Future<Map<String, dynamic>?> createSubscription({
    required String planId,
    required String billingCycle,
    required String subscriptionPlanId,
  }) async {
    Response response = await ApiService.post(
      "tenant/67c6a9351d03b16efe894b12/payment/subscription",
      isPaymentRequest: true,
      data: {
        "data": {
          "planId": planId,
          "billingCycle": billingCycle,
          "subscriptionPlanId": subscriptionPlanId,
          "serviceType": "subscription"
        }
      },
    );

    if (response.statusCode == 200) {
      try {
        return response.data;
      } catch (e) {
        print("Error parsing response: $e");
        return null;
      }
    } else {
      print("Error - Status Code: ${response.statusCode}");
      return null;
    }
  }

  Future<bool> cancelSubscription() async {
    Response response = await ApiService.patch(
      "tenant/67c6a9351d03b16efe894b12/payment/cancelSubscription",
      isPaymentRequest: true,
    );

    if (response.statusCode == 200) {
      try {
        return true;
      } catch (e) {
        print("Error parsing response: $e");
        return false;
      }
    } else {
      print("Error - Status Code: ${response.statusCode}");
      return false;
    }
  }
}
