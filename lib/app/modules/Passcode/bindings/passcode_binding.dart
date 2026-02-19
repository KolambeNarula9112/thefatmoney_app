import 'package:get/get.dart';

import '../controllers/passcode_controller.dart';

class PasscodeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PasscodeController>(
      () => PasscodeController(),
    );
  }
}
