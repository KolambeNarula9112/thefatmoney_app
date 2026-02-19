import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'dart:convert';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../controllers/help_and_support_controller.dart';
import 'user_requests_view.dart';

class HelpView extends StatefulWidget {
  const HelpView({Key? key}) : super(key: key);

  @override
  State<HelpView> createState() => _HelpViewState();
}

class _HelpViewState extends State<HelpView> {
  final HelpAndSupportController controller =
      Get.put(HelpAndSupportController());
  final RxString queryText = ''.obs;
  @override
  void initState() {
    super.initState();
    controller.queryController.addListener(() {
      queryText.value = controller.queryController.text;
    });
  }

 @override
void dispose() {
  controller.queryController.removeListener(() {});
 
  controller.queryController.clear();
  controller.selectedImages.clear();
  controller.selectedProductType.value = '';

  super.dispose();
}



  @override
  Widget build(BuildContext context) {
    final box = GetStorage();
    String currentUserStr = box.read('currentUser');
    dynamic currentUserJson = jsonDecode(currentUserStr ?? '{}');
    String userType =
        (currentUserJson?['userType'] ?? '').toString().toUpperCase();
    return Scaffold(
      appBar: commonWidgets.settingAppbar(
          title: "getHelp".tr, showMyRequestsText: true),
      body: Stack(
        children: [
          Container(
            height: double.infinity,
            width: double.infinity,
            decoration: AppTheme.updatedTheme,
          ),
          Padding(
            padding: EdgeInsets.only(bottom: 80.h),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 8.h),
                  // Only show dropdown if userType == "TESTER"
                  if (userType == "TESTER")
                    Obx(
                      () => Container(
                        margin: EdgeInsets.only(bottom: 2.h),
                        padding: EdgeInsets.symmetric(
                            horizontal: 8.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: const Color(0x330069CA),
                          borderRadius: BorderRadius.circular(8),
                          border: Border(
                            left: BorderSide(
                              color: const Color(0xFF0069CA),
                              width: 2.4,
                            ),
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.centerRight,
                          children: [
                            SizedBox(
                              height: 54.h,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        isExpanded: true,
                                        isDense: true,
                                        value: controller.selectedProductType
                                                .value.isEmpty
                                            ? null
                                            : controller
                                                .selectedProductType.value,
                                        hint: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              "productType".tr,
                                              style: const TextStyle(
                                                fontFamily: 'Poppins',
                                                fontWeight: FontWeight.w600,
                                                fontSize: 14,
                                                color: Colors.white,
                                              ),
                                            ),
                                            SizedBox(height: 2.h),
                                            Text(
                                              "pleaseSelect".tr,
                                              style: TextStyle(
                                                fontFamily: 'Poppins',
                                                fontWeight: FontWeight.w400,
                                                fontSize: 12.sp,
                                                color: Colors.white
                                                    .withOpacity(0.7),
                                              ),
                                            ),
                                          ],
                                        ),
                                        selectedItemBuilder:
                                            (BuildContext context) {
                                          return controller.productTypes
                                              .map<Widget>((String item) {
                                            return Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  "productType".tr,
                                                  style: const TextStyle(
                                                    fontFamily: 'Poppins',
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 14,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                SizedBox(height: 2.h),
                                                Text(
                                                  item,
                                                  style: const TextStyle(
                                                    fontFamily: 'Poppins',
                                                    fontWeight: FontWeight.w400,
                                                    fontSize: 14,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ],
                                            );
                                          }).toList();
                                        },
                                        items: controller.productTypes
                                            .map(
                                              (type) =>
                                                  DropdownMenuItem<String>(
                                                value: type,
                                                child: Text(
                                                  type,
                                                  style: const TextStyle(
                                                    fontFamily: 'Poppins',
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 14,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: (val) {
                                          controller.selectedProductType.value =
                                              val ?? '';
                                        },
                                        dropdownColor: const Color(0xFF0069CA),
                                        icon: const SizedBox.shrink(),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                FocusScope.of(context)
                                    .requestFocus(FocusNode());
                                Future.delayed(Duration(milliseconds: 100), () {
                                  controller.selectedProductType.refresh();
                                });
                              },
                              child: Container(
                                height: 25.0.h,
                                width: 25.0.w,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xff20FFFD),
                                      Color(0xff0098E8),
                                    ],
                                  ),
                                ),
                                child: Icon(
                                  Icons.arrow_forward_ios,
                                  size: 8.0.h,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  SizedBox(height: 12.h),
                  Text(
                    "yourQuery".tr,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Obx(() => commonWidgets.textField(
                        controller: controller.queryController,
                        maxLines: 4,
                        maxLength: 2000,
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          hintText: "tellUsAboutSuggestions".tr,
                          hintStyle: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.sp,
                        ),
                      )),
                  SizedBox(height: 24.h),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "screenshotForTroubleshooting".tr,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "stronglyRecommended".tr,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w400,
                              fontStyle: FontStyle.normal,
                              fontSize: 14,
                              height: 1.0,
                              letterSpacing: 0,
                              color: Colors.white,
                            ),
                          ),
                          Obx(() => Text(
                                '(${controller.selectedImages.length}/3)',
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w400,
                                  fontStyle: FontStyle.normal,
                                  fontSize: 14,
                                  height: 1.0,
                                  letterSpacing: 0,
                                  color: Colors.white,
                                ),
                              )),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),

                  Obx(() {
                    final isEmpty = controller.selectedImages.isEmpty;
                    double borderOpacity = isEmpty ? 0.5 : 1.0;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Theme(
                          data: Theme.of(context).copyWith(
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                          ),
                          child: TextField(
                            readOnly: true,
                            onTap: controller.selectedImages.length >= 3
                                ? null
                                : () => controller.pickImages(context),
                            decoration: InputDecoration(
                              prefixIcon: controller.selectedImages.length >= 3
                                  ? null
                                  : Container(
                                      margin: EdgeInsets.all(8.w),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(4),
                                        color: Colors.white,
                                      ),
                                      child: Icon(
                                        Icons.add,
                                        color: Colors.black,
                                        size: 20.w,
                                      ),
                                    ),
                              hintText: controller.selectedImages.length >= 3
                                  ? "maximumScreenshotsReached".tr
                                  : "uploadScreenshot".tr,
                              hintStyle: TextStyle(
                                color: isEmpty
                                    ? Colors.white.withOpacity(0.5)
                                    : Colors.white,
                                fontSize: 14.sp,
                              ),
                              enabled: controller.selectedImages.length < 3,
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                    color:
                                        Colors.white.withOpacity(borderOpacity),
                                    width: 1.0),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color:
                                      Colors.white.withOpacity(borderOpacity),
                                  width: 1.5,
                                ),
                              ),
                            ),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14.sp,
                            ),
                            cursorColor: const Color(0xff0098E8),
                          ),
                        ),
                        if (controller.selectedImages.isNotEmpty)
                          Column(
                            children: [
                              for (int i = 0;
                                  i < controller.selectedImages.length;
                                  i++) ...[
                                Container(
                                  margin:
                                      EdgeInsets.only(top: i == 0 ? 0 : 0.5),
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 0, vertical: 1.h),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Padding(
                                          padding: EdgeInsets.only(left: 1.0.h),
                                          child: Text(
                                            controller.selectedImages[i].path
                                                .split('/')
                                                .last,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12.sp,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.only(right: 1.0.h),
                                        child: IconButton(
                                          icon: Icon(
                                            Icons.close,
                                            color: Colors.white,
                                            size: 20.w,
                                          ),
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                          onPressed: () {
                                            controller.selectedImages
                                                .removeAt(i);
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ]
                            ],
                          ),
                      ],
                    );
                  }),
                  SizedBox(height: 12.h),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 20.h,
            left: 12.w,
            right: 12.w,
            child: Obx(() {
              bool allFieldsFilled = (userType == "TESTER")
                  ? controller.selectedProductType.value.isNotEmpty &&
                      queryText.value.isNotEmpty
                  : queryText.value.isNotEmpty;

              return Opacity(
                opacity: allFieldsFilled ? 1.0 : 0.3,
                child: AbsorbPointer(
                  absorbing: !allFieldsFilled,
                  child: commonWidgets.primaryButton(
                    allFieldsFilled,
                    eventName: "submit".tr,
                    onTap: () async {
                      if (allFieldsFilled) {
                        if (userType != "TESTER") {
                          controller.selectedProductType.value = "Accounting";
                        }
                        Get.focusScope?.unfocus();
                        await Future.delayed(Duration(milliseconds: 400),
                        
                            () async {
                          await controller.submitHelpAndSupport(
                              context: context);
                        });
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => UserRequestsView(),
                          ),
                        );
                      }
                    },
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
