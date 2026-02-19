import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';

class MyConnectivity {
  MyConnectivity._();

  static final _instance = MyConnectivity._();
  static MyConnectivity get instance => _instance;
  final _connectivity = Connectivity();
  final _controller = StreamController.broadcast();
  Stream get myStream => _controller.stream;

  void initialise() async {
    List<ConnectivityResult> results = await _connectivity.checkConnectivity();
    ConnectivityResult result = results.first; // Take the first result
    _checkStatus(result);

    _connectivity.onConnectivityChanged
        .listen((List<ConnectivityResult> results) {
      for (var result in results) {
        _checkStatus(result);
      }
    });
  }

  void _checkStatus(ConnectivityResult result) async {
    bool isOnline = false;
    
    // Skip internet lookup if connectivity is 'none'
    if (result == ConnectivityResult.none) {
      isOnline = false;
      _controller.sink.add({result: isOnline});
      return;
    }
    
    // Retry with progressive delays to handle app resume scenarios
    const maxRetries = 3;
    const retryDelays = [100, 200, 300];
    
    for (int attempt = 0; attempt < maxRetries; attempt++) {
      try {
        if (attempt > 0) {
          await Future.delayed(Duration(milliseconds: retryDelays[attempt - 1]));
        }
        
        final lookupResult = await InternetAddress.lookup('example.com')
            .timeout(Duration(seconds: 3));
        
        if (lookupResult.isNotEmpty && lookupResult[0].rawAddress.isNotEmpty) {
          isOnline = true;
          break;
        }
      } on SocketException catch (_) {
        isOnline = false;
      } on TimeoutException catch (_) {
        isOnline = false;
      }
    }
    
    _controller.sink.add({result: isOnline});
  }

  void disposeStream() => _controller.close();

  Future<bool> isNetworkAvailable() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  /// returns true if connected to mobile
  Future<bool> isConnectedToMobile() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult == ConnectivityResult.mobile;
  }

  /// returns true if connected to wifi
  Future<bool> isConnectedToWiFi() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult == ConnectivityResult.wifi;
  }
}
