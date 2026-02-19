// To parse this JSON data, do
//
//     final watchListModel = watchListModelFromJson(jsonString);

class WatchListModel {
  String? id;
  String? entity;
  String? configurationId;
  String? tenant;
  String? createdBy;
  String? updatedBy;
  String? createdAt;
  String? updatedAt;
  num? v;
  String? rowId;
  String? name;
  String? description;
  List<String>? stocks;

  WatchListModel({
    this.id,
    this.entity,
    this.configurationId,
    this.tenant,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.rowId,
    this.name,
    this.description,
    this.stocks,
  });

  factory WatchListModel.fromJson(Map<String, dynamic> json) => WatchListModel(
        id: json["_id"],
        entity: json["entity"],
        configurationId: json["configurationId"],
        tenant: json["tenant"],
        createdBy: json["createdBy"],
        updatedBy: json["updatedBy"],
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
        v: json["__v"],
        rowId: json["id"],
        name: json["name"],
        description: json["description"],
        stocks: json["stock"] == null
            ? []
            : List<String>.from(json["stock"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "entity": entity,
        "configurationId": configurationId,
        "tenant": tenant,
        "createdBy": createdBy,
        "updatedBy": updatedBy,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "__v": v,
        "id": rowId,
        "name": name,
        "description": description,
        "stock":
            stocks == null ? [] : List<dynamic>.from(stocks!.map((x) => x)),
      };
}
