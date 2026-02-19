class RecentTransactionData {
  final String id;
  final String reqTransactionId;
  final String userId;
  final String serviceType;
  final dynamic requestObj; 
  final ResponseObj responseObj;
  final String status;
  final String tenant;
  final bool isDeletedByUser;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int v;
  final String? resTransactionId;

  RecentTransactionData({
    required this.id,
    required this.reqTransactionId,
    required this.userId,
    required this.serviceType,
    required this.requestObj,
    required this.responseObj,
    required this.status,
    required this.tenant,
    required this.isDeletedByUser,
    required this.createdAt,
    required this.updatedAt,
    required this.v,
    this.resTransactionId,
  });

  factory RecentTransactionData.fromJson(Map<String, dynamic> json) {
  String serviceType = json['serviceType']?.toString() ?? '';
  final requestObjJson = json['requestObj'] ?? json['transactionPayload'];
  dynamic parsedRequestObj;
  
  if (serviceType.toLowerCase().contains('prepaid') || serviceType.toLowerCase().contains('mobile')) {
    parsedRequestObj = requestObjJson;
  } else {
    parsedRequestObj = requestObjJson ?? {};
  }
  ResponseObj? responseObj;
  if (json['responseObj'] != null) {
    responseObj = ResponseObj.fromJson(json['responseObj']);
  } else {
    responseObj = ResponseObj(
      apiTransId: '',
      status: json['status']?.toString() ?? '',
      errorMessage: '',
      operatorRef: '',
      transactionDate: '',
    );
  }

  return RecentTransactionData(
    id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
    reqTransactionId: json['reqTransactionId']?.toString() ?? '',
    userId: json['userId']?.toString() ?? '',
    serviceType: serviceType,
    requestObj: parsedRequestObj,
    responseObj: responseObj,
    status: json['status']?.toString() ?? '',
    tenant: json['tenant']?.toString() ?? '',
    isDeletedByUser: json['isDeletedByUser'] ?? false,
    createdAt: DateTime.parse(json['createdAt']),
    updatedAt: DateTime.parse(json['updatedAt']),
    v: json['__v'] is int ? json['__v'] : int.tryParse(json['__v']?.toString() ?? '0') ?? 0,
    resTransactionId: json['resTransactionId']?.toString() ?? '',
  );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reqTransactionId': reqTransactionId,
      'userId': userId,
      'serviceType': serviceType,
      'requestObj': requestObj is RequestObj ? requestObj.toJson() : requestObj,
      'responseObj': responseObj.toJson(),
      'status': status,
      'tenant': tenant,
      'isDeletedByUser': isDeletedByUser,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      '__v': v,
      'resTransactionId': resTransactionId,
    };
  }
}

class RequestObj {
  final RechargeFor rechargeFor;
  final String operatorCode;
  final String circleCode;
  final RechargePlan rechargePlan;
  final String rechargeMode;

  RequestObj({
    required this.rechargeFor,
    required this.operatorCode,
    required this.circleCode,
    required this.rechargePlan,
    required this.rechargeMode,
  });

  factory RequestObj.fromJson(Map<String, dynamic> json) {
  return RequestObj(
    rechargeFor: RechargeFor.fromJson(json['rechargeFor']),
    operatorCode: json['operatorCode']?.toString() ?? '',
    circleCode: json['circleCode']?.toString() ?? '', 
    rechargePlan: RechargePlan.fromJson(json['rechargePlan']),
    rechargeMode: json['rechargeMode']?.toString() ?? '',
  );
  }

  Map<String, dynamic> toJson() {
    return {
      'rechargeFor': rechargeFor.toJson(),
      'operatorCode': operatorCode,
      'circleCode': circleCode,
      'rechargePlan': rechargePlan.toJson(),
      'rechargeMode': rechargeMode,
    };
  }
}

class RechargeFor {
  final String name;
  final String mobileNo;

  RechargeFor({required this.name, required this.mobileNo});

  factory RechargeFor.fromJson(Map<String, dynamic> json) {
    return RechargeFor(
      name: json['name'] ?? '',
      mobileNo: json['mobileNo']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'mobileNo': mobileNo,
    };
  }
}

class RechargePlan {
  final String id;
  final String operatorId;
  final String circleId;
  final String rechargeAmount;
  final String rechargeTalktime;
  final String rechargeValidity;
  final String rechargeShortDesc;
  final String rechargeLongDesc;
  final String rechargeType;

  RechargePlan({
    required this.id,
    required this.operatorId,
    required this.circleId,
    required this.rechargeAmount,
    required this.rechargeTalktime,
    required this.rechargeValidity,
    required this.rechargeShortDesc,
    required this.rechargeLongDesc,
    required this.rechargeType,
  });

  factory RechargePlan.fromJson(Map<String, dynamic> json) {
    return RechargePlan(
      id: json['id']?.toString() ?? '',
      operatorId: json['operator_id']?.toString() ?? '',
      circleId: json['circle_id']?.toString() ?? '',
      rechargeAmount: json['recharge_amount']?.toString() ?? '',
      rechargeTalktime: json['recharge_talktime']?.toString() ?? '',
      rechargeValidity: json['recharge_validity'] ?? '',
      rechargeShortDesc: json['recharge_short_desc'] ?? '',
      rechargeLongDesc: json['recharge_long_desc'] ?? '',
      rechargeType: json['recharge_type'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'operator_id': operatorId,
      'circle_id': circleId,
      'recharge_amount': rechargeAmount,
      'recharge_talktime': rechargeTalktime,
      'recharge_validity': rechargeValidity,
      'recharge_short_desc': rechargeShortDesc,
      'recharge_long_desc': rechargeLongDesc,
      'recharge_type': rechargeType,
    };
  }
}

class ResponseObj {
  final String apiTransId;
  final String status;
  final String errorMessage;
  final String operatorRef;
  final String transactionDate;

  ResponseObj({
    required this.apiTransId,
    required this.status,
    required this.errorMessage,
    required this.operatorRef,
    required this.transactionDate,
  });

  factory ResponseObj.fromJson(Map<String, dynamic> json) {
    return ResponseObj(
      apiTransId: json['ApiTransID'],
      status: json['Status'],
      errorMessage: json['ErrorMessage'],
      operatorRef: json['OperatorRef'],
      transactionDate: json['TransactionDate'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ApiTransID': apiTransId,
      'Status': status,
      'ErrorMessage': errorMessage,
      'OperatorRef': operatorRef,
      'TransactionDate': transactionDate,
    };
  }
}
