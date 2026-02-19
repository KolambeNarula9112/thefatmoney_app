import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../../../../utils/common_widgets.dart';
import '../../../../theme/app_colors.dart';
import '../../../../utils/storage/prefs_key.dart';
import '../../../../core/network/api_service.dart';
import '../../../models/users/user_model.dart';
import '../../../models/utilities/RechargeResponse_model.dart';
import '../../../models/utilities/all_transaction_bills_model.dart';
import '../../../models/utilities/bill_details_model.dart';
import '../../../models/utilities/biller_info_model.dart';
import '../../../models/utilities/circle_code_model.dart';
import '../../../models/utilities/mobile_operator_detail_model.dart';
import '../../../models/utilities/mobile_plan_model.dart';
import '../../../models/utilities/operator_model.dart';
import '../../../models/utilities/recent_transaction_model.dart';
import '../../../models/utilities/service_type_model.dart';
import '../../../models/utilities/transactionById_model.dart';
import '../../../models/utilities/credit_card_model.dart';

UtilityApis utilityApis = UtilityApis();

class UtilityApis {
  String getTenantId() {
    String tenantId = "";
    String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
    dynamic currentUserJson = jsonDecode(currentUserStr);
    UserModel currentUser = UserModel.fromJson(currentUserJson);
    for (int i = 0; i < currentUser.tenants.length; i++) {
      tenantId = currentUser.tenants[i].tenantId;
    }
    return "67c6a9351d03b16efe894b12";
  }

  Future getServiceTypes() async {
    final userId = box.read(PrefsKey
        .tenantId); // Assuming box is some storage or preferences utility
    try {
      Response result = await ApiService.get(
          "/tenant/${getTenantId()}/serviceTypes",
          isUtilityRequest: true);
      print("utility service types ${result.data}");
      if (result.statusCode == 200) {
        return result.data ?? [];
      } else {
        return {};
      }
    } catch (e) {
      print("Error fetching service types: $e");
      return [];
    }
  }

  Future<List<OperatorData>> getOperator({required String serviceType}) async {
    try {
      Response result = await ApiService.get(
          "/tenant/${getTenantId()}/operators?",
          queryParameters: {"serviceType": serviceType},
          isUtilityRequest: true);
      if (result.statusCode == 200) {
        List<dynamic> list = result.data;
        List<dynamic> operatorList = [];
        for (var item in list) {
          if (item["data"] != null && item["data"] is List) {
            operatorList.addAll(item["data"]);
          }
        }
        return operatorList.map((e) => OperatorData.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Error fetching service types: $e");
      return [];
    }
  }

  Future<List<DynamicField>> getBillerInfo(
      {required Map<String, dynamic> data}) async {
    Response response = await ApiService.post(
        "/tenant/${getTenantId()}/billerInfo",
        isUtilityRequest: true,
        data: data);

    if (response.statusCode == 200) {
      print("biller info response${response.data}");
      try {
        List<DynamicField> dynamicFields = (response.data['Request'] as List)
            .map((e) => DynamicField.fromJson(e))
            .toList();
        return dynamicFields;
      } catch (e) {
        print("Error parsing response: $e");
        return [];
      }
    } else {
      print("Error - Status Code: ${response.statusCode}");
      return [];
    }
  }
  BillDetailsModel? lastFetchedBillDetailsModel;
  Future<BillDetailData> getBillDetails(
      {required Map<String, dynamic> data}) async {
    print("Request data: $data");

    Response response = await ApiService.post(
      "/tenant/${getTenantId()}/billFetch",
      isUtilityRequest: true,
      data: data,
    );

    print("Raw response: $response");
    print("Response data: ${response.data}");
    print("Response status code: ${response.statusCode}");

    if (response.statusCode == 200) {
      try {
        BillDetailsModel dataModel = BillDetailsModel.fromJson(response.data);
        lastFetchedBillDetailsModel = dataModel;
        print("Parsed BillDetailsModel: $dataModel");

        
        if (dataModel.statuscode?.toUpperCase() == "ERR" || 
           dataModel.statuscode == null || 
           dataModel.statuscode!.trim().isEmpty || 
          (dataModel.status?.toLowerCase().contains("error") == true || 
          dataModel.status?.toLowerCase().contains("Mandatory Input Parameter") == true ||
           dataModel.status?.toLowerCase().contains("server busy") == true)){
          print("Statuscode is ERR, returning hardcoded BillDetailData");

          return BillDetailData(
            dueAmount: "",
            dueDate: null,
            customerName: "",
            billNumber: "",
            billDate: null,
            billPeriod: "",
          );
        }

        BillDetailData billDetailData = dataModel.data ?? BillDetailData();
        print("Extracted BillDetailData: $billDetailData");

        return billDetailData;
      } catch (e) {
        print("Error parsing response: $e");
        return BillDetailData();
      }
    } else {
      print("Error - Status Code: ${response.statusCode}");
      return BillDetailData();
    }
  }
   Future<List<Map<String, dynamic>>> newServiceTypes(String tenantId) async {
     try {
       Response result = await ApiService.get(
         "/tenant/$tenantId/serviceTypes",
         isUtilityRequest: true,
       ); 
  
       if (result.statusCode == 200 && result.data != null) {
         final data = result.data;
         if (data['rows'] != null && data['rows'] is List) {
           return List<Map<String, dynamic>>.from(data['rows']);
         }
       }
       return []; 
     } catch (e) {
       return [];
     }
   }

  Future<MobileOperatorDetail> getMobileOperator(
      {required String mobileNo}) async {
    try {
      Response result = await ApiService.get(
          "/tenant/${getTenantId()}/operator/${mobileNo}",
          isUtilityRequest: true);
      if (result.statusCode == 200) {
        MobileOperatorDetail data = MobileOperatorDetail.fromJson(result.data);
        return data;
      } else {
        return MobileOperatorDetail();
      }
    } catch (e) {
      print("Error fetching service types: $e");
      return MobileOperatorDetail();
    }
  }

  Future<List<PlanDescription>> getMobilePlans(
      {required String mobileNo,
      required String operator,
      required String circle,
      required String dataType}) async {
    try {
      Response result =
          await ApiService.get("/tenant/${getTenantId()}/planFetch?",
              queryParameters: {
                "operatorCode": operator,
                "circleCode": circle,
                "mobileNumber": mobileNo,
                "data": dataType
              },
              isUtilityRequest: true);
      print("Harsh$result");
      if (result.statusCode == 200) {
        MobilePlanModel planData = MobilePlanModel.fromJson(result.data);
        List<PlanDescription> list = planData.planDescription ?? [];
        return list;
      } else {
        return [];
      }
    } catch (e) {
      print("Error fetching service types: $e");
      return [];
    }
  }

  Future<List<RecentTransactionData>> getRecentTransactions(
      {required String serviceType, String? operatorCode}) async {
    try {
      String tenantId = getTenantId();
      Response result = await ApiService.get(
        "/tenant/${getTenantId()}/transaction/recents/$serviceType",
        isUtilityRequest: true,
      );

      if (result.statusCode == 200) {
        List<dynamic> dataList = result.data;    
        final parsedList = dataList.map((e) {
          return RecentTransactionData.fromJson(e);
        }).toList();
        return parsedList;
      } else {
        return [];
      }
    } catch (e) {
      print("Error fetching recent transactions: $e");
      return [];
    }
  }
  Future<TransactionByID?> getTransactionByID({required String id}) async {
    try {
      String tenantId = getTenantId();
      final String url = "/tenant/$tenantId/transaction/$id";
      Response result = await ApiService.get(
        url,
        isUtilityRequest: true,
      );
      if (result.statusCode == 200) {
        return TransactionByID.fromJson(result.data);
      } else {
        print("Failed to fetch all transactions. Status: ${result.statusCode}");
        return null;
      }
    } catch (e) {
      print("Error fetching all transactions: $e");
      return null;
    }
  }

 Future<AllTransactionsResponse?> getAllTransactions({
  required String status,
  required String serviceType,
  required String userId,
}) async {
  try {
    String tenantId = getTenantId();
    final Uri uri = Uri(
      path: '/tenant/$tenantId/transaction',
      queryParameters: {
        if (status.isNotEmpty) 'filter[status]': status,
        if (serviceType.isNotEmpty) 'filter[serviceType]': serviceType,
        'filter[userId]': userId,
      },
    );
    final String url = uri.toString();

    Response result = await ApiService.get(
      url,
      isUtilityRequest: true,
    );
       // print("Utility API - All Transactions Response: ${result.data}");
       // print("This is user id $userId");
    if (result.statusCode == 200) {
      return AllTransactionsResponse.fromJson(result.data);
    } else {
      // print("Failed to fetch all transactions. Status: ${result.statusCode}");
      return null;
    }
  } catch (e) {
    // print("Error fetching all transactions: $e");
    return null;
  }
}

  Future<RechargeResponse?> _performActualRecharge({
    required String transactionEntryId,
    required String razorpayRecordId,
    required Map<String, dynamic> transactionPayload,
    required BuildContext context,
  }) async {
    try {
      final String tenantId = getTenantId();
      final String url = "/tenant/$tenantId/mobileRecharge";
      
      final requestBody = {
        "data": {
          "razorpayRecordId": razorpayRecordId,
          "transactionEntryId": transactionEntryId,
          "transactionPayload": transactionPayload,
        }
      };

      // print("Performing actual recharge with body: ${jsonEncode(requestBody)}");
      
      Response result = await ApiService.post(
        url,
        data: requestBody,
        isUtilityRequest: true,
      );

      // print("Actual recharge response: $result");

      if (result.statusCode == 200) {
        commonWidgets.showCustomToast(
          context,
          message: "Recharge Successful!",
          icon: Icon(Icons.check_circle, color: colors.white),
          iconBackgroundColor: Colors.green,
          backgroundColor: const Color(0xFFECFFEA),
          duration: const Duration(seconds: 4),
        );
        return RechargeResponse.fromJson(result.data);
      } else {
        // print("Failed to complete recharge. Status: ${result.statusCode}");
        commonWidgets.showCustomToast(
          context,
          message: "Recharge failed. Please contact support.",
          icon: Icon(Icons.error_outline, color: colors.white),
          iconBackgroundColor: Colors.red,
          backgroundColor: colors.utilityToastColor,
          duration: const Duration(seconds: 4),
        );
        return null;
      }
    } catch (e) {
      // print("Actual recharge error: $e");
      commonWidgets.showCustomToast(
        context,
        message: "Recharge failed. Please try again.",
        icon: Icon(Icons.error_outline, color: colors.white),
        iconBackgroundColor: Colors.red,
        backgroundColor: colors.utilityToastColor,
        duration: const Duration(seconds: 4),
      );
      return null;
    }
  }

  Future<RechargeResponse?> rechargeMobile({
    required String operatorCode,
    required String circleCode,
    required String key,
    required PlanDescription rechargePlan,
    required String rechargeMode,
    required RechargeUserInfo rechargeFor,
    required BuildContext context,
  }) async {
    try {
      final String tenantId = getTenantId();
      final String url = "/tenant/$tenantId/mobile-transaction-record";
      String currentUserStr = box.read(PrefsKey.currentUser);
      dynamic currentUserJson = jsonDecode(currentUserStr);
      UserModel currentUser = UserModel.fromJson(currentUserJson);

      final body = {
        "operatorCode": operatorCode.toString(),
        "serviceType": "prepaidMobile",
        "rechargeFor": {
          "mobileNo": (rechargeFor.mobileNo ?? "").toString(),
          "name": (rechargeFor.name ?? "").toString(),
        },
        "circleCode": circleCode.toString(),
        "key": key.toString(),
        "rechargeMode": rechargeMode.toString(),
        "rechargePlan": {
          "id": rechargePlan.id.toString(),
          "operator_id": (rechargePlan.operatorId ?? "").toString(),
          "circle_id": (rechargePlan.circleId ?? "").toString(),
          "recharge_amount": (rechargePlan.rechargeAmount ?? "").toString(),
          "recharge_talktime": (rechargePlan.rechargeTalktime ?? "").toString(),
          "recharge_validity": (rechargePlan.rechargeValidity ?? "").toString(),
          "recharge_short_desc":
              (rechargePlan.rechargeShortDesc ?? "").toString(),
          "recharge_long_desc":
              (rechargePlan.rechargeLongDesc ?? "").toString(),
          "recharge_type": rechargePlan.rechargeType.toString().split('.').last,
        }
      };
      final body2 = {
        "amount": (rechargePlan.rechargeAmount ?? "").toString(),
        "currency": "INR",
        "transactionPayload": body,
      };

      // print("Request Body: $body2");
      // print('PERFORM RECHARGE API DATA: ' + jsonEncode({"data": body2}));
      Response result = await ApiService.post(
        url,
        data: {"data": body2},
        isUtilityRequest: true,
      );
      // print("Response: $result");
      // print("Final API Body: ${jsonEncode({"data": body2})}");
      // print("Final API URL: $url");

      if (result.statusCode == 200 && result.data != null) {
        final responseData = result.data;
        final transactionEntryId = responseData['transactionEntryId'];
        final razorpayRecordId = responseData['paymentResponse']?['_id'];
        final transactionPayload = responseData['paymentResponse']?['transactionPayload'];
        
        if (transactionEntryId != null && razorpayRecordId != null && transactionPayload != null) {
          Razorpay razorpay = Razorpay();
          
          int amountInPaise;
          try {
            double amountInRupees = double.parse((rechargePlan.rechargeAmount ?? "0").toString());
            amountInPaise = (amountInRupees * 100).round();
          } catch (e) {
            print("Error parsing recharge amount: $e");
            amountInPaise = 0;
          }
          
          var options = {
            'key': 'rzp_test_UMB4Ak6GcRHTmQ',
            'amount': amountInPaise,
            'name': (rechargeFor.name).toString(),
            'description': 'Mobile Recharge',
            'retry': {'enabled': true, 'max_count': 1},
            'send_sms_hash': true,
            'prefill': {
              'contact': currentUser.phoneNumber.toString(),
              'email': currentUser.email.toString()
            },
            'external': {
              'wallets': ['paytm']
            }
          };

          razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse response) {
            handlePaymentErrorResponse(response, context);
          });
          
          razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse response) {
            handlePaymentSuccessResponse(response, context);
            _performActualRecharge(
              transactionEntryId: transactionEntryId,
              razorpayRecordId: razorpayRecordId,
              transactionPayload: transactionPayload,
              context: context,
            );
          });
          
          razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, handleExternalWalletSelected);
          razorpay.open(options);
          
          return null;
        } else {
          print("Missing required data in response");
          return null;
        }
      } else {
        print("Failed to create payment order. Status: ${result.statusCode}");
        return null;
      }
    } catch (e) {
      print("Recharge error: $e");
      return null;
    }
  }

  void handlePaymentErrorResponse(PaymentFailureResponse response, BuildContext context) {
    commonWidgets.showCustomToast(
      context,
      message: "Payment Failed",
      icon: Icon(Icons.error_outline, color: colors.white),
      iconBackgroundColor: Colors.red,
      backgroundColor: colors.utilityToastColor,
      duration: const Duration(seconds: 4),
    );
    // Get.back();
    // print("Payment Failed" +
    //     "Code: ${response.code}\nDescription: ${response.message}\nMetadata:${response.error.toString()}");
  }

  void handlePaymentSuccessResponse(PaymentSuccessResponse response, BuildContext context) {
    commonWidgets.showCustomToast(
      context,
      message: "Payment Successful",
      icon: Icon(Icons.check_circle, color: colors.white),
      iconBackgroundColor: Colors.green,
      backgroundColor: const Color(0xFFECFFEA),
      duration: const Duration(seconds: 4),
    );
    // print("Payment Successful" + "Payment ID: ${response.paymentId}");
  }

  void handleExternalWalletSelected(ExternalWalletResponse response) {
    print("External Wallet Selected" + "${response.walletName}");
  }

  Future<List<Circle>> getCircles() async {
    try {
      String tenantId = getTenantId();
      final String url = "/tenant/$tenantId/circles";

      Response result = await ApiService.get(
        url,
        isUtilityRequest: true,
      );

      if (result.statusCode == 200) {
        final Map<String, dynamic> jsonData = result.data;
        if (jsonData['Status'] == "1") {
          final List data = jsonData['data'] as List;
          return data.map((circle) => Circle.fromJson(circle)).toList();
        } else {
          print("Failed to load circles: ${jsonData['SuccessMessage']}");
          return [];
        }
      } else {
        print("Failed to fetch circles. Status: ${result.statusCode}");
        return [];
      }
    } catch (e) {
      print("Error fetching circles: $e");
      return [];
    }
  }

Future<List<BillerData>> getBillers({required String serviceType, String? userId}) async {
  try {
    String tenantId = getTenantId();
    Map<String, dynamic> queryParams = {};
    if (userId != null && userId.isNotEmpty) {
      queryParams['filter[userId]'] = userId;
    }
    Response result = await ApiService.get(
      "/tenant/$tenantId/billers",
      isUtilityRequest: true,
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );

    if (result.statusCode == 200) {
      List<dynamic> rows = result.data['rows'];
      return rows
          .where((e) => e['serviceType'] == serviceType)
          .map((e) => BillerData.fromJson(e))
          .toList();
    } else {
      return [];
    }
  } catch (e) {
    // print("Error fetching billers: $e");
    return [];
  }
}

Future<Response> postCreditCardBillData({
  required Map<String, dynamic> data,
}) async {
  try {
    Response response = await ApiService.post(
      "/tenant/${getTenantId()}/billers",
      isUtilityRequest: true,
      data: data,
    );
    return response;
  } catch (e) {
    rethrow;
  }
}

Future<bool> deleteBiller({required String billerId}) async {
  try {
    String tenantId = getTenantId();
    final url = "/tenant/$tenantId/billers/$billerId";
    int maxRetries = 3;
    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {     
        Response response = await ApiService.delete(
          url,
          isUtilityRequest: true,
        );
        if (response.statusCode == 200 || response.statusCode == 204) {
      // print("Biller deleted successfully: $billerId");
          return true;
        } else {
      // print("Failed to delete biller. Status: ${response.statusCode}");
          return false;
        }
      } catch (e) {
        // print("API: Delete attempt $attempt failed: $e");       
        if (attempt == maxRetries) {
          throw e;
        }
        await Future.delayed(Duration(seconds: attempt * 2));
      }
    }  
    return false;
  } catch (e) {
    // print("API: Error deleting biller after all retries: $e");
    return false;
  }
}
  Future<bool> makePayment(
      {required Map<String, dynamic> data,
      required String name,
      required String amount,
      required BuildContext context}) async {
    try {
      final String tenantId = getTenantId();
      final String url = "/tenant/$tenantId/bill-transaction-record";
      String currentUserStr = box.read(PrefsKey.currentUser);
      dynamic currentUserJson = jsonDecode(currentUserStr);
      UserModel currentUser = UserModel.fromJson(currentUserJson);
      
      // print("Bill Payment Request Body: $data");
      Response result = await ApiService.post(
        url,
        data: data,
        isUtilityRequest: true,
      );

      // print("Bill Payment Response: ${result.data}");

      if (result.statusCode == 200 && result.data != null) {
        final responseData = result.data;
        final transactionEntryId = responseData['transactionEntryId'];
        final razorpayRecordId = responseData['paymentResponse']?['_id'];
        final transactionPayload = responseData['paymentResponse']?['transactionPayload'];
        
        if (transactionEntryId != null && razorpayRecordId != null && transactionPayload != null) {
          Razorpay razorpay = Razorpay();
          
          int amountInPaise;
          try {
            double amountInRupees = double.parse(amount.toString());
            amountInPaise = (amountInRupees * 100).round();
          } catch (e) {
            print("Error parsing amount: $e");
            amountInPaise = 0;
          }
          
          var options = {
            'key': 'rzp_test_zpODIsuA8SjOzL',
            'amount': amountInPaise,
            'name': name,
            'description': 'Bill Payment',
            'retry': {'enabled': true, 'max_count': 1},
            'send_sms_hash': true,
            'prefill': {
              'contact': currentUser.phoneNumber.toString(),
              'email': currentUser.email.toString()
            },
            'external': {
              'wallets': ['paytm']
            }
          };

          razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse response) {
            handlePaymentErrorResponse(response, context);
          });
          
          razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse response) {
            handlePaymentSuccessResponse(response, context);
            _performActualBillPayment(
              transactionEntryId: transactionEntryId,
              razorpayRecordId: razorpayRecordId,
              transactionPayload: transactionPayload,
              context: context,
            );
          });
          
          razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, handleExternalWalletSelected);
          razorpay.open(options);
          
          return true;
        } else {
          // print("Missing required data in bill payment response");
          return false;
        }
      } else {
        // print("Failed to create bill payment order. Status: ${result.statusCode}");
        return false;
      }
    } catch (e) {
      // print("Bill payment error: $e");
      return false;
    }
  }

Future<bool> _performActualBillPayment({
  required String transactionEntryId,
  required String razorpayRecordId,
  required Map<String, dynamic> transactionPayload,
  required BuildContext context,
}) async {
  try {
    final String tenantId = getTenantId();
    final String url = "/tenant/$tenantId/billPayment";
    
    final requestBody = {
      "data": {
        "transactionEntryId": transactionEntryId,
        "razorpayRecordId": razorpayRecordId,
        "transactionPayload": transactionPayload,
      }
    };

    // print("Performing actual bill payment with body: ${jsonEncode(requestBody)}");
    
    Response result = await ApiService.post(
      url,
      data: requestBody,
      isUtilityRequest: true,
    );

    // print("Actual bill payment response: $result");

    if (result.statusCode == 200) {
      commonWidgets.showCustomToast(
        context,
        message: "Bill Payment Successful!",
        icon: Icon(Icons.check_circle, color: colors.white),
        iconBackgroundColor: Colors.green,
        backgroundColor: const Color(0xFFECFFEA),
        duration: const Duration(seconds: 4),
      );
      return true;
    } else {
      // print("Failed to complete bill payment. Status: ${result.statusCode}");
      commonWidgets.showCustomToast(
        context,
        message: "Bill payment failed. Please contact support.",
        icon: Icon(Icons.error_outline, color: colors.white),
        iconBackgroundColor: Colors.red,
        backgroundColor: colors.utilityToastColor,
        duration: const Duration(seconds: 4),
      );
      return false;
    }
  } catch (e) {
    // print("Actual bill payment error: $e");
    commonWidgets.showCustomToast(
      context,
      message: "Bill payment failed. Please try again.",
      icon: Icon(Icons.error_outline, color: colors.white),
      iconBackgroundColor: Colors.red,
      backgroundColor: colors.utilityToastColor,
      duration: const Duration(seconds: 4),
    );
    return false;
  }
}
}