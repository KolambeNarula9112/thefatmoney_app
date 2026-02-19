import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:thefatmoney/app/modules/Settings/views/widgets/language_settings.dart';

import '../../../data/models/users/user_model.dart';
import '../../../data/network/api_repo/auth_api/auth_api.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/storage/prefs_key.dart';
import '../controllers/settings_controller.dart';
import 'widgets/other_settings.dart';
import 'widgets/passcode_settings.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final SettingsController controller = Get.find<SettingsController>();
  ValueNotifier<bool> isLanguageEnabled = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    try {
      isLanguageEnabled.value = box.read("isLanguageEnabled") ?? false;
    } catch (e) {
      print(e);
      isLanguageEnabled.value = false;
    }
    fetch();
  }

  fetch() async {
    await authServiceCall.getUserDetails();
    controller.settingsData.value = await box.read(PrefsKey.settings);
    controller.settingsData.refresh();
    if (controller.settingsData["language"]["languageSetting"]
            .toString()
            .toLowerCase() ==
        "english") {
      controller.selectedLanguageIndex.value = 1;
      controller.selectedLanguageIndex.refresh();
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    String currentUserStr = box.read(PrefsKey.currentUser);
    dynamic currentUserJson = jsonDecode(currentUserStr);
    UserModel currentUser = UserModel.fromJson(currentUserJson);
    return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: commonWidgets.settingAppbar(title: 'settings'.tr),
        body: RefreshIndicator(
          onRefresh: () async {
            await authServiceCall.getUserDetails();
            controller.settingsData.value = await box.read(PrefsKey.settings);
            controller.settingsData.refresh();
            if (controller.settingsData["language"]["languageSetting"]
                    .toString()
                    .toLowerCase() ==
                "english") {
              controller.selectedLanguageIndex.value = 1;
              controller.selectedLanguageIndex.refresh();
            }
          },
          child: SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            child: Obx(
              () => Stack(
                children: [
                  Container(
                    height: Get.height,
                    width: Get.width,
                    decoration: BoxDecoration(
                        gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        colors.ScaffoldGradient2,
                        colors.ScaffoldGradient1
                      ],
                    )),
                  ),
                  SafeArea(
                    child: controller.settingsData.isEmpty
                        ? Center(
                            child: CircularProgressIndicator(
                              color: colors.blueColor,
                            ),
                          )
                        : SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            child: Container(
                              padding: EdgeInsets.only(left: 16.w, right: 16.w),
                              child: Column(
                                children: [
                                  30.height,
                                  OtherSettings(),
                                  PasscodeSettings(),
                                  ValueListenableBuilder(
                                      valueListenable: isLanguageEnabled,
                                      builder: (context, value, child) =>
                                          Visibility(
                                              visible: value,
                                              child: LanguageSettings()))
                                ],
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ));
  }
}
