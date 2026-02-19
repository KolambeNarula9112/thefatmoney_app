class ApiResponseModel {
  int? statusCode;
  String? status;
  dynamic data;

  ApiResponseModel({this.statusCode, this.status, this.data});

  ApiResponseModel.fromJson(Map<dynamic, dynamic> json) {
    statusCode = json['statusCode'];
    status = json['status'];
    data = json['data'];
  }

  Map<dynamic, dynamic> toJson() {
    final Map<dynamic, dynamic> data = <dynamic, dynamic>{};
    data['statusCode'] = statusCode;
    data['status'] = status;
    data['data'] = data;
    return data;
  }
}
