import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

class InsuranceController extends GetxController {
  RxInt selectedTabIndex = 0.obs;
  RxBool isStackCardAutoPlayActive = true.obs;
  Rx<String> selectedGainType = "General".obs;
  RxList<Widget> stackedCards = <Widget>[].obs;
  changeTabIndex(int i, BuildContext context) {
    selectedTabIndex.value = i;
    // Get.off(() => screens[i]);
    // Navigate to Second Screen
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(builder: (context) => screens[i]),
    // );
  }
}
