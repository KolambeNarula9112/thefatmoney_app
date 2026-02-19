import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/common_widgets/common_extension.dart';
import '../../../utils/common_widgets/loader.dart';
import '../controllers/settings_controller.dart';

class SetPasscodeView extends StatefulWidget {
  const SetPasscodeView({super.key});

  @override
  State<SetPasscodeView> createState() => _SetPasscodeViewState();
}

class _SetPasscodeViewState extends State<SetPasscodeView> {
  final controller = Get.find<SettingsController>();
  bool isSaveEnabled = false;

  @override
  void initState() {
    super.initState();
    controller.passcode.text = "";
    controller.confirmPasscode.text = "";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor:
          AppTheme.isLightTheme.value ? colors.white : colors.ScaffoldGradient1,
      appBar: commonWidgets.settingAppbar(title: "setPasscode".tr),
      body: Container(
        decoration: AppTheme.getBackgroundDecoration(),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                30.height,
                Obx(() {
                  bool isHidden = controller.isPassVisible.value;
                  return commonWidgets.textField(
                    labelText: "enterYourNewPasscode".tr,
                    controller: controller.passcode,
                    isSecure: isHidden,
                    maxLength: 4,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: false,
                      signed: false,
                    ),
                    inputFormat: [
                      FilteringTextInputFormatter
                          .digitsOnly, 
                    ],
                    suffixIcon: InkWell(
                      onTap: () {
                        controller.isPassVisible.value = !isHidden;
                      },
                      child: Icon(
                        isHidden
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: isHidden
                            ? colors.white.withOpacity(0.5)
                            : colors.white,
                      ),
                    ),
                  );
                }),
                //20.height,
                // Obx(() {
                //   bool isHidden = controller.isConfPassVisible.value;
                //   return commonWidgets.textField(
                //     controller: controller.confirmPasscode,
                //     labelText: "Re-enter your passcode",
                //     isSecure: isHidden,
                //     maxLength: 4,
                //     keyboardType: const TextInputType.numberWithOptions(
                //       decimal: false,
                //       signed: false,
                //     ),
                //     suffixIcon: InkWell(
                //       onTap: () {
                //         controller.isConfPassVisible.value = !isHidden;
                //       },
                //       child: Icon(
                //           isHidden
                //               ? Icons.visibility_off_outlined
                //               : Icons.visibility_outlined,
                //           color: isHidden
                //               ? colors.white.withOpacity(0.5)
                //               : colors.white),
                //     ),
                //   );
                // }),
                20.height,
                commonWidgets.primaryButton(true, onTap: () async {
                  if (controller.passcode.text.isEmpty) {
                    commonWidgets.showCustomToast(
                      context,
                      message: "pleaseEnterPasscode".tr,
                      icon: Icon(Icons.close, color: colors.white),
                      iconBackgroundColor: colors.redColor,
                      backgroundColor: colors.errorMessageColor,
                      duration: const Duration(seconds: 4),
                    );
                    // customLoader.showError(error: "Please Enter Passcode");
                  } else if (controller.passcode.text.length < 4) {
                    commonWidgets.showCustomToast(
                      context,
                      message: "pleaseEnter4DigitPasscode".tr,
                      icon: Icon(Icons.close, color: colors.white),
                      iconBackgroundColor: colors.redColor,
                      backgroundColor: colors.errorMessageColor,
                      duration: const Duration(seconds: 4),
                    );
                    // customLoader.showError(
                    //     error: "Please Enter 4 Digit Passcode");
                  } else {
                    await controller.setPasscode();
                  }
                }, eventName: "save".tr),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
