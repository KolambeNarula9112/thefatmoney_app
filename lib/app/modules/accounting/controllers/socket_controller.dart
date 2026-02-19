import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../../socket_service.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/utils.dart';
import 'accounting_dash_board_controller.dart';

class SocketController extends GetxController {
  final _box = GetStorage();
  final SocketService _socketService = SocketService();

  var postBatchData = {}.obs; // Reactive data for UI updates

  @override
  void onInit() {
    super.onInit();
    // initializeSocket();
  }

  Future<void> initializeSocket() async {
    final userId = await box.read(PrefsKey.user);

    if (userId.isEmpty) {
      print('⚠️ No userId found in storage.');
      return;
    }

    _socketService.connectSocket(userId: userId);
  }

  Future<void> connectUserToSocket() async {
    final userId = await box.read(PrefsKey.user);
    _socketService.emitEvent('registerUser', userId);
  }

  Future<void> listenBatchUpdate(
      {required AccountingDashboardController controller}) async {
    _socketService.onEvent('postBatchUpdate', (data) async {
      print('📦 postBatchUpdate received: $data');
      postBatchData.value = data;
      if (data['message'] == 'Post batch update completed') {
        await Utils.loadAccountingHomeScreenData(force: true);
        controller.isManualSyncing.value = false;
        controller.isManualSyncing.refresh();
        controller.isMessageSyncing.value = false;
        controller.isMessageSyncing.refresh();
      }
    });
  }

  @override
  void onClose() {
    _socketService.disconnectSocket();
    super.onClose();
  }
}
