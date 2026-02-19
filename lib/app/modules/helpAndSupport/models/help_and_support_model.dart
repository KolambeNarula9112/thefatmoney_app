class HelpAndSupportModel {
  List<HelpAndSupportRow>? rows;
  int? count;

  HelpAndSupportModel({this.rows, this.count});

  HelpAndSupportModel.fromJson(Map<String, dynamic> json) {
    if (json['rows'] != null) {
      rows = List<HelpAndSupportRow>.from(
        json['rows'].map((x) => HelpAndSupportRow.fromJson(x)),
      );
    }
    count = json['count'];
  }

  Map<String, dynamic> toJson() => {
        'rows': rows?.map((x) => x.toJson()).toList(),
        'count': count,
      };
}

class HelpAndSupportRow {
  String? id;
  UserId? userId;
  String? productType;
  String? query;
  List<ScreenShot>? screenShots;
  String? status;
  String? tenant;
  String? createdAt;
  String? updatedAt;
  List<String>? remarks;

  HelpAndSupportRow({
    this.id,
    this.userId,
    this.productType,
    this.query,
    this.screenShots,
    this.status,
    this.tenant,
    this.createdAt,
    this.updatedAt,
    this.remarks,
  });

  factory HelpAndSupportRow.fromJson(Map<String, dynamic> json) {
    UserId? userId;
    if (json['userId'] != null && json['userId'] is Map) {
      userId = UserId.fromJson(json['userId']);
    } else if (json['userId'] != null && json['userId'] is String) {
      userId = UserId(id: json['userId']);
    } else if (json['usedId'] != null) {
      userId = UserId(id: json['usedId']);
    }
    List<ScreenShot>? screenShots;
    if (json['screenShots'] != null) {
      if (json['screenShots'] is List) {
        if (json['screenShots'].isNotEmpty && json['screenShots'][0] is String) {
          // List of URLs
          screenShots = List<ScreenShot>.from(
            json['screenShots'].map((url) => ScreenShot(publicUrl: url)),
          );
        } else {
          screenShots = List<ScreenShot>.from(
            json['screenShots'].map((x) => ScreenShot.fromJson(x)),
          );
        }
      }
    }
    String? status = json['status'] ?? json['Status'];
    String? tenant = json['tenant'] ?? json['tenantId'];

    return HelpAndSupportRow(
      id: json['_id'] ?? json['id'],
      userId: userId,
      productType: json['productType'],
      query: json['query'],
      screenShots: screenShots,
      status: status,
      tenant: tenant,
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      remarks: json['remarks'] != null
          ? List<String>.from(json['remarks'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'userId': userId?.toJson(),
        'productType': productType,
        'query': query,
        'screenShots': screenShots?.map((x) => x.toJson()).toList(),
        'status': status,
        'tenant': tenant,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'remarks': remarks,
      };
}

class ScreenShot {
  String? id;
  String? publicUrl;
  String? privateUrl;
  String? name;
  int? sizeInBytes;
  String? tenant;
  String? createdAt;
  String? updatedAt;

  ScreenShot({
    this.id,
    this.publicUrl,
    this.privateUrl,
    this.name,
    this.sizeInBytes,
    this.tenant,
    this.createdAt,
    this.updatedAt,
  });

  factory ScreenShot.fromJson(Map<String, dynamic> json) {
    return ScreenShot(
      id: json['_id'],
      publicUrl: json['publicUrl'],
      privateUrl: json['privateUrl'],
      name: json['name'],
      sizeInBytes: json['sizeInBytes'],
      tenant: json['tenant'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'publicUrl': publicUrl,
        'privateUrl': privateUrl,
        'name': name,
        'sizeInBytes': sizeInBytes,
        'tenant': tenant,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };
}

class UserId {
  String? id;
  String? fullName;
  String? mongoId;

  UserId({this.id, this.fullName, this.mongoId});

  factory UserId.fromJson(Map<String, dynamic> json) {
    return UserId(
      id: json['id'],
      fullName: json['fullName'],
      mongoId: json['_id'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        '_id': mongoId,
      };
}