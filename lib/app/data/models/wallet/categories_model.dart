// To parse this JSON data, do
//
//     final categoriesModel = categoriesModelFromJson(jsonString);

import 'dart:convert';

CategoriesModel categoriesModelFromJson(String str) =>
    CategoriesModel.fromJson(json.decode(str));

String categoriesModelToJson(CategoriesModel data) =>
    json.encode(data.toJson());

class CategoriesModel {
  List<CategoryRow> rows;
  int count;

  CategoriesModel({
    required this.rows,
    required this.count,
  });

  factory CategoriesModel.fromJson(Map<String, dynamic> json) =>
      CategoriesModel(
        rows: List<CategoryRow>.from(
            json["rows"].map((x) => CategoryRow.fromJson(x))),
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "rows": List<dynamic>.from(rows.map((x) => x.toJson())),
        "count": count,
      };
}

class CategoryRow {
  bool? isActive;
  String? id;
  CategoryRow? parentCategory;
  String? categoryType;
  String? identifier;
  String? name;
  String? displayName;
  String? tenant;
  String? createdBy;
  String? updatedBy;
  String? createdAt;
  String? updatedAt;
  int? v;
  String? rowId;
  String? color;
  bool? thirdParty;
  Map<String, dynamic>? metadata;

  CategoryRow({
    this.isActive,
    this.id,
    this.parentCategory,
    this.categoryType,
    this.identifier,
    this.name,
    this.displayName,
    this.tenant,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.rowId,
    this.color,
    this.thirdParty,
    this.metadata,
  });

  factory CategoryRow.fromJson(Map<String, dynamic> json) => CategoryRow(
        isActive: json["isActive"] ?? false,
        id: json["_id"] ?? "",
        parentCategory: json["parentCategory"] == null
            ? null
            : json["parentCategory"].runtimeType == String
                ? null
                : CategoryRow.fromJson(json["parentCategory"]),
        categoryType: json["categoryType"] ?? "",
        identifier: json["identifier"] ?? "",
        name: json["name"] ?? "",
        displayName: json["displayName"],
        thirdParty: json["thirdParty"] ?? false,
        tenant: json["tenant"] ?? "",
        createdBy: json["createdBy"] ?? "",
        updatedBy: json["updatedBy"] ?? "",
        createdAt: json["createdAt"] ?? "",
        updatedAt: json["updatedAt"] ?? "",
        v: json["__v"] ?? 0,
        rowId: json["id"] ?? json["_id"] ?? "", // Use _id as fallback
        color: json["color"],
        metadata: json["metadata"],
      );

  Map<String, dynamic> toJson() => {
        "isActive": isActive,
        "_id": id,
        "parentCategory": parentCategory?.toJson(),
        "categoryType": categoryType,
        "identifier": identifier,
        "name": name,
        "displayName": displayName,
        "thirdParty": thirdParty,
        "tenant": tenant,
        "createdBy": createdBy,
        "updatedBy": updatedBy,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "__v": v,
        "id": rowId,
        "color": color,
        "metadata": metadata,
      };
}
