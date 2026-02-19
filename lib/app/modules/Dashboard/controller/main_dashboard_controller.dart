import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/network/api_service.dart';
import '../../../data/models/news/news_model.dart';
import '../../../utils/storage/prefs_key.dart';

class MainDashBoardController extends GetxController {
  List<Item> newsList = [];
  RxInt offset = 0.obs;
  RxInt totalCount = 0.obs;
  final int pageSize = 10;
  RxBool isLoading = false.obs;
  RxBool hasMore = true.obs;
  String currentSearchKey = "";
  ValueNotifier<bool> isScrolling = ValueNotifier(false);
  Timer? scrollStopTimer;

  @override
  void onInit() {
    super.onInit();
    // Initial fetch if needed
    // getNews(searchKey: currentSearchKey, reset: true);
  }

  Future<void> getNews({
    required String searchKey,
    int limit = 10,
    bool reset = false,
  }) async {
    if (isLoading.value) return;
    if (reset) currentSearchKey = searchKey;

    isLoading.value = true;

    try {
      final currentOffset = reset ? 0 : offset.value;
      if (reset) {
        newsList.clear();
        offset.value = 0;
        totalCount.value = 0;
        hasMore.value = true;
      }

      if (!hasMore.value) {
        isLoading.value = false;
        return;
      }

      final tenantId = box.read(PrefsKey.tenantId);
      final languageCode = Get.locale?.languageCode ?? 'en';
      final result = await ApiService.get("tenant/$tenantId/rssFeed",
          queryParameters: {
            "searchKey": searchKey,
            "limit": limit,
            "offset": currentOffset,
          },
          customheaders: {
            'Content-Type': 'application/json',
            'accept': 'application/json',
            'x-auth':
                '6dcb7b9d2c3f45e9833e1c7e517b2e2adf22e01a3dc759f4c10f2baf2cb3e1b4',
            'Accept-Language': languageCode,
          },
          quiet: true,
          isAuthRequest: true);

      if (result.statusCode == 200) {
        final model = NewsModel.fromJson(result.data);
        final items = model.items ?? [];

        if (items.isNotEmpty) {
          newsList.addAll(items);
          offset.value += items.length;
        }

        hasMore.value = items.length == limit;
      } else {
        hasMore.value = false;
      }
      update();
    } catch (e) {
      log("Error fetching news: $e");
      hasMore.value = false;
    } finally {
      isLoading.value = false;
    }
  }
}
