import 'package:get/get.dart';

class WatchlistController extends GetxController {
  // Observable list of watchlist names
  RxList<String> watchlists = <String>['My Watchlistsss'].obs;

  // Stores stocks for each watchlist
  RxMap<String, List<String>> watchlistStocks = <String, List<String>>{
    'My Watchlistssss': ['AADINDddv', 'SBI', 'TISCO', 'GAL', 'LIC']
  }.obs;

  // Track the currently selected watchlist index
  RxInt selectedIndex = 0.obs;
  RxString currentSortOption = 'Current Price'.obs;
  RxSet<String> addedStocks = <String>{}.obs;

  /// Adds a new watchlist name
  void addWatchlist(String name) {
    if (name.isNotEmpty && !watchlists.contains(name)) {
      watchlists.add(name);
      watchlistStocks[name] = []; // Initialize with empty stock list
      selectedIndex.value = watchlists.length - 1;
    }
  }

  void updateWatchlist(int index, String name, List<String> stocks) {
    final oldName = watchlists[index];
    if (oldName != name) {
      // If name changed, update the map key
      watchlistStocks[name] = watchlistStocks[oldName] ?? [];
      watchlistStocks.remove(oldName);
    }
    watchlists[index] = name;
    watchlistStocks[name] = stocks;
    update();
  }

  /// Removes a watchlist by index
  void removeWatchlist(int index) {
    if (index >= 0 && index < watchlists.length) {
      final name = watchlists[index];
      watchlistStocks.remove(name);
      watchlists.removeAt(index);

      if (selectedIndex.value >= watchlists.length) {
        selectedIndex.value = watchlists.length - 1;
      }
      if (watchlists.isEmpty) {
        selectedIndex.value = 0;
        addWatchlist('My Watchlist'); // Add default if empty
      }
    }
  }

  /// Clears all watchlists
  void clearWatchlists() {
    watchlists.clear();
    watchlistStocks.clear();
    selectedIndex.value = 0;
    addWatchlist('My Watchlist'); // Add default after clear
  }

  /// Sets the currently selected watchlist index
  void setSelectedIndex(int index) {
    if (index >= 0 && index < watchlists.length) {
      selectedIndex.value = index;
    }
  }

  /// Gets the current watchlist name
  String get currentWatchlist {
    return watchlists.isNotEmpty && selectedIndex.value < watchlists.length
        ? watchlists[selectedIndex.value]
        : '';
  }

  /// Gets stocks for a specific watchlist
  List<String> getStocksForWatchlist(int index) {
    if (index >= 0 && index < watchlists.length) {
      return watchlistStocks[watchlists[index]] ?? [];
    }
    return [];
  }

  /// Adds a stock to the current watchlist
  void addStockToCurrentWatchlist(String symbol) {
    if (symbol.isNotEmpty) {
      final currentName = currentWatchlist;
      if (currentName.isNotEmpty) {
        final stocks = watchlistStocks[currentName] ?? [];
        if (!stocks.contains(symbol)) {
          stocks.add(symbol);
          watchlistStocks[currentName] = stocks;
          update();
        }
      }
    }
  }

  bool isAdded(String stockTitle) {
    return addedStocks.contains(stockTitle);
  }

  void toggleStock(String stockTitle) {
    if (addedStocks.contains(stockTitle)) {
      addedStocks.remove(stockTitle);
    } else {
      addedStocks.add(stockTitle);
    }
    update(); // notify GetBuilder listeners
  }
}
