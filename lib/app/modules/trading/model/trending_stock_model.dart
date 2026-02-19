class TopGainersResponse {
  List<TopGainersData>? rows;
  int? count;

  TopGainersResponse({
    this.rows,
    this.count,
  });

  factory TopGainersResponse.fromJson(Map<String, dynamic> json) =>
      TopGainersResponse(
        rows: json["rows"] == null
            ? []
            : List<TopGainersData>.from(json["rows"]!.map((x) => TopGainersData.fromJson(x))),
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "rows": rows == null
            ? []
            : List<dynamic>.from(rows!.map((x) => x.toJson())),
        "count": count,
      };
}

class TopGainersData {
  String? id;
  String? bseCode;
  String? industry;
  String? isin;
  String? name;
  String? nseCode;
  String? symbol;
  String? exchange;
  num? ltp;
  num? prevClose;
  num? pnl;
  num? pnlPct;

  TopGainersData({
    this.id,
    this.bseCode,
    this.industry,
    this.isin,
    this.name,
    this.nseCode,
    this.symbol,
    this.exchange,
    this.ltp,
    this.prevClose,
    this.pnl,
    this.pnlPct,
  });

  factory TopGainersData.fromJson(Map<String, dynamic> json) => TopGainersData(
        id: json["_id"],
        bseCode: json["bseCode"],
        industry: json["industry"],
        isin: json["isin"],
        name: json["name"],
        nseCode: json["nseCode"],
        symbol: json["symbol"],
        exchange: json["exchange"],
        ltp: json["ltp"],
        prevClose: json["prevClose"],
        pnl: json["pnl"],
        pnlPct: json["pnlPct"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "bseCode": bseCode,
        "industry": industry,
        "isin": isin,
        "name": name,
        "nseCode": nseCode,
        "symbol": symbol,
        "exchange": exchange,
        "ltp": ltp,
        "prevClose": prevClose,
        "pnl": pnl,
        "pnlPct": pnlPct,
      };
}
