import 'package:dio/dio.dart';

import '../../../../../main.dart';
import '../../../../core/network/api_service.dart';

SettingsAPI settingsAPI = SettingsAPI();

class SettingsAPI {
  static Future getTermsAndCondition() async {
    Response result = await ApiService.baseLessGet(
      "https://ahd.fabbuilder.com/api/tenant/$tenantId/pagebyslug/fat-money-tnc",
    );
    print("sdfssfsd ${result.data}");
    if (result.statusCode == 200) {
      return result.data;
    } else {
      return [];
    }
  }

  static Future getPrivacyPolicy() async {
    Response result = await ApiService.baseLessGet(
      "https://ahd.fabbuilder.com/api/tenant/$tenantId/pagebyslug/fat-money-privacy",
    );
    print("getPrivacyPolicy>>>>> ${result.data}");
    if (result.statusCode == 200) {
      return result.data;
    } else {
      return [];
    }
  }

  static Future getFAQs() async {
    Response result = await ApiService.baseLessGet(
      "https://ahd.fabbuilder.com/api/tenant/$tenantId/faq?filter%5Blanguage%5D=&filter%5Bslugs%5D=FAT-FAQ&filter%5Btags%5D=FAT&orderBy=0&limit=20&offset=0",
    );
    print("sdfssfsd ${result.data}");
    if (result.statusCode == 200) {
      return result.data;
    } else {
      return [];
    }
  }

  static Future getAboutFTM() async {
    Response result = await ApiService.baseLessGet(
      "https://ahd.fabbuilder.com/api/tenant/$tenantId/pagebyslug/fat-money-tfm",
    );
    print("sdfssfsd ${result.data}");
    if (result.statusCode == 200) {
      return result.data;
    } else {
      return [];
    }
  }
}
