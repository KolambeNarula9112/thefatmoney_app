class InstrumentModel {
  List<InstrumentData>? rows;
  int? count;

  InstrumentModel({
    this.rows,
    this.count,
  });

  factory InstrumentModel.fromJson(Map<String, dynamic> json) =>
      InstrumentModel(
        rows: json["rows"] == null
            ? []
            : List<InstrumentData>.from(
                json["rows"]!.map((x) => InstrumentData.fromJson(x))),
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "rows": rows == null
            ? []
            : List<dynamic>.from(rows!.map((x) => x.toJson())),
        "count": count,
      };
}

class InstrumentData {
  String? id;
  String? bseCode;
  String? industry;
  String? isin;
  String? name;
  String? nseCode;
  String? series;
  String? symbol;
  String? type;
  num? ltp;
  num? prevClose;
  String? exchange;
  String? tenant;
  String? createdBy;
  String? updatedBy;
  int? v;
  String? createdAt;
  String? updatedAt;
  String? fincode;
  String? instrumentDataId;
  num? change;
  num? changePct;

  InstrumentData({
    this.id,
    this.bseCode,
    this.industry,
    this.isin,
    this.name,
    this.nseCode,
    this.series,
    this.symbol,
    this.type,
    this.ltp,
    this.prevClose,
    this.exchange,
    this.tenant,
    this.createdBy,
    this.updatedBy,
    this.v,
    this.createdAt,
    this.updatedAt,
    this.fincode,
    this.instrumentDataId,
    this.change,        
    this.changePct, 
  });

  factory InstrumentData.fromJson(Map<String, dynamic> json) => InstrumentData(
        id: json["_id"],
        bseCode: json["bseCode"],
        industry: json["industry"],
        isin: json["isin"],
        name: json["name"],
        nseCode: json["nseCode"],
        series: json["series"],
        symbol: json["symbol"],
        type: json["type"],
        ltp: json["ltp"],
        prevClose: json["prevClose"],
        exchange: json["exchange"],
        tenant: json["tenant"],
        createdBy: json["createdBy"],
        updatedBy: json["updatedBy"],
        v: json["__v"],
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
        fincode: json["fincode"],
        instrumentDataId: json["id"],
        change: json["change"],
        changePct: json["changePct"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "bseCode": bseCode,
        "industry": industry,
        "isin": isin,
        "name": name,
        "nseCode": nseCode,
        "series": series,
        "symbol": symbol,
        "type": type,
        "ltp": ltp,
        "prevClose": prevClose,
        "exchange": exchange,
        "tenant": tenant,
        "createdBy": createdBy,
        "updatedBy": updatedBy,
        "__v": v,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "fincode": fincode,
        "id": instrumentDataId,
      };
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InstrumentData &&
          runtimeType == other.runtimeType &&
          symbol == other.symbol;

  @override
  int get hashCode => symbol.hashCode;
}
