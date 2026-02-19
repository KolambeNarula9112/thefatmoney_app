// To parse this JSON data, do
//
//     final suspenseEntriesModel = suspenseEntriesModelFromJson(jsonString);

import 'dart:convert';

SuspenseEntriesModel suspenseEntriesModelFromJson(String str) =>
    SuspenseEntriesModel.fromJson(json.decode(str));

String suspenseEntriesModelToJson(SuspenseEntriesModel data) =>
    json.encode(data.toJson());

class SuspenseEntriesModel {
  List<SuspenseData> rows;
  int count;

  SuspenseEntriesModel({
    required this.rows,
    required this.count,
  });

  factory SuspenseEntriesModel.fromJson(Map<String, dynamic> json) =>
      SuspenseEntriesModel(
        rows: List<SuspenseData>.from(
            json["rows"].map((x) => SuspenseData.fromJson(x))),
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "rows": List<dynamic>.from(rows.map((x) => x.toJson())),
        "count": count,
      };
}

class SuspenseData {
  String id;
  String? mode;
  double? amount;
  String? message;
  Metadata? metadata;
  String? tenant;
  String? createdBy;
  String? updatedBy;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  SuspenseData({
    required this.id,
    this.mode,
    this.amount,
    this.message,
    this.metadata,
    this.tenant,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory SuspenseData.fromJson(Map<String, dynamic> json) => SuspenseData(
        id: json["_id"],
        mode: json["mode"].toString(),
        amount: double.parse((json["amount"] ?? "0.0").toString()),
        message: json["message"].toString(),
        metadata: json["metadata"] != null
            ? Metadata.fromJson(json["metadata"])
            : null,
        tenant: json["tenant"].toString(),
        createdBy: json["createdBy"].toString(),
        updatedBy: json["updatedBy"].toString(),
        createdAt: json["createdAt"] != null
            ? DateTime.parse(json["createdAt"])
            : DateTime.now(),
        updatedAt: json["updatedAt"] != null
            ? DateTime.parse(json["updatedAt"])
            : DateTime.now(),
        v: json["__v"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "mode": mode,
        "amount": amount,
        "message": message,
        "metadata": metadata?.toJson(),
        "tenant": tenant,
        "createdBy": createdBy,
        "updatedBy": updatedBy,
        "createdAt": createdAt != null
            ? createdAt!.toIso8601String()
            : DateTime.now().toIso8601String(),
        "updatedAt": updatedAt != null
            ? updatedAt!.toIso8601String()
            : DateTime.now().toIso8601String(),
        "__v": v,
      };
}

class Metadata {
  DateTime? date;

  Metadata({
    this.date,
  });

  factory Metadata.fromJson(Map<String, dynamic> json) => Metadata(
        date: json["date"] != null
            ? DateTime.parse(json["date"])
            : DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        "date": date != null
            ? date!.toIso8601String()
            : DateTime.now().toIso8601String(),
      };
}
