import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thefatmoney/app/modules/utilities/view/credit_details_view.dart';
import '../../../utils/common_widgets.dart';
import '../../../core/constants/asset_url.dart';
import '../controllers/utility_controller.dart';
import '../widgets/credit_card_list_widget.dart';
import '../../../theme/app_theme.dart';
import '../../../data/models/utilities/operator_model.dart';
import 'package:skeletons/skeletons.dart';

class AllCreditCards extends StatelessWidget {
  final UtilityController utilityController = Get.find<UtilityController>();
  final TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {

    WidgetsBinding.instance.addPostFrameCallback((_) {
      utilityController.getBillers(serviceType: "creditCard");
    });

    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(80.0.h),
        child: commonWidgets.utilityProviderAppBar(
          controller: searchController,
          hintText: "Search your cards",
        ),
      ),
      body: Stack(
        children: [
          Container(
            height: Get.height,
            width: Get.width,
            decoration: AppTheme.billTheme,
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.0.w),
              child: Obx(() {
                final isLoading = utilityController.isLoadingBillers.value;
                final billers = utilityController.billers;

                if (isLoading && billers.isEmpty) {
                  return _buildShimmerLoading();
                }

                if (billers.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          AssetUrl.nobankaccount,
                          height: 79.h,
                          width: 87.w,
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          "No Saved Cards",
                          style: GoogleFonts.poppins(
                            fontSize: 16.0.sp,
                            fontWeight: FontWeight.w400,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 25.0.h),
                    Text(
                      "Your Cards",
                      style: GoogleFonts.poppins(
                        fontSize: 16.0.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Expanded(
                      child: CreditCardListWidget(
                        maxItems: null, 
                        showDeleteOption: true,
                        onItemDeleted: () {
                          utilityController.getBillers(serviceType: "creditCard");
                        },
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 25.0.h),
        SkeletonLine(
          style: SkeletonLineStyle(
            width: 100.w,
            height: 20.h,
            borderRadius: BorderRadius.circular(4.r),
          ),
        ),
        SizedBox(height: 10.h),
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.only(top: 7.h, bottom: 25.h),
            itemCount: 8,
            separatorBuilder: (_, __) => SizedBox(height: 7.h),
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.only(top: 7.0.h, bottom: 7.0.h),
                child: SkeletonAvatar(
                  style: SkeletonAvatarStyle(
                    height: 56.0.h,
                    width: double.infinity,
                    borderRadius: BorderRadius.circular(8.0.r),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}