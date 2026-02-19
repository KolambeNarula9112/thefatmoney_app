import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

import '../../../../main.dart';
import '../../theme/app_colors.dart';

CustomLoader customLoader = CustomLoader();

class CustomLoader {
  EasyLoading easyLoading = EasyLoading.instance
    ..animationDuration = Duration(seconds: 2)
    ..userInteractions = false
    ..loadingStyle = EasyLoadingStyle.custom;

  OverlayEntry? _overlayEntry;
  AnimationController? _animationController;
  var dialogLoader;

  showLoader() {
    // stopLoader();

    // Throws overlay error
    // This Overlay widget cannot be marked as needing to build because the framework is already in the process of building widgets. A widget can be marked as needing to be built during the build phase only if one of its ancestors is currently building. This exception is allowed because the framework builds parent widgets before children, which means a dirty descendant will always be built. Otherwise, the framework might not visit this widget during this build phase.
    // I/flutter ( 8536): The widget on which setState() or markNeedsBuild() was called was:

    if (_animationController != null) return;

    _animationController = AnimationController(
      vsync: navigatorKey.currentState!, // Make sure navigatorKey is used here
      duration: const Duration(seconds: 2),
    )..repeat();

    // _overlayEntry = _createOverlayEntry();
    // navigatorKey.currentState?.overlay?.insert(_overlayEntry!);
    //
    // if (_overlayEntry != null)
    //   {
    //     stopLoader();
    //   }; // Prevent showing multiple loaders
    //
    // _animationController = AnimationController(
    //   vsync: navigatorKey.currentState!,
    //   duration: const Duration(seconds: 2),
    // )..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      dialogLoader = showDialog(
        context: navigatorKey.currentState!.context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return _loaderwidget();
        },
      );
    });
  }

  showProgressbar() {
    EasyLoading.showProgress(0.3, status: 'downloading...');
  }

  showSuccess() {
    EasyLoading.showSuccess('Great Success!');
  }

  showError({required String error}) {
    ShowMsg(error);
  }

  showInfo() {
    EasyLoading.showInfo('Useful Information.', dismissOnTap: true);
  }

  void ShowMsg(String msg) {
    final snackBar = SnackBar(
      backgroundColor: const Color.fromARGB(255, 251, 0, 0),
      content: Text(
        msg,
        style: TextStyle(fontWeight: FontWeight.bold, color: colors.white),
      ),
      duration: Duration(seconds: 2),
    );
    ScaffoldMessenger.of(navigatorKey.currentState!.context)
        .showSnackBar(snackBar);
  }

  showToast() {
    EasyLoading.showToast('Toast',
        toastPosition: EasyLoadingToastPosition.bottom,
        duration: Duration(seconds: 1),
        dismissOnTap: true,
        maskType: EasyLoadingMaskType.clear);
  }

  stopLoader() async {
    if (_animationController == null) return;
    if (dialogLoader == null) return;
    Get.back();
    dialogLoader = null;
    Future.delayed(Duration(milliseconds: 200), () {
      _animationController?.reset();
      _animationController?.dispose();
      _animationController = null;
    });
  }

  OverlayEntry _createOverlayEntry() {
    return OverlayEntry(
      builder: (context) => Positioned(
        top: 0,
        left: 0,
        right: 0,
        bottom: 0,
        child: _animationController != null
            ? Stack(
                children: [
                  // Background dimming
                  Container(
                    height: Get.height,
                    color: Colors.black26, // Dimmed background
                  ),
                  Center(
                    child: AnimatedBuilder(
                      animation: _animationController!,
                      builder: (context, child) {
                        return Transform(
                          transform: Matrix4.identity()
                            ..rotateY(_animationController!.value *
                                2.0 *
                                3.14159265359), // Rotates around X-axis
                          alignment: Alignment.center,
                          child: Image.asset(
                            'assets/loader.png',
                            width: 150,
                            height: 150,
                          ),
                        );
                      },
                    ),
                  )
                ],
              )
            : SizedBox(),
      ),
    );
  }

  Widget _loaderwidget() {
    return WillPopScope(
      onWillPop: () async => false,
      child: _animationController != null
          ? Stack(
              children: [
                // Background dimming
                Container(
                  height: Get.height,
                  color: Colors.black26, // Dimmed background
                ),
                Center(
                  child: AnimatedBuilder(
                    animation: _animationController!,
                    builder: (context, child) {
                      return Transform(
                        transform: Matrix4.identity()
                          ..rotateY((_animationController?.value ?? 0) *
                              2.0 *
                              3.14159265359), // Rotates around X-axis
                        alignment: Alignment.center,
                        child: Image.asset(
                          'assets/loader.png',
                          width: 150,
                          height: 150,
                        ),
                      );
                    },
                  ),
                )
              ],
            )
          : SizedBox(),
    );
  }
}
