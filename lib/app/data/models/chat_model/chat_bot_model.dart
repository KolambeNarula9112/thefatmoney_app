class ChatBotResponseModel {
  final List<Row>? rows;
  final int? count;

  ChatBotResponseModel({
    this.rows,
    this.count,
  });

  factory ChatBotResponseModel.fromJson(Map<String, dynamic> json) =>
      ChatBotResponseModel(
        rows: json["rows"] == null
            ? []
            : List<Row>.from(json["rows"]!.map((x) => Row.fromJson(x))),
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "rows": rows == null
            ? []
            : List<dynamic>.from(rows!.map((x) => x.toJson())),
        "count": count,
      };
}

class Row {
  final String? from;
  final String? command;
  final String? content;

  Row({
    this.from,
    this.command,
    this.content,
  });

  factory Row.fromJson(Map<String, dynamic> json) => Row(
        from: json["_id"],
        command: json["command"],
        content: json["content"],
        // status: json["status"],
        // messageFrom: json["messageFrom"],
        // chatType: chatTypeValues.map[json["chatType"]]!,
        // reminderFor: json["reminderFor"] == null
        //     ? []
        //     : List<dynamic>.from(json["reminderFor"]!.map((x) => x)),
        // messageInfo: json["messageInfo"] == null
        //     ? null
        //     : MessageInfo.fromJson(json["messageInfo"]),
        // reviewedBy: json["reviewedBy"],
        // isCompleted: json["isCompleted"],
        // providerLogs: json["providerLogs"] == null
        //     ? []
        //     : List<ProviderLog>.from(
        //         json["providerLogs"]!.map((x) => ProviderLog.fromJson(x))),
        // errorLogs: json["errorLogs"] == null
        //     ? []
        //     : List<String>.from(json["errorLogs"]!.map((x) => x)),
        // isReadBySupport: json["isReadBySupport"],
        // isRecurring: json["isRecurring"],
        // tenant: tenantValues.map[json["tenant"]]!,
        // createdBy: json["createdBy"],
        // updatedBy: json["updatedBy"],
        // attachment: json["attachment"] == null
        //     ? []
        //     : List<dynamic>.from(json["attachment"]!.map((x) => x)),
        // createdAt: json["createdAt"] == null
        //     ? null
        //     : DateTime.parse(json["createdAt"]),
        // updatedAt: json["updatedAt"] == null
        //     ? null
        //     : DateTime.parse(json["updatedAt"]),
        // v: json["__v"],
        // responseId: json["responseId"],
        // sentAt: json["sentAt"] == null ? null : DateTime.parse(json["sentAt"]),
        // responseStatus: json["responseStatus"],
        // rowId: json["id"],
        // template: json["template"],
      );

  Map<String, dynamic> toJson() => {
        "from": from,
        "command": command,
        "content": content,
        // "leadId": leadId,
        // "status": status,
        // "messageFrom": messageFrom,
        // "chatType": chatTypeValues.reverse[chatType],
        // "reminderFor": reminderFor == null
        //     ? []
        //     : List<dynamic>.from(reminderFor!.map((x) => x)),
        // "messageInfo": messageInfo?.toJson(),
        // "reviewedBy": reviewedBy,
        // "isCompleted": isCompleted,
        // "providerLogs": providerLogs == null
        //     ? []
        //     : List<dynamic>.from(providerLogs!.map((x) => x.toJson())),
        // "errorLogs": errorLogs == null
        //     ? []
        //     : List<dynamic>.from(errorLogs!.map((x) => x)),
        // "isReadBySupport": isReadBySupport,
        // "isRecurring": isRecurring,
        // "tenant": tenantValues.reverse[tenant],
        // "createdBy": createdBy,
        // "updatedBy": updatedBy,
        // "attachment": attachment == null
        //     ? []
        //     : List<dynamic>.from(attachment!.map((x) => x)),
        // "createdAt": createdAt?.toIso8601String(),
        // "updatedAt": updatedAt?.toIso8601String(),
        // "__v": v,
        // "responseId": responseId,
        // "sentAt": sentAt?.toIso8601String(),
        // "responseStatus": responseStatus,
        // "id": rowId,
        // "template": template,
      };
}

enum Channel {
  THE_66_CBD2_DF89472_F54878_DF876,
  THE_66_D81_DA68_E480372_B05_C3488,
  THE_67_EE82_E176467978_DF214_C4_B
}

final channelValues = EnumValues({
  "66cbd2df89472f54878df876": Channel.THE_66_CBD2_DF89472_F54878_DF876,
  "66d81da68e480372b05c3488": Channel.THE_66_D81_DA68_E480372_B05_C3488,
  "67ee82e176467978df214c4b": Channel.THE_67_EE82_E176467978_DF214_C4_B
});

enum ChatType { SUPPORT, USER }

final chatTypeValues =
    EnumValues({"support": ChatType.SUPPORT, "user": ChatType.USER});

class MessageInfo {
  final Type? type;
  final Text? text;
  final String? id;
  final Template? template;
  final DateTime? startTime;
  final DateTime? endTime;
  final String? joinUrl;
  final String? eventUri;

  MessageInfo({
    this.type,
    this.text,
    this.id,
    this.template,
    this.startTime,
    this.endTime,
    this.joinUrl,
    this.eventUri,
  });

  factory MessageInfo.fromJson(Map<String, dynamic> json) => MessageInfo(
        type: typeValues.map[json["type"]]!,
        text: json["text"] == null ? null : Text.fromJson(json["text"]),
        id: json["id"],
        template: json["template"] == null
            ? null
            : Template.fromJson(json["template"]),
        startTime: json["startTime"] == null
            ? null
            : DateTime.parse(json["startTime"]),
        endTime:
            json["endTime"] == null ? null : DateTime.parse(json["endTime"]),
        joinUrl: json["joinUrl"],
        eventUri: json["eventUri"],
      );

  Map<String, dynamic> toJson() => {
        "type": typeValues.reverse[type],
        "text": text?.toJson(),
        "id": id,
        "template": template?.toJson(),
        "startTime": startTime?.toIso8601String(),
        "endTime": endTime?.toIso8601String(),
        "joinUrl": joinUrl,
        "eventUri": eventUri,
      };
}

class Template {
  final String? name;
  final Language? language;

  Template({
    this.name,
    this.language,
  });

  factory Template.fromJson(Map<String, dynamic> json) => Template(
        name: json["name"],
        language: json["language"] == null
            ? null
            : Language.fromJson(json["language"]),
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "language": language?.toJson(),
      };
}

class Language {
  final String? code;

  Language({
    this.code,
  });

  factory Language.fromJson(Map<String, dynamic> json) => Language(
        code: json["code"],
      );

  Map<String, dynamic> toJson() => {
        "code": code,
      };
}

class Text {
  final String? body;

  Text({
    this.body,
  });

  factory Text.fromJson(Map<String, dynamic> json) => Text(
        body: json["body"],
      );

  Map<String, dynamic> toJson() => {
        "body": body,
      };
}

enum Type { CALENDLY, TEMPLATE, TEXT }

final typeValues = EnumValues(
    {"calendly": Type.CALENDLY, "template": Type.TEMPLATE, "text": Type.TEXT});

class ProviderLog {
  final String? id;
  final String? status;
  final String? timestamp;
  final String? recipientId;
  final Conversation? conversation;
  final Pricing? pricing;
  final String? messageStatus;
  final List<Error>? errors;

  ProviderLog({
    this.id,
    this.status,
    this.timestamp,
    this.recipientId,
    this.conversation,
    this.pricing,
    this.messageStatus,
    this.errors,
  });

  factory ProviderLog.fromJson(Map<String, dynamic> json) => ProviderLog(
        id: json["id"],
        status: json["status"],
        timestamp: json["timestamp"],
        recipientId: json["recipient_id"],
        conversation: json["conversation"] == null
            ? null
            : Conversation.fromJson(json["conversation"]),
        pricing:
            json["pricing"] == null ? null : Pricing.fromJson(json["pricing"]),
        messageStatus: json["message_status"],
        errors: json["errors"] == null
            ? []
            : List<Error>.from(json["errors"]!.map((x) => Error.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "status": status,
        "timestamp": timestamp,
        "recipient_id": recipientId,
        "conversation": conversation?.toJson(),
        "pricing": pricing?.toJson(),
        "message_status": messageStatus,
        "errors": errors == null
            ? []
            : List<dynamic>.from(errors!.map((x) => x.toJson())),
      };
}

class Conversation {
  final String? id;
  final String? expirationTimestamp;
  final Origin? origin;

  Conversation({
    this.id,
    this.expirationTimestamp,
    this.origin,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) => Conversation(
        id: json["id"],
        expirationTimestamp: json["expiration_timestamp"],
        origin: json["origin"] == null ? null : Origin.fromJson(json["origin"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "expiration_timestamp": expirationTimestamp,
        "origin": origin?.toJson(),
      };
}

class Origin {
  final String? type;

  Origin({
    this.type,
  });

  factory Origin.fromJson(Map<String, dynamic> json) => Origin(
        type: json["type"],
      );

  Map<String, dynamic> toJson() => {
        "type": type,
      };
}

class Error {
  final int? code;
  final String? title;
  final String? message;
  final ErrorData? errorData;
  final String? href;

  Error({
    this.code,
    this.title,
    this.message,
    this.errorData,
    this.href,
  });

  factory Error.fromJson(Map<String, dynamic> json) => Error(
        code: json["code"],
        title: json["title"],
        message: json["message"],
        errorData: json["error_data"] == null
            ? null
            : ErrorData.fromJson(json["error_data"]),
        href: json["href"],
      );

  Map<String, dynamic> toJson() => {
        "code": code,
        "title": title,
        "message": message,
        "error_data": errorData?.toJson(),
        "href": href,
      };
}

class ErrorData {
  final String? details;

  ErrorData({
    this.details,
  });

  factory ErrorData.fromJson(Map<String, dynamic> json) => ErrorData(
        details: json["details"],
      );

  Map<String, dynamic> toJson() => {
        "details": details,
      };
}

class Pricing {
  final bool? billable;
  final String? pricingModel;
  final String? category;

  Pricing({
    this.billable,
    this.pricingModel,
    this.category,
  });

  factory Pricing.fromJson(Map<String, dynamic> json) => Pricing(
        billable: json["billable"],
        pricingModel: json["pricing_model"],
        category: json["category"],
      );

  Map<String, dynamic> toJson() => {
        "billable": billable,
        "pricing_model": pricingModel,
        "category": category,
      };
}

enum Tenant { THE_667919_EA62_CE1937_DC2_C9_B0_F }

final tenantValues = EnumValues(
    {"667919ea62ce1937dc2c9b0f": Tenant.THE_667919_EA62_CE1937_DC2_C9_B0_F});

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}
