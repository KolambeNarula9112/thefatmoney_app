class LoanApplicationModel {
  List<LoanApplicationRow>? rows;
  num? count;

  LoanApplicationModel({this.rows, this.count});

  LoanApplicationModel.fromJson(Map<String, dynamic> json) {
    if (json['rows'] != null) {
      rows = <LoanApplicationRow>[];
      json['rows'].forEach((v) {
        rows!.add(new LoanApplicationRow.fromJson(v));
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

class LoanApplicationRow {
  bool? isLoanConfirmed;
  bool? loanAgreementSigned;
  bool? optInsurance;
  String? id;
  Purpose? purpose;
  num? amount;
  num? period;
  String? customer;
  String? status;
  Installment? installment;
  String? applicationNumber;
  String? tenant;
  String? createdBy;
  String? updatedBy;
  List<Collateral>? collateral;
  String? createdAt;
  String? updatedAt;
  num? v;
  String? loanConfirmedDate;
  num? closureAmount;
  num? gst;
  dynamic lateFees;
  double? numberOfInstallments;
  dynamic processingFees;
  LoanPlan? loanPlan;
  String? loanApplicationRowId;
  num? emiAmount;
  String? agreementSignDate;
  String? confirmDetailsDate;
  final String identifier;

  LoanApplicationRow({
    this.isLoanConfirmed,
    this.loanAgreementSigned,
    this.optInsurance,
    this.id,
    this.purpose,
    this.amount,
    this.period,
    this.customer,
    this.status,
    this.installment,
    this.applicationNumber,
    this.tenant,
    this.createdBy,
    this.updatedBy,
    this.collateral,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.loanConfirmedDate,
    this.closureAmount,
    this.gst,
    this.lateFees,
    this.numberOfInstallments,
    this.processingFees,
    this.loanPlan,
    this.loanApplicationRowId,
    this.emiAmount,
    this.agreementSignDate,
    this.confirmDetailsDate,
    required this.identifier,
  });

  factory LoanApplicationRow.fromJson(Map<String, dynamic> json) =>
      LoanApplicationRow(
        isLoanConfirmed: json["isLoanConfirmed"],
        loanAgreementSigned: json["loanAgreementSigned"],
        optInsurance: json["optInsurance"],
        id: json["_id"],
        purpose:
            json["purpose"] == null ? null : Purpose.fromJson(json["purpose"]),
        amount: json["amount"],
        period: json["period"],
        customer: json["customer"],
        status: json["status"],
        installment: json["installment"] == null
            ? null
            : Installment.fromJson(json["installment"]),
        applicationNumber: json["applicationNumber"],
        tenant: json["tenant"],
        createdBy: json["createdBy"],
        updatedBy: json["updatedBy"],
        collateral: json["collateral"] == null
            ? []
            : List<Collateral>.from(json["collateral"]!.map((x) => x)),
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
        v: json["__v"],
        loanConfirmedDate: json["loanConfirmedDate"],
        closureAmount: json["closureAmount"],
        gst: json["gst"],
        lateFees: json["lateFees"],
        numberOfInstallments: json["numberOfInstallments"]?.toDouble(),
        processingFees: json["processingFees"],
        loanPlan: json["loanPlan"] == null
            ? null
            : LoanPlan.fromJson(json["loanPlan"]),
        loanApplicationRowId: json["id"],
        emiAmount: json["emiAmount"],
        agreementSignDate: json["agreementSignDate"],
        confirmDetailsDate: json["confirmDetailsDate"],
        identifier: json["identifier"] ?? '', 
      );

  Map<String, dynamic> toJson() => {
        "isLoanConfirmed": isLoanConfirmed,
        "loanAgreementSigned": loanAgreementSigned,
        "optInsurance": optInsurance,
        "_id": id,
        "purpose": purpose?.toJson(),
        "amount": amount,
        "period": period,
        "customer": customer,
        "status": status,
        "installment": installment?.toJson(),
        "applicationNumber": applicationNumber,
        "tenant": tenant,
        "createdBy": createdBy,
        "updatedBy": updatedBy,
        "collateral": collateral == null
            ? []
            : List<Collateral>.from(collateral!.map((x) => x)),
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "__v": v,
        "loanConfirmedDate": loanConfirmedDate,
        "closureAmount": closureAmount,
        "gst": gst,
        "lateFees": lateFees,
        "numberOfInstallments": numberOfInstallments,
        "processingFees": processingFees,
        "loanPlan": loanPlan?.toJson(),
        "id": loanApplicationRowId,
        "emiAmount": emiAmount,
        "agreementSignDate": agreementSignDate,
        "confirmDetailsDate": confirmDetailsDate,
      };
}

class Installment {
  String? id;
  String? paymentStatus;
  String? emiStatus;
  String? paidDate;
  num? emiAmount;
  String? dueDate;
  String? customer;
  String? loanApplication;
  String? tenant;
  String? createdBy;
  String? updatedBy;
  String? createdAt;
  String? updatedAt;
  num? v;
  String? installmentId;

  Installment({
    this.id,
    this.paymentStatus,
    this.emiStatus,
    this.paidDate,
    this.emiAmount,
    this.dueDate,
    this.customer,
    this.loanApplication,
    this.tenant,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.installmentId,
  });

  factory Installment.fromJson(Map<String, dynamic> json) => Installment(
        id: json["_id"],
        paymentStatus: json["paymentStatus"],
        emiStatus: json["emiStatus"],
        paidDate: json["paidDate"],
        emiAmount: json["emiAmount"],
        dueDate: json["dueDate"],
        customer: json["customer"],
        loanApplication: json["loanApplication"],
        tenant: json["tenant"],
        createdBy: json["createdBy"],
        updatedBy: json["updatedBy"],
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
        v: json["__v"],
        installmentId: json["id"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "paymentStatus": paymentStatus,
        "emiStatus": emiStatus,
        "paidDate": paidDate,
        "emiAmount": emiAmount,
        "dueDate": dueDate,
        "customer": customer,
        "loanApplication": loanApplication,
        "tenant": tenant,
        "createdBy": createdBy,
        "updatedBy": updatedBy,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "__v": v,
        "id": installmentId,
      };
}

class Purpose {
  bool? isRequired;
  String? id;
  String? identifier;
  String? name;
  String? tenant;
  String? createdBy;
  String? updatedBy;
  String? createdAt;
  String? updatedAt;
  num? v;
  num? minAmount;
  String? purposeId;

  Purpose({
    this.isRequired,
    this.id,
    this.identifier,
    this.name,
    this.tenant,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.minAmount,
    this.purposeId,
  });

  factory Purpose.fromJson(Map<String, dynamic> json) => Purpose(
        isRequired: json["isRequired"],
        id: json["_id"],
        identifier: json["identifier"],
        name: json["name"],
        tenant: json["tenant"],
        createdBy: json["createdBy"],
        updatedBy: json["updatedBy"],
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
        v: json["__v"],
        minAmount: json["minAmount"],
        purposeId: json["id"],
      );

  Map<String, dynamic> toJson() => {
        "isRequired": isRequired,
        "_id": id,
        "identifier": identifier,
        "name": name,
        "tenant": tenant,
        "createdBy": createdBy,
        "updatedBy": updatedBy,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "__v": v,
        "minAmount": minAmount,
        "id": purposeId,
      };
}

class Collateral {
  String? sId;
  String? name;
  num? sizeInBytes;
  String? publicUrl;
  String? privateUrl;
  String? createdAt;
  String? updatedAt;
  String? id;
  String? downloadUrl;

  Collateral(
      {this.sId,
      this.name,
      this.sizeInBytes,
      this.publicUrl,
      this.privateUrl,
      this.createdAt,
      this.updatedAt,
      this.id,
      this.downloadUrl});

  Collateral.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    name = json['name'];
    sizeInBytes = json['sizeInBytes'];
    publicUrl = json['publicUrl'];
    privateUrl = json['privateUrl'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    id = json['id'];
    downloadUrl = json['downloadUrl'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    data['name'] = this.name;
    data['sizeInBytes'] = this.sizeInBytes;
    data['publicUrl'] = this.publicUrl;
    data['privateUrl'] = this.privateUrl;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['id'] = this.id;
    data['downloadUrl'] = this.downloadUrl;
    return data;
  }
}

class LoanPlan {
  bool? isActive;
  bool? optInsurance;
  bool? isSecuredLoan;
  String? sId;
  String? identifier;
  num? maxDays;
  num? minDays;
  num? maxLendingAmount;
  num? minLendingAmount;
  num? interestPerMonth;
  String? planName;
  String? tenant;
  String? createdBy;
  String? updatedBy;
  String? createdAt;
  String? updatedAt;
  num? iV;
  num? insuranceAmount;
  String? id;
  String? periodType;

  LoanPlan(
      {this.isActive,
      this.optInsurance,
      this.isSecuredLoan,
      this.sId,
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
      this.iV,
      this.insuranceAmount,
      this.id,
      this.periodType});

  LoanPlan.fromJson(Map<String, dynamic> json) {
    isActive = json['isActive'];
    optInsurance = json['optInsurance'];
    isSecuredLoan = json['isSecuredLoan'];
    sId = json['_id'];
    identifier = json['identifier'];
    maxDays = json['maxDays'];
    minDays = json['minDays'];
    maxLendingAmount = json['maxLendingAmount'];
    minLendingAmount = json['minLendingAmount'];
    interestPerMonth = json['interestPerMonth'];
    planName = json['planName'];
    tenant = json['tenant'];
    createdBy = json['createdBy'];
    updatedBy = json['updatedBy'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
    insuranceAmount = json['insuranceAmount'];
    id = json['id'];
    periodType = json['periodType'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['isActive'] = this.isActive;
    data['optInsurance'] = this.optInsurance;
    data['isSecuredLoan'] = this.isSecuredLoan;
    data['_id'] = this.sId;
    data['identifier'] = this.identifier;
    data['maxDays'] = this.maxDays;
    data['minDays'] = this.minDays;
    data['maxLendingAmount'] = this.maxLendingAmount;
    data['minLendingAmount'] = this.minLendingAmount;
    data['interestPerMonth'] = this.interestPerMonth;
    data['planName'] = this.planName;
    data['tenant'] = this.tenant;
    data['createdBy'] = this.createdBy;
    data['updatedBy'] = this.updatedBy;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['__v'] = this.iV;
    data['insuranceAmount'] = this.insuranceAmount;
    data['id'] = this.id;
    data['periodType'] = this.periodType;
    return data;
  }
}

class Customer {
  String? sId;
  String? id;
  String? firstName;
  String? lastName;
  String? email;

  Customer({this.sId, this.id, this.firstName, this.lastName, this.email});

  Customer.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    id = json['id'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    email = json['email'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    data['id'] = this.id;
    data['firstName'] = this.firstName;
    data['lastName'] = this.lastName;
    data['email'] = this.email;
    return data;
  }
}