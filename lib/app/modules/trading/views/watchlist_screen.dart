import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../widgets/watchlist_view.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: Get.height * 0.45,
      color: isDark ? Colors.transparent : Colors.white,
      child: WatchListView(),
    );
  }
}
