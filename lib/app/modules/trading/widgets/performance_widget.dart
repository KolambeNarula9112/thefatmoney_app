import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:skeletons/skeletons.dart';

import '../../../theme/app_colors.dart';
import '../../../utils/amount_util.dart';
import '../controllers/trading_controller.dart';
import '../model/performance_analysis_model.dart';

class PerformanceWidget extends StatefulWidget {
  final String? instrumentId;
  final double? currentPrice;

  const PerformanceWidget({Key? key, this.instrumentId, this.currentPrice})
      : super(key: key);

  @override
  State<PerformanceWidget> createState() => _PerformanceWidgetState();
}

class _PerformanceWidgetState extends State<PerformanceWidget> {
  final TradingController tradingController = Get.find<TradingController>();
  ValueNotifier<PerformanceAnalysisModel?> performanceData =
      ValueNotifier(null);
  double calculateIndicatorPosition(
      double? value, double? min, double? max, double lineWidth) {
    if (value == null || min == null || max == null || max == min) return 15.w;

    final clamped = value.clamp(min, max);
    final normalizedPosition = (clamped - min) / (max - min);
    final triangleWidth = 30.w;
    final availableWidth = lineWidth - triangleWidth;
    final rawPosition = normalizedPosition * availableWidth;
    final minPosition = triangleWidth / 2;
    final maxPosition = lineWidth - (triangleWidth / 2);
    return rawPosition.clamp(minPosition, maxPosition);
  }

  @override
  void initState() {
    super.initState();
    if (widget.instrumentId != null && widget.instrumentId != "-") {
      fetchPerformanceData();
    }
  }

  Future<void> fetchPerformanceData() async {
    if (widget.instrumentId != null) {
      final result = await tradingController.getInstrumentPerformanceById(
          instrumentId: widget.instrumentId ?? "");
      performanceData.value = result;
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder<PerformanceAnalysisModel?>(
      valueListenable: performanceData,
      builder: (context, PerformanceAnalysisModel? data, child) => Obx(
        () => tradingController.isPerformanceLoading.value && data == null
            ? Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: SkeletonAvatar(
                  style: SkeletonAvatarStyle(
                      borderRadius: BorderRadius.circular(8.r),
                      width: 300.w,
                      height: 200.h),
                ),
              )
            : (!(tradingController.isPerformanceLoading.value) && data == null)
                ? Container(
                    height: 100.h,
                    alignment: Alignment.center,
                    child: Text(
                      "No performance data found !",
                      style: GoogleFonts.poppins(
                          fontSize: 12.0.sp,
                          fontWeight: FontWeight.w400,
                          color: colors.white.withOpacity(0.5)),
                    ))
                : _buildPerformanceContent(data!, isDark),
      ),
    );
  }

  Widget _buildPerformanceContent(PerformanceAnalysisModel data, bool isDark) {
    bool hasData = data.high != null ||
        data.low != null ||
        data.open != null ||
        data.close != null ||
        data.volume != null ||
        data.high52Week != null ||
        data.low52Week != null;

    if (!hasData) {
      return Container(
        height: 100.h,
        alignment: Alignment.center,
        child: Text(
          "noperformanceData".tr,
          style: GoogleFonts.poppins(
              fontSize: 12.0.sp,
              fontWeight: FontWeight.w400,
              color: colors.white.withOpacity(0.5)),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 1.h,
          width: double.infinity,
          color: colors.white.withOpacity(0.1),
          margin: EdgeInsets.only(bottom: 15.h),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Today\'s Low',
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  data.low != null ? formatAmount(data.low!) : 'N/A',
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Today\'s High',
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  data.high != null ? formatAmount(data.high!) : 'N/A',
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: 15.h),
        LayoutBuilder(
          builder: (context, constraints) {
            final lineWidth = constraints.maxWidth;
            final position = calculateIndicatorPosition(
              widget.currentPrice,
              data.low,
              data.high,
              lineWidth,
            );

            return Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 2.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: colors.mediumBlue,
                  ),
                ),
                Positioned(
                  left: position,
                  bottom: -32.h,
                  child: Icon(
                    Icons.arrow_drop_up,
                    color: Colors.white,
                    size: 50.h,
                  ),
                ),
              ],
            );
          },
        ),
        SizedBox(height: 30.h),
        Container(
          height: 1.h,
          width: double.infinity,
          color: colors.white.withOpacity(0.1),
          margin: EdgeInsets.only(bottom: 15.h),
        ),
        SizedBox(height: 2.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '52 Week Low',
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  data.low52Week != null
                      ? formatAmount(data.low52Week!)
                      : 'N/A',
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '52 Week High',
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  data.high52Week != null
                      ? formatAmount(data.high52Week!)
                      : 'N/A',
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: 15.h),
        LayoutBuilder(
          builder: (context, constraints) {
            final lineWidth = constraints.maxWidth;
            final position = calculateIndicatorPosition(
              widget.currentPrice,
              data.low52Week,
              data.high52Week,
              lineWidth,
            );

            return Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 2.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: colors.mediumBlue,
                  ),
                ),
                Positioned(
                  left: position,
                  bottom: -32.h,
                  child: Icon(
                    Icons.arrow_drop_up,
                    color: Colors.white,
                    size: 50.h,
                  ),
                ),
              ],
            );
          },
        ),
        SizedBox(height: 30.h),
        Container(
          height: 1.h,
          width: double.infinity,
          color: colors.white.withOpacity(0.1),
          margin: EdgeInsets.only(bottom: 15.h),
        ),
        SizedBox(height: 2.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Open',
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    data.open != null ? formatAmount(data.open!) : 'N/A',
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Prev. Close',
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    data.close != null ? formatAmount(data.close!) : 'N/A',
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Volume',
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    data.volume != null
                        ? formatAmountWithoutRupee(data.volume!,
                            includeThousands: true)
                        : 'N/A',
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 20.h),
      ],
    );
  }
}

class TrianglePainter extends CustomPainter {
  final Color color;
  final bool isPointingUp;

  TrianglePainter({required this.color, this.isPointingUp = true});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();

    if (isPointingUp) {
      path.moveTo(size.width / 2, 0);
      path.lineTo(0, size.height);
      path.lineTo(size.width, size.height);
      path.close();
    } else {
      path.moveTo(0, 0);
      path.lineTo(size.width, 0);
      path.lineTo(size.width / 2, size.height);
      path.close();
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
