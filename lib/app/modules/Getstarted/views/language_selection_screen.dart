import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../generated/locales.g.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/tracing/user_tracing.dart';
import 'getStarted.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  String selectedLanguage = 'English';
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, String>> languages = [
    {'name': 'English', 'nativeName': 'English', 'locale': 'en_US'},
    {'name': 'Hindi', 'nativeName': 'हिंदी', 'locale': 'hi_IN'},
    {'name': 'Marathi', 'nativeName': 'मराठी', 'locale': 'mr_IN'},
    {'name': 'Telugu', 'nativeName': 'తెలుగు', 'locale': 'te_IN'},
    {'name': 'Gujarati', 'nativeName': 'ગુજરાતી', 'locale': 'gu_IN'},
    {'name': 'Bengali', 'nativeName': 'বাংলা', 'locale': 'bn_IN'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: AppTheme.getBackgroundDecoration(),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 70.h),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 20.h),
              Text(
                LocaleKeys.selectPreferredLanguage.tr,
                style: TextStyle(
                  color: colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 24.h),
              Expanded(
                child: RawScrollbar(
                  controller: _scrollController,
                  thumbVisibility: true,
                  thickness: 3.w,
                  radius: Radius.circular(10),
                  thumbColor: colors.buttonGradient2.withOpacity(0.7),
                  minThumbLength: 25.h,
                  minOverscrollLength: 8.h,
                  child: Padding(
                    padding: EdgeInsets.only(right: 8.w),
                    child: ListView.builder(
                      controller: _scrollController,
                      itemCount: languages.length,
                      itemBuilder: (context, index) {
                        final language = languages[index];
                        final isSelected = selectedLanguage == language['name'];

                        return Container(
                          margin: EdgeInsets.only(bottom: 8.h),
                          decoration: BoxDecoration(
                              color: isSelected
                                  ? colors.languageselectColor
                                  : colors.white,
                              borderRadius: BorderRadius.circular(8.r),
                              border: BoxBorder.all(
                                  color: colors.white.withOpacity(0.2))),
                          child: ListTile(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 0.h,
                            ),
                            title: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  language['nativeName']!,
                                  style: GoogleFonts.poppins(
                                    color: isSelected
                                        ? colors.white
                                        : colors.black,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                if (language['nativeName'] != language['name'])
                                  Text(
                                    language['name']!,
                                    style: GoogleFonts.poppins(
                                      color: isSelected
                                          ? colors.white.withOpacity(0.8)
                                          : colors.black.withOpacity(0.6),
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                              ],
                            ),
                            trailing: Container(
                              width: 24.w,
                              height: 24.h,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? colors.white
                                      : colors.buttonGradient2,
                                  width: 1.5.r,
                                ),
                                color: isSelected
                                    ? colors.white
                                    : Colors.transparent,
                              ),
                              child: isSelected
                                  ? Icon(
                                      Icons.check,
                                      size: 16.r,
                                      color: colors.black,
                                    )
                                  : null,
                            ),
                            onTap: () {
                              setState(() {
                                selectedLanguage = language['name']!;
                              });
                              final localeCode = language['locale']!;
                              final parts = localeCode.split('_');
                              if (parts.length == 2) {
                                Get.updateLocale(Locale(parts[0], parts[1]));
                              } else if (parts.isNotEmpty) {
                                Get.updateLocale(Locale(parts[0]));
                              }
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20.h),
              Container(
                width: double.infinity,
                height: 56.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: LinearGradient(
                    colors: [
                      colors.buttonGradient1,
                      colors.buttonGradient2,
                    ],
                  ),
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    // Save the selected language
                    final selectedLang = languages.firstWhere(
                      (lang) => lang['name'] == selectedLanguage,
                    );
                    final localeCode = selectedLang['locale']!;
                    await UserTracing.facebookAppEvents
                        .setAdvertiserTracking(enabled: false);
                    UserTracing.facebookAppEvents.logEvent(
                        name: "LanguageSelected",
                        parameters: {"language": localeCode});
                    // print("DEBUG LanguageSelection: Saving language: $localeCode");

                    // Save to local storage using PrefsKey constant
                    box.write(PrefsKey.selectedLanguage, localeCode);

                    //print("DEBUG LanguageSelection: Saved language confirmed: ${box.read(PrefsKey.selectedLanguage)}");

                    // Update app locale
                    final parts = localeCode.split('_');
                    Get.updateLocale(Locale(parts[0], parts[1]));

                    //print("DEBUG LanguageSelection: Current locale after update: ${Get.locale}");

                    // Navigate to next screen
                    Get.offAll(() => const GetStarted());
                  },
                  child: Text(
                    LocaleKeys.continueButton.tr,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }
}
