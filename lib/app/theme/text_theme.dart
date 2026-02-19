import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppTextTheme {
  static TextTheme get textTheme => TextTheme(
        displayMedium: TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.w400,
          fontFamily: 'medium',
        ),
        displaySmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w500,
          fontFamily: 'medium',
        ),
        bodyMedium: TextStyle(
          fontFamily: 'medium',
          fontSize: 16,
          fontWeight: FontWeight.w400,
        ),
        titleLarge: TextStyle(
          fontFamily: 'medium',
          fontSize: 24,
          fontWeight: FontWeight.w700,
          // color: Colors.black,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          fontFamily: 'medium',
        ),
        titleSmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          fontFamily: 'regular',
        ),
        labelSmall: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          fontFamily: 'regular',
        ),
        bodySmall: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w900,
          fontFamily: 'semibold',
        ),
        headlineSmall: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          fontFamily: 'regular',
        ),
        labelMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          fontFamily: 'medium',
        ),
      );
}
