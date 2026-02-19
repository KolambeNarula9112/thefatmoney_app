// To parse this JSON data, do
//
//     final userModel = userModelFromJson(jsonString);

import 'dart:convert';

import '../attachment/attachment_model.dart';

UserModel userModelFromJson(String str) => UserModel.fromJson(json.decode(str));

String userModelToJson(UserModel data) => json.encode(data.toJson());

class UserModel {
  bool? emailVerified;
  String? id;
  String? email;
  String? firstName;
  String? lastName;
  String? phoneNumber;
  String? fullName;
  String? nickName;
  List<AttachmentModel> avatars;
  List<TenantElement> tenants;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  String? userModelId;
  ExchangeRates? exchangeRates;
  bool? isKYCVerified;
  String? pan;
  String? dob;
  List<String>? personas;
  bool? isGoogleAuthPresent;
  List<Channels>? channels;
  String? iPAddress;
  Location? location;
  bool? isTermsAndConditionsAccepted;
  String? mailLastSyncup;
  String? smsLastSyncup;
  String? userType;
  String? referralCode;

  UserModel({
    this.emailVerified,
    this.id,
    this.email,
    this.firstName,
    this.lastName,
    this.phoneNumber,
    this.fullName,
    this.nickName,
    required this.avatars,
    required this.tenants,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.userModelId,
    this.exchangeRates,
    this.isKYCVerified,
    this.pan,
    this.dob,
    this.personas,
    this.isGoogleAuthPresent,
    this.channels,
    this.iPAddress,
    this.location,
    this.isTermsAndConditionsAccepted,
    this.mailLastSyncup,
    this.smsLastSyncup,
    this.userType,
    this.referralCode,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        emailVerified: json["emailVerified"],
        id: json["_id"],
        email: json["email"],
        firstName: json["firstName"],
        lastName: json["lastName"],
        phoneNumber: json["phoneNumber"],
        fullName: json["fullName"],
        nickName: json["nickName"],
        avatars: List<AttachmentModel>.from(
            json["avatars"].map((x) => AttachmentModel.fromJson(x))),
        tenants: List<TenantElement>.from(
            json["tenants"].map((x) => TenantElement.fromJson(x))),
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        v: (json["__v"] as num).toInt(),
        userModelId: json["id"],
        exchangeRates: json['exchangeRates'] != null
            ? new ExchangeRates.fromJson(json['exchangeRates'])
            : null,
        isKYCVerified: json["isKYCVerified"],
        pan: json["panNumber"],
        dob: json["dob"],
        personas: json["personas"] != null
            ? List<String>.from(json["personas"].map((x) => x))
            : null,
        isGoogleAuthPresent: json["isGoogleAuthPresent"],
        channels: json["channels"] == null
            ? []
            : List<Channels>.from(
                json["channels"]!.map((x) => Channels.fromJson(x))),
        iPAddress: json["iPAddress"],
        location: json["location"] != null
            ? Location.fromJson(json["location"])
            : null,
        isTermsAndConditionsAccepted: json["isTermsAndConditionsAccepted"],
        mailLastSyncup: json["mailLastSyncup"],
        smsLastSyncup: json["smsLastSyncup"],
        userType: json["userType"],
        referralCode: json["referralCode"],
      );

  Map<String, dynamic> toJson() => {
        "emailVerified": emailVerified,
        "_id": id,
        "email": email,
        "firstName": firstName,
        "lastName": lastName,
        "phoneNumber": phoneNumber,
        "fullName": fullName,
        "nickName": nickName,
        "avatars": List<AttachmentModel>.from((avatars ?? []).map((x) => x)),
        "tenants": List<dynamic>.from((tenants ?? []).map((x) => x.toJson())),
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "id": userModelId,
        "exchangeRates": exchangeRates?.toJson(),
        "isKYCVerified": isKYCVerified,
        "pan": pan,
        "dob": dob,
        "personas": personas != null
            ? List<String>.from(personas!.map((x) => x))
            : null,
        "isGoogleAuthPresent": isGoogleAuthPresent,
        "channels": channels == null
            ? []
            : List<dynamic>.from(channels!.map((x) => x.toJson())),
        "iPAddress": iPAddress,
        "location": location?.toJson(),
        "isTermsAndConditionsAccepted": isTermsAndConditionsAccepted,
        "mailLastSyncup": mailLastSyncup,
        "smsLastSyncup": smsLastSyncup,
        "userType": userType,
        "referralCode": referralCode,
      };
}

class TenantElement {
  List<dynamic> roles;
  String id;
  TenantTenant tenant;
  String status;
  DateTime updatedAt;
  DateTime createdAt;
  String tenantId;

  TenantElement({
    required this.roles,
    required this.id,
    required this.tenant,
    required this.status,
    required this.updatedAt,
    required this.createdAt,
    required this.tenantId,
  });

  factory TenantElement.fromJson(Map<String, dynamic> json) => TenantElement(
        roles: List<dynamic>.from(json["roles"].map((x) => x)),
        id: json["_id"],
        tenant: TenantTenant.fromJson(json["tenant"]),
        status: json["status"],
        updatedAt: DateTime.parse(json["updatedAt"]),
        createdAt: DateTime.parse(json["createdAt"]),
        tenantId: json["id"],
      );

  Map<String, dynamic> toJson() => {
        "roles": List<dynamic>.from(roles.map((x) => x)),
        "_id": id,
        "tenant": tenant.toJson(),
        "status": status,
        "updatedAt": updatedAt.toIso8601String(),
        "createdAt": createdAt.toIso8601String(),
        "id": tenantId,
      };
}

class TenantTenant {
  String plan;
  String planStatus;
  String id;
  String name;
  String url;
  String createdBy;
  String updatedBy;
  DateTime createdAt;
  DateTime updatedAt;
  int v;
  String tenantId;
  Settings settings;

  TenantTenant({
    required this.plan,
    required this.planStatus,
    required this.id,
    required this.name,
    required this.url,
    required this.createdBy,
    required this.updatedBy,
    required this.createdAt,
    required this.updatedAt,
    required this.v,
    required this.tenantId,
    required this.settings,
  });

  factory TenantTenant.fromJson(Map<String, dynamic> json) => TenantTenant(
        plan: json["plan"],
        planStatus: json["planStatus"],
        id: json["_id"],
        name: json["name"],
        url: json["url"],
        createdBy: json["createdBy"],
        updatedBy: json["updatedBy"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        tenantId: json["id"],
        settings: Settings.fromJson(json["settings"]),
      );

  Map<String, dynamic> toJson() => {
        "plan": plan,
        "planStatus": planStatus,
        "_id": id,
        "name": name,
        "url": url,
        "createdBy": createdBy,
        "updatedBy": updatedBy,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "__v": v,
        "id": tenantId,
        "settings": settings.toJson(),
      };
}

class Settings {
  String id;
  String theme;
  String tenant;
  String createdBy;
  List<dynamic> backgroundImages;
  List<dynamic> logos;
  DateTime createdAt;
  DateTime updatedAt;
  int v;
  String settingsId;

  Settings({
    required this.id,
    required this.theme,
    required this.tenant,
    required this.createdBy,
    required this.backgroundImages,
    required this.logos,
    required this.createdAt,
    required this.updatedAt,
    required this.v,
    required this.settingsId,
  });

  factory Settings.fromJson(Map<String, dynamic> json) => Settings(
        id: json["_id"],
        theme: json["theme"],
        tenant: json["tenant"],
        createdBy: json["createdBy"],
        backgroundImages:
            List<dynamic>.from(json["backgroundImages"].map((x) => x)),
        logos: List<dynamic>.from(json["logos"].map((x) => x)),
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        settingsId: json["id"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "theme": theme,
        "tenant": tenant,
        "createdBy": createdBy,
        "backgroundImages": List<dynamic>.from(backgroundImages.map((x) => x)),
        "logos": List<dynamic>.from(logos.map((x) => x)),
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "__v": v,
        "id": settingsId,
      };
}

class ExchangeRates {
  double? uSDINR;

  ExchangeRates({this.uSDINR});

  ExchangeRates.fromJson(Map<String, dynamic> json) {
    uSDINR = json['USDINR'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['USDINR'] = uSDINR;
    return data;
  }
}

class Channels {
  String? platform;
  String? version;
  String? deviceToken;
  String? deviceId;

  Channels({this.platform, this.version, this.deviceToken, this.deviceId});

  Channels.fromJson(Map<String, dynamic> json) {
    platform = json['platform'];
    version = json['version'];
    deviceToken = json['deviceToken'];
    deviceId = json['deviceId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['platform'] = platform;
    data['version'] = version;
    data['deviceToken'] = deviceToken;
    data['deviceId'] = deviceId;
    return data;
  }
}

class Location {
  double? lat;
  double? lng;

  Location({
    this.lat,
    this.lng,
  });

  factory Location.fromJson(Map<String, dynamic> json) => Location(
        lat: (json["lat"] as num?)?.toDouble(),
        lng: (json["lng"] as num?)?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "lat": lat,
        "lng": lng,
      };
}
