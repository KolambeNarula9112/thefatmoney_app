import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService {
  IO.Socket? socket;

  void connectSocket({required String userId}) {
    final url = 'https://staging-api-zlwf4mgukq-el.a.run.app?userId=$userId';

    socket = IO.io(
      '$url',
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );

    socket!.onConnect((_) {
      print('✅ Socket connected for userId: $userId');
    });

    socket!.onDisconnect((_) {
      print('❌ Socket disconnected');
    });

    // You can still add your other event listeners here if needed
    // but we’ll move postBatchUpdate handling to controller

    socket!.connect();
  }

  void disconnectSocket() {
    socket?.disconnect();
    print('🔌 Socket manually disconnected');
  }

  void onEvent(String eventName, Function(dynamic data) callback) {
    socket?.on(eventName, callback);
  }

  void emitEvent(String event, dynamic data) {
    socket?.emit(event, data);
    print('📤 Emitted event: $event with data: $data');
  }
}
