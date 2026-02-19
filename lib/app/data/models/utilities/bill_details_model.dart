class BillDetailData {
  final String? dueAmount;
  final DateTime? dueDate;
  final String? customerName;
  final String? billNumber;
  final DateTime? billDate;
  final String? billPeriod;

  BillDetailData({
    this.dueAmount,
    this.dueDate,
    this.customerName,
    this.billNumber,
    this.billDate,
    this.billPeriod,
  });

  factory BillDetailData.fromJson(Map<String, dynamic> json) => BillDetailData(
        dueAmount: json["DueAmount"] ?? "",
        dueDate: (json["DueDate"] == null ||
                json["DueDate"].toString().trim().isEmpty)
            ? null
            : DateTime.tryParse(json["DueDate"]) ?? null,
        customerName: json["CustomerName"] ?? "",
        billNumber: json["BillNumber"] ?? "",
        billDate: (json["BillDate"] == null ||
                json["BillDate"].toString().trim().isEmpty)
            ? null
            : DateTime.tryParse(json["BillDate"]) ?? null,
        billPeriod: json["BillPeriod"] ?? "",
      );

  Map<String, dynamic> toJson() => {
        "DueAmount": dueAmount,
        "DueDate": dueDate?.toIso8601String(),
        "CustomerName": customerName,
        "BillNumber": billNumber,
        "BillDate": billDate?.toIso8601String(),
        "BillPeriod": billPeriod,
      };

  @override
  String toString() {
    return 'BillDetailData(dueAmount: $dueAmount, dueDate: $dueDate, customerName: $customerName, billNumber: $billNumber, billDate: $billDate, billPeriod: $billPeriod)';
  }
}

class BillDetailsModel {
  final String? statuscode;
  final String? status;
  final BillDetailData? data;

  BillDetailsModel({
    this.statuscode,
    this.status,
    this.data,
  });

  factory BillDetailsModel.fromJson(Map<String, dynamic> json) =>
      BillDetailsModel(
        statuscode: json["statuscode"],
        status: json["status"],
        data:
            json["data"] == null ? null : BillDetailData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "statuscode": statuscode,
        "status": status,
        "data": data?.toJson(),
      };

  @override
  String toString() {
    return 'BillDetailsModel(statuscode: $statuscode, status: $status, data: $data)';
  }
}
