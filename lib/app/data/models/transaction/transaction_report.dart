// To parse this JSON data, do
//
//     final transactionReportModel = transactionReportModelFromJson(jsonString);

import 'dart:convert';

List<TransactionReportModel> transactionReportModelFromJson(String str) => List<TransactionReportModel>.from(json.decode(str).map((x) => TransactionReportModel.fromJson(x)));

String transactionReportModelToJson(List<TransactionReportModel> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class TransactionReportModel {
  DateTime date;
  List<TransactionData> transactions;

  TransactionReportModel({
    required this.date,
    required this.transactions,
  });

  factory TransactionReportModel.fromJson(Map<String, dynamic> json) => TransactionReportModel(
    date: DateTime.parse(json["date"]),
    transactions: List<TransactionData>.from(json["transactions"].map((x) => TransactionData.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "date": "${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}",
    "transactions": List<dynamic>.from(transactions.map((x) => x.toJson())),
  };
}

class TransactionData {
  String? id;
  bool isCredit;
  String reference;
  String paymentMethod;
  String remark;
  String description;
  String productId;
  String productName;
  String sku;
  String payerId;
  String payerName;
  String payeeId;
  String payeeName;
  dynamic onBehalfOfId;
  String onBehalfOfName;
  String additionalData;
  DateTime transactionDate;
  DateTime createdAt;
  DateTime updatedAt;
  String transactionTypeIdentifier;
  String tenantId;
  String createdById;
  String updatedById;
  String currency;
  TransactionTypeDetail transactionTypeDetail;
  CurrencyDetail currencyDetail;
  dynamic virtualValue;
  int amount;
  dynamic baseTransaction;
  String partnerLevelTypeIdentifier;
  Metadata metadata;

  TransactionData({
    required this.id,
    required this.isCredit,
    required this.reference,
    required this.paymentMethod,
    required this.remark,
    required this.description,
    required this.productId,
    required this.productName,
    required this.sku,
    required this.payerId,
    required this.payerName,
    required this.payeeId,
    required this.payeeName,
    required this.onBehalfOfId,
    required this.onBehalfOfName,
    required this.additionalData,
    required this.transactionDate,
    required this.createdAt,
    required this.updatedAt,
    required this.transactionTypeIdentifier,
    required this.tenantId,
    required this.createdById,
    required this.updatedById,
    required this.currency,
    required this.transactionTypeDetail,
    required this.currencyDetail,
    required this.virtualValue,
    required this.amount,
    required this.baseTransaction,
    required this.partnerLevelTypeIdentifier,
    required this.metadata,
  });

  factory TransactionData.fromJson(Map<String, dynamic> json) => TransactionData(
    id: json["id"],
    isCredit: json["isCredit"],
    reference: json["reference"],
    paymentMethod: json["paymentMethod"],
    remark: json["remark"],
    description: json["description"],
    productId: json["productId"],
    productName: json["productName"],
    sku: json["sku"],
    payerId: json["payerId"],
    payerName: json["payerName"],
    payeeId: json["payeeId"],
    payeeName: json["payeeName"],
    onBehalfOfId: json["onBehalfOfId"],
    onBehalfOfName: json["onBehalfOfName"],
    additionalData: json["additionalData"],
    transactionDate: DateTime.parse(json["transactionDate"]),
    createdAt: DateTime.parse(json["createdAt"]),
    updatedAt: DateTime.parse(json["updatedAt"]),
    transactionTypeIdentifier: json["transactionTypeIdentifier"],
    tenantId: json["tenantId"],
    createdById: json["createdById"],
    updatedById: json["updatedById"],
    currency: json["currency"],
    transactionTypeDetail: TransactionTypeDetail.fromJson(json["transactionTypeDetail"]),
    currencyDetail: CurrencyDetail.fromJson(json["currencyDetail"]),
    virtualValue: json["virtualValue"],
    amount: json["amount"],
    baseTransaction: json["baseTransaction"],
    partnerLevelTypeIdentifier: json["partnerLevelTypeIdentifier"],
    metadata: Metadata.fromJson(json["metadata"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "isCredit": isCredit,
    "reference": reference,
    "paymentMethod": paymentMethod,
    "remark": remark,
    "description": description,
    "productId": productId,
    "productName": productName,
    "sku": sku,
    "payerId": payerId,
    "payerName": payerName,
    "payeeId": payeeId,
    "payeeName": payeeName,
    "onBehalfOfId": onBehalfOfId,
    "onBehalfOfName": onBehalfOfName,
    "additionalData": additionalData,
    "transactionDate": transactionDate.toIso8601String(),
    "createdAt": createdAt.toIso8601String(),
    "updatedAt": updatedAt.toIso8601String(),
    "transactionTypeIdentifier": transactionTypeIdentifier,
    "tenantId": tenantId,
    "createdById": createdById,
    "updatedById": updatedById,
    "currency": currency,
    "transactionTypeDetail": transactionTypeDetail.toJson(),
    "currencyDetail": currencyDetail.toJson(),
    "virtualValue": virtualValue,
    "amount": amount,
    "baseTransaction": baseTransaction,
    "partnerLevelTypeIdentifier": partnerLevelTypeIdentifier,
    "metadata": metadata.toJson(),
  };
}

class CurrencyDetail {
  String id;
  String name;
  bool isActive;
  dynamic importHash;
  DateTime createdAt;
  DateTime updatedAt;
  dynamic deletedAt;
  String tenantId;
  String createdById;
  String updatedById;
  String iso;
  dynamic denomination;
  dynamic denominator;
  dynamic denominationSeparator;
  dynamic virtualValueConversion;
  dynamic stepAmount;
  dynamic stepVirtualValue;

  CurrencyDetail({
    required this.id,
    required this.name,
    required this.isActive,
    required this.importHash,
    required this.createdAt,
    required this.updatedAt,
    required this.deletedAt,
    required this.tenantId,
    required this.createdById,
    required this.updatedById,
    required this.iso,
    required this.denomination,
    required this.denominator,
    required this.denominationSeparator,
    required this.virtualValueConversion,
    required this.stepAmount,
    required this.stepVirtualValue,
  });

  factory CurrencyDetail.fromJson(Map<String, dynamic> json) => CurrencyDetail(
    id: json["id"],
    name: json["name"],
    isActive: json["isActive"],
    importHash: json["importHash"],
    createdAt: DateTime.parse(json["createdAt"]),
    updatedAt: DateTime.parse(json["updatedAt"]),
    deletedAt: json["deletedAt"],
    tenantId: json["tenantId"],
    createdById: json["createdById"],
    updatedById: json["updatedById"],
    iso: json["iso"],
    denomination: json["denomination"],
    denominator: json["denominator"],
    denominationSeparator: json["denominationSeparator"],
    virtualValueConversion: json["virtualValueConversion"],
    stepAmount: json["stepAmount"],
    stepVirtualValue: json["stepVirtualValue"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "isActive": isActive,
    "importHash": importHash,
    "createdAt": createdAt.toIso8601String(),
    "updatedAt": updatedAt.toIso8601String(),
    "deletedAt": deletedAt,
    "tenantId": tenantId,
    "createdById": createdById,
    "updatedById": updatedById,
    "iso": iso,
    "denomination": denomination,
    "denominator": denominator,
    "denominationSeparator": denominationSeparator,
    "virtualValueConversion": virtualValueConversion,
    "stepAmount": stepAmount,
    "stepVirtualValue": stepVirtualValue,
  };
}

class Metadata {
  String image;

  Metadata({
    required this.image,
  });

  factory Metadata.fromJson(Map<String, dynamic> json) => Metadata(
    image: json["image"],
  );

  Map<String, dynamic> toJson() => {
    "image": image,
  };
}

class TransactionTypeDetail {
  String id;
  String identifier;
  String name;
  dynamic importHash;
  DateTime createdAt;
  DateTime updatedAt;
  dynamic deletedAt;
  String tenantId;
  String createdById;
  String updatedById;
  bool isActive;
  dynamic category;
  List<String> identifierAlias;
  String partnerId;

  TransactionTypeDetail({
    required this.id,
    required this.identifier,
    required this.name,
    required this.importHash,
    required this.createdAt,
    required this.updatedAt,
    required this.deletedAt,
    required this.tenantId,
    required this.createdById,
    required this.updatedById,
    required this.isActive,
    required this.category,
    required this.identifierAlias,
    required this.partnerId,
  });

  factory TransactionTypeDetail.fromJson(Map<String, dynamic> json) => TransactionTypeDetail(
    id: json["id"],
    identifier: json["identifier"],
    name: json["name"],
    importHash: json["importHash"],
    createdAt: DateTime.parse(json["createdAt"]),
    updatedAt: DateTime.parse(json["updatedAt"]),
    deletedAt: json["deletedAt"],
    tenantId: json["tenantId"],
    createdById: json["createdById"],
    updatedById: json["updatedById"],
    isActive: json["isActive"],
    category: json["category"],
    identifierAlias: List<String>.from(json["identifierAlias"].map((x) => x)),
    partnerId: json["partnerId"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "identifier": identifier,
    "name": name,
    "importHash": importHash,
    "createdAt": createdAt.toIso8601String(),
    "updatedAt": updatedAt.toIso8601String(),
    "deletedAt": deletedAt,
    "tenantId": tenantId,
    "createdById": createdById,
    "updatedById": updatedById,
    "isActive": isActive,
    "category": category,
    "identifierAlias": List<dynamic>.from(identifierAlias.map((x) => x)),
    "partnerId": partnerId,
  };
}
