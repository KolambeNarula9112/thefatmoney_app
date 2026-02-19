import 'recent_transaction_model.dart';

class TransactionByID {
  final String id;
  final String reqTransactionId;
  final String userId;
  final String serviceType;
  final dynamic requestObj;
  final ResponseObj responseObj;
  final BillerInfoResponse? billerInfoResponse;
  final String? circleCode;
  final String? operatorCode;
  final String status;
  final String remark;
  final DateTime createdAt;

  TransactionByID({
    required this.id,
    required this.reqTransactionId,
    required this.userId,
    required this.serviceType,
    required this.requestObj,
    required this.responseObj,
    this.billerInfoResponse,
    this.circleCode,
    required this.status,
    this.operatorCode,
    required this.remark,
    required this.createdAt,
  });

  factory TransactionByID.fromJson(Map<String, dynamic> json) {
    String type = json['serviceType'] ?? '';
    dynamic requestObjJson = json['requestObj'] ?? {};
    dynamic transactionPayload = json['transactionPayload'] ?? {};
    bool isPending = (json['status']?.toString().toUpperCase() == 'PENDING');
    bool isPrepaid = type.toLowerCase().contains('prepaid') || type.toLowerCase().contains('mobile');
    dynamic requestObjParsed;
    if (isPending && (requestObjJson == null || requestObjJson.isEmpty)) {
      if (isPrepaid) {
        requestObjParsed = PrepaidMobileRequest(
          rechargeFor: RechargeFor(
            name: transactionPayload['rechargeFor']?['name'] ?? '',
            mobileNo: transactionPayload['rechargeFor']?['mobileNo'] ?? '',
          ),
          operatorCode: transactionPayload['operatorCode'] ?? '',
          circleCode: transactionPayload['circleCode']?.toString() ?? '',
          rechargePlan: RechargePlan(
            id: transactionPayload['rechargePlan']?['id'] ?? '',
            operatorId: transactionPayload['rechargePlan']?['operator_id'] ?? '',
            circleId: transactionPayload['rechargePlan']?['circle_id'] ?? '',
            rechargeAmount: transactionPayload['rechargePlan']?['recharge_amount'] ?? '',
            rechargeTalktime: transactionPayload['rechargePlan']?['recharge_talktime'] ?? '',
            rechargeValidity: transactionPayload['rechargePlan']?['recharge_validity'] ?? '',
            rechargeShortDesc: transactionPayload['rechargePlan']?['recharge_short_desc'] ?? '',
            rechargeLongDesc: transactionPayload['rechargePlan']?['recharge_long_desc'] ?? '',
            rechargeType: transactionPayload['rechargePlan']?['recharge_type'] ?? '',
          ),
          rechargeMode: transactionPayload['rechargeMode']?.toString() ?? '',
        );
      } else {
        requestObjParsed = OtherServiceRequest(
          operatorCode: transactionPayload['operatorCode'] ?? '',
          consumerNumber: transactionPayload['consumerNumber'] ?? '',
          amount: transactionPayload['amount'] ?? 0,
          otherValues: (transactionPayload['otherValues'] as List?)?.map((e) => e.toString()).toList(),
        );
      }
    } else {
      requestObjParsed = isPrepaid
          ? PrepaidMobileRequest.fromJson(requestObjJson)
          : OtherServiceRequest.fromJson(requestObjJson);
    }
    return TransactionByID(
      id: json['_id'] ?? json['id'] ?? '',
      reqTransactionId: json['reqTransactionId'] ?? '',
      userId: json['userId'] ?? '',
      circleCode: json['circleCode'] ?? '',
      operatorCode: json['operatorCode'] ?? '',
      serviceType: type,
      requestObj: requestObjParsed,
      responseObj: ResponseObj.fromJson(json['responseObj'] ?? {}),
      billerInfoResponse: json['billerInfoResponse'] != null
          ? BillerInfoResponse.fromJson(json['billerInfoResponse'])
          : null,
      status: json['status'] ?? '',
      remark: json['remark'] ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}

class PrepaidMobileRequest {
  final RechargeFor rechargeFor;
  final String operatorCode;
  final String circleCode;
  final RechargePlan rechargePlan;
  final String rechargeMode;

  PrepaidMobileRequest({
    required this.rechargeFor,
    required this.operatorCode,
    required this.circleCode,
    required this.rechargePlan,
    required this.rechargeMode,
  });

  factory PrepaidMobileRequest.fromJson(Map<String, dynamic> json) {
    return PrepaidMobileRequest(
      rechargeFor: RechargeFor.fromJson(json['rechargeFor'] ?? {}),
      operatorCode: json['operatorCode'] ?? '',
      circleCode: json['circleCode']?.toString() ?? '',
      rechargePlan: RechargePlan.fromJson(json['rechargePlan'] ?? {}),
      rechargeMode: json['rechargeMode']?.toString() ?? '',
    );
  }
}
class OtherServiceRequest {
  final String operatorCode;
  final String consumerNumber;
  final num amount;
  final List<String>? otherValues; 

  OtherServiceRequest({
    required this.operatorCode,
    required this.consumerNumber,
    required this.amount,
    this.otherValues,
  });

  factory OtherServiceRequest.fromJson(Map<String, dynamic> json) {
    return OtherServiceRequest(
      operatorCode: json['operatorCode'] ?? '',
      consumerNumber: json['consumerNumber'] ?? '',
      amount: json['amount'] ?? 0,
      otherValues: (json['otherValues'] as List?)?.map((e) => e.toString()).toList(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'operatorCode': operatorCode,
      'consumerNumber': consumerNumber,
      'amount': amount,
      if (otherValues != null) 'otherValues': otherValues,
    };
  }
}
class ResponseObj {
  final String apiTransID;
  final String status;
  final String errorMessage;
  final String operatorRef;
  final String transactionDate;

  ResponseObj({
    required this.apiTransID,
    required this.status,
    required this.errorMessage,
    required this.operatorRef,
    required this.transactionDate,
  });

  factory ResponseObj.fromJson(Map<String, dynamic> json) {
    return ResponseObj(
      apiTransID: json['ApiTransID'] ?? json['apiTransID'] ?? '',
      status: json['Status'] ?? json['status'] ?? '',
      errorMessage: json['ErrorMessage'] ?? json['errorMessage'] ?? '',
      operatorRef: json['OperatorRef'] ?? json['operatorRef'] ?? '',
      transactionDate: json['TransactionDate'] ?? json['transactionDate'] ?? '',
    );
  }
}

class BillerInfoItem {
  final String key;
  final String value;
  final String isOptional;

  BillerInfoItem({
    required this.key,
    required this.value,
    required this.isOptional,
  });

  factory BillerInfoItem.fromJson(Map<String, dynamic> json) {
    return BillerInfoItem(
      key: json['Key'] ?? '',
      value: json['Value'] ?? '',
      isOptional: json['isOptional']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Key': key,
      'Value': value,
      'isOptional': isOptional,
    };
  }
}

class BillerInfoResponse {
  final List<BillerInfoItem> request;

  BillerInfoResponse({required this.request});

  factory BillerInfoResponse.fromJson(Map<String, dynamic> json) {
    var list = json['Request'] as List? ?? [];
    return BillerInfoResponse(
      request: list.map((item) => BillerInfoItem.fromJson(item)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Request': request.map((item) => item.toJson()).toList(),
    };
  }
}
