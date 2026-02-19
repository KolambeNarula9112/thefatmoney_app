class LoanInstallmentModel {
    List<LoanInstallmentRow>? rows;
    int? count;

    LoanInstallmentModel({
        this.rows,
        this.count,
    });

    factory LoanInstallmentModel.fromJson(Map<String, dynamic> json) => LoanInstallmentModel(
        rows: json["rows"] == null ? [] : List<LoanInstallmentRow>.from(json["rows"]!.map((x) => LoanInstallmentRow.fromJson(x))),
        count: json["count"],
    );

    Map<String, dynamic> toJson() => {
        "rows": rows == null ? [] : List<dynamic>.from(rows!.map((x) => x.toJson())),
        "count": count,
    };
}

class LoanInstallmentRow {
    String? id;
    String? paymentStatus;
    String? emiStatus;
    String? paidDate;
    int? emiAmount;
    String? dueDate;
    String? customer;
    String? loanApplication;
    String? tenant;
    String? createdBy;
    String? updatedBy;
    String? createdAt;
    String? updatedAt;
    int? v;
    String? rowId;

    LoanInstallmentRow({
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
        this.rowId,
    });

    factory LoanInstallmentRow.fromJson(Map<String, dynamic> json) => LoanInstallmentRow(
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
        rowId: json["id"],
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
        "id": rowId,
    };
}
