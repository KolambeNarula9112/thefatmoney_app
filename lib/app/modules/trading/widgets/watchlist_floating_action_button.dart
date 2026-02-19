import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../theme/app_colors.dart';
import '../controllers/trading_controller.dart';
import 'watchlist_view.dart';

class WatchlistFloatingAction extends StatefulWidget {
  const WatchlistFloatingAction({super.key});

  @override
  State<WatchlistFloatingAction> createState() => _WatchlistFloatingAction();
}

class _WatchlistFloatingAction extends State<WatchlistFloatingAction> {
  TradingController controller = Get.find<TradingController>();
  @override
  void initState() {
    super.initState();
  }

  void clickHandler() {
    showWatchlistCreationSheet(context, controller);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          bottom: 80,
          right: 10,
          child: GestureDetector(
            onTap: () => clickHandler(),
            child: Container(
              height: 55,
              width: 55,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [colors.buttonGradient1, colors.buttonGradient2],
                ),
              ),
              child: InkWell(
                child: Icon(Icons.add, color: colors.white, size: 30),
              ),
            ),
          ),
        )
      ],
    );
  }
}
