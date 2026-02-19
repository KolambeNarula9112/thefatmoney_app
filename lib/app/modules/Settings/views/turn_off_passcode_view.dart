import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../controllers/settings_controller.dart';
class TurnOffPasscodeView extends GetView<SettingsController> {
  const TurnOffPasscodeView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    controller.passcode.clear();
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppTheme.isLightTheme.value
          ? colors.white
          : colors.ScaffoldGradient1,
      appBar: commonWidgets.settingAppbar(title: "turnOffPasscode".tr),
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
                    labelText: "enterYourCurrentPasscode".tr,
                    controller: controller.passcode,
                    isSecure: controller.isPassVisible.value,
                    maxLength: 4,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: false, signed: false),
                         inputFormat: [
                      FilteringTextInputFormatter
                          .digitsOnly, 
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
                // SizedBox(
                //   height: 30,
                //   // child: Obx(
                //   //   () => Text(
                //   //     controller.err.value,
                //   //     style: TextStyle(color: colors.redColor),
                //   //   ),
                //   // ),
                // ),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller.passcode,
                  builder: (context, value, child) {
                    final enabled = value.text.trim().length == 4;
                    return AbsorbPointer(
                      absorbing: !enabled,
                      child: Opacity(
                        opacity: enabled ? 1.0 : 0.5,
                        child: commonWidgets.primaryButton(
                          true,
                          onTap: enabled
                              ? () async {
                                  // since button is enabled only for 4-digit input,
                                  // directly verify pin
                                  bool isSuccess = await controller.verifyPin(context);
                                  if (isSuccess) {
                                    controller.updatePasscodeSettings();
                                    controller.isPasscodeOn.value = false;
                                    Get.back(result: true);
                                  }
                                }
                              : null,
                          eventName: "save".tr,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
