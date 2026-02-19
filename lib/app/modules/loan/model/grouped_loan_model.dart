class GroupedLoanModel {
  List<LoanApplications>? loanApplications;
  String? pendingAmount;
  String? paidAmount;
  String? totalAmount;
  String? averageRateInterest;

  GroupedLoanModel(
      {this.loanApplications,
        this.pendingAmount,
        this.paidAmount,
        this.totalAmount,
        this.averageRateInterest});

  GroupedLoanModel.fromJson(Map<String, dynamic> json) {
    if (json['loanApplications'] != null) {
      loanApplications = <LoanApplications>[];
      json['loanApplications'].forEach((v) {
        loanApplications!.add(new LoanApplications.fromJson(v));
      });
    }
    pendingAmount = json['pendingAmount'];
    paidAmount = json['paidAmount'];
    totalAmount = json['totalAmount'];
    averageRateInterest = json['averageRateInterest'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.loanApplications != null) {
      data['loanApplications'] =
          this.loanApplications!.map((v) => v.toJson()).toList();
    }
    data['pendingAmount'] = this.pendingAmount;
    data['paidAmount'] = this.paidAmount;
    data['totalAmount'] = this.totalAmount;
    data['averageRateInterest'] = this.averageRateInterest;
    return data;
  }
}

class LoanApplications {
  String? id;
  num? totalLoanAmount;
  num? totalPendingAmount;
  num? totalPaidAmount;

  LoanApplications(
      {this.id,
        this.totalLoanAmount,
        this.totalPendingAmount,
        this.totalPaidAmount});

  LoanApplications.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    totalLoanAmount = json['totalLoanAmount'];
    totalPendingAmount = json['totalPendingAmount'];
    totalPaidAmount = json['totalPaidAmount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['totalLoanAmount'] = this.totalLoanAmount;
    data['totalPendingAmount'] = this.totalPendingAmount;
    data['totalPaidAmount'] = this.totalPaidAmount;
    return data;
  }
}
