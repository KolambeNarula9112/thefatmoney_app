class StockPriceModel {
  String? securityId;
  String? exchange;
  num? cp;
  num? changeInAbsoluteValue;
  num? lastPrice;
  num? currentPrice;
  num? lowPrice;
  num? highPrice;
  num? openPrice;
  num? volume;
  String? updateDate;

  StockPriceModel({
    this.securityId,
    this.exchange,
    this.cp,
    this.changeInAbsoluteValue,
    this.lastPrice,
    this.currentPrice,
    this.lowPrice,
    this.highPrice,
    this.openPrice,
    this.volume,
    this.updateDate,
  });

  factory StockPriceModel.fromJson(Map<String, dynamic> json) =>
      StockPriceModel(
        securityId: json["securityId"],
        exchange: json["exchange"],
        cp: json["cp"],
        changeInAbsoluteValue: json["changeInAbsoluteValue"],
        lastPrice: json["lastPrice"],
        currentPrice: json["currentPrice"],
        lowPrice: json["lowPrice"],
        highPrice: json["highPrice"],
        openPrice: json["openPrice"],
        volume: json["volume"],
        updateDate: json["updateDate"],
      );

  Map<String, dynamic> toJson() => {
        "securityId": securityId,
        "exchange": exchange,
        "cp": cp,
        "changeInAbsoluteValue": changeInAbsoluteValue,
        "lastPrice": lastPrice,
        "currentPrice": currentPrice,
        "lowPrice": lowPrice,
        "highPrice": highPrice,
        "openPrice": openPrice,
        "volume": volume,
        "updateDate": updateDate,
      };
}

class TimeSeriesModel {
  List<StockPriceTimeSery>? rows;
  int? count;

  TimeSeriesModel({
    this.rows,
    this.count,
  });

  factory TimeSeriesModel.fromJson(Map<String, dynamic> json) =>
      TimeSeriesModel(
        rows: json["rows"] == null
            ? []
            : List<StockPriceTimeSery>.from(
                json["rows"]!.map((x) => StockPriceTimeSery.fromJson(x))),
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "rows": rows == null
            ? []
            : List<dynamic>.from(rows!.map((x) => x.toJson())),
        "count": count,
      };
}

class StockPriceTimeSery {
  String? date;
  double? open;
  double? high;
  double? low;
  double? close;
  int? volume;

  StockPriceTimeSery({
    this.date,
    this.open,
    this.high,
    this.low,
    this.close,
    this.volume,
  });

  factory StockPriceTimeSery.fromJson(Map<String, dynamic> json) =>
      StockPriceTimeSery(
        date: json["date"],
        open: json["open"]?.toDouble(),
        high: json["high"]?.toDouble(),
        low: json["low"]?.toDouble(),
        close: json["close"]?.toDouble(),
        volume: json["volume"],
      );

  Map<String, dynamic> toJson() => {
        "date": date,
        "open": open,
        "high": high,
        "low": low,
        "close": close,
        "volume": volume,
      };
}

class StockAnalysisChartModel {
  String? id;
  String? type;
  String? timPeriod;
  List<String>? attributes;
  List<String>? attributeLabels;
  DateTime? date;

  StockAnalysisChartModel({
    this.id,
    this.type,
    this.timPeriod,
    this.attributes,
    this.attributeLabels,
    this.date,
  });

  factory StockAnalysisChartModel.fromJson(Map<String, dynamic> json) =>
      StockAnalysisChartModel(
        id: json["id"],
        type: json["type"],
        timPeriod: json["timPeriod"],
        attributes: json["attributes"] == null
            ? []
            : List<String>.from(json["attributes"]!.map((x) => x)),
        attributeLabels: json["attributeLabels"] == null
            ? []
            : List<String>.from(json["attributeLabels"]!.map((x) => x)),
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "type": type,
        "timPeriod": timPeriod,
        "attributes": attributes == null
            ? []
            : List<dynamic>.from(attributes!.map((x) => x)),
        "attributeLabels": attributeLabels == null
            ? []
            : List<dynamic>.from(attributeLabels!.map((x) => x)),
        "date":
            "${date!.year.toString().padLeft(4, '0')}-${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')}",
      };
}

class StockDatas {
  String? securityId;
  double? currentPrice;
  double? cp;
  double? marketCap;
  String? industry;
  double? buyWeightage;
  double? closePrice;

  StockDatas({
    this.securityId,
    this.currentPrice,
    this.cp,
    this.marketCap,
    this.industry,
    this.buyWeightage,
    this.closePrice,
  });

  factory StockDatas.fromJson(Map<String, dynamic> json) => StockDatas(
        securityId: json["securityId"],
        currentPrice: json["currentPrice"]?.toDouble(),
        cp: json["cp"]?.toDouble(),
        marketCap: json["marketCap"]?.toDouble(),
        industry: json["industry"],
        buyWeightage: json["buyWeightage"]?.toDouble(),
        closePrice: json["closePrice"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "securityId": securityId,
        "currentPrice": currentPrice,
        "cp": cp,
        "marketCap": marketCap,
        "industry": industry,
        "buyWeightage": buyWeightage,
        "closePrice": closePrice,
      };
}
