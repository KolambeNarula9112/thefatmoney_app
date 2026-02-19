class RechargeResponse {
  final String apiTransID;
  final String status;
  final String errorMessage;
  final String operatorRef;
  final String transactionDate;

  RechargeResponse({
    required this.apiTransID,
    required this.status,
    required this.errorMessage,
    required this.operatorRef,
    required this.transactionDate,
  });

  factory RechargeResponse.fromJson(Map<String, dynamic> json) {
    return RechargeResponse(
      apiTransID: json['ApiTransID'] ?? '',
      status: json['Status'] ?? '',
      errorMessage: json['ErrorMessage'] ?? '',
      operatorRef: json['OperatorRef'] ?? '',
      transactionDate: json['TransactionDate'] ?? '',
    );
  }
}
