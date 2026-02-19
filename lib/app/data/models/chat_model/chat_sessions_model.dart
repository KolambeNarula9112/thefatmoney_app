import 'chatBot_message_model.dart';

class ChatSessionsListModel {
  List<ChatSessions>? rows;
  int? count;

  ChatSessionsListModel({
    this.rows,
    this.count,
  });

  factory ChatSessionsListModel.fromJson(Map<String, dynamic> json) =>
      ChatSessionsListModel(
        rows: json["rows"] == null
            ? []
            : List<ChatSessions>.from(
                json["rows"]!.map((x) => ChatSessions.fromJson(x))),
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "rows": rows == null
            ? []
            : List<dynamic>.from(rows!.map((x) => x.toJson())),
        "count": count,
      };
}

class ChatSessions {
  String? id;
  String? tenantId;
  String? userId;
  String? title;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  String? rowId;
  final List<ResponseMetadata>? responseMetadata;

  ChatSessions(
      {this.id,
      this.tenantId,
      this.userId,
      this.title,
      this.createdAt,
      this.updatedAt,
      this.v,
      this.rowId,
      this.responseMetadata});

  factory ChatSessions.fromJson(Map<String, dynamic> json) => ChatSessions(
        id: json["_id"],
        tenantId: json["tenantId"],
        userId: json["userId"],
        title: json["title"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        rowId: json["id"],
        responseMetadata: json["responseMetadata"] == null
            ? []
            : List<ResponseMetadata>.from(json["responseMetadata"]!
                .map((x) => ResponseMetadata.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "tenantId": tenantId,
        "userId": userId,
        "title": title,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "id": rowId,
        "responseMetadata": responseMetadata == null
            ? []
            : List<dynamic>.from(responseMetadata!.map((x) => x.toJson())),
      };
}
