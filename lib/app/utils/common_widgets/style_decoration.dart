import 'package:flutter/material.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

StyleAndDecoration styleAndDecoration = StyleAndDecoration();

class StyleAndDecoration {
  BoxDecoration borderButtonDecoration = BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      // border: Border.fromBorderSide(BorderSide.lerp(
      //     BorderSide(color: color.buttonGradient1),
      //     BorderSide(color: color.buttonGradient2),
      //     20)),
      color: colors.white,
      border: Border.all(color: colors.textButtonColor)
      // border: GradientBoxBorder(gradient:LinearGradient(colors: [colors.buttonGradient1,
      // colors.buttonGradient2]))
      // gradient: LinearGradient(
      //   colors: [
      //     color.buttonGradient1.withOpacity(0.3),
      //     color.buttonGradient2.withOpacity(0.3)
      //   ],
      // ),
      );
  BoxDecoration borderlessButtonDecoration = BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      color: colors.white,
      border: Border.all(color: colors.blankFieldBorder));
  BoxDecoration settingbtnselectedDecoration = BoxDecoration(
      border: Border.all(color: colors.blueColor),
      borderRadius: BorderRadius.circular(12.0),
      color: colors.buttonBlueShade);

  BoxDecoration settingbtnDecoration = BoxDecoration(
      border: Border.all(color: colors.blankFieldBorder),
      borderRadius: BorderRadius.circular(12.0),
      color: colors.transparent);
  BoxDecoration solidGradientBoxDecoration = BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      gradient: LinearGradient(
          colors: [colors.buttonGradient1, colors.buttonGradient2]));
  BoxDecoration liteGradientBoxDecoration = BoxDecoration(
    borderRadius: BorderRadius.circular(8),
    gradient: LinearGradient(
      colors: [colors.buttonGradient1, colors.buttonGradient2],
    ),
  );

  BoxDecoration borderContainerDecoration = BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      // border: Border.fromBorderSide(BorderSide.lerp(
      //     BorderSide(color: color.buttonGradient1),
      //     BorderSide(color: color.buttonGradient2),
      //     20)),
      color: AppTheme.isLightTheme.value ? colors.white : colors.transparent,
      border: GradientBoxBorder(
          gradient: LinearGradient(
              colors: [colors.buttonGradient1, colors.buttonGradient2]))
      // gradient: LinearGradient(
      //   colors: [
      //     color.buttonGradient1.withOpacity(0.3),
      //     color.buttonGradient2.withOpacity(0.3)
      //   ],
      // ),
      );
  BoxDecoration settingsContainerDecoration = BoxDecoration(
      borderRadius: BorderRadius.circular(5),
      // border: Border.fromBorderSide(BorderSide.lerp(
      //     BorderSide(color: color.buttonGradient1),
      //     BorderSide(color: color.buttonGradient2),
      //     20)),
      color: colors.white,
      border: Border.all(color: colors.blueColor)
      // gradient: LinearGradient(
      //   colors: [
      //     color.buttonGradient1.withOpacity(0.3),
      //     color.buttonGradient2.withOpacity(0.3)
      //   ],
      // ),
      );

  TextStyle inputFieldTextStyle = TextStyle(
      color: colors.darkText, fontSize: 20.0, fontWeight: FontWeight.w500);

  TextStyle richTextStyle = TextStyle(
      color: AppTheme.isLightTheme.value ? colors.liteText : colors.white,
      fontFamily: "regular",
      fontSize: 16.0,
      fontWeight: FontWeight.w400);

  // Color hexToColor(String code) {
  //   if (code == null) {
  //     return Colors.black;
  //   }
  //   return Color(int.parse(code.substring(1, 7), radix: 16) + 0xFF000000);
  // }

  Color hexToColor(String hexString) {
    try {
      final buffer = StringBuffer();
      if (hexString.length == 7 || hexString.length == 9) {
        buffer.write('FF');
      }
      buffer.write(hexString.replaceFirst('#', ''));
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (e) {
      // Return a default color in case of an error
      return Colors.grey; // Replace with your default color
    }
  }
}
