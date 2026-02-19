class PerformanceAnalysisModel {
  double? open;
  double? high;
  double? low;
  double? close;
  int? volume;
  double? high52Week;
  double? low52Week;

  PerformanceAnalysisModel({
    this.open,
    this.high,
    this.low,
    this.close,
    this.volume,
    this.high52Week,
    this.low52Week,
  });

  PerformanceAnalysisModel.fromJson(Map<String, dynamic> json) {
    print("Parsing JSON: $json"); // Debug log
    open = json['open']?.toDouble();
    high = json['high']?.toDouble();
    low = json['low']?.toDouble();
    close = json['close']?.toDouble();
    volume = json['volume'];
    high52Week = json['high52Week']?.toDouble();
    low52Week = json['low52Week']?.toDouble();
    print("Parsed high52Week: $high52Week, low52Week: $low52Week"); 
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['open'] = open;
    data['high'] = high;
    data['low'] = low;
    data['close'] = close;
    data['volume'] = volume;
    data['high52Week'] = high52Week;
    data['low52Week'] = low52Week;
    return data;
  }

  double? get dayChange => close != null && open != null ? close! - open! : null;
  
  double? get dayChangePercent => 
      open != null && open! > 0 && dayChange != null 
          ? (dayChange! / open!) * 100 
          : null;

  double? get weekRange52 => 
      high52Week != null && low52Week != null 
          ? high52Week! - low52Week! 
          : null;

  double? get currentVs52WeekHigh => 
      close != null && high52Week != null && high52Week! > 0
          ? ((close! - high52Week!) / high52Week!) * 100
          : null;

  double? get currentVs52WeekLow => 
      close != null && low52Week != null && low52Week! > 0
          ? ((close! - low52Week!) / low52Week!) * 100
          : null;
}
