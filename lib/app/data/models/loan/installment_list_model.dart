class InstallmentListModel {
  List<InstallmentListRow>? rows;
  int? count;

  InstallmentListModel({
    this.rows,
    this.count,
  });

  factory InstallmentListModel.fromJson(Map<String, dynamic> json) =>
      InstallmentListModel(
        rows: json["rows"] == null
            ? []
            : List<InstallmentListRow>.from(
                json["rows"]!.map((x) => InstallmentListRow.fromJson(x))),
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "rows": rows == null
            ? []
            : List<dynamic>.from(rows!.map((x) => x.toJson())),
        "count": count,
      };
}

class InstallmentListRow {
  String? id;
  LoanApplicationDetail? loanApplication;
  String? customer;
  String? dueDate;
  double? emiAmount;
  String? paymentStatus;
  String? createdBy;
  String? updatedBy;
  String? tenant;
  int? v;
  String? createdAt;
  String? updatedAt;
  String? rowId;

  InstallmentListRow({
    this.id,
    this.loanApplication,
    this.customer,
    this.dueDate,
    this.emiAmount,
    this.paymentStatus,
    this.createdBy,
    this.updatedBy,
    this.tenant,
    this.v,
    this.createdAt,
    this.updatedAt,
    this.rowId,
  });

  factory InstallmentListRow.fromJson(Map<String, dynamic> json) =>
      InstallmentListRow(
        id: json["_id"],
        loanApplication: json["loanApplication"] == null
            ? null
            : LoanApplicationDetail.fromJson(json["loanApplication"]),
        customer: json["customer"],
        dueDate: json["dueDate"],
        emiAmount: json["emiAmount"]?.toDouble(),
        paymentStatus: json["paymentStatus"],
        createdBy: json["createdBy"],
        updatedBy: json["updatedBy"],
        tenant: json["tenant"],
        v: json["__v"],
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
        rowId: json["id"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "loanApplication": loanApplication?.toJson(),
        "customer": customer,
        "dueDate": dueDate,
        "emiAmount": emiAmount,
        "paymentStatus": paymentStatus,
        "createdBy": createdBy,
        "updatedBy": updatedBy,
        "tenant": tenant,
        "__v": v,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "id": rowId,
      };
}

class LoanApplicationDetail {
  bool? isLoanConfirmed;
  bool? optInsurance;
  String? id;
  String? purpose;
  int? amount;
  int? period;
  String? customer;
  String? status;
  dynamic installment;
  String? applicationNumber;
  String? tenant;
  String? createdBy;
  String? updatedBy;
  List<dynamic>? collateral;
  String? createdAt;
  String? updatedAt;
  int? v;
  double? closureAmount;
  int? gst;
  dynamic lateFees;
  String? nextInstallmentDueDate;
  int? numberOfInstallments;
  dynamic processingFees;
  LoanPlanDetail? loanPlan;
  String? detailId;

  LoanApplicationDetail({
    this.isLoanConfirmed,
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
    this.closureAmount,
    this.gst,
    this.lateFees,
    this.nextInstallmentDueDate,
    this.numberOfInstallments,
    this.processingFees,
    this.loanPlan,
    this.detailId,
  });

  factory LoanApplicationDetail.fromJson(Map<String, dynamic> json) =>
      LoanApplicationDetail(
        isLoanConfirmed: json["isLoanConfirmed"],
        optInsurance: json["optInsurance"],
        id: json["_id"],
        purpose: json["purpose"],
        amount: json["amount"],
        period: json["period"],
        customer: json["customer"],
        status: json["status"],
        installment: json["installment"],
        applicationNumber: json["applicationNumber"],
        tenant: json["tenant"],
        createdBy: json["createdBy"],
        updatedBy: json["updatedBy"],
        collateral: json["collateral"] == null
            ? []
            : List<dynamic>.from(json["collateral"]!.map((x) => x)),
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
        v: json["__v"],
        closureAmount: json["closureAmount"]?.toDouble(),
        gst: json["gst"],
        lateFees: json["lateFees"],
        nextInstallmentDueDate: json["nextInstallmentDueDate"],
        numberOfInstallments: json["numberOfInstallments"],
        processingFees: json["processingFees"],
        loanPlan: json["loanPlan"] == null
            ? null
            : LoanPlanDetail.fromJson(json["loanPlan"]),
        detailId: json["id"],
      );

  Map<String, dynamic> toJson() => {
        "isLoanConfirmed": isLoanConfirmed,
        "optInsurance": optInsurance,
        "_id": id,
        "purpose": purpose,
        "amount": amount,
        "period": period,
        "customer": customer,
        "status": status,
        "installment": installment,
        "applicationNumber": applicationNumber,
        "tenant": tenant,
        "createdBy": createdBy,
        "updatedBy": updatedBy,
        "collateral": collateral == null
            ? []
            : List<dynamic>.from(collateral!.map((x) => x)),
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "__v": v,
        "closureAmount": closureAmount,
        "gst": gst,
        "lateFees": lateFees,
        "nextInstallmentDueDate": nextInstallmentDueDate,
        "numberOfInstallments": numberOfInstallments,
        "processingFees": processingFees,
        "loanPlan": loanPlan?.toJson(),
        "id": detailId,
      };
}

class LoanPlanDetail {
  double? interestPerMonth;

  LoanPlanDetail({
    this.interestPerMonth,
  });

  factory LoanPlanDetail.fromJson(Map<String, dynamic> json) => LoanPlanDetail(
        interestPerMonth: json["interestPerMonth"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "interestPerMonth": interestPerMonth,
      };
}
