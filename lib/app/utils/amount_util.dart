import "package:intl/intl.dart";

String formatAmount(var amount) {
  double parsedAmount = double.tryParse(amount.toString()) ?? 0.0;
  double absAmount = parsedAmount.abs();

  if (absAmount >= 1e7) {
    // Crores without rounding
    double value = (parsedAmount * 100 ~/ 1e7) /
        100; // keeps 2 decimal places without rounding
    return "₹$value CR";
  } else if (absAmount >= 1e5) {
    // Lakhs without rounding
    double value = (parsedAmount * 100 ~/ 1e5) / 100;
    return "₹$value L";
  } else {
    // Below 1 Lakh, normal formatting
    return NumberFormat.currency(
      locale: 'en_IN', // Locale for Indian formatting
      symbol: '₹', // Currency symbol
      decimalDigits: 2, // Number of decimal places
    ).format(parsedAmount);
  }
}

String formatAmountWithoutRupee(var amount, {bool includeThousands = false}) {
  double parsedAmount = double.tryParse(amount.toString()) ?? 0.0;

  double parsedAmount_test =
      double.tryParse(amount.toString().replaceAll("-", "")) ?? 0.0;

  if (parsedAmount_test >= 1e7) {
    // Format as Crores
    return "${(parsedAmount / 1e7).toStringAsFixed(2)} CR";
  } else if (parsedAmount_test >= 1e5) {
    // Format as Lakhs
    return "${(parsedAmount / 1e5).toStringAsFixed(2)} L";
  } else if (includeThousands && parsedAmount_test >= 1e3) {
    // Format as Thousands
    return "${(parsedAmount / 1e3).toStringAsFixed(2)} K";
  } else {
    // Format with comma separators for amounts below 1 Lakh
    String formattedAmount = NumberFormat.currency(
      locale: 'en_IN', // Locale for Indian formatting
      symbol: '', // Currency symbol
      decimalDigits: 2, // Number of decimal places
    ).format(parsedAmount);

    return formattedAmount;
  }
}

String formatAmountShort(var amount) {
  if (amount >= 1e9) {
    return "${(amount / 1e9).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')}B";
  } else if (amount >= 1e6) {
    return "${(amount / 1e6).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')}M";
  } else if (amount >= 1e3) {
    return "${(amount / 1e3).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')}K";
  } else {
    // Below 1000 → use commas (Indian format 1,10,100)
    return NumberFormat.decimalPattern('en_IN').format(amount);
  }
}

String formatAmountWithoutDecimal(var amount) {
  double parsedAmount = double.tryParse(amount.toString()) ?? 0.0;

  double parsedAmount_test =
      double.tryParse(amount.toString().replaceAll("-", "")) ?? 0.0;

  if (parsedAmount_test >= 1e7) {
    // Format as Crores
    return "₹${(parsedAmount / 1e7).toStringAsFixed(2)} CR";
  } else if (parsedAmount_test >= 1e5) {
    // Format as Lakhs
    return "₹${(parsedAmount / 1e5).toStringAsFixed(2)} L";
  } else {
    // Format with comma separators for amounts below 1 Lakh
    String formattedAmount = NumberFormat.currency(
      locale: 'en_IN', // Locale for Indian formatting
      symbol: '₹', // Currency symbol
      decimalDigits: parsedAmount % 1 == 0 ? 0 : 2, // Number of decimal places
    ).format(parsedAmount);

    return formattedAmount;
  }
}
