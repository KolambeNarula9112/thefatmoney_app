// To parse this JSON data, do
//
//     final walletReportAModel = walletReportAModelFromJson(jsonString);

import 'dart:convert';

List<WalletReportAModel> walletReportAModelFromJson(String str) => List<WalletReportAModel>.from(json.decode(str).map((x) => WalletReportAModel.fromJson(x)));

String walletReportAModelToJson(List<WalletReportAModel> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class WalletReportAModel {
  DateTime date;
  String currency;
  DailyAmounts dailyAmounts;
  DailyAmounts totalAmounts;
  DailyAmounts dailyVirtualValues;
  DailyAmounts totalVirtualValues;
  DailyAmounts dailyCreditAmounts;
  DailyAmounts totalCreditAmounts;
  DailyAmounts dailyCrediVirtualValues;
  DailyAmounts totalCrediVirtualValues;
  DailyAmounts groupedDebitAmounts;
  DailyAmounts totalDebitAmounts;
  DailyAmounts dailyDebitVirtualValues;
  DailyAmounts totalDebitVirtualValues;
  DailyAmounts dailyTransactions;
  DailyAmounts totalTransactions;
  DateTime endDate;

  WalletReportAModel({
    required this.date,
    required this.currency,
    required this.dailyAmounts,
    required this.totalAmounts,
    required this.dailyVirtualValues,
    required this.totalVirtualValues,
    required this.dailyCreditAmounts,
    required this.totalCreditAmounts,
    required this.dailyCrediVirtualValues,
    required this.totalCrediVirtualValues,
    required this.groupedDebitAmounts,
    required this.totalDebitAmounts,
    required this.dailyDebitVirtualValues,
    required this.totalDebitVirtualValues,
    required this.dailyTransactions,
    required this.totalTransactions,
    required this.endDate,
  });

  factory WalletReportAModel.fromJson(Map<String, dynamic> json) => WalletReportAModel(
    date: DateTime.parse(json["date"]),
    currency: json["currency"],
    dailyAmounts: DailyAmounts.fromJson(json["groupedAmounts"]),
    totalAmounts: DailyAmounts.fromJson(json["totalAmounts"]),
    dailyVirtualValues: DailyAmounts.fromJson(json["dailyVirtualValues"]),
    totalVirtualValues: DailyAmounts.fromJson(json["totalVirtualValues"]),
    dailyCreditAmounts: DailyAmounts.fromJson(json["groupedCreditAmounts"]),
    totalCreditAmounts: DailyAmounts.fromJson(json["totalCreditAmounts"]),
    dailyCrediVirtualValues: DailyAmounts.fromJson(json["dailyCrediVirtualValues"]),
    totalCrediVirtualValues: DailyAmounts.fromJson(json["totalCrediVirtualValues"]),
    groupedDebitAmounts: DailyAmounts.fromJson(json["groupedDebitAmounts"]),
    totalDebitAmounts: DailyAmounts.fromJson(json["totalDebitAmounts"]),
    dailyDebitVirtualValues: DailyAmounts.fromJson(json["dailyDebitVirtualValues"]),
    totalDebitVirtualValues: DailyAmounts.fromJson(json["totalDebitVirtualValues"]),
    dailyTransactions: DailyAmounts.fromJson(json["dailyTransactions"]),
    totalTransactions: DailyAmounts.fromJson(json["totalTransactions"]),
    endDate: DateTime.parse(json["endDate"]),
  );

  Map<String, dynamic> toJson() => {
    "date": "${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}",
    "currency": currency,
    "groupedAmounts": dailyAmounts.toJson(),
    "totalAmounts": totalAmounts.toJson(),
    "dailyVirtualValues": dailyVirtualValues.toJson(),
    "totalVirtualValues": totalVirtualValues.toJson(),
    "groupedCreditAmounts": dailyCreditAmounts.toJson(),
    "totalCreditAmounts": totalCreditAmounts.toJson(),
    "dailyCrediVirtualValues": dailyCrediVirtualValues.toJson(),
    "totalCrediVirtualValues": totalCrediVirtualValues.toJson(),
    "groupedDebitAmounts": groupedDebitAmounts.toJson(),
    "totalDebitAmounts": totalDebitAmounts.toJson(),
    "dailyDebitVirtualValues": dailyDebitVirtualValues.toJson(),
    "totalDebitVirtualValues": totalDebitVirtualValues.toJson(),
    "dailyTransactions": dailyTransactions.toJson(),
    "totalTransactions": totalTransactions.toJson(),
    "endDate": "${endDate.year.toString().padLeft(4, '0')}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}",
  };
}

class DailyAmounts {
  int food;
  int bonus;
  int phone;
  int apple;
  int store;
  int? amount;
  int health;
  int salary;
  int fashion;

  DailyAmounts({
    required this.food,
    required this.bonus,
    required this.phone,
    required this.apple,
    required this.store,
    this.amount,
    required this.health,
    required this.salary,
    required this.fashion,
  });

  factory DailyAmounts.fromJson(Map<String, dynamic> json) => DailyAmounts(
    food: json["FOOD"],
    bonus: json["Bonus"],
    phone: json["PHONE"],
    apple: json["apple"],
    store: json["store"],
    amount: json["AMOUNT"],
    health: json["Health"],
    salary: json["Salary"],
    fashion: json["Fashion"],
  );

  Map<String, dynamic> toJson() => {
    "FOOD": food,
    "Bonus": bonus,
    "PHONE": phone,
    "apple": apple,
    "store": store,
    "AMOUNT": amount,
    "Health": health,
    "Salary": salary,
    "Fashion": fashion,
  };
}
