import 'package:intl/intl.dart';

String formatNumericCurrencyWithoutDecimal(num? value) {
  if (value != null) {
    value = value.round();
    var f = NumberFormat.currency(locale: "en_IN", symbol: "");
    return f.format(value).split(".")[0];
  }
  return "0";
}

String formatNumericCurrency(num? value) {
  if (value != null) {
    var f = NumberFormat.currency(locale: "en_IN", symbol: "");
    return f.format(value);
  }
  return "0";
}
