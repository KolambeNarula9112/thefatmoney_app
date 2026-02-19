class UserBrokerAccountModel {
    List<UserBrokerAccountModelRow>? rows;
    int? count;

    UserBrokerAccountModel({
        this.rows,
        this.count,
    });

    factory UserBrokerAccountModel.fromJson(Map<String, dynamic> json) => UserBrokerAccountModel(
        rows: json["rows"] == null ? [] : List<UserBrokerAccountModelRow>.from(json["rows"]!.map((x) => UserBrokerAccountModelRow.fromJson(x))),
        count: json["count"],
    );

    Map<String, dynamic> toJson() => {
        "rows": rows == null ? [] : List<dynamic>.from(rows!.map((x) => x.toJson())),
        "count": count,
    };
}

class UserBrokerAccountModelRow {
    bool? isActive;
    String? id;
    String? userId;
    String? broker;
    String? accountIdentifier;
    String? authCode;
    String? tenant;
    String? createdBy;
    String? updatedBy;
    String? createdAt;
    String? updatedAt;
    int? v;
    String? rowId;

    UserBrokerAccountModelRow({
        this.isActive,
        this.id,
        this.userId,
        this.broker,
        this.accountIdentifier,
        this.authCode,
        this.tenant,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.v,
        this.rowId,
    });

    factory UserBrokerAccountModelRow.fromJson(Map<String, dynamic> json) => UserBrokerAccountModelRow(
        isActive: json["isActive"],
        id: json["_id"],
        userId: json["userId"],
        broker: json["broker"],
        accountIdentifier: json["accountIdentifier"],
        authCode: json["authCode"],
        tenant: json["tenant"],
        createdBy: json["createdBy"],
        updatedBy: json["updatedBy"],
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
        v: json["__v"],
        rowId: json["id"],
    );

    Map<String, dynamic> toJson() => {
        "isActive": isActive,
        "_id": id,
        "userId": userId,
        "broker": broker,
        "accountIdentifier": accountIdentifier,
        "authCode": authCode,
        "tenant": tenant,
        "createdBy": createdBy,
        "updatedBy": updatedBy,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "__v": v,
        "id": rowId,
    };
}
