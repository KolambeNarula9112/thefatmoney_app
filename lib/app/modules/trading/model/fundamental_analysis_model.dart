class FundamentalAnalysisModel {
  List<FundamentalAnalysisData>? rows;
  int? count;

  FundamentalAnalysisModel({
    this.rows,
    this.count,
  });

  factory FundamentalAnalysisModel.fromJson(Map<String, dynamic> json) =>
      FundamentalAnalysisModel(
        rows: json["rows"] == null
            ? []
            : List<FundamentalAnalysisData>.from(
                json["rows"]!.map((x) => FundamentalAnalysisData.fromJson(x))),
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "rows": rows == null
            ? []
            : List<dynamic>.from(rows!.map((x) => x.toJson())),
        "count": count,
      };
}

class FundamentalAnalysisData {
  String? label;
  String? value;

  FundamentalAnalysisData({
    this.label,
    this.value,
  });

  factory FundamentalAnalysisData.fromJson(Map<String, dynamic> json) =>
      FundamentalAnalysisData(
        label: json["label"],
        value: json["value"],
      );

  Map<String, dynamic> toJson() => {
        "label": label,
        "value": value,
      };
}
