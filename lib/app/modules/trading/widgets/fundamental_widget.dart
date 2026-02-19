import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:skeletons/skeletons.dart';

import '../../../theme/app_colors.dart';
import '../../../utils/amount_util.dart';
import '../controllers/trading_controller.dart';
import '../model/fundamental_analysis_model.dart';

class FundamentalWidget extends StatefulWidget {
  final String? instrumentId;
  const FundamentalWidget({Key? key, this.instrumentId}) : super(key: key);

  @override
  State<FundamentalWidget> createState() => _FundamentalWidgetState();
}

class _FundamentalWidgetState extends State<FundamentalWidget> {
  ValueNotifier<List<FundamentalAnalysisData>> fundamentalAnalysisdata =
      ValueNotifier([]);
  final TradingController tradingController = Get.find<TradingController>();

  @override
  void initState() {
    if (widget.instrumentId != null && widget.instrumentId != "-") {
      fetchData();
    }
    super.initState();
  }

  Future<void> fetchData() async {
    if (widget.instrumentId != null) {
      fundamentalAnalysisdata.value =
          await tradingController.getInstrumentFundamentalById(
              instrumentId: widget.instrumentId ?? "");
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: fundamentalAnalysisdata,
      builder: (context, List<FundamentalAnalysisData> data, child) => Obx(
        () => tradingController.isFundamentalLoading.value && data.isEmpty
            ? Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: SkeletonAvatar(
                  style: SkeletonAvatarStyle(
                      borderRadius: BorderRadius.circular(8.r),
                      width: 300.w,
                      height: 100.h),
                ),
              )
            : (!(tradingController.isFundamentalLoading.value) && data.isEmpty)
                ? Container(
                    height: 100.h,
                    alignment: Alignment.center,
                    child: Text(
                      "nodatafound".tr,
                      style: GoogleFonts.poppins(
                          fontSize: 12.0.sp,
                          fontWeight: FontWeight.w400,
                          color: colors.white.withOpacity(0.5)),
                    ))
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 1.h,
                        width: double.infinity,
                        color: colors.white.withOpacity(0.1),
                        margin: EdgeInsets.only(bottom: 10.h),
                      ),
                      GridView.builder(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: /*(data.length) > 9 ? 9 :*/ data.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 5.w,
                            mainAxisSpacing: 0,
                            childAspectRatio: 3.5),
                        itemBuilder: (BuildContext context, int index) {
                          return Container(
                            margin: EdgeInsets.only(bottom: 10.h),
                            padding: EdgeInsets.only(right: 8.w),
                            child: getAnalysisPropertyItem(
                                data[index].label ?? "-",
                                formatAmountWithoutRupee(data[index].value)
                                    .toString()),
                          );
                        },
                      ),
                      // Padding(
                      //   padding: EdgeInsets.only(bottom: 10.h),
                      //   child: Row(
                      //     children: [
                      //       GestureDetector(
                      //         onTap: () {
                      //           // locator<UserTracing>().trace(
                      //           //     "fundamental_widget",
                      //           //     ScreensTracing.fundamentalAnalysisScreen.name,
                      //           //     ScreensTracing.stockAnalysisScreen.action
                      //           //         .stockAnalysisScreenFundamentalAnalysisSeeMore,
                      //           //     params: {
                      //           //       "securityId": widget.instrumentId ?? "-",
                      //           //     });
                      //           // Get.toNamed(FundamentalAnalysisScreen.routeName,
                      //           //     parameters: {
                      //           //       "securityId": widget.instrumentId ?? "-",
                      //           //     });
                      //         },
                      //         child: const Text(
                      //           'See More',
                      //           style: TextStyle(
                      //               color: Colors.white,
                      //               fontSize: 14,
                      //               fontWeight: FontWeight.w400),
                      //         ),
                      //       ),
                      //       SizedBox(
                      //         width: 7.w,
                      //       ),
                      //       SvgPicture.asset(
                      //         'assets/icons/forward.svg',
                      //         color: Colors.white,
                      //       ),
                      //     ],
                      //   ),
                      // ),
                    ],
                  ),
      ),
    );
  }

  Widget getAnalysisPropertyItem(String label, String value) {
    return MiniCardAnalysis(
        padding: const EdgeInsets.all(0),
        margin: const EdgeInsets.all(0),
        title: label,
        // signal: signal,
        subTitle: value);
  }
}

class MiniCardAnalysis extends StatelessWidget {
  final String title;
  final String? titleActionText;
  final String subTitle;
  final String? subTitleActionText;
  final String? subTitleActionTextType;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final dynamic signal;

  const MiniCardAnalysis({
    Key? key,
    required this.title,
    required this.subTitle,
    this.titleActionText,
    this.subTitleActionText,
    this.subTitleActionTextType = "",
    this.padding,
    this.margin,
    this.signal,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              style: TextStyle(
                  overflow: TextOverflow.ellipsis,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w400,
                  color: isDark ? Colors.white : Colors.black),
            ),
          ),
          SizedBox(height: 5.h),
          Text(
            subTitle,
            style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: getAnalysisValue(signal, isDark)),
          ),
        ]);
  }

  Color getAnalysisValue(value, bool isDark) {
    if (value == "Bearish" || value == "-1") {
      return Colors.red;
    } else if (value == "Bullish" || value == "1") {
      return Colors.green;
    } else if (value == "0") {
      return Colors.yellow;
    } else {
      return isDark ? Colors.white : Colors.black;
    }
  }
}
