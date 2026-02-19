import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';

import '../../../../di/di.dart';
import '../../../core/constants/asset_url.dart';
import '../../../core/network/api_service.dart';
import '../../../data/models/broker/broker_model.dart';
import '../../../data/models/broker/user_broker_account_model.dart';
import '../../../data/models/trading/instrument_model.dart';
import '../../../data/models/trading/portfolio_model.dart';
import '../../../data/models/trading/portfolio_summary_model.dart';
import '../../../data/models/trading/watchlist_model.dart';
import '../../../data/network/api_repo/trading_api_repo/trading_api.dart';
import '../../../routes/app_pages.dart';
import '../../../utils/common_widgets/loader.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../aiChatBot/view/chatBotView.dart';
import '../../utilities/widgets/news_widget_all.dart';
import '../model/fundamental_analysis_model.dart';
import '../model/pending_order_model.dart';
import '../model/performance_analysis_model.dart';
import '../model/trending_stock_model.dart';
import '../views/pending_order_screen.dart';
import '../views/portfolio_screen.dart';
import '../views/trading_dashboard_view.dart';
import '../views/trading_screen.dart';
import '../widgets/add_stock_watchlist.dart';
import '../widgets/watchlist_view.dart';

class TradingController extends GetxController {
  Rx<String> selectedStockType = "Large Cap".obs;
  RxInt selectedTabIndex = 0.obs;
  Rx<String> selectedGainType = "Top Gainers".obs;
  RxList<WatchListData> watchList = <WatchListData>[].obs;
  RxList<InstrumentData> instruments = <InstrumentData>[].obs;
  // RxInt selectedIndex = 0.obs;
  RxList<Broker> availableBroker = <Broker>[].obs;
  RxList<UserBrokerAccountModelRow> userBrokers =
      <UserBrokerAccountModelRow>[].obs;
  Rx<PortfolioSummaryModel> userPortfolioSummary = PortfolioSummaryModel().obs;

  RxBool isStackCardAutoPlayActive = true.obs;
  Rx<int> newsIndex = 0.obs;
  RxList<Widget> stackedCards =
      <Widget>[FirstCard(), FirstCard(), FirstCard()].obs;
  ValueNotifier<String> selectedHomeTab = ValueNotifier("Overview");
  RxList<TopGainersData> topLooserStocks = <TopGainersData>[].obs;
  Rx<TopGainersResponse> topLoosersResponse =
      TopGainersResponse(rows: <TopGainersData>[]).obs;
  RxList<TopGainersData> gainingStocks = <TopGainersData>[].obs;
  Rx<TopGainersResponse> gainingResponse =
      TopGainersResponse(rows: <TopGainersData>[]).obs;
  RxList<PendingOrderResponse> pendingOrders = <PendingOrderResponse>[].obs;

  Rx<WatchlistResponse> watchListData = WatchlistResponse().obs;
  RxBool isLoading = false.obs;
  RxBool isTopGainerLoading = false.obs;
  RxBool isTopLooserLoading = false.obs;
  RxBool isLoadingMoreGainers = false.obs;
  RxBool isLoadingMoreLoosers = false.obs;
  RxBool isFundamentalLoading = false.obs;
  RxBool isPerformanceLoading = false.obs;
  var allGainingStocks = <TopGainersData>[].obs;
  var displayedGainingStocks = <TopGainersData>[].obs;

  var allLooserStocks = <TopGainersData>[].obs;
  var displayedLooserStocks = <TopGainersData>[].obs;

  String _lastSearchQuery = "";
  bool get _isSearchEmpty => _lastSearchQuery.trim().isEmpty;

  bool canLoadMoreGainers = true;
  bool canLoadMoreLoosers = true;
  RxBool isOrdersLoading = false.obs;
  RxBool isOverallLoading = false.obs;
  RxBool isBrokerLoading = false.obs;

  changeTabIndex(int i, BuildContext context) {
    selectedTabIndex.value = i;
    // Get.off(() => screens[i]);
    // Navigate to Second Screen
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(builder: (context) => screens[i]),
    // );
  }

  getUserWatchList({int? offset, bool force = false}) async {
    if (force) {
      watchList.clear();
      isLoading.value = true;
    } else {
      // Only show loading if there is no data already
      if (watchList.isEmpty) {
        isLoading.value = true;
      }
    }

    final result = await tradingApis.getWatchList(offset: offset);

    isLoading.value = false;
    watchListData.value = result;
    watchList.value = result.rows ?? [];
    watchList.refresh();
    update();
  }

  RxInt selectedIndex = 5.obs;
  RxInt selectedWatchlistTabIndex = 0.obs;
  RxString currentWatchlistSortKey = ''.obs;
  RxList<String> BottomNames = <String>[
    "portfolio",
    "watchlist",
    "logo",
    "news",
    "orders",
    "logo",
  ].obs;

  RxList<String> bottomIcons = <String>[
    AssetUrl.portfolioIcon,
    AssetUrl.watchlistIcon,
    AssetUrl.bottomBarLogo,
    AssetUrl.newsIcon,
    AssetUrl.ordersIcon,
    AssetUrl.bottomBarLogo,
  ].obs;

  RxList screens = [
    PortfolioScreen(),
    WatchListView(),
    TradingDashboardView(),
    NewsViewAll(
      sourceScreen: "trading",
      searchKeyword: "nse+bse+stock+market+india",
      showAppBar: false,
    ),
    PendingOrderScreen(),
    ChatBotView()
  ].obs;

  void changeSelectedIndex(int index) {
    selectedIndex.value = index;
    locator<UserTracing>().trace("", getTabTitle(index), getTabAction(index));
  }

  String getTabTitle(num idx) {
    switch (idx) {
      case 0:
        return ScreensTracing.portfolioScreen.name;
      case 1:
        return ScreensTracing.watchListScreen.name;
      case 2:
        return ScreensTracing.tradingScreen;
      case 3:
        return ScreensTracing.tradingNewsScreen.name;
      case 4:
        return ScreensTracing.orderScreen.name;
      case 5:
        return ScreensTracing.chatBotScreen.name;
      default:
        return '';
    }
  }

  String getTabAction(num idx) {
    switch (idx) {
      case 0:
        return ScreensTracing.portfolioScreen.action.portfolioScreenButton;
      case 1:
        return ScreensTracing.watchListScreen.action.watchlistScreenButton;
      case 2:
        return ScreensTracing.tradingScreen;
      case 3:
        return ScreensTracing.tradingNewsScreen.action.tradingNewsScreenButton;
      case 4:
        return ScreensTracing.orderScreen.action.orderScreenButton;
      case 5:
        return ScreensTracing.chatBotScreen.action.chatBotScreenButton;
      default:
        return '';
    }
  }

  Future<void> getUserInstruments({String? filterName}) async {
    instruments.clear();
    isLoading.value = true;
    final result = await tradingApis.getInstruments(query: filterName);
    isLoading.value = false;
    result.toSet().toList();
    instruments.value = result;
    instruments.refresh();
  }

  createNewWatchList({required String name}) async {
    final result = await tradingApis.createWatchList(name: name);
    if (result) {
      Get.back();
      await getUserWatchList(force: true);
      locator<UserTracing>()
          .trace("", ScreensTracing.addStockScreen, "Add Stock Button Tapped");
      final newWatchlistIndex = watchList.indexWhere((wl) => wl.name == name);

      if (newWatchlistIndex != -1 && newWatchlistIndex < watchList.length) {
        // Update the selected watchlist tab index to the newly created watchlist
        selectedWatchlistTabIndex.value = newWatchlistIndex;

        Get.to(
          () => AddStockScreen(
            watchListName: watchList[newWatchlistIndex].name ?? "",
            watchListId: watchList[newWatchlistIndex].id ?? "",
            selectedStocks:
                (watchList[newWatchlistIndex].instruments ?? []).isNotEmpty
                    ? (watchList[newWatchlistIndex].instruments ?? [])
                    : [],
          ),
        );
      }
      update();
    } else {
      Get.back();
    }
  }

  Future<void> fetchAvailableBroker() async {
    try {
      availableBroker.clear();
      final userId =
          box.read(PrefsKey.tenantId); // Assuming 'box' is your storage utility
      final result =
          await ApiService.get("tenant/$userId/broker", isTradingRequest: true);

      if (result.statusCode == 200) {
        availableBroker.clear();
        for (var data in result.data["rows"]) {
          availableBroker.add(Broker.fromJson(data));
        }
        availableBroker.refresh();
        print('the available broker value is=>${availableBroker}');
      } else {
        throw Exception('Failed to fetch available broker data');
      }
    } catch (e) {
      print('Error fetching available broker data: $e');
      throw Exception('Failed to fetch available broker data');
    }
  }

  Future<void> fetchUserBrokerAccount(bool isRefresh, bool isQuiet) async {
    try {
      if (isRefresh) {
        userBrokers.clear();
      }
      final userId =
          box.read(PrefsKey.tenantId); // Assuming 'box' is your storage utility
      final result = await ApiService.get("tenant/$userId/broker-accounts",
          quiet: isQuiet, isTradingRequest: true);

      if (result.statusCode == 200) {
        if (isRefresh) {
          userBrokers.clear();
        }
        for (var data in result.data["rows"]) {
          userBrokers.add(UserBrokerAccountModelRow.fromJson(data));
        }
        userBrokers.refresh();
        print('the user broker value is=>${userBrokers}');
      } else {
        throw Exception('Failed to fetch user broker data');
      }
    } catch (e) {
      print('Error fetching user broker data: $e');
      throw Exception('Failed to fetch user broker data');
    }
  }

  Future<PortfolioModel> getUserPortFolioDetails(String? broker) async {
    try {
      final userId =
          box.read(PrefsKey.tenantId); // Assuming 'box' is your storage utility
      final result = await ApiService.get(
          "tenant/$userId/portfolio/summary/$broker",
          isTradingRequest: true);

      if (result.statusCode == 200) {
        PortfolioModel userPortfolioDetails =
            PortfolioModel.fromJson(result.data);
        return userPortfolioDetails;
      } else {
        throw Exception('Failed to fetch user portfolio data');
      }
    } catch (e) {
      print('Error fetching user portfolio data: $e');
      throw Exception('Failed to fetch user portfolio data');
    }
  }

  Future<void> getUserPortFolioSummary({bool force = true}) async {
    try {
      if (force || (userPortfolioSummary.value.portfolios ?? []).isEmpty) {
        isLoading.value = true;
      } else {
        return;
      }
      final userId =
          box.read(PrefsKey.tenantId); // Assuming 'box' is your storage utility
      final result = await ApiService.get("tenant/$userId/portfolio/summary",
          isTradingRequest: true);
      if (result.statusCode == 200) {
        isLoading.value = false;
        userPortfolioSummary.value =
            PortfolioSummaryModel.fromJson(result.data);
        userPortfolioSummary.refresh();
      } else {
        isLoading.value = false;
        throw Exception('Failed to fetch user portfolio data');
      }
    } catch (e) {
      isLoading.value = false;
      print('Error fetching user portfolio data: $e');
      throw Exception('Failed to fetch user portfolio data');
    } finally {
      isLoading.value = false;
    }
  }

  updateUserBrokerAccount(
      String broker, accountId, authCode, bool isActive, userId) async {
    try {
      final tenant =
          box.read(PrefsKey.tenantId); // Assuming 'box' is your storage utility
      final result = await ApiService.put("tenant/$tenant/broker-accounts",
          data: {
            "data": {
              "broker": broker,
              "accountIdentifier": accountId,
              "authCode": authCode,
              "refreshToken": authCode,
              "accessToken": authCode,
              "isActive": isActive,
              "userId": userId,
            }
          },
          isTradingRequest: true);

      if (result.statusCode == 200) {
        return "OK";
        // fetchUserBrokerAccount(true, true);
        // print('the user broker value is=>${availableBroker}');
      } else {
        throw Exception('Failed to fetch user broker data');
      }
    } catch (e) {
      print('Error fetching user broker data: $e');
      throw Exception('Failed to fetch user broker data');
    }
  }

  refreshHoldings(Broker? broker) async {
    try {
      customLoader.showLoader();
      final tenant =
          box.read(PrefsKey.tenantId); // Assuming 'box' is your storage utility
      final result = await ApiService.get(
          "tenant/$tenant/broker-accounts/holdings?broker=${broker?.broker}",
          isTradingRequest: true);
      customLoader.stopLoader();
      if (result.statusCode == 200) {
        getUserPortFolioSummary();
        return "OK";
        // print('the user broker value is=>${availableBroker}');
      } else if (result.statusCode == 400 || result.statusCode == 500) {
        loginBroker(broker ?? Broker(), tag: "refresh");
      }
    } catch (e) {
      loginBroker(broker ?? Broker(), tag: "refresh");
    }
  }

  UserBrokerAccountModelRow? findBroker(String brokerName) {
    UserBrokerAccountModelRow? broker = userBrokers.firstWhereOrNull(
      (element) => element.broker == brokerName,
    );
    return broker;
  }

  addStockToWatchList(
      {required Map<String, dynamic> data, required String watchListId}) async {
    final result = await tradingApis.addStocksToWatchList(
        data: data, watchListId: watchListId);
    if (result) {
      final currentWatchlistId = watchListId;
      await getUserWatchList(force: true);

      final newIndex =
          watchList.indexWhere((wl) => wl.id == currentWatchlistId);

      if (newIndex != -1) {
        selectedWatchlistTabIndex.value = newIndex;
      }

      update();
    } else {
      Get.back();
    }
  }

  deleteUserWatchList({required List<String> watchListIds}) async {
    final result =
        await tradingApis.deleteWatchList(watchListIds: watchListIds);
    if (result) {
      await getUserWatchList(force: true);
      update();
      Get.back();
      return true;
    } else {
      Get.back();
      return false;
    }
  }

  singleStockOrderPlancement({
    Broker? broker,
    String? instrumentId,
    String? direction,
    int? quantity,
    String? exchange,
    String? orderType,
    String? price,
  }) async {
    try {
      final tenant = box.read(PrefsKey.tenantId);
      final result =
          await ApiService.post("tenant/$tenant/broker-accounts/orderRequest",
              data: {
                "data": {
                  "broker": broker?.broker ?? "",
                  "instrumentId": instrumentId,
                  "direction": direction,
                  "quantity": quantity,
                  "exchange": exchange,
                  "orderType": orderType,
                  "amount": price,
                }
              },
              isTradingRequest: true);

      if (result.statusCode == 200) {
        locator<UserTracing>().trace(
            "", ScreensTracing.placeOrderScreen, "Place Order Button Tapped",
            params: {"Stock": instrumentId});
        Get.toNamed(Routes.PLACE_ORDER_SCREEN,
            arguments: {"broker": broker?.broker, "url": result.data["url"]});

        // fetchUserBrokerAccount(true, true);
        // print('the user broker value is=>${availableBroker}');
      } else if (result.statusCode == 400) {
        loginBroker(broker ?? Broker(), tag: "order");
      } else {
        toast(result.data);
        throw Exception('Failed to fetch user broker data');
      }
    } catch (e) {
      print('Error fetching user broker data: $e');
      throw Exception('Failed to fetch user broker data');
    }
  }

  Future<void> placeOrder({
    required Broker broker,
    required String instrumentId,
    required String direction,
    required int quantity,
    required String exchange,
    required String orderType,
  }) async {
    try {
      customLoader.showLoader();
      final tenant = box.read(PrefsKey.tenantId);
      final result =
          await ApiService.post("tenant/$tenant/broker-accounts/orders",
              data: {
                "data": {
                  "broker": broker.broker,
                  "instrumentId": instrumentId,
                  "direction": direction,
                  "quantity": quantity,
                  "exchange": exchange,
                  "orderType": orderType,
                }
              },
              isTradingRequest: true);

      customLoader.stopLoader();
      if (result.statusCode == 200) {
        toast("Order Placed Successfully");
      }else if(result.statusCode == 400){
        loginBroker(broker, tag: "order");
      } else {
        toast(result.data['message'] ?? "Failed to place order");
      }
    } catch (e) {
      customLoader.stopLoader();
      print('Error placing order: $e');
      toast("Error placing order");
    }
  }

  getOrders({Broker? broker, bool force = false}) async {
    try {
      pendingOrders.clear();
      final tenant = box.read(PrefsKey.tenantId);
      final result = await ApiService.get(
          "tenant/$tenant/broker-accounts/orders?broker=${broker?.broker}",
          isTradingRequest: true);

      if (result.statusCode == 200) {
        List<PendingOrderResponse> pendingOrders = [];
        isLoading.value = false;
        if (result.data["rows"] == null) return pendingOrders;
        for (var data in result.data["rows"]) {
          pendingOrders.add(PendingOrderResponse.fromJson(data));
        }
        this.pendingOrders.value = pendingOrders;
        this.pendingOrders.refresh();
        return pendingOrders;
      } else if (result.statusCode == 404) {
        isLoading.value = false;
        return [];
      } else if (result.statusCode == 400 || result.statusCode == 500) {
        if (force) {
          loginBroker(broker ?? Broker());
        }
      } else {
        throw Exception('Failed to fetch user broker data');
      }
    } catch (e) {
      print('Error fetching user broker data: $e');
      throw Exception('Failed to fetch user broker data');
    }
  }

  Future<InstrumentData> getInstrumentById({String? instrumentId}) async {
    // isLoading.value = true;
    final result =
        await tradingApis.getInstrumentById(instrumentId: instrumentId);
    // isLoading.value = false;
    return result;
  }

  Future<List<FundamentalAnalysisData>> getInstrumentFundamentalById(
      {String? instrumentId}) async {
    isFundamentalLoading(true);
    final result = await tradingApis.getInstrumentFundamentalById(
        instrumentId: instrumentId);
    isFundamentalLoading(false);
    return result.rows ?? [];
  }

  Future<PerformanceAnalysisModel> getInstrumentPerformanceById(
      {String? instrumentId}) async {
    isPerformanceLoading(true);
    final result = await tradingApis.getInstrumentPerformanceById(
        instrumentId: instrumentId);
    isPerformanceLoading(false);
    return result;
  }

  Future<void> getInstrumentTopGainer({int? offset, bool force = false}) async {
    if (force || offset == 0) {
      allGainingStocks.clear();
      gainingStocks.clear();
      isTopGainerLoading(true);
      canLoadMoreGainers = true;
    } else {
      if (isLoadingMoreGainers.value || !canLoadMoreGainers) return;
      isLoadingMoreGainers(true);
    }

    try {
      final result =
          await tradingApis.getTopGainerInstruments(offset: offset ?? 0);

      if (force || offset == 0) {
        isTopGainerLoading(false);
        gainingResponse.value = result;
      } else {
        isLoadingMoreGainers(false);
        if (gainingResponse.value.rows != null) {}
      }

      if ((result.rows?.length ?? 0) < 10) {
        canLoadMoreGainers = false;
      }

      for (TopGainersData data in result.rows ?? []) {
        if (allGainingStocks.any((element) => element.id == data.id)) continue;
        allGainingStocks.add(data);
      }

      if (_isSearchEmpty) {
        gainingStocks.assignAll(allGainingStocks);
      } else {
        searchGainers(_lastSearchQuery);
      }
    } catch (e) {
      if (force || offset == 0) {
        isTopGainerLoading(false);
      } else {
        isLoadingMoreGainers(false);
      }
      debugPrint("Error fetching top gainers: $e");
    }
  }

  Future<void> getInstrumentTopLooser({int? offset, bool force = false}) async {
    if (offset == 0 || force) {
      allLooserStocks.clear();
      topLooserStocks.clear();
      isTopLooserLoading(true);
      canLoadMoreLoosers = true;
    } else {
      if (isLoadingMoreLoosers.value || !canLoadMoreLoosers) return;
      isLoadingMoreLoosers(true);
    }

    try {
      final result =
          await tradingApis.getTopLooserInstruments(offset: offset ?? 0);

      if (offset == 0 || force) {
        isTopLooserLoading(false);
        topLoosersResponse.value = result;
      } else {
        isLoadingMoreLoosers(false);
      }

      if ((result.rows?.length ?? 0) < 10) {
        canLoadMoreLoosers = false;
      }

      for (TopGainersData data in result.rows ?? []) {
        if (allLooserStocks.any((element) => element.id == data.id)) continue;
        allLooserStocks.add(data);
      }

      if (_isSearchEmpty) {
        topLooserStocks.assignAll(allLooserStocks);
      } else {
        searchLosers(_lastSearchQuery);
      }
    } catch (e) {
      if (offset == 0 || force) {
        isTopLooserLoading(false);
      } else {
        isLoadingMoreLoosers(false);
      }
      debugPrint("Error fetching top losers: $e");
    }
  }

  Future<void> searchGainers(String query) async {
    _lastSearchQuery = query;
    if (query.isEmpty) {
      gainingStocks.assignAll(allGainingStocks);
      return;
    }

    try {
      isTopGainerLoading(true);
      final result = await tradingApis.getTopGainerInstruments(
          offset: 0, search: query, limit: 100);
      isTopGainerLoading(false);
      final rows = result.rows ?? [];
      gainingStocks.assignAll(rows);
    } catch (e) {
      isTopGainerLoading(false);

      gainingStocks.assignAll(
        allGainingStocks.where((stock) =>
            stock.symbol?.toLowerCase().contains(query.toLowerCase()) ?? false),
      );
    }
  }

  Future<void> searchLosers(String query) async {
    _lastSearchQuery = query;
    if (query.isEmpty) {
      topLooserStocks.assignAll(allLooserStocks);
      return;
    }

    try {
      isTopLooserLoading(true);
      final result = await tradingApis.getTopLooserInstruments(
          offset: 0, search: query, limit: 100);
      isTopLooserLoading(false);
      final rows = result.rows ?? [];
      topLooserStocks.assignAll(rows);
    } catch (e) {
      isTopLooserLoading(false);

      topLooserStocks.assignAll(
        allLooserStocks.where((stock) =>
            stock.symbol?.toLowerCase().contains(query.toLowerCase()) ?? false),
      );
    }
  }

  void sortGainersByLTP(bool ascending) {
    final sorted = [...gainingStocks];
    sorted.sort((a, b) => ascending
        ? (a.ltp ?? 0).compareTo(b.ltp ?? 0)
        : (b.ltp ?? 0).compareTo(a.ltp ?? 0));
    gainingStocks.assignAll(sorted);
  }

  void sortGainersByPNL(bool ascending) {
    final sorted = [...gainingStocks];
    sorted.sort((a, b) => ascending
        ? (a.pnl ?? 0).compareTo(b.pnl ?? 0)
        : (b.pnl ?? 0).compareTo(a.pnl ?? 0));
    gainingStocks.assignAll(sorted);
  }

  void sortLosersByLTP(bool ascending) {
    final sorted = [...topLooserStocks];
    sorted.sort((a, b) => ascending
        ? (a.ltp ?? 0).compareTo(b.ltp ?? 0)
        : (b.ltp ?? 0).compareTo(a.ltp ?? 0));
    topLooserStocks.assignAll(sorted);
  }

  void sortLosersByPNL(bool ascending) {
    final sorted = [...topLooserStocks];
    sorted.sort((a, b) => ascending
        ? (a.pnl ?? 0).compareTo(b.pnl ?? 0)
        : (b.pnl ?? 0).compareTo(a.pnl ?? 0));
    topLooserStocks.assignAll(sorted);
  }

  getHoldingPositions({Broker? broker}) async {
    try {
      final tenant = box.read(PrefsKey.tenantId);
      final result = await ApiService.get(
          "tenant/$tenant/broker-accounts/positions?broker=${broker?.broker}",
          isTradingRequest: true);

      if (result.statusCode == 200) {
        List<PortfolioModel> positions = [];
        isLoading.value = false;
        if (result.data["rows"] == null) return positions;
        for (var data in result.data["rows"]) {
          positions.add(PortfolioModel.fromJson(data));
        }

        return positions;
      } else if (result.statusCode == 400 || result.statusCode == 500) {
        loginBroker(broker ?? Broker());
      } else {
        throw Exception('Failed to fetch user broker data');
      }
    } catch (e) {
      print('Error fetching user broker data: $e');
      throw Exception('Failed to fetch user broker data');
    }
  }

  loginBroker(Broker broker, {String? tag}) {
    UserBrokerAccountModelRow? userSubscribedBroker =
        findBroker(broker.broker ?? "");
    // if (userSubscribedBroker == null ||
    //     userSubscribedBroker.accountIdentifier == "") {
    if (broker.isActive!) {
      if (broker.broker == "ANGELONE") {
        Get.toNamed(Routes.ANGELONE_CONNECTION, parameters: {
          "apiUrl": broker.appUrl ?? "",
          "broker": broker.broker ?? "",
          "action": tag ?? "link",
          "accountId": userSubscribedBroker != null
              ? userSubscribedBroker.accountIdentifier ?? ""
              : "",
          "id":
              userSubscribedBroker != null ? userSubscribedBroker.id ?? "" : "",
        });
      } else if (broker.broker == "ZERODHA") {
        Get.toNamed(Routes.ZERODHA_CONNECTION, parameters: {
          "apiUrl": broker.appUrl ?? "",
          "broker": broker.broker ?? "",
          "action": tag ?? "link",
          "accountId": userSubscribedBroker != null
              ? userSubscribedBroker.accountIdentifier ?? ""
              : "",
          "id":
              userSubscribedBroker != null ? userSubscribedBroker.id ?? "" : "",
        });
      } else if (broker.broker == "UPSTOX") {
        Get.toNamed(Routes.UPSTOX_CONNECTION, parameters: {
          "apiUrl": broker.appUrl ?? "",
          "broker": broker.broker ?? "",
          "action": tag ?? "link",
          "accountId": userSubscribedBroker != null
              ? userSubscribedBroker.accountIdentifier ?? ""
              : "",
          "id":
              userSubscribedBroker != null ? userSubscribedBroker.id ?? "" : "",
        });
      } else if (broker.broker == "ALICEBLUE") {
        Get.toNamed(Routes.ALICEBLUE_CONNECTION, parameters: {
          "apiUrl": broker.appUrl ?? "",
          "broker": broker.broker ?? "",
          "action": tag ?? "link",
          "accountId": userSubscribedBroker != null
              ? userSubscribedBroker.accountIdentifier ?? ""
              : "",
          "id":
              userSubscribedBroker != null ? userSubscribedBroker.id ?? "" : "",
        });
      }
    }
    // }
  }
}
