import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/app/utils/common_widgets/common_extension.dart';

import '../../../../../../di/di.dart';
import '../../../../../theme/app_colors.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../utils/common_widgets.dart';
import '../../../../../utils/constant/padding_side.dart';
import '../../../../../utils/tracing/user_tracing.dart';
import '../../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../../../new_acc_dashboard/controller/acc_bottom_bar_controller.dart';
import '../../../controllers/accounting_controller.dart';
import '../../../controllers/accounting_dash_board_controller.dart';
import '../../../controllers/new_transaction_controller.dart';

class TransactionTabBar extends StatefulWidget {
  const TransactionTabBar({super.key});

  @override
  State<TransactionTabBar> createState() => _TransactionTabBar();
}

class _TransactionTabBar extends State<TransactionTabBar> {
  final accountingController = Get.find<AccountingController>();
  final controller = Get.find<NewTransactionController>();
  final dashboardController = Get.find<AccountingDashboardController>();
  final accBottomBarController = Get.find<AccBottomBarController>();
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Get.width,
      padding: EdgeInsets.only(
        left: Get.width * commonSize.paddingWidth * 0.8,
        right: Get.width * commonSize.paddingWidth * 0.8,
        top: 10,
      ),
      decoration: BoxDecoration(
        color: colors.appbar,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(12.0.r),
          bottomRight: Radius.circular(12.0.r),
        ),
      ),
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.only(left: 10.0.w, right: 10.0.w),
            child: SizedBox(
              width: Get.width * 0.82,
              child: SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                scrollDirection: Axis.horizontal,
                child: Obx(
                  () => Row(
                    children: [
                      InkWell(
                        onTap: () async {
                          controller.selectedTabValue.value = 0;
                          controller.selectedTabValue.refresh();
                        },
                        child: SizedBox(
                          width: 65.0.w,
                          child: Column(
                            children: [
                              commonWidgets.mediumText(
                                text: "all".tr,
                                fontSize: 14.0,
                                fontWeight: FontWeight.w400,
                                Color: AppTheme.isLightTheme.value
                                    ? colors.blueColor
                                    : colors.white,
                              ),
                              10.height,
                              Obx(() {
                                return Visibility(
                                  visible:
                                      controller.selectedTabValue.value == 0,
                                  child: Container(
                                    height: 3,
                                    decoration: BoxDecoration(
                                        gradient: LinearGradient(colors: [
                                      Color(0xFF003464).withValues(alpha: 0),
                                      Color(0xFF2885FF),
                                      Color(0xFF003464).withValues(alpha: 0),
                                    ])),
                                  ),
                                );
                              })
                            ],
                          ),
                        ),
                      ),
                      5.width,
                      InkWell(
                        onTap: () async {
                          locator<UserTracing>().trace(
                            "",
                            ScreensTracing.incomeTransactionScreen.name,
                            ScreensTracing.transactionScreen.action
                                .transactionScreenTabChangedButton,
                          );

                          controller.selectedTabValue.value = 2;
                          controller.selectedTabValue.refresh();
                        },
                        child: SizedBox(
                          width: 80.0.w,
                          child: Column(
                            children: [
                              commonWidgets.mediumText(
                                text: "income".tr,
                                fontSize: 14.0,
                                fontWeight: FontWeight.w400,
                                Color: AppTheme.isLightTheme.value
                                    ? colors.blueColor
                                    : colors.white,
                              ),
                              10.height,
                              Obx(() {
                                return Visibility(
                                  visible:
                                      controller.selectedTabValue.value == 2,
                                  child: Container(
                                    height: 3,
                                    decoration: BoxDecoration(
                                        gradient: LinearGradient(colors: [
                                      Color(0xFF003464).withValues(alpha: 0),
                                      Color(0xFF2885FF),
                                      Color(0xFF003464).withValues(alpha: 0),
                                    ])),
                                  ),
                                );
                              })
                            ],
                          ),
                        ),
                      ),
                      5.width,
                      InkWell(
                        onTap: () async {
                          locator<UserTracing>().trace(
                            "",
                            ScreensTracing.expenseTransactionScreen.name,
                            ScreensTracing.transactionScreen.action
                                .transactionScreenTabChangedButton,
                          );
                          controller.selectedTabValue.value = 4;
                          controller.selectedTabValue.refresh();
                        },
                        child: SizedBox(
                          width: 80.0.w,
                          child: Column(
                            children: [
                              commonWidgets.mediumText(
                                text: "expense".tr,
                                fontSize: 14.0,
                                fontWeight: FontWeight.w400,
                                Color: AppTheme.isLightTheme.value
                                    ? colors.blueColor
                                    : colors.white,
                              ),
                              10.height,
                              Obx(() {
                                return Visibility(
                                  visible:
                                      controller.selectedTabValue.value == 4,
                                  child: Container(
                                    height: 3,
                                    decoration: BoxDecoration(
                                        gradient: LinearGradient(colors: [
                                      Color(0xFF003464).withValues(alpha: 0),
                                      Color(0xFF2885FF),
                                      Color(0xFF003464).withValues(alpha: 0),
                                    ])),
                                  ),
                                );
                              })
                            ],
                          ),
                        ),
                      ),
                      5.width,
                      Visibility(
                        visible: accBottomBarController.selectedIndex != 0,
                        child: InkWell(
                          onTap: () async {
                            locator<UserTracing>().trace(
                              "",
                              ScreensTracing.budgetScreen.name,
                              ScreensTracing.transactionScreen.action
                                  .transactionScreenTabChangedButton,
                            );
                            controller.selectedTabValue.value = 1;
                            controller.selectedTabValue.refresh();
                          },
                          child: SizedBox(
                            width: 80.0.w,
                            child: Column(
                              children: [
                                commonWidgets.mediumText(
                                  text: "monthlyBudget".tr,
                                  fontSize: 14.0,
                                  fontWeight: FontWeight.w400,
                                  Color: AppTheme.isLightTheme.value
                                      ? colors.blueColor
                                      : colors.white,
                                ),
                                10.height,
                                Obx(() {
                                  return Visibility(
                                    visible:
                                        controller.selectedTabValue.value == 1,
                                    child: Container(
                                      height: 3,
                                      decoration: BoxDecoration(
                                          gradient: LinearGradient(colors: [
                                        Color(0xFF003464).withValues(alpha: 0),
                                        Color(0xFF2885FF),
                                        Color(0xFF003464).withValues(alpha: 0),
                                      ])),
                                    ),
                                  );
                                })
                              ],
                            ),
                          ),
                        ),
                      ),
                      5.width,
                      InkWell(
                        onTap: controller.isLoading.value
                            ? () {}
                            : () async {
                                locator<UserTracing>().trace(
                                  "",
                                  ScreensTracing.suspenseTransactionScreen.name,
                                  ScreensTracing.transactionScreen.action
                                      .transactionScreenTabChangedButton,
                                );
                                controller.selectedTabValue.value = 3;
                              },
                        child: SizedBox(
                          width: 80.0.w,
                          child: Column(
                            children: [
                              commonWidgets.mediumText(
                                text: "suspense".tr,
                                fontSize: 14.0,
                                fontWeight: FontWeight.w400,
                                Color: AppTheme.isLightTheme.value
                                    ? colors.blueColor
                                    : colors.white,
                              ),
                              10.height,
                              Obx(() {
                                return Visibility(
                                  visible:
                                      controller.selectedTabValue.value == 3,
                                  child: Container(
                                    height: 3,
                                    decoration: BoxDecoration(
                                        gradient: LinearGradient(colors: [
                                      Color(0xFF003464).withValues(alpha: 0),
                                      Color(0xFF2885FF),
                                      Color(0xFF003464).withValues(alpha: 0),
                                    ])),
                                  ),
                                );
                              })
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
