// To parse this JSON data, do
//
//     final subscriptionPlanModel = subscriptionPlanModelFromJson(jsonString);

import 'dart:convert';

SubscriptionPlanModel subscriptionPlanModelFromJson(String str) =>
    SubscriptionPlanModel.fromJson(json.decode(str));

String subscriptionPlanModelToJson(SubscriptionPlanModel data) =>
    json.encode(data.toJson());

class SubscriptionPlanModel {
  List<SubscriptionPlanRow>? rows;
  int? count;

  SubscriptionPlanModel({
    this.rows,
    this.count,
  });

  factory SubscriptionPlanModel.fromJson(Map<String, dynamic> json) =>
      SubscriptionPlanModel(
        rows: json["rows"] == null
            ? []
            : List<SubscriptionPlanRow>.from(
                json["rows"]!.map((x) => SubscriptionPlanRow.fromJson(x))),
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "rows": rows == null
            ? []
            : List<dynamic>.from(rows!.map((x) => x.toJson())),
        "count": count,
      };
}

class SubscriptionPlanRow {
  bool? isActive;
  bool? isMostPopular;
  String? id;
  String? name;
  String? description;
  List<Icon>? icon;
  List<Price>? prices;
  List<Feature>? features;
  String? identifier;
  String? tenant;
  String? createdBy;
  String? updatedBy;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  String? rowId;

  SubscriptionPlanRow({
    this.isActive,
    this.isMostPopular,
    this.id,
    this.name,
    this.description,
    this.icon,
    this.prices,
    this.features,
    this.identifier,
    this.tenant,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.rowId,
  });

  factory SubscriptionPlanRow.fromJson(Map<String, dynamic> json) =>
      SubscriptionPlanRow(
        isActive: json["isActive"],
        isMostPopular: json["isMostPopular"],
        id: json["_id"],
        name: json["name"],
        description: json["description"],
        icon: json["icon"] == null
            ? []
            : List<Icon>.from(json["icon"]!.map((x) => Icon.fromJson(x))),
        prices: json["prices"] == null
            ? []
            : List<Price>.from(json["prices"]!.map((x) => Price.fromJson(x))),
        features: json["features"] == null
            ? []
            : List<Feature>.from(
                json["features"]!.map((x) => Feature.fromJson(x))),
        identifier: json["identifier"],
        tenant: json["tenant"],
        createdBy: json["createdBy"],
        updatedBy: json["updatedBy"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        rowId: json["id"],
      );

  Map<String, dynamic> toJson() => {
        "isActive": isActive,
        "isMostPopular": isMostPopular,
        "_id": id,
        "name": name,
        "description": description,
        "icon": icon == null
            ? []
            : List<dynamic>.from(icon!.map((x) => x.toJson())),
        "prices": prices == null
            ? []
            : List<dynamic>.from(prices!.map((x) => x.toJson())),
        "features": features == null
            ? []
            : List<dynamic>.from(features!.map((x) => x.toJson())),
        "identifier": identifier,
        "tenant": tenant,
        "createdBy": createdBy,
        "updatedBy": updatedBy,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "id": rowId,
      };
}

class Feature {
  String? id;
  String? key;
  String? value;

  Feature({
    this.id,
    this.key,
    this.value,
  });

  factory Feature.fromJson(Map<String, dynamic> json) => Feature(
        id: json["_id"],
        key: json["key"],
        value: json["value"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "key": key,
        "value": value,
      };
}

class Icon {
  String? id;
  String? name;
  int? sizeInBytes;
  String? publicUrl;
  String? privateUrl;
  DateTime? updatedAt;
  DateTime? createdAt;
  String? iconId;

  Icon({
    this.id,
    this.name,
    this.sizeInBytes,
    this.publicUrl,
    this.privateUrl,
    this.updatedAt,
    this.createdAt,
    this.iconId,
  });

  factory Icon.fromJson(Map<String, dynamic> json) => Icon(
        id: json["_id"],
        name: json["name"],
        sizeInBytes: json["sizeInBytes"],
        publicUrl: json["publicUrl"],
        privateUrl: json["privateUrl"],
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        iconId: json["id"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
        "sizeInBytes": sizeInBytes,
        "publicUrl": publicUrl,
        "privateUrl": privateUrl,
        "updatedAt": updatedAt?.toIso8601String(),
        "createdAt": createdAt?.toIso8601String(),
        "id": iconId,
      };
}

class Price {
  num? discountPercent;
  String? planId;
  num? amount;
  num? finalAmount;
  String? billingCycle;

  Price({
    this.discountPercent,
    this.planId,
    this.amount,
    this.finalAmount,
    this.billingCycle,
  });

  factory Price.fromJson(Map<String, dynamic> json) => Price(
        discountPercent: json["discountPercent"],
        planId: json["planId"],
        amount: json["amount"],
        finalAmount: json["finalAmount"],
        billingCycle: json["billingCycle"],
      );

  Map<String, dynamic> toJson() => {
        "discountPercent": discountPercent,
        "planId": planId,
        "amount": amount,
        "finalAmount": finalAmount,
        "billingCycle": billingCycle,
      };
}
