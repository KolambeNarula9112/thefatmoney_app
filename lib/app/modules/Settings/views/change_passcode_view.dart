import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../controllers/settings_controller.dart';

class ChangePasscodeView extends StatefulWidget {
  const ChangePasscodeView({Key? key}) : super(key: key);

  @override
  State<ChangePasscodeView> createState() => _ChangePasscodeViewState();
}

class _ChangePasscodeViewState extends State<ChangePasscodeView> {
  final controller = Get.find<SettingsController>();

  @override
  void initState() {
    super.initState();
    //listener
    controller.passcode.addListener(controller.validateChangePasscodeForm);
    controller.newPasscode.addListener(controller.validateChangePasscodeForm);
    controller.confirmPasscode
        .addListener(controller.validateChangePasscodeForm);
  }

  @override
  void dispose() {
    // remove listeners
    controller.passcode.removeListener(controller.validateChangePasscodeForm);
    controller.newPasscode
        .removeListener(controller.validateChangePasscodeForm);
    controller.confirmPasscode
        .removeListener(controller.validateChangePasscodeForm);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor:
          AppTheme.isLightTheme.value ? colors.white : colors.ScaffoldGradient1,
      appBar: commonWidgets.settingAppbar(title: "changePasscode".tr),
      body: Container(
        decoration: AppTheme.getBackgroundDecoration(),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                30.height,
                Obx(() {
                  return commonWidgets.textField(
                    labelText: "enterYourPasscode".tr,
                    controller: controller.passcode,
                    isSecure: controller.isPassVisible.value,
                    maxLength: 4,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: false,
                      signed: false,
                    ),
                    inputFormat: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    suffixIcon: InkWell(
                      onTap: () {
                        controller.isPassVisible.value =
                            !controller.isPassVisible.value;
                      },
                      child: Icon(
                        controller.isPassVisible.value
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: colors.lightGreyColor,
                      ),
                    ),
                  );
                }),
                20.height,
                Obx(() {
                  return commonWidgets.textField(
                    controller: controller.newPasscode,
                    labelText: "enterYourNewPasscode".tr,
                    isSecure: controller.isNewPassVisible.value,
                    maxLength: 4,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: false,
                      signed: false,
                    ),
                      inputFormat: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    suffixIcon: InkWell(
                      onTap: () {
                        controller.isNewPassVisible.value =
                            !controller.isNewPassVisible.value;
                      },
                      child: Icon(
                        controller.isNewPassVisible.value
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: colors.lightGreyColor,
                      ),
                    ),
                  );
                }),
                20.height,
                //50.height,
                Obx(() {
                  return Opacity(
                    opacity:
                        controller.isChangePasscodeFormValid.value ? 1.0 : 0.3,
                    child: IgnorePointer(
                      ignoring: !controller.isChangePasscodeFormValid.value,
                      child: commonWidgets.primaryButton(
                        true,
                        eventName: "save".tr,
                        onTap: () {
                          controller.debouncer(() async {
                            Get.focusScope!.unfocus();
                            await Future.delayed(Duration(milliseconds: 400));
                            if (controller.passcode.text.isEmpty) {
                              commonWidgets.showCustomToast(
                                context,
                                message: "pleaseEnterPasscode".tr,
                                icon: Icon(Icons.close, color: colors.white),
                                iconBackgroundColor: colors.redColor,
                                backgroundColor: colors.errorMessageColor,
                                duration: const Duration(seconds: 4),
                              );
                            } else if (controller.passcode.text.length < 4) {
                              commonWidgets.showCustomToast(
                                context,
                                message: "pleaseEnter4DigitPasscode".tr,
                                icon: Icon(Icons.close, color: colors.white),
                                iconBackgroundColor: colors.redColor,
                                backgroundColor: colors.errorMessageColor,
                                duration: const Duration(seconds: 4),
                              );
                            } else {
                              controller.changePasscode();
                            }
                          });
                        },
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
