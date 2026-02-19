import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../../core/network/socket_url.dart';
import '../../../utils/storage/prefs_key.dart';

io.Socket? socketInstance;

//Initialize Socket Connection
dynamic initSocketManager() {
  print("fskjfhskjdfkjsd");
  // buildContext = context;
  // if (socket != null) return;
  socketInstance = io.io(
    "${SocketConstants.socketUrl}",
    <String, dynamic>{
      SocketConstants.transportsHeader: [SocketConstants.webSocketOption],
    },
  );
  print(SocketConstants.socketUrl);
  socketInstance?.connect();
  socketGlobalListeners();
}

//Socket Global Listener Events
dynamic socketGlobalListeners() {
  print("fdskjfhdskjfdkjs");
  socketInstance?.on(SocketConstants.eventConnect, onConnect);
  socketInstance?.on(SocketConstants.eventDisconnect, onDisconnect);
  socketInstance?.on(SocketConstants.onSocketError, onConnectError);
  socketInstance?.on(SocketConstants.eventConnectTimeout, onConnectError);
  // socketInstance?.on(
  //     SocketConstants.socket_register_call, onsocketregistercall);
  // socketInstance?.on(SocketConstants.socket_disconnect, onDisconnect);
  // socketInstance?.on(
  //     SocketConstants.join_room_connected, joinRoomConnectedCall);
  // socketInstance?.on(
  //   SocketConstants.new_message,
  //   (data) {
  //     onNewMessage(data);
  //     onNewSupportMessage(data);
  //   },
  // );
  // socketInstance?.on(
  //   SocketConstants.count_update,
  //   (data) {
  //     onCountUpdate(data);
  //   },
  // );
  // socketInstance?.on(
  //   SocketConstants.get_notification_count,
  //   (data) {
  //     print(data);
  //     print("ghgvjgkghkbhhb");
  //     onNewNotification(data);
  //   },
  // );
}

//Get This Event After Successful Connection To Socket
dynamic onConnect(_) async {
  print(socketInstance?.id);
  print(box.read(PrefsKey.tenantId));
  print('nfjeincuyufhrhu');

  print("Socket connect.....................");
  socketInstance!.emit(
    "socket_register",
    {
      "user_id": await box.read(PrefsKey.tenantId),
    },
  );
  print("${socketInstance!.id}===> connected socket....................");
}

dynamic onsocketregistercall(data) async {
  print(data);
  print("Socket register successfully.....................");
  box.write(PrefsKey.socketId, socketInstance!.id);
}

//Get This Event After Connection Lost To Socket Due To Network Or Any Other Reason
dynamic onDisconnect(_) {
  print("Socket Disconnect.....................");

  // ConsoleLogUtils.printLog("===> Disconnected socket....................");
}

//Get This Event After Connection Error To Socket With Error
dynamic onConnectError(error) {
  // ConsoleLogUtils.printLog("===> ConnectError socket.................... $error");
}

// Get This Event After send Message
dynamic onNewMessage(data) async {
  print("On New Message Emits received");
  print(data);
  // ChatScreenController chatController = Get.find();
  // chatController.newMessageEvent(data);
}

dynamic onNewSupportMessage(data) async {
  print("On New Support Message Emits received");
  print(data);
  // SupportChatController supportChatController = Get.find();
  // supportChatController.newMessageEvent(data);
}

// Get This Event After send Message to update data in background
dynamic onCountUpdate(data) async {
  print("On Update Messages count Emits received");
  // MessageScreenController messagesController = Get.find();
  // messagesController.updateCountMessage(data);
}

dynamic onNewNotification(data) async {
  print(data);
  print("On Update Notification count Emits received");
  // HomeController homeController=Get.find();
  // homeController.updateNotificationCount(data);
}

dynamic joinRoomConnectedCall(data) async {
  print(data);
  print("Join room connected successfully.....................");
}

class emits {
  joinroom(data) {
    print(data);
    print("join room done");
    // socketInstance?.emit(SocketConstants.join_room, data);
    print("This is joined");
  }

  leftroom(data) {
    print(data);
    print('rijceghnjfbcyhfj');
    // socketInstance?.emit(SocketConstants.left_room, data);
  }

  notificationRead(data) {
    // socketInstance?.emit(SocketConstants.is_notified, data);
  }
}
