class StockModel {
  String? id;
  String? entity;
  String? configurationId;
  String? tenant;
  String? createdBy;
  String? updatedBy;
  DateTime? createdAt;
  DateTime? updatedAt;
  num? v;
  String? stockModelId;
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

  StockModel({
    this.id,
    this.entity,
    this.configurationId,
    this.tenant,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.stockModelId,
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
  });

  factory StockModel.fromJson(Map<String, dynamic> json) => StockModel(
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
        stockModelId: json["id"],
        closePrice: json["closePrice"],
        cp: json["cp"]?.toDouble(),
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
        "id": stockModelId,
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
      };
}
