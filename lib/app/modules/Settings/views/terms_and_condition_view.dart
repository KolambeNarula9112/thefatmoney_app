import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../di/di.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/constant/padding_side.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';

class TermsAndConditionView extends StatelessWidget {
  final String heading;
  final String htmlContent;

  const TermsAndConditionView({
    Key? key,
    required this.heading,
    required this.htmlContent,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.isLightTheme.value
          ? colors.ScaffoldGradient1
          : colors.whitebgColor,
      appBar: AppBar(
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleSpacing: 0,
        title: Text(
          heading,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16.sp,
            color: AppTheme.isLightTheme.value
                ? Colors.white
                : colors.iconDarkColor,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: colors.transparent,
        shadowColor: colors.transparent,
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
      ),
      body: SingleChildScrollView(
        // padding: EdgeInsets.symmetric(
        //   horizontal: Get.width * commonSize.paddingWidth,
        // ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Divider(
              color: colors.dividerColour,
              thickness: 1.2.r,
            ),
            SizedBox(
              height: 15.h,
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Get.width * commonSize.paddingWidth,
              ),
              child: HtmlWidget(
                htmlContent,
                onTapUrl: (url) async {
                  final uri = Uri.parse(url.trim());
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  } else {
                    print('Could not launch $url');
                  }
                  return true;
                },
                textStyle: TextStyle(
                  color: colors.privacyColor,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
                customStylesBuilder: (element) {
                  if (element.localName == 'a') {
                    return {
                      'color':
                          AppTheme.isLightTheme.value ? '#1976D2' : '#2196F3',
                      'text-decoration': 'underline',
                    };
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
