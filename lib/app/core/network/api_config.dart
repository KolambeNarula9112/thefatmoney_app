import 'dart:convert';

import 'package:dio/dio.dart';

import '../../data/models/config_model/dio_model.dart';
import '../../utils/common_widgets/common_extension.dart';
import '../../utils/storage/prefs_key.dart';

Future<ApiResponseModel?> handleResponse(Response response) async {
  if (response.statusCode.isSuccessful()) {
    var resModel = ApiResponseModel.fromJson(response.data);
    print(response.statusCode);
    print(response.data);
    print("fsdkfhjksfbnhshjfhsd");
    return resModel;
  } else if (response.statusCode == 401) {
    await clearBoxData();
    throw ('Please login again');
  } else if (response.statusCode == 400) {
    print("dfjksdgjhsdfb");
    var resModel = ApiResponseModel.fromJson(jsonDecode(response.data));
    return resModel;
  } else {
    return null;
  }
}

bool checkSuccessCase(Response? response) {
  return response != null && response.statusCode == 200;
}
