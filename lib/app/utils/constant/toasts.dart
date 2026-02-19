import 'package:fluttertoast/fluttertoast.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
class Toasty {
  static showGeneralToast({required String message}) {
    Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        timeInSecForIosWeb: 5,
        backgroundColor: AppTheme.isLightTheme.value
            ? colors.lightBlueShade
            : colors.ScaffoldGradient2,
        textColor:
            AppTheme.getBrightness(lightThemecolor: colors.lightGreyColor),
        fontSize: 16.0);
  }
}
