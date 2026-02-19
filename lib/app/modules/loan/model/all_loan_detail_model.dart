class AllLoanDetailModel {
  List<LoanDetaiArray>? rows;
  num? count;

  AllLoanDetailModel({this.rows, this.count});

  AllLoanDetailModel.fromJson(Map<String, dynamic> json) {
    if (json['rows'] != null) {
      rows = <LoanDetaiArray>[];
      json['rows'].forEach((v) {
        rows!.add(new LoanDetaiArray.fromJson(v));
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

class LoanDetaiArray {
  String? sId;
  LoanApplication? loanApplication;
  Customer? customer;
  String? dueDate;
  num? emiAmount;
  String? paymentStatus;
  String? createdBy;
  String? updatedBy;
  String? tenant;
  num? iV;
  String? createdAt;
  String? updatedAt;
  String? id;

  LoanDetaiArray(
      {this.sId,
        this.loanApplication,
        this.customer,
        this.dueDate,
        this.emiAmount,
        this.paymentStatus,
        this.createdBy,
        this.updatedBy,
        this.tenant,
        this.iV,
        this.createdAt,
        this.updatedAt,
        this.id});

  LoanDetaiArray.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    loanApplication = json['loanApplication'] != null
        ? new LoanApplication.fromJson(json['loanApplication'])
        : null;
    customer = json['customer'] != null
        ? new Customer.fromJson(json['customer'])
        : null;
    dueDate = json['dueDate'];
    emiAmount = json['emiAmount'];
    paymentStatus = json['paymentStatus'];
    createdBy = json['createdBy'];
    updatedBy = json['updatedBy'];
    tenant = json['tenant'];
    iV = json['__v'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    if (this.loanApplication != null) {
      data['loanApplication'] = this.loanApplication!.toJson();
    }
    if (this.customer != null) {
      data['customer'] = this.customer!.toJson();
    }
    data['dueDate'] = this.dueDate;
    data['emiAmount'] = this.emiAmount;
    data['paymentStatus'] = this.paymentStatus;
    data['createdBy'] = this.createdBy;
    data['updatedBy'] = this.updatedBy;
    data['tenant'] = this.tenant;
    data['__v'] = this.iV;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['id'] = this.id;
    return data;
  }
}

class LoanApplication {
  bool? optInsurance;
  String? sId;
  String? purpose;
  num? amount;
  num? period;
  num? closureAmount;
  List<Null>? collateral;
  String? status;
  LoanPlan? loanPlan;
  String? customer;
  Null installment;
  String? applicationNumber;
  String? tenant;
  String? createdBy;
  String? updatedBy;
  String? createdAt;
  String? updatedAt;
  num? iV;
  num? gst;
  num? lateFees;
  num? numberOfInstallments;
  num? processingFees;
  String? id;

  LoanApplication(
      {this.optInsurance,
        this.sId,
        this.purpose,
        this.amount,
        this.period,
        this.closureAmount,
        this.collateral,
        this.status,
        this.loanPlan,
        this.customer,
        this.installment,
        this.applicationNumber,
        this.tenant,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.iV,
        this.gst,
        this.lateFees,
        this.numberOfInstallments,
        this.processingFees,
        this.id});

  LoanApplication.fromJson(Map<String, dynamic> json) {
    optInsurance = json['optInsurance'];
    sId = json['_id'];
    purpose = json['purpose'];
    amount = json['amount'];
    period = json['period'];
    closureAmount = json['closureAmount'];
    if (json['collateral'] != null) {
      collateral = <Null>[];
      json['collateral'].forEach((v) {
        // collateral!.add(new Null.fromJson(v));
      });
    }
    status = json['status'];
    loanPlan = json['loanPlan'] != null
        ? new LoanPlan.fromJson(json['loanPlan'])
        : null;
    customer = json['customer'];
    installment = json['installment'];
    applicationNumber = json['applicationNumber'];
    tenant = json['tenant'];
    createdBy = json['createdBy'];
    updatedBy = json['updatedBy'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
    gst = json['gst'];
    lateFees = json['lateFees'];
    numberOfInstallments = json['numberOfInstallments'];
    processingFees = json['processingFees'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['optInsurance'] = this.optInsurance;
    data['_id'] = this.sId;
    data['purpose'] = this.purpose;
    data['amount'] = this.amount;
    data['period'] = this.period;
    data['closureAmount'] = this.closureAmount;
    if (this.collateral != null) {
      // data['collateral'] = this.collateral!.map((v) => v.toJson()).toList();
    }
    data['status'] = this.status;
    if (this.loanPlan != null) {
      data['loanPlan'] = this.loanPlan!.toJson();
    }
    data['customer'] = this.customer;
    data['installment'] = this.installment;
    data['applicationNumber'] = this.applicationNumber;
    data['tenant'] = this.tenant;
    data['createdBy'] = this.createdBy;
    data['updatedBy'] = this.updatedBy;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['__v'] = this.iV;
    data['gst'] = this.gst;
    data['lateFees'] = this.lateFees;
    data['numberOfInstallments'] = this.numberOfInstallments;
    data['processingFees'] = this.processingFees;
    data['id'] = this.id;
    return data;
  }
}

class LoanPlan {
  bool? isActive;
  bool? optInsurance;
  bool? isSecuredLoan;
  String? sId;
  Null identifier;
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
