// To parse this JSON data, do
//
//     final notesModel = notesModelFromJson(jsonString);

import 'dart:convert';

NotesModel notesModelFromJson(String str) =>
    NotesModel.fromJson(json.decode(str));

String notesModelToJson(NotesModel data) => json.encode(data.toJson());

class NotesModel {
  List<NotesRow> rows;
  int count;

  NotesModel({
    required this.rows,
    required this.count,
  });

  factory NotesModel.fromJson(Map<String, dynamic> json) => NotesModel(
        rows:
            List<NotesRow>.from(json["rows"].map((x) => NotesRow.fromJson(x))),
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "rows": List<dynamic>.from(rows.map((x) => x.toJson())),
        "count": count,
      };
}

class NotesRow {
  String id;
  String title;
  String note;
  DateTime date;
  String tenant;
  String createdBy;
  String updatedBy;
  DateTime createdAt;
  DateTime updatedAt;
  int v;
  String rowId;

  NotesRow({
    required this.id,
    required this.title,
    required this.note,
    required this.date,
    required this.tenant,
    required this.createdBy,
    required this.updatedBy,
    required this.createdAt,
    required this.updatedAt,
    required this.v,
    required this.rowId,
  });

  factory NotesRow.fromJson(Map<String, dynamic> json) => NotesRow(
        id: json["_id"],
        title: json["title"] ?? "",
        note: json["note"] ?? "",
        date: DateTime.parse(json["date"]),
        tenant: json["tenant"],
        createdBy: json["createdBy"],
        updatedBy: json["updatedBy"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        rowId: json["id"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "title": title,
        "note": note,
        "date": date.toIso8601String(),
        "tenant": tenant,
        "createdBy": createdBy,
        "updatedBy": updatedBy,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "__v": v,
        "id": rowId,
      };
}
