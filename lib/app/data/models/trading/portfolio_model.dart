import '../broker/broker_model.dart';

class PortfolioModel {
  Broker? broker;
  num? invested;
  num? current;
  num? pnl;
  num? pnlPct;
  List<Holding>? holdings;

  PortfolioModel({
    this.broker,
    this.invested,
    this.current,
    this.pnl,
    this.pnlPct,
    this.holdings,
  });

  factory PortfolioModel.fromJson(Map<String, dynamic> json) => PortfolioModel(
        broker: json["broker"] == null ? null : Broker.fromJson(json["broker"]),
        invested: json["invested"],
        current: json["current"],
        pnl: json["pnl"],
        pnlPct: json["pnlPct"],
        holdings: json["holdings"] == null
            ? []
            : List<Holding>.from(
                json["holdings"]!.map((x) => Holding.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "broker": broker?.toJson(),
        "invested": invested,
        "current": current,
        "pnl": pnl,
        "pnlPct": pnlPct,
        "holdings": holdings == null
            ? []
            : List<dynamic>.from(holdings!.map((x) => x.toJson())),
      };
  PortfolioModel copyWith({
    Broker? broker,
    num? invested,
    num? current,
    num? pnl,
    num? pnlPct,
    List<Holding>? holdings,
  }) {
    return PortfolioModel(
      broker: broker ?? this.broker,
      invested: invested ?? this.invested,
      current: current ?? this.current,
      pnl: pnl ?? this.pnl,
      pnlPct: pnlPct ?? this.pnlPct,
      holdings: holdings ?? this.holdings,
    );
  }
}

class Holding {
  String? symbol;
  num? price;
  num? quantity;
  String? exchange;
  num? currentPrice;
  num? change;
  num? changePct;
  num? pnl;
  num? pnlPct;

  Holding({
    this.symbol,
    this.price,
    this.quantity,
    this.exchange,
    this.currentPrice,
    this.change,
    this.changePct,
    this.pnl,
    this.pnlPct,
  });

  factory Holding.fromJson(Map<String, dynamic> json) => Holding(
        symbol: json["symbol"],
        price: json["price"],
        quantity: json["quantity"],
        exchange: json["exchange"],
        currentPrice: json["currentPrice"],
        change: json["change"],
        changePct: json["changePct"],
        pnl: json["pnl"],
        pnlPct: json["pnlPct"],
      );

  Map<String, dynamic> toJson() => {
        "symbol": symbol,
        "price": price,
        "quantity": quantity,
        "exchange": exchange,
        "currentPrice": currentPrice,
        "change": change,
        "changePct": changePct,
        "pnl": pnl,
        "pnlPct": pnlPct,
      };
}
