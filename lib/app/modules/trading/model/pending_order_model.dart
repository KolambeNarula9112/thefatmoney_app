class PendingOrderResponse {
  String? symbol;
  num? avgPrice;
  int? quantity;
  String? exchange;
  String? orderType;
  String? orderStatus;
  String? orderId;
  String? direction;
  num? price;
  num? currentPrice;
  num? change;
  num? changePct;
  num? pnl;
  num? pnlPct;

  PendingOrderResponse({
    this.symbol,
    this.avgPrice,
    this.quantity,
    this.exchange,
    this.orderType,
    this.orderStatus,
    this.orderId,
    this.direction,
    this.price,
    this.currentPrice,
    this.change,
    this.changePct,
    this.pnl,
    this.pnlPct,
  });

  factory PendingOrderResponse.fromJson(Map<String, dynamic> json) =>
      PendingOrderResponse(
        symbol: json["symbol"],
        avgPrice: json["avgPrice"],
        quantity: json["quantity"],
        exchange: json["exchange"],
        orderType: json["orderType"],
        orderStatus: json["orderStatus"],
        orderId: json["orderId"],
        direction: json["direction"],
        price: json["price"],
        currentPrice: json["currentPrice"],
        change: json["change"],
        changePct: json["changePct"],
        pnl: json["pnl"],
        pnlPct: json["pnlPct"],
      );

  Map<String, dynamic> toJson() => {
        "symbol": symbol,
        "avgPrice": avgPrice,
        "quantity": quantity,
        "exchange": exchange,
        "orderType": orderType,
        "orderStatus": orderStatus,
        "orderId": orderId,
        "direction": direction,
        "price": price,
        "currentPrice": currentPrice,
        "change": change,
        "changePct": changePct,
        "pnl": pnl,
        "pnlPct": pnlPct,
      };
}
