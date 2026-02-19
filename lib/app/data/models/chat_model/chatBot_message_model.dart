class ChatBotMessageModel {
  bool? success;
  int? count;
  List<MessageData>? rows;

  ChatBotMessageModel({
    this.success,
    this.count,
    this.rows,
  });

  factory ChatBotMessageModel.fromJson(Map<String, dynamic> json) =>
      ChatBotMessageModel(
        success: json["success"],
        count: json["count"],
        rows: json["rows"] == null
            ? []
            : List<MessageData>.from(
                json["rows"]!.map((x) => MessageData.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "count": count,
        "rows": rows == null
            ? []
            : List<dynamic>.from(rows!.map((x) => x.toJson())),
      };
}

class MessageData {
  String? id;
  String? tenantId;
  String? eventUri;
  String? userId;
  Data? data;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  Feedback? feedback;
  String? rowId;

  MessageData({
    this.id,
    this.tenantId,
    this.eventUri,
    this.userId,
    this.data,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.feedback,
    this.rowId,
  });

  factory MessageData.fromJson(Map<String, dynamic> json) => MessageData(
        id: json["_id"],
        tenantId: json["tenantId"],
        eventUri: json["eventUri"],
        userId: json["userId"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        feedback: json["feedback"] == null
            ? null
            : Feedback.fromJson(json["feedback"]),
        rowId: json["id"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "tenantId": tenantId,
        "eventUri": eventUri,
        "userId": userId,
        "data": data?.toJson(),
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "feedback": feedback?.toJson(),
        "id": rowId,
      };
}

class Data {
  Request? request;
  String? response;
  List<ResponseMetadata>? responseMetadata;

  Data({
    this.request,
    this.response,
    this.responseMetadata,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        request:
            json["request"] == null ? null : Request.fromJson(json["request"]),
        response: json["response"],
        responseMetadata: json["responseMetadata"] == null
            ? []
            : List<ResponseMetadata>.from(json["responseMetadata"]!
                .map((x) => ResponseMetadata.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "request": request?.toJson(),
        "response": response,
        "responseMetaData": responseMetadata == null
            ? []
            : List<dynamic>.from(responseMetadata!.map((x) => x.toJson())),
      };
}

class Request {
  String? model;
  String? type;
  String? source;
  String? tone;
  String? goal;
  String? persona;
  String? language;
  String? onBehalfOf;
  String? command;

  Request({
    this.model,
    this.type,
    this.source,
    this.tone,
    this.goal,
    this.persona,
    this.language,
    this.onBehalfOf,
    this.command,
  });

  factory Request.fromJson(Map<String, dynamic> json) => Request(
        model: json["model"],
        type: json["type"],
        source: json["source"],
        tone: json["tone"],
        goal: json["goal"],
        persona: json["persona"],
        language: json["language"],
        onBehalfOf: json["onBehalfOf"],
        command: json["command"],
      );

  Map<String, dynamic> toJson() => {
        "model": model,
        "type": type,
        "source": source,
        "tone": tone,
        "goal": goal,
        "persona": persona,
        "language": language,
        "onBehalfOf": onBehalfOf,
        "command": command,
      };
}

class Feedback {
  String? type;

  Feedback({
    this.type,
  });

  factory Feedback.fromJson(Map<String, dynamic> json) => Feedback(
        type: json["type"],
      );

  Map<String, dynamic> toJson() => {
        "type": type,
      };
}

class ResponseMetadata {
  String? type;
  String? url;
  String? text;
  String? link;
  String? deeplink;
  String? displayText;

  ResponseMetadata(
      {this.type,
      this.url,
      this.text,
      this.link,
      this.deeplink,
      this.displayText});

  ResponseMetadata.fromJson(Map<String, dynamic> json) {
    type = json['type'];
    url = json['url'];
    text = json['text'];
    link = json['link'];
    deeplink = json['deeplink'];
    displayText = json['displayText'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['type'] = type;
    data['url'] = url;
    data['text'] = text;
    data['link'] = link;
    data['deeplink'] = deeplink;
    data['displayText'] = displayText;
    return data;
  }
}
