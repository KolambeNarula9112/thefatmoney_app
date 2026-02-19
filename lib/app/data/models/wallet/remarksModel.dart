// To parse this JSON data, do
//
//     final remarksModel = remarksModelFromJson(jsonString);

import 'dart:convert';

RemarksModel remarksModelFromJson(String str) => RemarksModel.fromJson(json.decode(str));

String remarksModelToJson(RemarksModel data) => json.encode(data.toJson());

class RemarksModel {
  int offset;
  int limit;
  int count;
  List<RemarksRow> rows;

  RemarksModel({
    required this.offset,
    required this.limit,
    required this.count,
    required this.rows,
  });

  factory RemarksModel.fromJson(Map<String, dynamic> json) => RemarksModel(
    offset: json["offset"],
    limit: json["limit"],
    count: json["count"],
    rows: List<RemarksRow>.from(json["rows"].map((x) => RemarksRow.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "offset": offset,
    "limit": limit,
    "count": count,
    "rows": List<dynamic>.from(rows.map((x) => x.toJson())),
  };
}

class RemarksRow {
  String remark;
  String? createdAt;

  RemarksRow({
    required this.remark,
    this.createdAt,
  });

  factory RemarksRow.fromJson(Map<String, dynamic> json) => RemarksRow(
    remark: json["remark"],
    createdAt: json["createdAt"],
  );

  Map<String, dynamic> toJson() => {
    "remark": remark,
    "createdAt": createdAt,
  };
}


