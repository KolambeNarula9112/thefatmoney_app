import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:get/get.dart';
import 'package:html/parser.dart' as html_parser;

import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/constant/padding_side.dart';
import '../../Settings/controllers/settings_controller.dart';

class TncWidget extends StatefulWidget {
  final String? data;
  const TncWidget({Key? key, this.data}) : super(key: key);

  @override
  State<TncWidget> createState() => _TncWidgetState();
}

class _TncWidgetState extends State<TncWidget> {
  final SettingsController settingsController = Get.find<SettingsController>();
  final Set<Factory<OneSequenceGestureRecognizer>> gestureRecognizers = {
    Factory(() => EagerGestureRecognizer())
  };
  ScrollController scrollController = ScrollController();

  ValueNotifier<bool> isReachedAtBottom = ValueNotifier<bool>(false);
  ValueNotifier<bool> isAgreeToTnC = ValueNotifier<bool>(false);
  String? h2Title;
  String? cleanedHtml;

  @override
  void initState() {
    super.initState();

    if (widget.data != null) {
      final doc = html_parser.parse(widget.data!);
      final h2Element = doc.querySelector('h2');
      h2Title = h2Element?.text.trim();
      h2Element?.remove();
      cleanedHtml = doc.body?.innerHtml;
    }

    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 50) {
        isReachedAtBottom.value = true;
      } else {
        isReachedAtBottom.value = false;
      }
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return PopScope(
      onPopInvokedWithResult: (didPop, value) {},
      child: SizedBox(
        height: Get.height * 0.8,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Row(
                children: [
                  if (h2Title != null)
                    Expanded(
                      child: Text(
                        h2Title!,
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: colors.iconDarkColor,
                        ),
                      ),
                    ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context, false);
                    },
                    child: const Icon(
                      Icons.close,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            Divider(
              color: colors.dividerColour,
              thickness: 1.2,
            ),
            SizedBox(height: 12.h),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: ScrollbarTheme(
                  data: ScrollbarThemeData(
                      thumbColor:
                          WidgetStateProperty.all(colors.ScaffoldGradient1),
                      thickness: WidgetStateProperty.all(4),
                      radius: Radius.circular(20),
                      mainAxisMargin: 10,
                      minThumbLength: 40,
                      crossAxisMargin: 3),
                  child: Scrollbar(
                    controller: scrollController,
                    thumbVisibility: true,
                    child: SingleChildScrollView(
                      controller: scrollController,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: Get.width * commonSize.paddingWidth,
                        ),
                        child: HtmlWidget(
                          cleanedHtml ?? settingsController.terms,
                          textStyle: TextStyle(
                            color: colors.privacyColor,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
                          ),
                          customStylesBuilder: (element) {
                            if (element.localName == 'a') {
                              return {
                                'color': AppTheme.isLightTheme.value
                                    ? '#1976D2' 
                                    : '#2196F3',
                                'text-decoration': 'underline',
                              };
                            }
                            return null;
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            ValueListenableBuilder(
              valueListenable: isReachedAtBottom,
              builder: (context, bool isReachedAtBottomValue, child) => Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: ValueListenableBuilder(
                  valueListenable: isAgreeToTnC,
                  builder: (context, bool isAgreeToTnCValue, child) =>
                      GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: isReachedAtBottomValue
                        ? () {
                            isAgreeToTnC.value = !isAgreeToTnCValue;
                          }
                        : null, // Disable tap when not reached bottom
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 13.h,
                          width: 13.w,
                          margin: EdgeInsets.only(top: 4.h),
                          child: Checkbox(
                            checkColor: colors.white,
                            fillColor: WidgetStateProperty.resolveWith<Color>(
                                (Set<WidgetState> states) {
                              if (states.contains(WidgetState.selected)) {
                                return isReachedAtBottomValue
                                    ? (isDark
                                        ? colors.buttonGradient2
                                        : Colors.black)
                                    : colors.greyFont;
                              }
                              return Colors.white;
                            }),
                            side: BorderSide(
                                color: isReachedAtBottomValue
                                    ? Colors.grey
                                    : Colors.grey.withOpacity(0.5),
                                width: 1),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4)),
                            value: isReachedAtBottomValue
                                ? isAgreeToTnCValue
                                : false,
                            onChanged: isReachedAtBottomValue
                                ? (value) {
                                    isAgreeToTnC.value = value!;
                                  }
                                : null, // Disable when not reached bottom
                          ),
                        ),
                        SizedBox(width: 9.w),
                        Flexible(
                          child: Opacity(
                            opacity: isReachedAtBottomValue
                                ? 1.0
                                : 0.5,
                            child: Text.rich(
                              TextSpan(
                                text: "byContinuingAgree".tr,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w400,
                                  color: isDark
                                      ? colors.privacyColor
                                      : Colors.black,
                                ),
                                children: [
                                  TextSpan(
                                    text: "termsAndConditions".tr,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w400,
                                      color: AppTheme.isLightTheme.value
                                          ? colors.blueColor
                                          : const Color(0xFF00BAEC),
                                    ),
                                    recognizer: isReachedAtBottomValue
                                        ? (TapGestureRecognizer()
                                          ..onTap = () {
                                            settingsController.getTerms(
                                              isBottomSheet: true,
                                              context: context,
                                            );
                                          })
                                        : null,
                                  ),
                                  TextSpan(text: "and".tr),
                                  TextSpan(
                                    text: "privacyPolicy".tr,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w400,
                                      fontFamily: "regular",
                                      color: AppTheme.isLightTheme.value
                                          ? colors.blueColor
                                          : const Color(0xFF00BAEC),
                                    ),
                                    recognizer: isReachedAtBottomValue
                                        ? (TapGestureRecognizer()
                                          ..onTap = () {
                                            settingsController
                                                .getPrivacyPolicies(
                                              isBottomSheet: true,
                                              context: context,
                                            );
                                          })
                                        : null,
                                  ),
                                 TextSpan(text: "agreeSuffix".tr),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Container(
              margin: EdgeInsets.only(right: 20.w, top: 10.h, left: 20.w),
              width: double.infinity,
              height: 45,
              child: ValueListenableBuilder2<bool, bool>(
                first: isReachedAtBottom,
                second: isAgreeToTnC,
                builder: (context, isReached, isChecked, child) {
                  final isEnabled = isReached && isChecked;
                  return Opacity(
                    opacity: isEnabled ? 1.0 : 0.3,
                    child: commonWidgets.primaryButton(
                      isEnabled,
                      eventName: "proceed".tr,
                      isDark: false,
                      onTap:
                          isEnabled ? () => Navigator.pop(context, true) : null,
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

/// A helper widget to listen to two ValueNotifiers at once
class ValueListenableBuilder2<A, B> extends StatelessWidget {
  final ValueNotifier<A> first;
  final ValueNotifier<B> second;
  final Widget Function(BuildContext, A, B, Widget?) builder;
  final Widget? child;

  const ValueListenableBuilder2({
    Key? key,
    required this.first,
    required this.second,
    required this.builder,
    this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<A>(
      valueListenable: first,
      builder: (context, a, _) {
        return ValueListenableBuilder<B>(
          valueListenable: second,
          builder: (context, b, _) {
            return builder(context, a, b, child);
          },
        );
      },
    );
  }
}
