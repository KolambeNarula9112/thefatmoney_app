import 'package:get/get.dart';
import 'package:thefatmoney/app/modules/new_acc_dashboard/views/acc_bottom_bar_view.dart';
import 'package:thefatmoney/di/di.dart';

import '../../../routes/app_pages.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../new_trading_dashboard/views/trading_bottom_bar_view.dart';
import '../../trading/views/trading_screen.dart';

class SideMenuController extends GetxController {
  RxInt selectedIndex = 1.obs;

  changeTab(int index) {
    selectedIndex.value = index;
    selectedIndex.refresh();
    routeToNewDashboard();
  }

  routeToNewDashboard() {
    switch (selectedIndex.value) {
      case 0:
        {
          Get.back();
        }
        break;
      case 1:
        {
          locator<UserTracing>().trace("", ScreensTracing.accDashboardScreen.name,
              "Side Menu Dashboard Button Tapped");
          Get.offAllNamed(Routes.NEW_BOTTOM_BAR);
        }
        break;
      case 2:
        {
          locator<UserTracing>().trace("", ScreensTracing.tradingScreen,
              "Side Menu Trading Button Tapped");
          Get.offAll(() => TradingScreen());
        }
        break;
      case 3:
        {
          Get.back();
        }
        break;
      case 4:
        {
          Get.back();
        }
        break;
      case 5:
        {
          Get.back();
        }
        break;
    }
  }
}
