import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'dart:convert';
import '../../../../../di/di.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/storage/prefs_key.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../controllers/utility_controller.dart';
import '../../widgets/electricity_provider_widget.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:thefatmoney/app/modules/utilities/view/add_credit_card_view.dart';
import '../all_credit_card.dart';
import '../../widgets/pay_bill_banner_widget.dart';
import 'package:skeletons/skeletons.dart';
import '../../widgets/credit_card_list_widget.dart';

class CreditCardProviders extends StatefulWidget {
  const CreditCardProviders({super.key});

  @override
  State<CreditCardProviders> createState() => _CreditCardProvidersState();
}

class _CreditCardProvidersState extends State<CreditCardProviders> {
  final TextEditingController controller = TextEditingController();
  final UtilityController utilityController = Get.find<UtilityController>();
  final int itemCount = 3;

  @override
  void initState() {
    utilityController.getOperators(serviceType: "creditCard");
    utilityController.getRecentTransactions(serviceType: "creditCard");
    utilityController.getBillers(serviceType: "creditCard");
    controller.addListener(() {
      utilityController.filterOperators(controller.text.trim());
    });
    super.initState();
  }

  @override
  void dispose() {
    controller.dispose();
    utilityController.clearUtilityData();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
          preferredSize: Size.fromHeight(80.0.h),
          child: commonWidgets.creditProviderAppBar(
            controller: controller,
            hintText: "Search by Banks",
          )),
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
                padding: EdgeInsets.symmetric(horizontal: 12.0.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 4.0.h),
                    Obx(() {
                      final billers = utilityController.billers;
                      final operators = utilityController.operators;
                      final isFiltered =
                          utilityController.filteredOperators.length !=
                              utilityController.operators.length;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!isFiltered) ...[
                            NewPayBillsWidget(),
                            SizedBox(height: 12.0.h),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4.w),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  utilityController
                                              .isLoadingTransactions.value &&
                                          operators.isEmpty
                                      ? SkeletonLine(
                                          style: SkeletonLineStyle(
                                            height: 18.0.h,
                                            width: 120.0.w,
                                            borderRadius:
                                                BorderRadius.circular(6.0.r),
                                          ),
                                        )
                                      : Text(
                                          "Your Recent Card",
                                          style: TextStyle(
                                            fontSize: 16.0.sp,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                  utilityController
                                              .isLoadingTransactions.value &&
                                          operators.isEmpty
                                      ? SkeletonLine(
                                          style: SkeletonLineStyle(
                                            height: 30.0.h,
                                            width: 80.0.w,
                                            borderRadius:
                                                BorderRadius.circular(8.0.r),
                                          ),
                                        )
                                      : GestureDetector(
                                          onTap: () {
                                            locator<UserTracing>().trace(
                                                "",
                                                ScreensTracing.allCreditCardScreen,
                                                "All Button Tapped");
                                            Get.to(() => AllCreditCards());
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
                                ],
                              ),
                            ),
                            SizedBox(height: 4.0.h),
                            if (operators.isEmpty)
                              Column(
                                children: List.generate(2, (index) {
                                  return Padding(
                                    padding: EdgeInsets.only(top: 8.0.h),
                                    child: SkeletonAvatar(
                                      style: SkeletonAvatarStyle(
                                        height: 56.0.h,
                                        width: double.infinity,
                                        borderRadius:
                                            BorderRadius.circular(12.0.r),
                                      ),
                                    ),
                                  );
                                }),
                              )
                            else if (billers.isEmpty)
                              Column(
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
                                    "No recent card!",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10.0.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              )
                            else
                              CreditCardListWidget(
                                maxItems: 2,
                                showDeleteOption: true,
                                onItemDeleted: () {
                                  utilityController.getBillers(
                                      serviceType: "creditCard");
                                },
                              ),
                            Divider(
                              color: Colors.white,
                              thickness: 0.2.h,
                              height: 24.0.h,
                            ),
                            SizedBox(height: 4.0.h),
                          ],
                          SizedBox(height: 8.0.h),
                          Obx(() {
                            final filteredList =
                                utilityController.filteredOperators;
                            final isSearching =
                                controller.text.trim().isNotEmpty;
                            final isLoading =
                                utilityController.operators.isEmpty;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (isLoading && !isSearching) ...[
                                  SkeletonLine(
                                    style: SkeletonLineStyle(
                                      height: 30.0.h,
                                      width: 120.0.w,
                                      borderRadius:
                                          BorderRadius.circular(8.0.r),
                                    ),
                                  ),
                                  SizedBox(height: 10.0.h),
                                  Column(
                                    children: List.generate(8, (index) {
                                      return Padding(
                                        padding: EdgeInsets.only(bottom: 7.0.h),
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
                                  SizedBox(height: 10.0.h),
                                ] else if (!isLoading &&
                                    isSearching &&
                                    filteredList.isEmpty) ...[
                                  SizedBox(
                                    height: MediaQuery.of(context).size.height *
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
                                            "No matching banks found!",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12.0.sp,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                ] else ...[
                                  Text(
                                    isSearching
                                        ? "Search results"
                                        : "All Banks",
                                    style: TextStyle(
                                      fontSize: 16.0.sp,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 10.0.h),
                                  ListView.builder(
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
                                              ScreensTracing.allCreditCardScreen,
                                              "All Button Tapped");
                                          Get.to(() => AddCreditCardView(
                                                operatorCode:
                                                    operator.operatorCode ?? "",
                                                operatorName:
                                                    operator.operatorName ?? "",
                                              ))?.then((_) {
                                            utilityController.getBillers(
                                                serviceType: "creditCard");
                                            utilityController
                                                .getRecentTransactions(
                                                    serviceType: "creditCard");
                                            setState(() {});
                                          });
                                        },
                                        child: Padding(
                                          padding:
                                              EdgeInsets.only(bottom: 7.0.h),
                                          child: OperatorsWidget(
                                            provider:
                                                operator.operatorName ?? "",
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  SizedBox(height: 20.0.h),
                                ],
                              ],
                            );
                          }),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
