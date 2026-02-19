class MobileOperatorDetail {
  final String? status;
  final String? operatorCode;
  final String? circleCode;

  MobileOperatorDetail({
    this.status,
    this.operatorCode,
    this.circleCode,
  });

  factory MobileOperatorDetail.fromJson(Map<String, dynamic> json) =>
      MobileOperatorDetail(
        status: json["Status"],
        operatorCode: json["OperatorCode"],
        circleCode: json["CircleCode"],
      );

  Map<String, dynamic> toJson() => {
        "Status": status,
        "OperatorCode": operatorCode,
        "CircleCode": circleCode,
      };
}
