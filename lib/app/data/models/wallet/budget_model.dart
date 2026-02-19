// To parse this JSON data, do
//
//     final budgetModel = budgetModelFromJson(jsonString);

import 'dart:convert';

BudgetModel budgetModelFromJson(String str) =>
    BudgetModel.fromJson(json.decode(str));

String budgetModelToJson(BudgetModel data) => json.encode(data.toJson());

class BudgetModel {
  List<BudgetRow>? rows;

  BudgetModel({
    this.rows,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) => BudgetModel(
        rows: json["rows"] == null
            ? []
            : List<BudgetRow>.from(
                json["rows"]!.map((x) => BudgetRow.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "rows": rows == null
            ? []
            : List<dynamic>.from(rows!.map((x) => x.toJson())),
      };
}

class BudgetRow {
  String? id;
  bool? isActive;
  bool? thirdParty;
  String? categoryType;
  String? color;
  String? identifier;
  String? name;
  String? displayName;
  String? createdBy;
  String? tenant;
  String? updatedBy;
  String? createdAt;
  String? updatedAt;
  int? v;
  List<Child>? children;
  List<Child>? distribution;
  String? budgetId;
  dynamic amount;
  dynamic totalExpenseAmount;
  RowMetadata? metadata;
  List<dynamic>? budgets;

  // Helper getter to access budgets array data
  bool? get isRecurBudget {
    if (budgets != null && budgets!.isNotEmpty) {
      final firstBudget = budgets![0] as Map<String, dynamic>?;
      return firstBudget?['isRecurBudget'] as bool?;
    }
    return null;
  }

  BudgetRow({
    this.id,
    this.isActive,
    this.thirdParty,
    this.categoryType,
    this.color,
    this.identifier,
    this.name,
    this.displayName,
    this.createdBy,
    this.tenant,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.children,
    this.distribution,
    this.budgetId,
    this.amount,
    this.totalExpenseAmount,
    this.metadata,
    this.budgets,
  });

  factory BudgetRow.fromJson(Map<String, dynamic> json) => BudgetRow(
        id: json["_id"],
        isActive: json["isActive"],
        thirdParty: json["thirdParty"],
        categoryType: json["categoryType"],
        color: json["color"],
        identifier: json["identifier"],
        name: json["name"],
        displayName: json["displayName"],
        createdBy: json["createdBy"],
        tenant: json["tenant"],
        updatedBy: json["updatedBy"],
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
        v: json["__v"],
        children: json["children"] == null
            ? []
            : List<Child>.from(json["children"]!.map((x) => Child.fromJson(x))),
        distribution: json["distribution"] == null
            ? []
            : List<Child>.from(
                json["distribution"]!.map((x) => Child.fromJson(x))),
        budgetId: json["budgetId"],
        amount: json["amount"],
        totalExpenseAmount: json["totalExpenseAmount"],
        metadata: json["metadata"] == null
            ? null
            : RowMetadata.fromJson(json["metadata"]),
        budgets: json["budgets"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "isActive": isActive,
        "thirdParty": thirdParty,
        "categoryType": categoryType,
        "color": color,
        "identifier": identifier,
        "name": name,
        "displayName": displayName,
        "createdBy": createdBy,
        "tenant": tenant,
        "updatedBy": updatedBy,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "__v": v,
        "children": children == null
            ? []
            : List<dynamic>.from(children!.map((x) => x.toJson())),
        "distribution": distribution == null
            ? []
            : List<dynamic>.from(distribution!.map((x) => x)),
        "budgetId": budgetId,
        "amount": amount,
        "totalExpenseAmount": totalExpenseAmount,
        "metadata": metadata?.toJson(),
        "budgets": budgets,
      };
}

class Child {
  String? id;
  bool? isActive;
  bool? thirdParty;
  String? categoryType;
  String? color;
  String? identifier;
  String? name;
  String? displayName;
  String? parentCategory;
  String? createdBy;
  String? tenant;
  String? updatedBy;
  String? createdAt;
  String? updatedAt;
  int? v;
  ChildMetadata? metadata;

  Child({
    this.id,
    this.isActive,
    this.thirdParty,
    this.categoryType,
    this.color,
    this.identifier,
    this.name,
    this.displayName,
    this.parentCategory,
    this.createdBy,
    this.tenant,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.metadata,
  });

  factory Child.fromJson(Map<String, dynamic> json) => Child(
        id: json["_id"],
        isActive: json["isActive"],
        thirdParty: json["thirdParty"],
        categoryType: json["categoryType"],
        color: json["color"],
        identifier: json["identifier"],
        name: json["name"],
        displayName: json["displayName"],
        parentCategory: json["parentCategory"],
        createdBy: json["createdBy"],
        tenant: json["tenant"],
        updatedBy: json["updatedBy"],
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
        v: json["__v"],
        metadata: json["metadata"] == null
            ? null
            : ChildMetadata.fromJson(json["metadata"]),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "isActive": isActive,
        "thirdParty": thirdParty,
        "categoryType": categoryType,
        "color": color,
        "identifier": identifier,
        "name": name,
        "displayName": displayName,
        "parentCategory": parentCategory,
        "createdBy": createdBy,
        "tenant": tenant,
        "updatedBy": updatedBy,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "__v": v,
        "metadata": metadata?.toJson(),
      };
}

class ChildMetadata {
  String? accountNumber;

  ChildMetadata({
    this.accountNumber,
  });

  factory ChildMetadata.fromJson(Map<String, dynamic> json) => ChildMetadata(
        accountNumber: json["accountNumber"],
      );

  Map<String, dynamic> toJson() => {
        "accountNumber": accountNumber,
      };
}

class RowMetadata {
  String? alertFrequency;

  RowMetadata({
    this.alertFrequency,
  });

  factory RowMetadata.fromJson(Map<String, dynamic> json) => RowMetadata(
        alertFrequency: json["alertFrequency"],
      );

  Map<String, dynamic> toJson() => {
        "alertFrequency": alertFrequency,
      };
}
