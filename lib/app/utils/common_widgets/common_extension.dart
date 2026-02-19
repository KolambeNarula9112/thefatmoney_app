import 'package:flutter/material.dart';
import 'package:get/get.dart';

extension CommonExtension on int? {
  Widget get height => SizedBox(height: this?.toDouble());

  Widget get width => SizedBox(width: this?.toDouble());

  bool isSuccessful() => this! >= 200 && this! <= 206;

  double get screenHeight => Get.height;

  double get screenWidth => Get.width;

}
