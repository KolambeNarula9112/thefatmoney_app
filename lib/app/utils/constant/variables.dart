import 'package:flutter/material.dart';
import 'package:get/get.dart';

var deviceID = "".obs;
Rx<ScrollController> mainDashboardScrollCtrl = ScrollController().obs;
RxBool isShow = false.obs;
RxString tenant = "4b4c2dfb-f4df-4956-a055-89787e74cd4a".obs;