import '../broker/broker_model.dart';

class PortfolioSummaryModel {
  num? invested;
  num? current;
  num? pnl;
  num? pnlPct;
  List<Portfolio>? portfolios;

  PortfolioSummaryModel({
    this.invested,
    this.current,
    this.pnl,
    this.pnlPct,
    this.portfolios,
  });

  factory PortfolioSummaryModel.fromJson(Map<String, dynamic> json) =>
      PortfolioSummaryModel(
        invested: json["invested"],
        current: json["current"],
        pnl: json["pnl"],
        pnlPct: json["pnlPct"],
        portfolios: json["portfolios"] == null
            ? []
            : List<Portfolio>.from(
                json["portfolios"]!.map((x) => Portfolio.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "invested": invested,
        "current": current,
        "pnl": pnl,
        "pnlPct": pnlPct,
        "portfolios": portfolios == null
            ? []
            : List<dynamic>.from(portfolios!.map((x) => x.toJson())),
      };
}

class Portfolio {
  num? invested;
  num? current;
  num? pnl;
  num? pnlPct;
  String? updatedAt;
  Broker? broker;

  Portfolio({
    this.invested,
    this.current,
    this.pnl,
    this.pnlPct,
    this.updatedAt,
    this.broker,
  });

  factory Portfolio.fromJson(Map<String, dynamic> json) => Portfolio(
        invested: json["invested"],
        current: json["current"],
        pnl: json["pnl"],
        pnlPct: json["pnlPct"],
        updatedAt: json["updatedAt"],
        broker: json["broker"] == null ? null : Broker.fromJson(json["broker"]),
      );

  Map<String, dynamic> toJson() => {
        "invested": invested,
        "current": current,
        "pnl": pnl,
        "pnlPct": pnlPct,
        "updatedAt": updatedAt,
        "broker": broker?.toJson(),
      };
}
