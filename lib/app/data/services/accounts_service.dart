import 'package:dio/dio.dart';

import '../../core/network/api_service.dart';

class AccountsService {
  static Future<bool> syncAccount(
      {required Map<String, dynamic> payload,
      required String tenantId,
      required String token}) async {
    Response result = await ApiService.postWithHeaders(
      "tenant/$tenantId/sync-account",
      data: {'data': payload},
      isLoading: false,
      header: {
        'Content-Type': 'application/json',
        'accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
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
    Response result = await ApiService.postWithHeaders(
      "tenant/$tenantId/deleteCategoryWithWapas",
      isLoading: false,
      data: {"data": payload},
      header: {
        'Content-Type': 'application/json',
        'accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (result.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }
}
