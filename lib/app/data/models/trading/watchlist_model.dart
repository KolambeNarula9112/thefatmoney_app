class WatchlistResponse {
  List<WatchListData>? rows;
  int? count;

  WatchlistResponse({
    this.rows,
    this.count,
  });

  factory WatchlistResponse.fromJson(Map<String, dynamic> json) =>
      WatchlistResponse(
        rows: json["rows"] == null
            ? []
            : List<WatchListData>.from(
                json["rows"]!.map((x) => WatchListData.fromJson(x))),
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "rows": rows == null
            ? []
            : List<dynamic>.from(rows!.map((x) => x.toJson())),
        "count": count,
      };
}

class WatchListData {
  String? id;
  String? name;
  String? tenant;
  String? createdBy;
  String? updatedBy;
  String? createdAt;
  String? updatedAt;
  int? v;
  List<Instrument>? instruments;
  String? rowId;

  WatchListData({
    this.id,
    this.name,
    this.tenant,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.instruments,
    this.rowId,
  });

  factory WatchListData.fromJson(Map<String, dynamic> json) => WatchListData(
        id: json["_id"],
        name: json["name"],
        tenant: json["tenant"],
        createdBy: json["createdBy"],
        updatedBy: json["updatedBy"],
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
        v: json["__v"],
        instruments: json["instruments"] == null
            ? []
            : List<Instrument>.from(
                json["instruments"]!.map((x) => Instrument.fromJson(x))),
        rowId: json["id"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
        "tenant": tenant,
        "createdBy": createdBy,
        "updatedBy": updatedBy,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "__v": v,
        "instruments": instruments == null
            ? []
            : List<dynamic>.from(instruments!.map((x) => x.toJson())),
        "id": rowId,
      };
}

class Instrument {
  String? symbol;
  String? exchange;
  String? name;
  String? instrumentId;
  num? currentPrice;
  num? change;
  num? changePct;

  Instrument({
    this.symbol,
    this.exchange,
    this.name,
    this.instrumentId,
    this.currentPrice,
    this.change,
    this.changePct,
  });

  factory Instrument.fromJson(Map<String, dynamic> json) => Instrument(
        symbol: json["symbol"],
        exchange: json["exchange"],
        name: json["name"],
        instrumentId: json["instrumentId"],
        currentPrice: json["currentPrice"],
        change: json["change"],
        changePct: json["changePct"],
      );

  Map<String, dynamic> toJson() => {
        "symbol": symbol,
        "exchange": exchange,
        "name": name,
        "instrumentId": instrumentId,
        "currentPrice": currentPrice,
        "change": change,
        "changePct": changePct,
      };
}
