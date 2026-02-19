import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../../../di/di.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../controllers/utility_controller.dart';
import '../../widgets/electricity_provider_widget.dart';
import '../biller_info_view.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import '../../../../data/models/utilities/recent_transaction_model.dart';
import '../../../../utils/gradient_text.dart';
import '../particularbillTransaction_screen.dart';
import '../all_utility_bills_view.dart';
import '../../widgets/pay_bill_banner_widget.dart';
import 'package:skeletons/skeletons.dart';
import '../../../../../main.dart';

class UtilityProvidersScreen extends StatefulWidget {
  final String serviceType;
  final String searchHintText;
  final String title;

  const UtilityProvidersScreen({
    super.key,
    required this.serviceType,
    required this.searchHintText,
    required this.title,
  });

  @override
  State<UtilityProvidersScreen> createState() => _UtilityProvidersScreenState();
}

class _UtilityProvidersScreenState extends State<UtilityProvidersScreen>
    with RouteAware {
  final TextEditingController controller = TextEditingController();
  final UtilityController utilityController = Get.find<UtilityController>();
  final PageController _pageController = PageController();
  final int itemCount = 3;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void initState() {
    utilityController.getOperators(serviceType: widget.serviceType);
    utilityController.getRecentTransactions(serviceType: widget.serviceType);
    controller.addListener(() {
      utilityController.filterOperators(controller.text.trim());
    });
    super.initState();
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    controller.dispose();
    utilityController.clearUtilityData();
    super.dispose();
  }

  @override
  void didPopNext() {
    utilityController.getRecentTransactions(serviceType: widget.serviceType);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(80.0.h),
        child: commonWidgets.utilityProviderAppBar(
          controller: controller,
          hintText: widget.searchHintText,
        ),
      ),
      body: Stack(
        children: [
          Container(
            height: Get.height,
            width: Get.width,
            decoration: AppTheme.updatedTheme,
          ),
          SafeArea(
            child: LayoutBuilder(builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(left: 12.0.w, right: 12.0.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 8.0.h),
                        Obx(() {
                          return utilityController.filteredOperators.length ==
                                  utilityController.operators.length
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // commonWidgets.buildPayBillsPageView(
                                    //   controller: _pageController,
                                    //   itemCount: itemCount,
                                    //   // height: 210.0.h,
                                    // ),
                                    NewPayBillsWidget(),
                                    SizedBox(height: 12.0.h),
                                    Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 4.w),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          utilityController
                                                      .isLoadingTransactions
                                                      .value &&
                                                  utilityController
                                                      .recentTransactions
                                                      .isEmpty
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
                                                  "Your Recent Bills",
                                                  style: TextStyle(
                                                    fontSize: 16.0.sp,
                                                    fontWeight: FontWeight.w900,
                                                  ),
                                                ),
                                          if (!utilityController
                                                  .isLoadingTransactions
                                                  .value &&
                                              utilityController
                                                  .recentTransactions
                                                  .isNotEmpty)
                                            GestureDetector(
                                              onTap: () {
                                                locator<UserTracing>().trace(
                                                    "",
                                                    ScreensTracing
                                                        .allBillsScreen,
                                                    "View All Button Tapped");
                                                Get.to(() => AllUtilityBills());
                                              },
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 5,
                                                        horizontal: 9.5),
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.0.r),
                                                  color: colors.mediumBlue,
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Text(
                                                      "View All",
                                                      style: TextStyle(
                                                        color: colors.white,
                                                        fontSize: 12.sp,
                                                        fontWeight:
                                                            FontWeight.w500,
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
                                                  .isLoadingTransactions
                                                  .value &&
                                              utilityController
                                                  .recentTransactions.isEmpty)
                                            SkeletonLine(
                                              style: SkeletonLineStyle(
                                                height: 28.0.h,
                                                width: 80.0.w,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        8.0.r),
                                              ),
                                            ),
                                        ],
                                      ),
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
                                          final operatorCode =
                                              transaction.requestObj?[
                                                      'operatorCode'] ??
                                                  "N/A";
                                          final consumerNumber = transaction
                                                  .requestObj?['consumerNumber']
                                                  ?.toString() ??
                                              "N/A";
                                          final amount = transaction
                                                  .requestObj?['amount']
                                                  ?.toString() ??
                                              "N/A";
                                          final status =
                                              transaction.status ?? "FAILURE";
                                          final date =
                                              transaction.createdAt != null
                                                  ? transaction.createdAt
                                                      .toString()
                                                      .substring(0, 10)
                                                  : "N/A";

                                          return Padding(
                                            padding:
                                                EdgeInsets.only(top: 7.0.h),
                                            child: Container(
                                              height: 56.0.h,
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        8.0.r),
                                                border: Border.all(
                                                  width: 1.0.w,
                                                  color: Color(0xffECF5FF)
                                                      .withOpacity(0.20),
                                                ),
                                              ),
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 11.0.w),
                                                child: Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  children: [
                                                    Container(
                                                      height: 30.0.h,
                                                      width: 30.0.w,
                                                      decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        color:
                                                            Color(0xffF7E0FF),
                                                      ),
                                                      child: Center(
                                                        child: Text(
                                                          operatorCode
                                                                  .isNotEmpty
                                                              ? operatorCode[0]
                                                              : "T",
                                                          style: GoogleFonts
                                                              .poppins(
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            fontSize: 14.0.sp,
                                                            color: Color(
                                                                0xff92709E),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 10.0.w),
                                                    Expanded(
                                                      child: Padding(
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                vertical:
                                                                    7.0.h),
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Text(
                                                              "$operatorCode - $consumerNumber",
                                                              style: GoogleFonts
                                                                  .poppins(
                                                                fontSize:
                                                                    14.0.sp,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                            ),
                                                            Text(
                                                              "₹$amount • ${status == "SUCCESS" ? "Paid" : "Failed"} on ${date.length > 10 ? date.substring(0, 10) : date}",
                                                              style: GoogleFonts
                                                                  .poppins(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                                fontSize:
                                                                    12.0.sp,
                                                                color: status ==
                                                                        "SUCCESS"
                                                                    ? Colors
                                                                        .white
                                                                    : Colors
                                                                        .red,
                                                              ),
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 10.0.w),
                                                    GestureDetector(
                                                      onTap: () {
                                                        locator<UserTracing>().trace(
                                                            "",
                                                            ScreensTracing
                                                                .billDetailScreen,
                                                            "Detail Button Tapped");
                                                        Get.to(() =>
                                                            BillDetailScreen(
                                                              transactionId:
                                                                  transaction
                                                                          .id ??
                                                                      "",
                                                            ));
                                                      },
                                                      child: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          GradientText(
                                                            status == "SUCCESS"
                                                                ? "View Details"
                                                                : "Retry",
                                                            colors: [
                                                              Color(0xff20FFFD),
                                                              Color(0xff0098E8)
                                                            ],
                                                            style: GoogleFonts
                                                                .poppins(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                              fontSize: 12.0.sp,
                                                            ),
                                                          ),
                                                          SizedBox(
                                                              width: 7.0.w),
                                                          Container(
                                                            height: 18.0.h,
                                                            width: 18.0.w,
                                                            decoration:
                                                                BoxDecoration(
                                                              shape: BoxShape
                                                                  .circle,
                                                              gradient:
                                                                  LinearGradient(
                                                                colors: [
                                                                  Color(
                                                                      0xff20FFFD),
                                                                  Color(
                                                                      0xff0098E8)
                                                                ],
                                                              ),
                                                            ),
                                                            child: Icon(
                                                              Icons
                                                                  .arrow_forward_ios,
                                                              size: 8.0.h,
                                                              color:
                                                                  Colors.white,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    )
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    })
                                  ],
                                )
                              : SizedBox.shrink();
                        }),
                        SizedBox(height: 12.0.h),
                        Obx(() {
                          if (utilityController.operators.isEmpty &&
                              controller.text.trim().isEmpty &&
                              utilityController.filteredOperators.isEmpty) {
                            final expectedCount =
                                utilityController.filteredOperators.length;
                            final shimmerCount =
                                expectedCount > 0 ? expectedCount : 8;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SkeletonLine(
                                  style: SkeletonLineStyle(
                                    height: 30.0.h,
                                    width: 120.0.w,
                                    borderRadius: BorderRadius.circular(8.0.r),
                                  ),
                                ),
                                SizedBox(height: 12.0.h),
                                Column(
                                  children:
                                      List.generate(shimmerCount, (index) {
                                    return Padding(
                                      padding: EdgeInsets.only(bottom: 10.0.h),
                                      child: SkeletonAvatar(
                                        style: SkeletonAvatarStyle(
                                          height: 56.0.h,
                                          width: double.infinity,
                                          borderRadius:
                                              BorderRadius.circular(8.0.r),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ],
                            );
                          } else {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  controller.text.trim().isEmpty
                                      ? "${widget.title}"
                                      : "Search results",
                                  style: TextStyle(
                                    fontSize: 16.0.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 12.0.h),
                                Obx(() {
                                  final filteredList =
                                      utilityController.filteredOperators;
                                  final searchQuery = controller.text.trim();

                                  if (searchQuery.isNotEmpty &&
                                      filteredList.isEmpty) {
                                    return SizedBox(
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.7,
                                      child: Center(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Image.asset(
                                              AssetUrl.nobankaccount,
                                              height: 79.h,
                                              width: 87.w,
                                            ),
                                            SizedBox(height: 10.0.h),
                                            Text(
                                              "No operators found!",
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 12.0.sp,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }

                                  return ListView.builder(
                                    itemCount: filteredList.length,
                                    shrinkWrap: true,
                                    physics: NeverScrollableScrollPhysics(),
                                    itemBuilder:
                                        (BuildContext context, int index) {
                                      final operator = filteredList[index];
                                      return GestureDetector(
                                        onTap: () {
                                          locator<UserTracing>().trace(
                                              "",
                                              ScreensTracing.billerInfoScreen,
                                              "Details Button Tapped");
                                          Get.to(() => BillerInfoView(
                                                operatorCode:
                                                    operator.operatorCode ?? "",
                                                operatorName:
                                                    operator.operatorName ?? "",
                                                serviceType: widget.serviceType,
                                              ));
                                        },
                                        child: OperatorsWidget(
                                          provider: operator.operatorName ?? "",
                                        ),
                                      );
                                    },
                                  );
                                }),
                              ],
                            );
                          }
                        }),
                        SizedBox(height: 20.0.h),
                      ],
                    ),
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
