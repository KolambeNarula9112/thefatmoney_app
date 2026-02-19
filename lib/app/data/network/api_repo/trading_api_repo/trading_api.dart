import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../modules/trading/model/fundamental_analysis_model.dart';
import '../../../../modules/trading/model/performance_analysis_model.dart';
import '../../../../modules/trading/model/stock_price_model.dart';
import '../../../../modules/trading/model/trending_stock_model.dart';
import '../../../../utils/storage/prefs_key.dart';
import '../../../../core/network/api_service.dart';
import '../../../models/trading/instrument_model.dart';
import '../../../models/trading/watchlist_model.dart';
import '../../../models/users/user_model.dart';

TradingApis tradingApis = TradingApis();

class TradingApis {
  String getTenantId() {
    String tenantId = "";
    String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
    dynamic currentUserJson = jsonDecode(currentUserStr);
    UserModel currentUser = UserModel.fromJson(currentUserJson);
    for (int i = 0; i < currentUser.tenants.length; i++) {
      tenantId = currentUser.tenants[i].tenantId;
    }
    return tenantId;
  }

  Future<WatchlistResponse> getWatchList({int? offset}) async {
    try {
      Response result = await ApiService.get(
          "tenant/67c6a9351d03b16efe894b12/watchlist",
          isTradingRequest: true);
      if (result.statusCode == 200) {
        WatchlistResponse watchListData =
            WatchlistResponse.fromJson(result.data);
        return watchListData;
      } else {
        return WatchlistResponse();
      }
    } catch (e) {
      print("Error fetching watchlist: $e");
      return WatchlistResponse();
    }
  }

  Future<bool> createWatchList({required String name}) async {
    Response response = await ApiService.post(
        "tenant/67c6a9351d03b16efe894b12/watchlist",
        isTradingRequest: true,
        data: {
          "data": {"name": name}
        });

    if (response.statusCode == 200) {
      try {
        return true;
      } catch (e) {
        print("Error parsing response: $e");
        return false;
      }
    } else {
      print("Error - Status Code: ${response.statusCode}");
      return false;
    }
  }

  Future<List<InstrumentData>> getInstruments({String? query}) async {
    try {
      Response result = await ApiService.get(
          "tenant/67c6a9351d03b16efe894b12/instrument/autocomplete",
          queryParameters: {
            "query": query,
          },
          isTradingRequest: true);
      if (result.statusCode == 200) {
        List<InstrumentData> instrumentData = [];
        for (int i = 0; i < result.data.length; i++) {
          instrumentData.add(InstrumentData.fromJson(result.data[i]));
        }
        return instrumentData;
      } else {
        return [];
      }
    } catch (e) {
      print("Error fetching instruments: $e");
      return [];
    }
  }

  Future<InstrumentData> getInstrumentById({String? instrumentId}) async {
    try {
      Response result = await ApiService.get(
          "tenant/67c6a9351d03b16efe894b12/instrument/$instrumentId",
          isTradingRequest: true);
      if (result.statusCode == 200) {
        InstrumentData instrumentData = InstrumentData.fromJson(result.data);
        return instrumentData;
      } else {
        return InstrumentData();
      }
    } catch (e) {
      print("Error fetching instruments: $e");
      return InstrumentData();
    }
  }

  Future<FundamentalAnalysisModel> getInstrumentFundamentalById(
      {String? instrumentId}) async {
    try {
      Response result = await ApiService.get(
          "tenant/67c6a9351d03b16efe894b12/instrument/$instrumentId/fundamentals",
          isTradingRequest: true);
      if (result.statusCode == 200) {
        FundamentalAnalysisModel instrumentData =
            FundamentalAnalysisModel.fromJson(result.data);
        return instrumentData;
      } else {
        return FundamentalAnalysisModel();
      }
    } catch (e) {
      print("Error fetching instruments: $e");
      return FundamentalAnalysisModel();
    }
  }

  Future<PerformanceAnalysisModel> getInstrumentPerformanceById(
      {String? instrumentId}) async {
    try {
      Response result = await ApiService.get(
          "tenant/67c6a9351d03b16efe894b12/instrument/$instrumentId/price",
          isTradingRequest: true);

      if (result.statusCode == 200) {
        // print("Performance API Response: ${result.data}");
        // print("high52Week field: ${result.data['high52Week']}");
        // print("low52Week field: ${result.data['low52Week']}");
        // print("All keys in response: ${result.data.keys.toList()}");

        PerformanceAnalysisModel performanceData =
            PerformanceAnalysisModel.fromJson(result.data);
        return performanceData;
      } else {
        // print("Performance API Error: Status ${result.statusCode}");
        return PerformanceAnalysisModel();
      }
    } catch (e) {
      // print("Error fetching performance analysis: $e");
      return PerformanceAnalysisModel();
    }
  }

  Future<TimeSeriesModel> getInstrumentTimeSeriesById(
      {String? instrumentId, String? from, String? to}) async {
    try {
      Response result = await ApiService.get(
          "tenant/67c6a9351d03b16efe894b12/instrument/$instrumentId/timeSeries?from=$from&to=$to&interval=5m",
          isTradingRequest: true);
      if (result.statusCode == 200) {
        TimeSeriesModel instrumentData = TimeSeriesModel.fromJson(result.data);
        return instrumentData;
      } else {
        return TimeSeriesModel();
      }
    } catch (e) {
      print("Error fetching instruments: $e");
      return TimeSeriesModel();
    }
  }

  Future<TopGainersResponse> getTopGainerInstruments(
      {required int offset, String? search, int? limit}) async {
    try {
      final queryParams = <String, dynamic>{
        "offset": offset,
        "limit": (limit ?? 10).toString(),
      };
      if (search != null && search.trim().isNotEmpty) {
        queryParams["search"] = search;
      }

      Response result = await ApiService.get(
          "tenant/67c6a9351d03b16efe894b12/instrument/topGainers",
          queryParameters: queryParams,
          isTradingRequest: true);
      if (result.statusCode == 200) {
        TopGainersResponse instrumentData =
            TopGainersResponse.fromJson(result.data);
        return instrumentData;
      } else {
        return TopGainersResponse();
      }
    } catch (e) {
      print("Error fetching instruments: $e");
      return TopGainersResponse();
    }
  }

  Future<TopGainersResponse> getTopLooserInstruments(
      {required int offset, String? search, int? limit}) async {
    try {
      final queryParams = <String, dynamic>{
        "offset": offset,
        "limit": (limit ?? 10).toString(),
      };
      if (search != null && search.trim().isNotEmpty) {
        queryParams["search"] = search;
      }

      Response result = await ApiService.get(
          "tenant/67c6a9351d03b16efe894b12/instrument/topLoosers",
          queryParameters: queryParams,
          isTradingRequest: true);
      if (result.statusCode == 200) {
        TopGainersResponse instrumentData =
            TopGainersResponse.fromJson(result.data);
        return instrumentData;
      } else {
        return TopGainersResponse();
      }
    } catch (e) {
      print("Error fetching instruments: $e");
      return TopGainersResponse();
    }
  }

  Future<bool> addStocksToWatchList(
      {required String watchListId, required Map<String, dynamic> data}) async {
    Response response = await ApiService.put(
        "tenant/67c6a9351d03b16efe894b12/watchlist/$watchListId",
        isTradingRequest: true,
        data: data);

    if (response.statusCode == 200) {
      try {
        return true;
      } catch (e) {
        print("Error parsing response: $e");
        return false;
      }
    } else {
      print("Error - Status Code: ${response.statusCode}");
      return false;
    }
  }

  Future<bool> deleteWatchList({required List<String> watchListIds}) async {
    try {
      Response response = await ApiService.delete(
        "tenant/67c6a9351d03b16efe894b12/watchlist",
        isTradingRequest: true,
        queryParameters: {
          for (var id in watchListIds) 'ids[]': id,
        },
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        print("Error - Status Code: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      print("Request failed: $e");
      return false;
    }
  }
}
