import 'package:dio/dio.dart';

import '../../../../core/network/api_service.dart';

class AccountsAPI {
  static Future<bool> syncAccount(
      {required Map<String, dynamic> payload,
      required String tenantId,
      required String token}) async {
    Response result = await ApiService.post(
      "tenant/$tenantId/sync-account",
      data: {'data': payload},
      isLoading: false,
    );
    bool isSuccess = false;
    print("sdfssfsd ${result.data}");
    if (result.statusCode == 200) {
      isSuccess = true;
      return isSuccess;
    } else {
      print("ffsklfsn ${result.data}");
      return isSuccess;
    }
  }

  static Future<bool> deleteCategoriesWithWapas(
      {required String tenantId,
      required String token,
      required dynamic payload}) async {
    Response result = await ApiService.post(
      "tenant/$tenantId/deleteCategoryWithWapas",
      isLoading: false,
      data: {"data": payload},
    );
    if (result.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }
}
