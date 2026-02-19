class OperatorModel {
  final String? serviceTypeName;
  final List<OperatorData>? data;

  OperatorModel({
    this.serviceTypeName,
    this.data,
  });

  factory OperatorModel.fromJson(Map<String, dynamic> json) => OperatorModel(
        serviceTypeName: json["ServiceTypeName"],
        data: json["data"] == null
            ? []
            : List<OperatorData>.from(
                json["data"]!.map((x) => OperatorData.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "ServiceTypeName": serviceTypeName,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class OperatorData {
  final String? operatorCode;
  final String? operatorName;

  OperatorData({
    this.operatorCode,
    this.operatorName,
  });

  factory OperatorData.fromJson(Map<String, dynamic> json) => OperatorData(
        operatorCode: json["OperatorCode"],
        operatorName: json["OperatorName"],
      );

  Map<String, dynamic> toJson() => {
        "OperatorCode": operatorCode,
        "OperatorName": operatorName,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OperatorData &&
          runtimeType == other.runtimeType &&
          operatorCode == other.operatorCode;

  @override
  int get hashCode => operatorCode.hashCode;
}

