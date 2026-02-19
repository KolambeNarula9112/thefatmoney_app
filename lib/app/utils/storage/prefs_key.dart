import 'package:flutter/rendering.dart';
import 'package:get_storage/get_storage.dart';

GetStorage box = GetStorage();

clearBoxData() async {
  String? referredBy = await box.read(PrefsKey.referredBy);
  box.erase();
  if (referredBy != null) {
    await box.write(PrefsKey.referredBy, referredBy);
  }
}

abstract class PrefsKey {
  // Boolean Variable
  static const isLogin = "isLogin";
  static const userToken = "authToken";
  static const deviceToken = "deviceToken";
  static const tenantId = "tenantId";
  static const user = "user";
  static const socketId = "socketId";
  static const deviceId = "deviceId";
  static const settings = "settings";
  static const smsData = "smsData";
  static const currentUser = "currentUser";
  static const loanPurposeList = "loanPurposeList";
  static const isLightTheme = "isLightTheme";
  static const biometrics = "biometrics";
  static const deepLinkUri = "deepLinkUri";
  static const isProfileCompleted = "isProfileCompleted";
  static const isAutoSync = "isAutoSync";
  static const referredBy = "referredBy";
  static const selectedLanguage = "selectedLanguage";
}
