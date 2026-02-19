class MobilePlanModel {
  final String? status;
  final List<PlanDescription>? planDescription;

  MobilePlanModel({
    this.status,
    this.planDescription,
  });

  factory MobilePlanModel.fromJson(Map<String, dynamic> json) =>
      MobilePlanModel(
        status: json["Status"],
        planDescription: json["PlanDescription"] == null
            ? []
            : List<PlanDescription>.from(json["PlanDescription"]!
                .map((x) => PlanDescription.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "Status": status,
        "PlanDescription": planDescription == null
            ? []
            : List<dynamic>.from(planDescription!.map((x) => x.toJson())),
      };
}

class PlanDescription {
  final String? id;
  final String? operatorId;
  final String? circleId;
  final String? rechargeAmount;
  final String? rechargeTalktime;
  final String? rechargeValidity;
  final String? rechargeShortDesc;
  final String? rechargeLongDesc;
  final RechargeType? rechargeType;

  PlanDescription({
    this.id,
    this.operatorId,
    this.circleId,
    this.rechargeAmount,
    this.rechargeTalktime,
    this.rechargeValidity,
    this.rechargeShortDesc,
    this.rechargeLongDesc,
    this.rechargeType,
  });

  factory PlanDescription.fromJson(Map<String, dynamic> json) =>
      PlanDescription(
        id: json["id"],
        operatorId: json["operator_id"],
        circleId: json["circle_id"],
        rechargeAmount: json["recharge_amount"],
        rechargeTalktime: json["recharge_talktime"],
        rechargeValidity: json["recharge_validity"],
        rechargeShortDesc: json["recharge_short_desc"],
        rechargeLongDesc: json["recharge_long_desc"],
        rechargeType: rechargeTypeValues.map[json["recharge_type"]],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "operator_id": operatorId,
        "circle_id": circleId,
        "recharge_amount": rechargeAmount,
        "recharge_talktime": rechargeTalktime,
        "recharge_validity": rechargeValidity,
        "recharge_short_desc": rechargeShortDesc,
        "recharge_long_desc": rechargeLongDesc,
        "recharge_type": rechargeTypeValues.reverse[rechargeType],
      };
}

class RechargeUserInfo {
  final String mobileNo;
  final String name;

  RechargeUserInfo({
    required this.mobileNo,
    required this.name,
  });

  factory RechargeUserInfo.fromJson(Map<String, String> json) {
    return RechargeUserInfo(
      mobileNo: json['mobileNo'] ?? '',
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "mobileno": mobileNo,
      "name": name,
    };
  }
}

enum RechargeType { DATA, FULLTT, PLAN_VOUCHER, STV, TOPUP }

final rechargeTypeValues = EnumValues({
  "DATA": RechargeType.DATA,
  "FULLTT": RechargeType.FULLTT,
  "PlanVoucher": RechargeType.PLAN_VOUCHER,
  "STV": RechargeType.STV,
  "TOPUP": RechargeType.TOPUP
});

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}
