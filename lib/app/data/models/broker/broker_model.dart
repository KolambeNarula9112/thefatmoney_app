class BrokerAccountModel {
  List<Broker>? rows;
  int? count;

  BrokerAccountModel({
    this.rows,
    this.count,
  });

  factory BrokerAccountModel.fromJson(Map<String, dynamic> json) =>
      BrokerAccountModel(
        rows: json["rows"] == null
            ? []
            : List<Broker>.from(json["rows"]!.map((x) => Broker.fromJson(x))),
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "rows": rows == null
            ? []
            : List<dynamic>.from(rows!.map((x) => x.toJson())),
        "count": count,
      };
}

class Broker {
  bool? isActive;
  String? id;
  String? broker;
  String? displayName;
  String? icon;
  String? appUrl;
  String? tenant;
  String? rowId;

  Broker({
    this.isActive,
    this.id,
    this.broker,
    this.displayName,
    this.icon,
    this.appUrl,
    this.tenant,
    this.rowId,
  });

  factory Broker.fromJson(Map<String, dynamic> json) => Broker(
        isActive: json["isActive"],
        id: json["_id"],
        broker: json["broker"],
        displayName: json["displayName"],
        icon: json["icon"],
        appUrl: json["appUrl"],
        tenant: json["tenant "],
        rowId: json["id"],
      );

  Map<String, dynamic> toJson() => {
        "isActive": isActive,
        "_id": id,
        "broker": broker,
        "displayName": displayName,
        "icon": icon,
        "appUrl": appUrl,
        "tenant ": tenant,
        "id": rowId,
      };
}
