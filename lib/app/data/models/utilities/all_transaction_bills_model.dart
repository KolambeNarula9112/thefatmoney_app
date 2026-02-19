class TransactionData {
  final String? id;
  final String? reqTransactionId;
  final String? userId;
  final String? serviceType;
  final String? status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? resTransactionId;
  final String? displayName;

  TransactionData({
    this.id,
    this.reqTransactionId,
    this.userId,
    this.serviceType,
    this.status,
    required this.createdAt,
    required this.updatedAt,
    this.resTransactionId,
    this.displayName, 
  });

  factory TransactionData.fromJson(Map<String, dynamic> json) {
    return TransactionData(
      id: json['id'] ?? json['_id'] ?? '',
      reqTransactionId: json['reqTransactionId']?.toString() ?? '',
      userId: json['userId'] ?? '',
      serviceType: json['serviceType'] ?? '',
      status: json['status'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      resTransactionId: json['resTransactionId'],
      displayName: json['displayName'] ?? '',
    );
  }
}

class AllTransactionsResponse {
  final int count;
  final List<TransactionData> rows;

  AllTransactionsResponse({
    required this.count,
    required this.rows,
  });

  factory AllTransactionsResponse.fromJson(Map<String, dynamic> json) {
    return AllTransactionsResponse(
      count: json['count'],
      rows: List<TransactionData>.from(
        json['rows'].map((x) => TransactionData.fromJson(x)),
      ),
    );
  }
}
