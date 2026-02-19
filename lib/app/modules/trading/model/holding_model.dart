class HoldingModel {
  String? id;
  String? entity;
  String? configurationId;
  String? tenant;
  String? createdBy;
  String? updatedBy;
  DateTime? createdAt;
  DateTime? updatedAt;
  num? v;
  String? holdingModelId;
  num? pnlPct;
  num? pnl;
  num? currentValue;
  num? investedValue;
  String? brokerName;
  List<InstrumentModel>? holdingStocks;

  HoldingModel({
    this.id,
    this.entity,
    this.configurationId,
    this.tenant,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.holdingModelId,
    this.pnlPct,
    this.pnl,
    this.currentValue,
    this.investedValue,
    this.brokerName,
    this.holdingStocks,
  });

  factory HoldingModel.fromJson(Map<String, dynamic> json) => HoldingModel(
        id: json["_id"],
        entity: json["entity"],
        configurationId: json["configurationId"],
        tenant: json["tenant"],
        createdBy: json["createdBy"],
        updatedBy: json["updatedBy"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        holdingModelId: json["id"],
        pnlPct: json["pnlPct"],
        pnl: json["pnl"],
        currentValue: json["currentValue"],
        investedValue: json["investedValue"],
        brokerName: json["brokerName"],
        holdingStocks: json["holdingStocks"] == null
            ? []
            : List<InstrumentModel>.from(
                json["holdingStocks"]!.map((x) => InstrumentModel.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "entity": entity,
        "configurationId": configurationId,
        "tenant": tenant,
        "createdBy": createdBy,
        "updatedBy": updatedBy,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "id": holdingModelId,
        "pnlPct": pnlPct,
        "pnl": pnl,
        "currentValue": currentValue,
        "investedValue": investedValue,
        "brokerName": brokerName,
        "holdingStocks": holdingStocks == null
            ? []
            : List<dynamic>.from(holdingStocks!.map((x) => x.toJson())),
      };
}

class InstrumentModel {
  String? id;
  String? entity;
  String? configurationId;
  String? tenant;
  String? createdBy;
  String? updatedBy;
  DateTime? createdAt;
  DateTime? updatedAt;
  num? v;
  String? instrumentModelId;
  num? closePrice;
  num? cp;
  num? price;
  dynamic delistedDate;
  bool? delisted;
  dynamic stdDevOfReturn;
  bool? predictException;
  bool? fundamentalException;
  bool? techException;
  bool? nseStock;
  bool? niftyStock;
  bool? worldStock;
  dynamic updateDate;
  String? industry;
  dynamic fundamentalCode;
  dynamic nseCode;
  dynamic bseCode;
  String? securityId;
  String? name;
  String? isin;
  num? fiftyDaysMa;
  num? oscillator;
  num? adx;
  num? ebitda;
  num? earnings;
  num? marketCap;
  num? currentPrice;

  InstrumentModel({
    this.id,
    this.entity,
    this.configurationId,
    this.tenant,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.instrumentModelId,
    this.closePrice,
    this.cp,
    this.price,
    this.delistedDate,
    this.delisted,
    this.stdDevOfReturn,
    this.predictException,
    this.fundamentalException,
    this.techException,
    this.nseStock,
    this.niftyStock,
    this.worldStock,
    this.updateDate,
    this.industry,
    this.fundamentalCode,
    this.nseCode,
    this.bseCode,
    this.securityId,
    this.name,
    this.isin,
    this.fiftyDaysMa,
    this.oscillator,
    this.adx,
    this.ebitda,
    this.earnings,
    this.marketCap,
    this.currentPrice,
  });

  factory InstrumentModel.fromJson(Map<String, dynamic> json) =>
      InstrumentModel(
        id: json["_id"],
        entity: json["entity"],
        configurationId: json["configurationId"],
        tenant: json["tenant"],
        createdBy: json["createdBy"],
        updatedBy: json["updatedBy"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        instrumentModelId: json["id"],
        closePrice: json["closePrice"],
        cp: json["cp"],
        price: json["price"],
        delistedDate: json["delistedDate"],
        delisted: json["delisted"],
        stdDevOfReturn: json["stdDevOfReturn"],
        predictException: json["predictException"],
        fundamentalException: json["fundamentalException"],
        techException: json["techException"],
        nseStock: json["nseStock"],
        niftyStock: json["niftyStock"],
        worldStock: json["worldStock"],
        updateDate: json["updateDate"],
        industry: json["industry"],
        fundamentalCode: json["fundamentalCode"],
        nseCode: json["nseCode"],
        bseCode: json["bseCode"],
        securityId: json["securityId"],
        name: json["name"],
        isin: json["isin"],
        fiftyDaysMa: json["fiftyDaysMa"],
        oscillator: json["oscillator"],
        adx: json["adx"],
        ebitda: json["ebitda"],
        earnings: json["earnings"],
        marketCap: json["marketCap"],
        currentPrice: json["currentPrice"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "entity": entity,
        "configurationId": configurationId,
        "tenant": tenant,
        "createdBy": createdBy,
        "updatedBy": updatedBy,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "id": instrumentModelId,
        "closePrice": closePrice,
        "cp": cp,
        "price": price,
        "delistedDate": delistedDate,
        "delisted": delisted,
        "stdDevOfReturn": stdDevOfReturn,
        "predictException": predictException,
        "fundamentalException": fundamentalException,
        "techException": techException,
        "nseStock": nseStock,
        "niftyStock": niftyStock,
        "worldStock": worldStock,
        "updateDate": updateDate,
        "industry": industry,
        "fundamentalCode": fundamentalCode,
        "nseCode": nseCode,
        "bseCode": bseCode,
        "securityId": securityId,
        "name": name,
        "isin": isin,
        "fiftyDaysMa": fiftyDaysMa,
        "oscillator": oscillator,
        "adx": adx,
        "ebitda": ebitda,
        "earnings": earnings,
        "marketCap": marketCap,
        "currentPrice": currentPrice,
      };
}
