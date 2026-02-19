// class PostLoanApplicationBody {
//   Data? data;
//
//   PostLoanApplicationBody({this.data});
//
//   PostLoanApplicationBody.fromJson(Map<String, dynamic> json) {
//     data = json['data'] != null ? new Data.fromJson(json['data']) : null;
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     if (this.data != null) {
//       data['data'] = this.data!.toJson();
//     }
//     return data;
//   }
// }
//
// class Data {
//   String? purpose;
//   int? amount;
//   int? period;
//   double? closureAmount;
//   List<Null>? collateral;
//   String? status;
//   LoanPlan? loanPlan;
//   bool? optInsurance;
//
//   Data(
//       {this.purpose,
//         this.amount,
//         this.period,
//         this.closureAmount,
//         this.collateral,
//         this.status,
//         this.loanPlan,
//         this.optInsurance});
//
//   Data.fromJson(Map<String, dynamic> json) {
//     purpose = json['purpose'];
//     amount = json['amount'];
//     period = json['period'];
//     closureAmount = json['closureAmount'];
//     if (json['collateral'] != null) {
//       collateral = <Null>[];
//       json['collateral'].forEach((v) {
//         collateral!.add(new Null.fromJson(v));
//       });
//     }
//     status = json['status'];
//     loanPlan = json['loanPlan'] != null
//         ? new LoanPlan.fromJson(json['loanPlan'])
//         : null;
//     optInsurance = json['optInsurance'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['purpose'] = this.purpose;
//     data['amount'] = this.amount;
//     data['period'] = this.period;
//     data['closureAmount'] = this.closureAmount;
//     if (this.collateral != null) {
//       data['collateral'] = this.collateral!.map((v) => v.toJson()).toList();
//     }
//     data['status'] = this.status;
//     if (this.loanPlan != null) {
//       data['loanPlan'] = this.loanPlan!.toJson();
//     }
//     data['optInsurance'] = this.optInsurance;
//     return data;
//   }
// }
//
// class LoanPlan {
//   bool? isActive;
//   bool? optInsurance;
//   bool? isSecuredLoan;
//   String? sId;
//   Null? identifier;
//   int? maxDays;
//   int? minDays;
//   int? maxLendingAmount;
//   int? minLendingAmount;
//   int? interestPerMonth;
//   String? planName;
//   String? tenant;
//   String? createdBy;
//   String? updatedBy;
//   String? createdAt;
//   String? updatedAt;
//   int? iV;
//   int? insuranceAmount;
//   String? id;
//   String? periodType;
//
//   LoanPlan(
//       {this.isActive,
//         this.optInsurance,
//         this.isSecuredLoan,
//         this.sId,
//         this.identifier,
//         this.maxDays,
//         this.minDays,
//         this.maxLendingAmount,
//         this.minLendingAmount,
//         this.interestPerMonth,
//         this.planName,
//         this.tenant,
//         this.createdBy,
//         this.updatedBy,
//         this.createdAt,
//         this.updatedAt,
//         this.iV,
//         this.insuranceAmount,
//         this.id,
//         this.periodType});
//
//   LoanPlan.fromJson(Map<String, dynamic> json) {
//     isActive = json['isActive'];
//     optInsurance = json['optInsurance'];
//     isSecuredLoan = json['isSecuredLoan'];
//     sId = json['_id'];
//     identifier = json['identifier'];
//     maxDays = json['maxDays'];
//     minDays = json['minDays'];
//     maxLendingAmount = json['maxLendingAmount'];
//     minLendingAmount = json['minLendingAmount'];
//     interestPerMonth = json['interestPerMonth'];
//     planName = json['planName'];
//     tenant = json['tenant'];
//     createdBy = json['createdBy'];
//     updatedBy = json['updatedBy'];
//     createdAt = json['createdAt'];
//     updatedAt = json['updatedAt'];
//     iV = json['__v'];
//     insuranceAmount = json['insuranceAmount'];
//     id = json['id'];
//     periodType = json['periodType'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['isActive'] = this.isActive;
//     data['optInsurance'] = this.optInsurance;
//     data['isSecuredLoan'] = this.isSecuredLoan;
//     data['_id'] = this.sId;
//     data['identifier'] = this.identifier;
//     data['maxDays'] = this.maxDays;
//     data['minDays'] = this.minDays;
//     data['maxLendingAmount'] = this.maxLendingAmount;
//     data['minLendingAmount'] = this.minLendingAmount;
//     data['interestPerMonth'] = this.interestPerMonth;
//     data['planName'] = this.planName;
//     data['tenant'] = this.tenant;
//     data['createdBy'] = this.createdBy;
//     data['updatedBy'] = this.updatedBy;
//     data['createdAt'] = this.createdAt;
//     data['updatedAt'] = this.updatedAt;
//     data['__v'] = this.iV;
//     data['insuranceAmount'] = this.insuranceAmount;
//     data['id'] = this.id;
//     data['periodType'] = this.periodType;
//     return data;
//   }
// }
