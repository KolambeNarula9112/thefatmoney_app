class LoanPlanModel {
  List<LoanPlanRows>? rows;
  int? count;

  LoanPlanModel({
    this.rows,
    this.count,
  });

  factory LoanPlanModel.fromJson(Map<String, dynamic> json) => LoanPlanModel(
        rows: json["rows"] == null
            ? []
            : List<LoanPlanRows>.from(json["rows"]!.map((x) => LoanPlanRows.fromJson(x))),
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "rows": rows == null ? [] : List<dynamic>.from(rows!.map((x) => x.toJson())),
        "count": count,
      };
}

class LoanPlanRows {
  bool? isActive;
  bool? optInsurance;
  bool? isSecuredLoan;
  String? id;
  int? insuranceAmount;
  String? identifier;
  int? maxDays;
  int? minDays;
  int? maxLendingAmount;
  int? minLendingAmount;
  int? interestPerMonth;
  String? planName;
  String? tenant;
  String? createdBy;
  String? updatedBy;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  String? rowId;
 int? sequence;
  List<LoanPlanIcon>? icon; 

  LoanPlanRows({
    this.isActive,
    this.optInsurance,
    this.isSecuredLoan,
    this.id,
    this.insuranceAmount,
    this.identifier,
    this.maxDays,
    this.minDays,
    this.maxLendingAmount,
    this.minLendingAmount,
    this.interestPerMonth,
    this.planName,
    this.tenant,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.rowId,
    this.sequence,
    this.icon, 
  });

  factory LoanPlanRows.fromJson(Map<String, dynamic> json) => LoanPlanRows(
        isActive: json["isActive"],
        optInsurance: json["optInsurance"],
        isSecuredLoan: json["isSecuredLoan"],
        id: json["_id"],
        insuranceAmount: json["insuranceAmount"],
        identifier: json["identifier"],
        maxDays: json["maxDays"],
        minDays: json["minDays"],
        maxLendingAmount: json["maxLendingAmount"],
        minLendingAmount: json["minLendingAmount"],
        interestPerMonth: json["interestPerMonth"],
        planName: json["planName"],
        tenant: json["tenant"],
        createdBy: json["createdBy"],
        updatedBy: json["updatedBy"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        rowId: json["id"],
        sequence: json["sequence"],
        icon: json["icon"] == null
            ? []
            : List<LoanPlanIcon>.from(json["icon"].map((x) => LoanPlanIcon.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "isActive": isActive,
        "optInsurance": optInsurance,
        "isSecuredLoan": isSecuredLoan,
        "_id": id,
        "insuranceAmount": insuranceAmount,
        "identifier": identifier,
        "maxDays": maxDays,
        "minDays": minDays,
        "maxLendingAmount": maxLendingAmount,
        "minLendingAmount": minLendingAmount,
        "interestPerMonth": interestPerMonth,
        "planName": planName,
        "tenant": tenant,
        "createdBy": createdBy,
        "updatedBy": updatedBy,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "id": rowId,
        "sequence": sequence, 
        "icon": icon == null ? [] : List<dynamic>.from(icon!.map((x) => x.toJson())), 
      };
}

class LoanPlanIcon {
  String? id;
  String? name;
  int? sizeInBytes;
  String? publicUrl;
  String? privateUrl;
  DateTime? createdAt;
  DateTime? updatedAt;

  LoanPlanIcon({
    this.id,
    this.name,
    this.sizeInBytes,
    this.publicUrl,
    this.privateUrl,
    this.createdAt,
    this.updatedAt,
  });

  factory LoanPlanIcon.fromJson(Map<String, dynamic> json) => LoanPlanIcon(
        id: json["_id"],
        name: json["name"],
        sizeInBytes: json["sizeInBytes"],
        publicUrl: json["publicUrl"],
        privateUrl: json["privateUrl"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
        "sizeInBytes": sizeInBytes,
        "publicUrl": publicUrl,
        "privateUrl": privateUrl,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
      };
}