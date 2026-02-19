import "package:intl/intl.dart";

int getMonthInt(String monthString) {
  Map<String, int> monthMap = {
    "january": 1,
    "february": 2,
    "march": 3,
    "april": 4,
    "may": 5,
    "june": 6,
    "july": 7,
    "august": 8,
    "september": 9,
    "october": 10,
    "november": 11,
    "december": 12
  };
  // Return the corresponding integer value from the map, or null if not found
  return monthMap[monthString] ?? 0;
}

formatDate(date, String format) {
  if (date != null && date != "") {
    if (date.runtimeType == DateTime) {
      return DateFormat(format).format(date);
    }
    return DateFormat(format).format(DateTime.parse(date));
  } else {
    return "";
  }
}

String convertToIsoString(String dateString,{String format = "dd MMM yy (EEE) hh:mm a"}) {
  // Define the input format
  final inputFormat = DateFormat(format);

  // Parse the input date string
  final DateTime parsedDate = inputFormat.parse(dateString);

  // Convert to ISO string
  final String isoString = parsedDate.toIso8601String();

  return isoString;
}