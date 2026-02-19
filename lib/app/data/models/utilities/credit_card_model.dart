class BillerData {
  final String id;
  final String accountId;
  final String userId;
  final String serviceType;
  final String operatorCode;
  final String? operatorName;
  final String? customerName;
  final double? amount;
  final String? dueDate;
   final Map<String, dynamic>? metaData;

  BillerData({
    required this.id,
    this.operatorName,
    required this.accountId,
    required this.userId,
    required this.serviceType,
    required this.operatorCode,
    this.customerName,
    this.amount,
     this.dueDate,
    this.metaData, 
  });

  factory BillerData.fromJson(Map<String, dynamic> json) {
  final rawAmount = json['billFetchRes']?['DueAmount'];
  final rawDueDate = json['billFetchRes']?['DueDate'];
  print('Parsing amount: $rawAmount');
  return BillerData(
    id: json['_id'],
    accountId: json['accountId'] ?? '',
    userId: json['userId'],
    serviceType: json['serviceType'],
    operatorCode: json['operatorCode'] ?? '',
    operatorName: json['operatorName'],
    customerName: json['billFetchRes']?['CustomerName'],
    amount: rawAmount != null ? double.tryParse(rawAmount.toString()) : null,
    dueDate: rawDueDate, 
    metaData: json['metaData'] != null
          ? Map<String, dynamic>.from(json['metaData'])
          : null,
  );
}

}