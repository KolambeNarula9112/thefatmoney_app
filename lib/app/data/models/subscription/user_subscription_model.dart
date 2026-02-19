class UserSubscriptionPlanModel {
  DateTime? renewDate;
  String? id;
  String? plan;
  String? paymentId;
  DateTime? startDate;
  String? status;
  String? planIdentifier;
  String? user;
  String? tenant;
  String? createdBy;
  String? updatedBy;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  String? userSubscriptionPlanModelId;

  UserSubscriptionPlanModel({
    this.renewDate,
    this.id,
    this.plan,
    this.paymentId,
    this.startDate,
    this.status,
    this.planIdentifier,
    this.user,
    this.tenant,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.userSubscriptionPlanModelId,
  });

  factory UserSubscriptionPlanModel.fromJson(Map<String, dynamic> json) =>
      UserSubscriptionPlanModel(
        renewDate: json["renewDate"] == null
            ? null
            : DateTime.parse(json["renewDate"]),
        id: json["_id"],
        plan: json["plan"],
        paymentId: json["paymentId"],
        startDate: json["startDate"] == null
            ? null
            : DateTime.parse(json["startDate"]),
        status: json["status"],
        planIdentifier: json["planIdentifier"],
        user: json["user"],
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
        userSubscriptionPlanModelId: json["id"],
      );

  Map<String, dynamic> toJson() => {
        "renewDate": renewDate?.toIso8601String(),
        "_id": id,
        "plan": plan,
        "paymentId": paymentId,
        "startDate": startDate?.toIso8601String(),
        "status": status,
        "planIdentifier": planIdentifier,
        "user": user,
        "tenant": tenant,
        "createdBy": createdBy,
        "updatedBy": updatedBy,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "id": userSubscriptionPlanModelId,
      };
}
