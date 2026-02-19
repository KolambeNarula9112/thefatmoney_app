import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../routes/app_pages.dart';
import '../utils/storage/prefs_key.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  //TODO: change back to false
  static RxBool isLightTheme = false.obs;

  static toggleTheme() async {
    isLightTheme.value = !isLightTheme.value;
    await box.write(PrefsKey.isLightTheme, isLightTheme.value);
    Get.changeThemeMode(isLightTheme.value ? ThemeMode.light : ThemeMode.dark);

    // //status bar
    SystemChrome.setSystemUIOverlayStyle(
      isLightTheme.value
          ? SystemUiOverlayStyle(
              systemNavigationBarColor: Color(0xFF000000),
              systemNavigationBarIconBrightness: Brightness.light,
              statusBarIconBrightness: Brightness.dark,
              statusBarBrightness: Brightness.light,
              statusBarColor: colors.white,
            )
          : SystemUiOverlayStyle(
              systemNavigationBarColor: Color(0xFF000000),
              systemNavigationBarIconBrightness: Brightness.light,
              statusBarIconBrightness: Brightness.light,
              statusBarBrightness: Brightness.dark,
              statusBarColor: Colors.transparent,
            ),
    );

    Get.offAllNamed(Routes.SPLASH, parameters: {"bypass": "true"});
  }

  static getThemeStatus() async {
    var _isLight = await box.read(PrefsKey.isLightTheme);
    isLightTheme.value = _isLight ?? false; //TODO: change back to false
    //status bar
    SystemChrome.setSystemUIOverlayStyle(
      isLightTheme.value
          ? SystemUiOverlayStyle(
              systemNavigationBarColor: Color(0xFF000000),
              systemNavigationBarIconBrightness: Brightness.light,
              statusBarIconBrightness: Brightness.dark,
              statusBarBrightness: Brightness.light,
            )
          : SystemUiOverlayStyle(
              systemNavigationBarColor: Color(0xFF000000),
              systemNavigationBarIconBrightness: Brightness.light,
              statusBarIconBrightness: Brightness.light,
              statusBarBrightness: Brightness.dark,
              statusBarColor: colors.ScaffoldGradient1,
            ),
    );
    Get.changeThemeMode(isLightTheme.value ? ThemeMode.light : ThemeMode.dark);
  }

  static ThemeData lightTheme = ThemeData(
    fontFamily: 'Poppins',
    brightness: Brightness.light,
    // primaryColor: primaryColor,
  );
  static ThemeData darkTheme = ThemeData(
    fontFamily: 'Poppins',
    brightness: Brightness.dark,
    // primaryColor: primaryColor,
  );

  static const BoxDecoration darkThemeDecoration = BoxDecoration(
    image: DecorationImage(
      image: AssetImage('assets/images/dark_background.png'),
      fit: BoxFit.cover,
    ),
  );
  // static BoxDecoration darkThemeDecoration = BoxDecoration(
  //   gradient: LinearGradient(
  //     colors: [colors.ScaffoldGradient1, colors.ScaffoldGradient2],
  //     // Gradient colors
  //     begin: Alignment.topLeft,
  //     // Gradient begins at the top left
  //     end: Alignment.bottomRight,
  //     // Gradient ends at the bottom right
  //     stops: [0.0, 1.0],
  //     // Stops for each color
  //     tileMode: TileMode.clamp, // Handle overflow
  //   ),
  // );

static const BoxDecoration maindashboardTheme=BoxDecoration(
  image: DecorationImage(
     image: AssetImage('assets/images/dark_background.png'),
    fit: BoxFit.cover,
  ),
);
// static const BoxDecoration loanTheme=BoxDecoration(
//   image: DecorationImage(
//      image: AssetImage('assets/images/loancard.png'),
//     fit: BoxFit.cover,
//   ),
// );
static const BoxDecoration billTheme = BoxDecoration(
  color: const Color(0xFF0E0837),
);
static const BoxDecoration updatedTheme=BoxDecoration(
  image: DecorationImage(
     image: AssetImage('assets/images/main_dashboard_bg.png'),
    fit: BoxFit.cover,
  ),
);
  static BoxDecoration lightThemeDecoration = BoxDecoration(
    color: colors.white,
  );

  static getBackgroundDecoration() {
    return !isLightTheme.value ? darkThemeDecoration : lightThemeDecoration;
  }

  static getSecondaryBackground({Color? lightThemecolor}) {
    return isLightTheme.value
        ? lightThemecolor ?? colors.lightBlueShade
        : colors.lightBlueShade.withOpacity(0.06);
  }

  static getBrightness({Color? lightThemecolor}) {
    return isLightTheme.value ? colors.black : colors.white;
  }
}
