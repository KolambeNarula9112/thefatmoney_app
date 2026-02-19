import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../../../di/di.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../controllers/utility_controller.dart';
import '../biller_info_view.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:thefatmoney/app/modules/utilities/view/add_credit_card_view.dart';
import '../../../../data/models/utilities/operator_model.dart';
import '../all_credit_card.dart';
import '../../widgets/electricity_provider_widget.dart';

class CreditCardBanks extends StatefulWidget {
  const CreditCardBanks({super.key});

  @override
  State<CreditCardBanks> createState() => _CreditCardBanksState();
}

class _CreditCardBanksState extends State<CreditCardBanks> {
  final TextEditingController controller = TextEditingController();
  final UtilityController utilityController = Get.find<UtilityController>();

  @override
  void initState() {
    utilityController.getOperators(serviceType: "creditCard");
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
        child: commonWidgets.utilityProviderAppBar(
          controller: controller,
          hintText: "Search by Banks",
        ),
      ),
      body: Stack(
        children: [
          Container(
            height: Get.height,
            width: Get.width,
            decoration: AppTheme.getBackgroundDecoration(),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.0.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20.0.h),
                    Obx(() {
                      final isFiltered =
                          utilityController.filteredOperators.length !=
                              utilityController.operators.length;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isFiltered ? "Search results" : "All Banks",
                            style: TextStyle(
                              fontSize: 16.0.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 10.0.h),
                        ],
                      );
                    }),
                    Obx(() {
                      final filteredList = utilityController.filteredOperators;
                      final isSearching = controller.text.trim().isNotEmpty;

                      if (isSearching && filteredList.isEmpty) {
                        return SizedBox(
                          height: MediaQuery.of(context).size.height * 0.7,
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
                        );
                      }

                      return Column(
                        children: [
                          ListView.builder(
                            itemCount: filteredList.length,
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemBuilder: (BuildContext context, int index) {
                              final operator = filteredList[index];
                              return GestureDetector(
                                onTap: () {
                                  locator<UserTracing>().trace("",
                                      ScreensTracing.addCardScreen, "Add Button Tapped");
                                  Get.to(() => AddCreditCardView(
                                        operatorCode:
                                            operator.operatorCode ?? "",
                                        operatorName:
                                            operator.operatorName ?? "",
                                      ));
                                },
                                child: OperatorsWidget(
                                  provider: operator.operatorName ?? "",
                                ),
                              );
                            },
                          ),
                          SizedBox(height: 20.0.h),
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
