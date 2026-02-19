class SubscriptionModel {
  String? planId;
  String? name;
  String? identifier;
  List<Product>? products;
  List<Feature>? features;

  SubscriptionModel({
    this.planId,
    this.name,
    this.identifier,
    this.products,
    this.features,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) =>
      SubscriptionModel(
        planId: json["id"],
        name: json["name"],
        identifier: json["identifier"],
        products: json["products"] == null
            ? []
            : List<Product>.from(
            json["products"]!.map((x) => Product.fromJson(x))),
        features: json["features"] == null
            ? []
            : List<Feature>.from(
            json["features"]!.map((x) => Feature.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
    "planId": planId,
    "name": name,
    "identifier": identifier,
    "products": products == null
        ? []
        : List<dynamic>.from(products!.map((x) => x.toJson())),
    "features": features == null
        ? []
        : List<dynamic>.from(features!.map((x) => x.toJson())),
  };
}

class Feature {
  String? key;
  String? displayName;
  bool? isHighlighted;

  Feature({
    this.key,
    this.displayName,
    this.isHighlighted,
  });

  factory Feature.fromJson(Map<String, dynamic> json) => Feature(
    key: json["key"],
    displayName: json["displayName"],
    isHighlighted: json["isHighlighted"],
  );

  Map<String, dynamic> toJson() => {
    "key": key,
    "displayName": displayName,
    "isHighlighted": isHighlighted,
  };
}

class Product {
  num? amount;
  num? finalAmount;
  num? razorpayAmount;
  num? razorpayFinalAmount;
  String? period;
  String? androidKey;
  String? iosKey;
  String? webKey;
  String? androidGateway;
  String? iosGateway;
  String? webGateway;
  String? mode;

  Product({
    this.amount,
    this.finalAmount,
    this.razorpayAmount,
    this.razorpayFinalAmount,
    this.period,
    this.androidKey,
    this.iosKey,
    this.webKey,
    this.androidGateway,
    this.iosGateway,
    this.webGateway,
    this.mode,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    amount: json["amount"],
    finalAmount: json["finalAmount"],
    razorpayAmount: json["razorpayAmount"],
    razorpayFinalAmount: json["razorpayFinalAmount"],
    period: json["period"],
    androidKey: json["androidKey"],
    iosKey: json["iosKey"],
    webKey: json["webKey"],
    androidGateway: json["androidGateway"],
    iosGateway: json["iosGateway"],
    webGateway: json["webGateway"],
    mode: json["mode"],
  );

  Map<String, dynamic> toJson() => {
    "amount": amount,
    "finalAmount": finalAmount,
    "razorpayAmount": razorpayAmount,
    "razorpayFinalAmount": razorpayFinalAmount,
    "period": period,
    "androidKey": androidKey,
    "iosKey": iosKey,
    "webKey": webKey,
    "androidGateway": androidGateway,
    "iosGateway": iosGateway,
    "webGateway": webGateway,
    "mode": mode,
  };
}
