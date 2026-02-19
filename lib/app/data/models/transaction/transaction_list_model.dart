
class TransactionsListModel {
  int? offset;
  int? limit;
  int? count;
  List<TransactionModel>? rows;

  TransactionsListModel({this.offset, this.limit, this.count, this.rows});

  TransactionsListModel.fromJson(Map<String, dynamic> json) {
    offset = json['offset'];
    limit = json['limit'];
    count = json['count'];
    if (json['rows'] != null) {
      rows = <TransactionModel>[];
      json['rows'].forEach((v) {
        rows!.add(new TransactionModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['offset'] = this.offset;
    data['limit'] = this.limit;
    data['count'] = this.count;
    if (this.rows != null) {
      data['rows'] = this.rows!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class TransactionModel {
  String? id;
  bool? isCredit;
  String? reference;
  String? paymentMethod;
  String? remark;
  String? description;
  String? productId;
  String? productName;
  String? sku;
  String? payerId;
  String? payerName;
  String? payeeId;
  String? payeeName;
  String? onBehalfOfId;
  String? onBehalfOfName;
  String? additionalData;
  String? transactionDate;
  String? createdAt;
  String? updatedAt;
  String? transactionTypeIdentifier;
  String? tenantId;
  String? createdById;
  String? updatedById;
  String? currency;
  TransactionTypeDetail? transactionTypeDetail;
  // CurrencyDetail? currencyDetail;
  double? amount;
  String? baseTransaction;
  String? partnerLevelTypeIdentifier;
  // Metadata? metadata;

  TransactionModel(
      {this.id,
        this.isCredit,
        this.reference,
        this.paymentMethod,
        this.remark,
        this.description,
        this.productId,
        this.productName,
        this.sku,
        this.payerId,
        this.payerName,
        this.payeeId,
        this.payeeName,
        this.onBehalfOfId,
        this.onBehalfOfName,
        this.additionalData,
        this.transactionDate,
        this.createdAt,
        this.updatedAt,
        this.transactionTypeIdentifier,
        this.tenantId,
        this.createdById,
        this.updatedById,
        this.currency,
        this.transactionTypeDetail,
        // this.currencyDetail,
        this.amount,
        this.baseTransaction,
        this.partnerLevelTypeIdentifier,
        // this.metadata
      });

  TransactionModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    isCredit = json['isCredit'];
    reference = json['reference'];
    paymentMethod = json['paymentMethod'];
    remark = json['remark'];
    description = json['description'];
    productId = json['productId'];
    productName = json['productName'];
    sku = json['sku'];
    payerId = json['payerId'];
    payerName = json['payerName'];
    payeeId = json['payeeId'];
    payeeName = json['payeeName'];
    onBehalfOfId = json['onBehalfOfId'];
    onBehalfOfName = json['onBehalfOfName'];
    additionalData = json['additionalData'];
    transactionDate = json['transactionDate'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    transactionTypeIdentifier = json['transactionTypeIdentifier'];
    tenantId = json['tenantId'];
    createdById = json['createdById'];
    updatedById = json['updatedById'];
    currency = json['currency'];
    transactionTypeDetail = json['transactionTypeDetail'] != null
        ? new TransactionTypeDetail.fromJson(json['transactionTypeDetail'])
        : null;
    // currencyDetail = json['currencyDetail'] != null
    //     ? new CurrencyDetail.fromJson(json['currencyDetail'])
    //     : null;
    amount = json['amount'];
    baseTransaction = json['baseTransaction'];
    partnerLevelTypeIdentifier = json['partnerLevelTypeIdentifier'];
    // metadata = json['metadata'] != null
    //     ? new Metadata.fromJson(json['metadata'])
    //     : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['isCredit'] = this.isCredit;
    data['reference'] = this.reference;
    data['paymentMethod'] = this.paymentMethod;
    data['remark'] = this.remark;
    data['description'] = this.description;
    data['productId'] = this.productId;
    data['productName'] = this.productName;
    data['sku'] = this.sku;
    data['payerId'] = this.payerId;
    data['payerName'] = this.payerName;
    data['payeeId'] = this.payeeId;
    data['payeeName'] = this.payeeName;
    data['onBehalfOfId'] = this.onBehalfOfId;
    data['onBehalfOfName'] = this.onBehalfOfName;
    data['additionalData'] = this.additionalData;
    data['transactionDate'] = this.transactionDate;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['transactionTypeIdentifier'] = this.transactionTypeIdentifier;
    data['tenantId'] = this.tenantId;
    data['createdById'] = this.createdById;
    data['updatedById'] = this.updatedById;
    data['currency'] = this.currency;
    if (this.transactionTypeDetail != null) {
      data['transactionTypeDetail'] = this.transactionTypeDetail!.toJson();
    }
    // if (this.currencyDetail != null) {
    //   data['currencyDetail'] = this.currencyDetail!.toJson();
    // }
    data['amount'] = this.amount;
    data['baseTransaction'] = this.baseTransaction;
    data['partnerLevelTypeIdentifier'] = this.partnerLevelTypeIdentifier;
    // if (this.metadata != null) {
    //   data['metadata'] = this.metadata!.toJson();
    // }
    return data;
  }
}

class TransactionTypeDetail {
  String? id;
  String? identifier;
  String? name;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;
  String? createdById;
  String? updatedById;
  bool? isActive;
  List<String>? identifierAlias;
  String? partnerId;

  TransactionTypeDetail(
      {this.id,
        this.identifier,
        this.name,
        this.createdAt,
        this.updatedAt,
        this.deletedAt,
        this.createdById,
        this.updatedById,
        this.isActive,
        this.identifierAlias,
        this.partnerId});

  TransactionTypeDetail.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    identifier = json['identifier'];
    name = json['name'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    deletedAt = json['deletedAt'];
    createdById = json['createdById'];
    updatedById = json['updatedById'];
    isActive = json['isActive'];
    identifierAlias = json['identifierAlias'].cast<String>();
    partnerId = json['partnerId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['identifier'] = this.identifier;
    data['name'] = this.name;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['deletedAt'] = this.deletedAt;
    data['createdById'] = this.createdById;
    data['updatedById'] = this.updatedById;
    data['isActive'] = this.isActive;
    data['identifierAlias'] = this.identifierAlias;
    data['partnerId'] = this.partnerId;
    return data;
  }
}

class CurrencyDetail {
  String? id;
  String? name;
  bool? isActive;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;
  String? tenantId;
  String? createdById;
  String? updatedById;
  String? iso;

  CurrencyDetail(
      {this.id,
        this.name,
        this.isActive,
        this.createdAt,
        this.updatedAt,
        this.deletedAt,
        this.tenantId,
        this.createdById,
        this.updatedById,
        this.iso,});

  CurrencyDetail.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    isActive = json['isActive'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    deletedAt = json['deletedAt'];
    tenantId = json['tenantId'];
    createdById = json['createdById'];
    updatedById = json['updatedById'];
    iso = json['iso'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['isActive'] = this.isActive;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['deletedAt'] = this.deletedAt;
    data['tenantId'] = this.tenantId;
    data['createdById'] = this.createdById;
    data['updatedById'] = this.updatedById;
    data['iso'] = this.iso;
    return data;
  }
}

class Metadata {
  // AttachmentModel? image;
  String? image;
  bool? bookmark;

  Metadata({this.image, this.bookmark});

  Metadata.fromJson(Map<String, dynamic> json) {
    image = json['image'];
    // image = json['image'] != null
    //     ? new AttachmentModel.fromJson(json['image'])
    //     : null;
    bookmark = json['bookmark'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['image'] = this.image;
    // if (this.image != null) {
    //   data['image'] = this.image!.toJson();
    // }
    data['bookmark'] = this.bookmark;
    return data;
  }
}
