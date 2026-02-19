import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/di/di.dart';
import '../../../theme/app_colors.dart';

import '../../../theme/app_theme.dart';
import '../../../utils/constant/padding_side.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/settings_controller.dart';

class FaqsView extends GetView<SettingsController> {
  const FaqsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SettingsController>(builder: (logic) {
      final String appBarTitle =
          (controller.faqs != null && controller.faqs.isNotEmpty)
              ? (controller.faqs[0]['content']?['title'] ?? 'FAQs')
              : 'FAQs';

      return Scaffold(
        backgroundColor: AppTheme.isLightTheme.value
            ? colors.ScaffoldGradient1
            : colors.whitebgColor,
        appBar: AppBar(
          title: Text(
            appBarTitle,
            style: TextStyle(
              color: AppTheme.isLightTheme.value
                  ? colors.white
                  : colors.iconDarkColor,
            ),
          ),
          leading: IconButton(
            onPressed: () {
              locator<UserTracing>().trace(ScreensTracing.backButton,
                  ScreensTracing.backButton, ScreensTracing.backButton);
              Get.back();
            },
            icon: Icon(
              Icons.arrow_back,
              color: colors.iconDarkColor,
            ),
          ),
          backgroundColor: colors.transparent,
          shadowColor: colors.transparent,
        ),
        body: controller.faqs == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(
                    color: colors.dividerColour,
                    thickness: 1.2.r,
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: controller.faqs.length,
                      itemBuilder: (BuildContext context, int index) {
                        final faq = controller.faqs[index];
                        final content = faq['content']?['content'] ?? '';
                        return Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: Get.width * commonSize.paddingWidth,
                            vertical: 10,
                          ),
                          child: HtmlWidget(
                            content,
                            renderMode: RenderMode.column,
                            textStyle: TextStyle(
                              color: colors.privacyColor,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
      );
    });
  }
}
