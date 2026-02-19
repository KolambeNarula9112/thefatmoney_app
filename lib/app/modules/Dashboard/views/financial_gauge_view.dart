import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FinancialScoreGauge extends StatelessWidget {
  final double score;
  final String status; 

  const FinancialScoreGauge({
    super.key,
    required this.score,
    required this.status, 
  });

  @override
  Widget build(BuildContext context) {
    final _scoreColor = _getScoreColor(score); 

    return SizedBox(
      height: 160.h,
      width: 490.w,
      child: SingleChildScrollView(
        child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: 60.w,
              maxWidth: MediaQuery.of(context).size.width * 0.5,
            ),
            child: IntrinsicWidth(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  status,
                  textAlign: TextAlign.center,
                  maxLines: 2, 
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                    fontSize: 10.sp,
                    height: 1.1, 
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 8.h),
        SizedBox(
          height: 100.h,
          width: 100.w,
            child: SfRadialGauge(
                axes: <RadialAxis>[
                  RadialAxis(
                    startAngle: 180,
                    endAngle: 0,
                    minimum: 0,
                    maximum: 100,
                    showTicks: false,
                    showLabels: false,
                    radiusFactor: 1,
                    axisLineStyle: AxisLineStyle(
                      thickness: 0.40,
                      color: Colors.grey.shade200,
                      thicknessUnit: GaugeSizeUnit.factor,
                    ),
                    pointers: <GaugePointer>[
                      NeedlePointer(
                        value: score,
                        needleLength: 0.9,
                        lengthUnit: GaugeSizeUnit.factor,
                        needleColor: Colors.blue,
                        knobStyle: KnobStyle(
                          knobRadius: 0.09,
                          sizeUnit: GaugeSizeUnit.factor,
                          color: Colors.blue,
                        ),
                      )
                    ],
                    ranges: <GaugeRange>[
                      GaugeRange(
                        startValue: 0,
                        endValue: score,
                        color: _scoreColor,
                        startWidth: 0.40,
                        endWidth: 0.40,
                        rangeOffset: 0,
                        sizeUnit: GaugeSizeUnit.factor,
                      ),
                    ],
                      // annotations: <GaugeAnnotation>[
                  //   GaugeAnnotation(
                  //     widget: Text(
                  //       score.toStringAsFixed(0),
                  //       style: const TextStyle(
                  //         color: Colors.white,
                  //         fontSize: 10,
                  //         fontWeight: FontWeight.bold,
                  //       ),
                  //     ),                
                  //     // angle: startAngle - ((score - minimum) / (maximum - minimum)) * (startAngle - endAngle),
                  //     positionFactor: 0.1,
                  //   ),
                  // ],
                  ),
                ],
              ),
            ),
        ],
        ),
      ),
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return const Color(0xFF00D09C);
    if (score >= 60) return const Color(0xFF2081FF);
    if (score >= 40) return const Color(0xFFFFDE20);
    return Colors.red;
  }
}