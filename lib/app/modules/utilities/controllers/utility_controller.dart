import 'dart:convert';

import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

import '../../../data/models/utilities/all_transaction_bills_model.dart';
import '../../../data/models/utilities/bill_details_model.dart';
import '../../../data/models/utilities/biller_info_model.dart';
import '../../../data/models/utilities/circle_code_model.dart';
import '../../../data/models/utilities/credit_card_model.dart';
import '../../../data/models/utilities/mobile_operator_detail_model.dart';
import '../../../data/models/utilities/mobile_plan_model.dart';
import '../../../data/models/utilities/operator_model.dart';
import '../../../data/models/utilities/recent_transaction_model.dart';
import '../../../data/models/utilities/transactionById_model.dart';
import '../../../data/network/api_repo/utility_api_repo/utility_api.dart';
import '../../../utils/storage/prefs_key.dart';

class UtilityController extends GetxController {
  RxList<OperatorData> operators = <OperatorData>[].obs;
  RxList<DynamicField> billerInfoFeilds = <DynamicField>[].obs;
  Rx<BillDetailData> billData = BillDetailData().obs;
  Rx<MobileOperatorDetail> mobileOperatorData = MobileOperatorDetail().obs;
  RxList<PlanDescription> planDescription = <PlanDescription>[].obs;
  RxList<OperatorData> filteredOperators = <OperatorData>[].obs;
  RxList<RecentTransactionData> recentTransactions =
      <RecentTransactionData>[].obs;
  RxList<Circle> circles = <Circle>[].obs;
  var ParticularTransaction = <TransactionByID>[].obs;
  var allTransactions = <TransactionData>[].obs;
  var showPlusButton = false.obs;
  RxString servicetype = "".obs;
  RxBool isLoadingOperators = false.obs;
  RxBool isLoadingTransactions = false.obs;
  Rxn<BillDetailsModel> billDetailsModel = Rxn<BillDetailsModel>();
  RxList<dynamic> utilityServiceTypes = <dynamic>[].obs;
  final RxMap<String, String> serviceTypeMap = <String, String>{}.obs;
  final RxList<Map<String, dynamic>> quickAcess = <Map<String, dynamic>>[].obs;
  var billers = <BillerData>[].obs;
  var isLoadingBillers = false.obs;

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  String? getCurrentUserId() {
    try {
      String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
      if (currentUserStr.isNotEmpty) {
        dynamic currentUserJson = jsonDecode(currentUserStr);
        return currentUserJson['_id'];
      }
    } catch (e) {}
    return null;
  }

  void clearUtilityData() {
    operators.clear();
    filteredOperators.clear();
    recentTransactions.clear();
    billerInfoFeilds.clear();
    billData.value = BillDetailData();
    planDescription.clear();
    servicetype.value = "";
    isLoadingOperators.value = false;
    isLoadingTransactions.value = false;
  }

  void updateText(String text) {
    showPlusButton.value =
        text.length == 10 && RegExp(r'^\d{10}$').hasMatch(text);
  }

  getUtilityServiceType({bool force = false}) async {
    if (serviceTypeMap.isNotEmpty && !force) {
      return;
    }

    await FlutterContacts.requestPermission(readonly: true);

    final result = await utilityApis.getServiceTypes();
    if (result != null && result['serviceTypes'] != null) {
      serviceTypeMap.value = Map<String, String>.from(result['serviceTypes']);
      quickAcess.value = serviceTypeMap.entries.map((entry) {
        final key = entry.key;
        final name = entry.value;

        return {
          "serviceType": key,
          "name": name,
          "iconUrl": getIconUrlFor(key),
        };
      }).toList();
    }
  }

  getOperators({String? serviceType, bool force = false}) async {
    if (filteredOperators.isNotEmpty && !force) {
      return;
    }

    final result =
        await utilityApis.getOperator(serviceType: serviceType ?? "");
    if (result != null) {
      filteredOperators.value = result;
      operators
        ..clear()
        ..addAll(result);
      operators.refresh();
      update();
    }
  }

  void filterOperators(String query) {
    if (query.isEmpty) {
      filteredOperators.value = operators;
    } else {
      filteredOperators.value = operators
          .where((op) => (op.operatorName ?? '')
              .toLowerCase()
              .contains(query.toLowerCase()))
          .toList();
    }
  }

  getBillerInfo({required String operatorCode}) async {
    final result =
        await utilityApis.getBillerInfo(data: {"operatorCode": operatorCode});
    billerInfoFeilds.clear();
    billerInfoFeilds.addAll(result);
    billerInfoFeilds.refresh();
    update();
  }

  Future<BillDetailData> getBillDetail(
      {required Map<String, dynamic> data}) async {
    // print("Calling getBillDetails with data: $data");

    try {
      final result = await utilityApis.getBillDetails(data: data);
      billDetailsModel.value = utilityApis.lastFetchedBillDetailsModel;
      // print("Received result from getBillDetails: $result");
      billData.value = result;
      // print("Updated billData.value");

      billData.refresh();
      // print("Called billData.refresh()");

      update();
      // print("Called update()");
      final statusCode =
          billDetailsModel.value?.statuscode?.toUpperCase() ?? "";
      final statusMessage = billDetailsModel.value?.status?.toLowerCase() ?? "";

      if (statusCode.isEmpty ||
          statusCode == "ERR" ||
          statusMessage.contains("server busy") ||
          statusMessage.contains("try again") ||
          statusMessage.contains("error")) {
        throw Exception(
            billDetailsModel.value?.status ?? "Unknown error occurred.");
      }

      return result;
    } catch (e) {
      print("Error in getBillDetail: $e");
      billDetailsModel.value = null;
      rethrow;
    }
  }

  Future<void> getBillers({required String serviceType, String? userId}) async {
    isLoadingBillers(true);
    try {
      final effectiveUserId = userId ?? getCurrentUserId();
      final result = await utilityApis.getBillers(
          serviceType: serviceType, userId: effectiveUserId);
      billers.clear();
      billers.addAll(result);
      billers.refresh();
      update();
    } catch (e) {
      print("Error fetching billers: $e");
    } finally {
      isLoadingBillers(false);
    }
  }

  Future<void> newServiceTypes({bool force = false}) async {
    if (utilityServiceTypes.isNotEmpty && !force) {
      return;
    }

    isLoadingOperators.value = true;
    try {
      String tenantId = box.read(PrefsKey.tenantId);
      final result = await utilityApis.newServiceTypes(tenantId);
      if (result != null) {
        utilityServiceTypes
          ..clear()
          ..addAll(result);
      }
    } catch (e) {
    } finally {
      isLoadingOperators.value = false;
    }
  }

  String getIconUrlFor(String serviceType) {
    String normalized(String input) => input.toLowerCase().replaceAll('_', '');

    final match = utilityServiceTypes.firstWhere(
      (item) => normalized(item['serviceName']) == normalized(serviceType),
      orElse: () => <String, dynamic>{},
    );

    return match != null &&
            match['avatars'] != null &&
            match['avatars'].isNotEmpty &&
            match['avatars'][0]['publicUrl'] != null
        ? match['avatars'][0]['publicUrl']
        : '';
  }

  Future<MobileOperatorDetail> getMobileOperatorDetail(
      {required String mobileNo}) async {
    final result = await utilityApis.getMobileOperator(mobileNo: mobileNo);
    mobileOperatorData.value = result;
    mobileOperatorData.refresh();
    update();
    return result;
  }

  Future<List<PlanDescription>> getMobilePlanDetail(
      {required String mobileNo,
      required String operator,
      required String circle,
      required String dataType}) async {
    final result = await utilityApis.getMobilePlans(
        mobileNo: mobileNo,
        operator: operator,
        circle: circle,
        dataType: dataType);

    planDescription.clear();
    planDescription.addAll(result);
    planDescription.refresh();
    update();
    return result;
  }

  Future<void> getRecentTransactions({
    required String serviceType,
    String? operatorCode,
  }) async {
    isLoadingTransactions.value = true;
    try {
      final result = await utilityApis.getRecentTransactions(
        serviceType: serviceType,
        operatorCode: operatorCode,
      );
      recentTransactions.clear();
      recentTransactions.addAll(result);
    } catch (e) {
    } finally {
      isLoadingTransactions.value = false;
      update();
    }
  }

  Future<TransactionByID?> getTransactionByID({required String id}) async {
    try {
      final response = await utilityApis.getTransactionByID(id: id);

      if (response != null) {
        return TransactionByID(
            createdAt: response.createdAt,
            id: response.id,
            circleCode: response.circleCode,
            remark: response.remark,
            reqTransactionId: response.reqTransactionId,
            requestObj: response.requestObj,
            responseObj: response.responseObj,
            billerInfoResponse: response.billerInfoResponse,
            serviceType: response.serviceType,
            status: response.status,
            userId: response.userId);
      } else {
        print("No transactions found.");
      }
    } catch (e) {
      print("Error getting all transactions: $e");
    }
  }

  Future<void> getAllTransactions({
    required String status,
    required String serviceType,
    required String userId,
  }) async {
    isLoadingTransactions(true);
    try {
      final response = await utilityApis.getAllTransactions(
        status: status,
        serviceType: serviceType,
        userId: userId,
      );

      if (response != null) {
        allTransactions.clear();
        allTransactions.addAll(response.rows);
        allTransactions.refresh();
        update();
        print("Fetched all transactions: ${response.count}");
      } else {
        print("No transactions found.");
      }
    } catch (e) {
      print("Error getting all transactions: $e");
    } finally {
      isLoadingTransactions(false);
    }
  }

  Future<bool> performRecharge({
    required String operatorCode,
    required String circleCode,
    required String key,
    required String rechargeMode,
    required PlanDescription rechargePlan,
    required RechargeUserInfo rechargeFor,
    required context,
  }) async {
    try {
      final response = await utilityApis.rechargeMobile(
        operatorCode: operatorCode,
        circleCode: circleCode,
        key: key,
        rechargeMode: rechargeMode,
        rechargePlan: rechargePlan,
        rechargeFor: rechargeFor,
        context: context,
      );

      if (response != null) {
        print("Recharge Status: ${response.status}");
        return response.status == "SUCCESS";
      } else {
        return false;
      }
    } catch (e) {
      print("Recharge failed: $e");
      return false;
    }
  }

  Future<void> getCircles() async {
    try {
      final result = await utilityApis.getCircles();
      circles.clear();
      circles.addAll(result);
      circles.refresh();
      update();
      print('Fetched circles: ${result.length}');
    } catch (e) {
      print('Error fetching circles: $e');
    }
  }

  Future<void> postCreditCardBill({
    required String operatorCode,
    required String creditCardNumber,
    required String mobileNumber,
    Map<String, dynamic>? billFetchReq,
    Map<String, dynamic>? billFetchRes,
  }) async {
    final data = {
      "data": {
        "operatorCode": operatorCode,
        "serviceType": "creditCard",
        "metaData": {
          "creditCardNumber": creditCardNumber,
          "mobileNumber": mobileNumber,
        }
      }
    };
    // print("Sending credit card metadata: ${jsonEncode(data)}");
    try {
      await utilityApis.postCreditCardBillData(data: data);
    } catch (e) {
      // print("Error in postCreditCardBillData: $e");
      throw e;
    }
  }

  Future<void> postCreditCardBillFull({
    required String operatorCode,
    required String creditCardNumber,
    required String mobileNumber,
    required Map<String, dynamic> billFetchReq,
    required Map<String, dynamic> billFetchRes,
  }) async {
    final data = {
      "data": {
        "operatorCode": operatorCode,
        "serviceType": "creditCard",
        "metaData": {
          "creditCardNumber": creditCardNumber,
          "mobileNumber": mobileNumber,
        },
        "billFetchReq": billFetchReq,
        "billFetchRes": billFetchRes,
      }
    };

    //  print("Posting bill details: ${jsonEncode(data)}");
    try {
      await utilityApis.postCreditCardBillData(data: data); //
    } catch (e) {
      // print("Error in postCreditCardBillFromDetails: $e");
      throw e;
    }
  }

  Future<void> AddBillers({
    required String operatorCode,
    required String serviceType,
    required Map<String, dynamic> billFetchReq,
    required Map<String, dynamic> billFetchRes,
  }) async {
    final data = {
      "data": {
        "operatorCode": operatorCode,
        "serviceType": serviceType,
        "billFetchReq": billFetchReq,
        "billFetchRes": billFetchRes,
      }
    };
    //  print("Posting bill details: ${jsonEncode(data)}");
    try {
      await utilityApis.postCreditCardBillData(data: data);
      // print("Posting bill details: ${jsonEncode(data)}");
    } catch (e) {
      // print("Error in postCreditCardBillFromDetails: $e");
      throw e;
    }
  }

  Future<void> payUtilityBills(
      {required Map<String, dynamic> data,
      required String name,
      required String amount,
      required context}) async {
    try {
      final result =
          await utilityApis.makePayment(data: data, name: name, amount: amount, context: context);
    } catch (e) {
      // print('Error fetching circles: $e');
    }
  }

  Future<bool> deleteBiller({required String billerId}) async {
    try {
      final result = await utilityApis.deleteBiller(billerId: billerId);

      if (result) {
        billers.removeWhere((biller) => biller.id == billerId);
        billers.refresh();
        update();
      }

      return result;
    } catch (e) {
      // print("Error in deleteBiller controller: $e");
      return false;
    }
  }
  String getAmountFromTransaction(TransactionByID? tx) {
    if (tx == null) return "0";
    final serviceType = tx.serviceType ?? "";

    if (serviceType.toLowerCase().contains('prepaid') ||
        serviceType.toLowerCase().contains('mobile')) {
      final req = tx.requestObj;
      if (req is PrepaidMobileRequest) {
        return req.rechargePlan.rechargeAmount.toString();
      } else if (req is Map<String, dynamic>) {
        try {
          final parsedReq = PrepaidMobileRequest.fromJson(req);
          return parsedReq.rechargePlan.rechargeAmount.toString();
        } catch (_) {
          return "0";
        }
      }
    } else {
      final req = tx.requestObj;
      if (req is OtherServiceRequest) {
        return req.amount.toString();
      } else if (req is Map<String, dynamic>) {
        return req['amount']?.toString() ?? "0";
      }
    }
    return "0";
  }
}
