import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

import '../../../../../di/di.dart';
import '../../../../data/models/utilities/mobile_operator_detail_model.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../controllers/utility_controller.dart';
import 'recharge_detail_screen.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import '../../../../data/models/utilities/recent_transaction_model.dart';
import '../all_recharge_bills_view.dart';
import '../../widgets/pay_bill_banner_widget.dart';
import '../particularbillTransaction_screen.dart';
import 'package:skeletons/skeletons.dart';

class PrepaidPostpaidScreen extends StatefulWidget {
  final String serviceType;
  final String? selectedCircle;

  const PrepaidPostpaidScreen(
      {super.key, required this.serviceType, this.selectedCircle});

  @override
  State<PrepaidPostpaidScreen> createState() => _PrepaidPostpaidScreenState();
}

class _PrepaidPostpaidScreenState extends State<PrepaidPostpaidScreen> {
  final TextEditingController controller = TextEditingController();
  // List<Contact>? _contacts;
  var _contacts = <Contact>[].obs;
  var _filtercontacts = <Contact>[].obs;
  bool _permissionDenied = false;
  bool _isLoadingContacts = true;
  final UtilityController utilityController = Get.find<UtilityController>();
  final PageController _pageController = PageController();
  final int itemCount = 3;
  Color generateColorFromString(String input) {
    final hash = input.codeUnits
        .fold(0, (prev, char) => (prev * 31 + char) & 0x7FFFFFFF);
    final hue = (hash % 360).toDouble();
    return HSLColor.fromAHSL(1.0, hue, 0.45, 0.88).toColor();
  }

  Color darkenColor(Color color, [double amount = 0.3]) {
    final hsl = HSLColor.fromColor(color);
    final darkened =
        hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return darkened.toColor();
  }

  @override
  void initState() {
    _fetchContacts();
    utilityController.getOperators(serviceType: widget.serviceType);
    utilityController.getRecentTransactions(serviceType: widget.serviceType);
    controller.addListener(() {
      _filterContacts(controller.text);
    });
    super.initState();
  }

  @override
  void dispose() {
    controller.dispose();
    utilityController.clearUtilityData();
    super.dispose();
  }

  Future _fetchContacts() async {
    try {
      if (!await FlutterContacts.requestPermission()) {
        setState(() => _permissionDenied = true);
        return;
      }
      var contacts = await FlutterContacts.getContacts(withProperties: true);
      var validContacts = contacts.where((contact) {
        return contact.phones.isNotEmpty &&
            contact.phones.first.number.isNotEmpty &&
            contact.displayName.isNotEmpty &&
            contact.phones.first.number.replaceAll(RegExp(r'\D'), '').length >=
                10;
      }).toList();

      _contacts.assignAll(validContacts);
      _filtercontacts.assignAll(validContacts);
    } catch (e) {
      debugPrint('Error fetching contacts: $e');
    } finally {
      setState(() => _isLoadingContacts = false);
    }
  }

  void _filterContacts(String query) {
    if (query.isEmpty) {
      _filtercontacts.assignAll(_contacts);
    } else {
      final filtered = _contacts
          .where((contact) =>
              contact.displayName.toLowerCase().contains(query.toLowerCase()) ||
              (contact.phones.isNotEmpty &&
                  contact.phones.first.number
                      .replaceAll(RegExp(r'\D'), '')
                      .contains(query)))
          .toList();
      _filtercontacts.assignAll(filtered);
    }
  }

  Widget _buildContactCircle(String title) {
    return Container(
      height: 42.0.h,
      width: 42.0.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: generateColorFromString(title),
      ),
      child: Center(
        child: Text(
          title.isNotEmpty ? title[0].toUpperCase() : '?',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w500,
            fontSize: 16.0.sp,
            color: darkenColor(generateColorFromString(title)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
          preferredSize: Size.fromHeight(80.0.h),
          child: Postpaid_prepaidProviderAppBar(controller: controller)),
      body: Stack(
        children: [
          Container(
            height: Get.height,
            width: Get.width,
            decoration: AppTheme.updatedTheme,
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                  padding: EdgeInsets.only(left: 12.0.w, right: 12.0.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 8.0.h),
                      Obx(() {
                        return _filtercontacts.length == _contacts.length
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  NewPayBillsWidget(),
                                  SizedBox(height: 12.0.h),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(left: 2.w),
                                        child: utilityController
                                                    .isLoadingTransactions
                                                    .value &&
                                                utilityController
                                                    .recentTransactions.isEmpty
                                            ? SkeletonLine(
                                                style: SkeletonLineStyle(
                                                  height: 25.0.h,
                                                  width: 120.0.w,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          6.0.r),
                                                ),
                                              )
                                            : Text(
                                                "Your Recent Recharge",
                                                style: TextStyle(
                                                  fontSize: 16.0.sp,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                      ),
                                      if (!utilityController
                                              .isLoadingTransactions.value &&
                                          utilityController
                                              .recentTransactions.isNotEmpty)
                                        GestureDetector(
                                          onTap: () {
                                            locator<UserTracing>().trace(
                                                "",
                                                ScreensTracing
                                                    .allRechargeScreen,
                                                "All Button Tapped");
                                            Get.to(
                                                () => AllRechargeBillsScreen());
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 5, horizontal: 9.5),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(8.0.r),
                                              color: colors.mediumBlue,
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  "View All",
                                                  style: TextStyle(
                                                    color: colors.white,
                                                    fontSize: 12.sp,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                                Icon(
                                                  Icons
                                                      .keyboard_arrow_right_rounded,
                                                  color: Theme.of(context)
                                                              .brightness ==
                                                          Brightness.dark
                                                      ? Colors.white
                                                      : colors.blueColor,
                                                  size: 20.sp,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      if (utilityController
                                              .isLoadingTransactions.value &&
                                          utilityController
                                              .recentTransactions.isEmpty)
                                        SkeletonLine(
                                          style: SkeletonLineStyle(
                                            height: 28.0.h,
                                            width: 80.0.w,
                                            borderRadius:
                                                BorderRadius.circular(8.0.r),
                                          ),
                                        ),
                                    ],
                                  ),
                                  SizedBox(height: 2.0.h),
                                  Obx(() {
                                    if (utilityController
                                        .isLoadingTransactions.value) {
                                      return Column(
                                        children: List.generate(2, (index) {
                                          return Padding(
                                            padding:
                                                EdgeInsets.only(top: 7.0.h),
                                            child: SkeletonAvatar(
                                              style: SkeletonAvatarStyle(
                                                height: 56.0.h,
                                                width: double.infinity,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        8.0.r),
                                              ),
                                            ),
                                          );
                                        }),
                                      );
                                    }
                                    if (utilityController
                                        .recentTransactions.isEmpty) {
                                      return Column(
                                        children: [
                                          SizedBox(height: 8.0.h),
                                          Center(
                                            child: Image.asset(
                                              AssetUrl.nobankaccount,
                                              height: 79.h,
                                              width: 87.w,
                                            ),
                                          ),
                                          SizedBox(height: 2.0.h),
                                          Text(
                                            "No recent bills found!",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 10.0.sp,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          SizedBox(height: 6.0.h),
                                          Divider(
                                            color: Colors.white,
                                            thickness: 0.2.h,
                                            height: 24.0.h,
                                          ),
                                        ],
                                      );
                                    }
                                    return ListView.builder(
                                      itemCount: utilityController
                                                  .recentTransactions.length >
                                              2
                                          ? 2
                                          : utilityController
                                              .recentTransactions.length,
                                      shrinkWrap: true,
                                      physics: NeverScrollableScrollPhysics(),
                                      itemBuilder: (context, index) {
                                        final transaction = utilityController
                                            .recentTransactions[index];
                                        final request = RequestObj.fromJson(
                                            transaction.requestObj);
                                        final name = request.rechargeFor.name;
                                        final number =
                                            request.rechargeFor.mobileNo;
                                        //  final amount = request.rechargePlan.rechargeAmount;
                                        // final date = transaction.responseObj
                                        //         ?.transactionDate ??
                                        //     "";
                                        // final status =
                                        //     transaction.status ?? "";

                                        // String displayText = status == "SUCCESS"
                                        //     ? "Paid ₹$amount on $date"
                                        //     : "₹$amount has failed on $date";

                                        return Padding(
                                          padding: EdgeInsets.symmetric(
                                              vertical: 2.0.h),
                                          child: GestureDetector(
                                            onTap: () {
                                              locator<UserTracing>().trace(
                                                  "",
                                                  ScreensTracing
                                                      .billDetailScreen,
                                                  "Detail Button Tapped");
                                              Get.to(() => BillDetailScreen(
                                                    transactionId:
                                                        transaction.id ?? "",
                                                  ));
                                            },
                                            child: Container(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 7.0.h,
                                                  horizontal: 0.w),
                                              decoration: BoxDecoration(
                                                color:
                                                    Colors.white.withOpacity(0),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        12.0.r),
                                              ),
                                              child: Row(
                                                children: [
                                                  Container(
                                                    height: 42.0.h,
                                                    width: 42.0.w,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color:
                                                          generateColorFromString(
                                                              name),
                                                    ),
                                                    child: Center(
                                                      child: Text(
                                                        name.isNotEmpty
                                                            ? name[0]
                                                                .toUpperCase()
                                                            : '?',
                                                        style:
                                                            GoogleFonts.poppins(
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          fontSize: 16.0.sp,
                                                          color: darkenColor(
                                                              generateColorFromString(
                                                                  name)),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(width: 10.0.w),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          name,
                                                          style: TextStyle(
                                                            color: Colors.white,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            fontSize: 14.0.sp,
                                                          ),
                                                        ),
                                                        SizedBox(height: 4.0.h),
                                                        Text(
                                                          number,
                                                          style: TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 12.0.sp,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              // IconButton(
                                              //   onPressed: () {
                                              //     // TODO: menu later
                                              //   },
                                              //   icon: Icon(
                                              //     Icons.more_vert,
                                              //     color: Colors.white,
                                              //   ),
                                              // ),
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  }),
                                ],
                              )
                            : SizedBox.shrink();
                      }),
                      SizedBox(height: 12.0.h),
                      Text(
                        "All Contact",
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w500, fontSize: 16.0.sp),
                      ),
                      SizedBox(
                        height: 19.0.h,
                      ),
                      if (_permissionDenied)
                        Center(child: Text('Permission denied'))
                      else if (_isLoadingContacts)
                        Padding(
                          padding: EdgeInsets.only(top: 7.0.h),
                          child: Column(
                            children: List.generate(8, (index) {
                              return Padding(
                                padding: EdgeInsets.only(bottom: 12.0.h),
                                child: SkeletonAvatar(
                                  style: SkeletonAvatarStyle(
                                    height: 56.0.h,
                                    width: double.infinity,
                                    borderRadius: BorderRadius.circular(8.0.r),
                                  ),
                                ),
                              );
                            }),
                          ),
                        )
                      else
                        Obx(() {
                          final searchedText = controller.text.trim();
                          final isNumber =
                              RegExp(r'^[0-9]{10}$').hasMatch(searchedText);
                          final contactExists = _filtercontacts.isNotEmpty;
                          if (_contacts.isEmpty) {
                            return Container(
                              height: Get.height / 1.75,
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(height: 16.0.h),
                                    Image.asset(
                                      AssetUrl.nobankaccount,
                                      height: 79.h,
                                      width: 87.w,
                                    ),
                                    Text(
                                      "No contacts found!",
                                      style: GoogleFonts.poppins(
                                        fontSize: 16.0.sp,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white.withOpacity(0.8),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          if (!contactExists &&
                              !isNumber &&
                              searchedText.isNotEmpty) {
                            return Container(
                              height: Get.height / 1.75,
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(height: 16.0.h),
                                    Image.asset(
                                      AssetUrl.nobankaccount,
                                      height: 79.h,
                                      width: 87.w,
                                    ),
                                    Text(
                                      "No contacts found",
                                      style: GoogleFonts.poppins(
                                        fontSize: 16.0.sp,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white.withOpacity(0.8),
                                      ),
                                    ),
                                    SizedBox(height: 8.0.h),
                                    Text(
                                      "Try searching with a different name or number.",
                                      style: GoogleFonts.poppins(
                                        fontSize: 12.0.sp,
                                        fontWeight: FontWeight.w400,
                                        color: Colors.white.withOpacity(0.6),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          return Container(
                            height: Get.height / 1.75,
                            child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: contactExists
                                  ? _filtercontacts.length
                                  : (isNumber ? 1 : 0),
                              itemBuilder: (context, i) {
                                if (contactExists) {
                                  final contact = _filtercontacts[i];
                                  String rawNumber = contact.phones.isNotEmpty
                                      ? contact.phones.first.number
                                      : '';
                                  String cleanedNumber =
                                      rawNumber.replaceAll(RegExp(r'\D'), '');
                                  if (cleanedNumber.length > 10) {
                                    cleanedNumber = cleanedNumber
                                        .substring(cleanedNumber.length - 10);
                                  }

                                  return GestureDetector(
                                    onTap: () async {
                                      MobileOperatorDetail operatorDetail =
                                          await utilityController
                                              .getMobileOperatorDetail(
                                                  mobileNo: cleanedNumber);
                                      locator<UserTracing>().trace(
                                          "",
                                          ScreensTracing.rechargeDetailScreen,
                                          "Details Button Tapped");
                                      Get.to(() => RechargeDetailScreen(
                                            operatorDetail: operatorDetail,
                                            mobileNo: contact.phones.isNotEmpty
                                                ? contact.phones.first.number
                                                : '',
                                            contactName: contact.displayName,
                                          ));
                                    },
                                    child: Container(
                                      color: Colors.transparent,
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                            vertical: 8.0.h),
                                        child: Row(
                                          children: [
                                            _buildContactCircle(
                                                contact.displayName),
                                            SizedBox(width: 11.0.w),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(contact.displayName,
                                                      style:
                                                          GoogleFonts.poppins(
                                                              fontSize: 14.0.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500)),
                                                  Text(
                                                    contact.phones.isNotEmpty
                                                        ? contact
                                                            .phones.first.number
                                                            .replaceAll(' ', '')
                                                        : '(none)',
                                                    style: GoogleFonts.poppins(
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      fontSize: 12.0.sp,
                                                      color: contact
                                                              .phones.isNotEmpty
                                                          ? Colors.white
                                                          : Colors.red,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                } else if (isNumber) {
                                  return GestureDetector(
                                    onTap: () async {
                                      MobileOperatorDetail operatorDetail =
                                          await utilityController
                                              .getMobileOperatorDetail(
                                                  mobileNo: searchedText);
                                      locator<UserTracing>().trace(
                                          "",
                                          ScreensTracing.rechargeDetailScreen,
                                          "Detail Button Tapped");
                                      Get.to(() => RechargeDetailScreen(
                                            operatorDetail: operatorDetail,
                                            mobileNo: searchedText,
                                            contactName: "New Contact",
                                          ));
                                    },
                                    child: Container(
                                      color: Colors.transparent,
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                            vertical: 8.0.h),
                                        child: Row(
                                          children: [
                                            _buildContactCircle("N"),
                                            SizedBox(width: 11.0.w),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text("New Contact",
                                                      style:
                                                          GoogleFonts.poppins(
                                                              fontSize: 14.0.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500)),
                                                  Text(
                                                    searchedText,
                                                    style: GoogleFonts.poppins(
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      fontSize: 12.0.sp,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                } else {
                                  return SizedBox.shrink();
                                }
                              },
                            ),
                          );
                        }),
                    ],
                  )),
            ),
          ),
        ],
      ),
    );
  }

  Widget Postpaid_prepaidProviderAppBar(
      {required TextEditingController controller}) {
    final c = Get.put(UtilityController());

    controller.addListener(() {
      c.updateText(controller.text);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      c.updateText(controller.text);
    });

    return AppBar(
      backgroundColor: colors.appbar,
      shadowColor: colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(12.r),
          bottomLeft: Radius.circular(12.r),
        ),
      ),
      titleSpacing: 0,
      centerTitle: false,
      leading: Padding(
        padding: EdgeInsets.only(left: 12.0.w, top: 12.0.h),
        child: Container(
          height: 36.0.h,
          width: 36.0.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.white,
          ),
          child: IconButton(
            onPressed: () {
              locator<UserTracing>().trace(ScreensTracing.backButton,
                  ScreensTracing.backButton, ScreensTracing.backButton);
              Get.back();
            },
            icon: Icon(
              Icons.arrow_back,
              color: colors.black,
            ),
          ),
        ),
      ),
      title: Padding(
        padding: EdgeInsets.only(left: 9.0.w, top: 12.0.h),
        child: SizedBox(
          height: 41.0.h,
          width: 267.0.w,
          child: Center(
            child: Container(
              height: 41.0.h,
              width: 267.0.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100.0.r),
                border: Border.all(
                  color: const Color(0xffD1E8FD).withOpacity(0.2),
                  width: 1.0.w,
                ),
              ),
              child: Obx(() {
                return Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        style: TextStyle(
                          fontSize: 12.0.sp,
                          fontWeight: FontWeight.w400,
                        ),
                        controller: controller,
                        decoration: InputDecoration(
                          prefixIcon: Icon(
                            Icons.search,
                            color: colors.blueColor,
                            size: 22.sp,
                          ),
                          prefixIconConstraints: BoxConstraints(
                            minWidth: 32.w,
                            minHeight: 32.h,
                          ),
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 10.0.h,
                            horizontal: 7.0.h,
                          ),
                          hintText: "Enter name or mobile number",
                          hintStyle: TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: 10.0.sp,
                          ),
                          border: InputBorder.none,
                          counterText: "",
                        ),
                        keyboardType: TextInputType.text,
                      ),
                    ),
                    if (c.showPlusButton.value)
                      Padding(
                        padding: EdgeInsets.only(right: 8.0.w),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          constraints: BoxConstraints(
                            minWidth: 14.w,
                            minHeight: 14.h,
                          ),
                          icon: Image.asset(
                            'assets/icons/Ph_length.png',
                            width: 15.46.w,
                            height: 19.0.h,
                            fit: BoxFit.contain,
                          ),
                          onPressed: () async {
                            String phoneNumber = controller.text;
                            MobileOperatorDetail operatorDetail =
                                await utilityController.getMobileOperatorDetail(
                                    mobileNo: controller.text);
                            locator<UserTracing>().trace(
                                "",
                                ScreensTracing.rechargeDetailScreen,
                                "Detail Button Tapped");
                            Get.to(() => RechargeDetailScreen(
                                  operatorDetail: operatorDetail,
                                  mobileNo: phoneNumber,
                                ));
                          },
                        ),
                      ),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
      actions: [
        Builder(
          builder: (context) {
            return GestureDetector(
              onTapDown: (TapDownDetails details) {
                final Offset tapPosition = details.globalPosition;
                commonWidgets.showCustomMenu(context, tapPosition);
              },
              child: Padding(
                padding: EdgeInsets.only(right: 12.0.w, top: 12.0.h),
                child: SizedBox(
                  width: 23.0.w,
                  height: 33.0.h,
                  child: Icon(
                    Icons.more_vert,
                    color: colors.white,
                    size: 20.sp,
                  ),
                ),
              ),
            );
          },
        ),
      ],
      toolbarHeight: 80.0.h,
    );
  }
}
