import 'package:dio/dio.dart';

import '../../core/network/api_service.dart';
import '../../core/network/wallet_config.dart';
import '../../utils/storage/prefs_key.dart';
import '../models/transaction/transaction_list_model.dart';
import '../models/wallet/remarksModel.dart';

class WalletService {
  static Future<dynamic> getStatistics(
      {String? group,
      var startDate,
      var endDate,
      bool isIncludedPrevious = false}) async {
    final userId = await box.read(PrefsKey.user);
    Response result = await ApiService.headerLessPost(
        "$walletBaseUrl/reports/getbalances?filter%5BPartnerId%5D=$userId&filter%5BCurrency%5D=INR&filter%5BDateRange%5D=$startDate&filter%5BDateRange%5D=$endDate&group=$group&includePrevious=$isIncludedPrevious&includeToday=true",
        quiet: true);
    final data = result.data;
    if (result.statusCode == 200) {
      return data;
    } else {
      throw Exception(result.statusMessage);
    }
  }

  static Future<dynamic> getReport(
      {String? group,
      String? searchText,
      var startDate,
      var endDate,
      var transactionType,
      var productId, //array
      required String orderBy,
      bool? isCredit,
      bool isIncludedPrevious = false,
      bool bookmark = false,
      bool flag = false}) async {
    final userId = await box.read(PrefsKey.user);
    String tenantId = "4b4c2dfb-f4df-4956-a055-89787e74cd4a";
    String url =
        "$walletBaseUrl/reports/transactions/grouped/balances?filter%5BPartnerId%5D=$userId&filter%5BCreatedAtRange%5D=$startDate&filter%5BCreatedAtRange%5D=$endDate&filter%5BCurrency%5D=INR&OrderBy=$orderBy&filter%5BIsCredit%5D=${isCredit == null ? '' : isCredit}";
    if (bookmark) {
      url += "&bookmark=${bookmark}";
    }
    if (flag) {
      url += "&flag=${flag}";
    }
    if (transactionType != null) {
      transactionType.forEach((type) {
        url += "&filter%5BTransactionTypes%5D%5B%5D=$type";
      });
    }
    // Response result = await ApiService.headerLessPost(url, quiet: true);
    Response result = await ApiService.post(
        "/tenant/$tenantId/reports/transactions/grouped?filter%5BPartnerId%5D=$userId&OrderBy=$orderBy&group=Monthly",
        data: {
          "PartnerId": userId,
          "CreatedAtRange": [startDate, endDate],
          "Currency": "INR",
          "OnlyProductTransactions": true,
          if (isCredit != null) "IsCredit": isCredit,
          if (bookmark) "MetaData": {"bookmark": bookmark},
          if (flag) "MetaData": {"flag": flag},
          if (bookmark && flag)
            "MetaData": {"bookmark": bookmark, "flag": flag},
          if (transactionType != null && transactionType.isNotEmpty)
            "TransactionTypeAliases": transactionType,
          if (productId != null && productId.isNotEmpty)
            "ProductIds": productId,
          if (searchText != null) "searchText": searchText
        },
        isWalletRequest: true,
        isLoading: false);
    final data = result.data;
    if (result.statusCode == 200) {
      return data;
    } else {
      throw Exception(result.statusMessage);
    }
  }

  static Future<dynamic> getUserCurrentBalance() async {
    final userId = await box.read(PrefsKey.user);
    String tenantId = "4b4c2dfb-f4df-4956-a055-89787e74cd4a";

    Response result = await ApiService.post(
        "/tenant/$tenantId/getcurrentbalances?filter%5BUserId%5D=$userId&filter%5BCurrency%5D=INR&filter%5BTransactionTypes%5D%5B%5D=IncomeExpenseBalance",
        isWalletRequest: true,
        isLoading: false);
    final data = result.data;
    if (result.statusCode == 200) {
      return data;
    } else {
      throw Exception(result.statusMessage);
    }
  }

  static Future<List<RemarksRow>> getRemarks({
    required String remarks,
    bool quiet = false,
  }) async {
    final userId = await box.read(PrefsKey.user);
    String url =
        "$walletBaseUrl/transactions/?filter%5BPartnerId%5D=$userId&filter%5BCurrency%5D=INR&filter%5BRemark%5D=$remarks";
    Response result = await ApiService.headerLessPost(url, quiet: quiet);
    final data = result.data;
    if (result.statusCode == 200) {
      RemarksModel remarksModel = RemarksModel.fromJson(result.data);
      final data = remarksModel.rows;
      return data;
    } else {
      throw Exception(result.statusMessage);
    }
  }

  static Future<List<TransactionModel>> getTransaction(
      {filter, suspense, limit}) async {
    var params = {
      "filter": filter,
    };
    if (suspense != null) {
      params["suspense"] = suspense;
    }
    if (limit != null) {
      params["limit"] = limit;
    }
    Response result = await ApiService.headerLessPost(
        "$walletBaseUrl/transactions",
        queryParameters: params,
        quiet: true);
    if (result.statusCode == 200) {
      TransactionsListModel transactionsListModel =
          TransactionsListModel.fromJson(result.data);
      return transactionsListModel.rows ?? [];
    } else {
      throw Exception(result.statusMessage);
    }
  }
}
