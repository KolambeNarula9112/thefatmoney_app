class LoanPurposeModel {
  List<LoanPurposeRows>? rows;
  int? count;

  LoanPurposeModel({this.rows, this.count});

  LoanPurposeModel.fromJson(Map<String, dynamic> json) {
    if (json['rows'] != null) {
      rows = <LoanPurposeRows>[];
      json['rows'].forEach((v) {
        rows!.add(new LoanPurposeRows.fromJson(v));
      });
    }
    count = json['count'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.rows != null) {
      data['rows'] = this.rows!.map((v) => v.toJson()).toList();
    }
    data['count'] = this.count;
    return data;
  }
}

class LoanPurposeRows {
  bool? isRequired;
  String? sId;
  String? identifier;
  String? name;
  String? tenant;
  String? createdBy;
  String? updatedBy;
  String? createdAt;
  String? updatedAt;
  int? iV;
  int? minAmount;
  String? id;

  LoanPurposeRows(
      {this.isRequired,
        this.sId,
        this.identifier,
        this.name,
        this.tenant,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.iV,
        this.minAmount,
        this.id});

  LoanPurposeRows.fromJson(Map<String, dynamic> json) {
    isRequired = json['isRequired'];
    sId = json['_id'];
    identifier = json['identifier'];
    name = json['name'];
    tenant = json['tenant'];
    createdBy = json['createdBy'];
    updatedBy = json['updatedBy'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
    minAmount = json['minAmount'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['isRequired'] = this.isRequired;
    data['_id'] = this.sId;
    data['identifier'] = this.identifier;
    data['name'] = this.name;
    data['tenant'] = this.tenant;
    data['createdBy'] = this.createdBy;
    data['updatedBy'] = this.updatedBy;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['__v'] = this.iV;
    data['minAmount'] = this.minAmount;
    data['id'] = this.id;
    return data;
  }
}
