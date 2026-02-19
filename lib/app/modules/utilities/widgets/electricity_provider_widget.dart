import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class OperatorsWidget extends StatefulWidget {
  final String provider;
  const OperatorsWidget({super.key, required this.provider});

  @override
  State<OperatorsWidget> createState() => _OperatorsWidgetState();
}

class _OperatorsWidgetState extends State<OperatorsWidget> {
  final List<Color> backgroundColors = [
    Color(0xffFADBB6),
    Color(0xffB6FAD9),
    Color(0xffB6E0FA),
    Color(0xffF0E5FF),
    Color(0xffFFE6EE),
    Color(0xffF7E0FF),
    Color(0xffB6E0FA),
    Color(0xffD8FFEC),
  ];

  final List<Color> fontColorsColors = [
    Color(0xffA07035),
    Color(0xff3D8964),
    Color(0xff4C7086),
    Color(0xff82709C),
    Color(0xffB5758B),
    Color(0xff92709E),
    Color(0xff4C7086),
    Color(0xffA07035),
  ];
  @override
  Widget build(BuildContext context) {
     final int index = widget.provider.hashCode % backgroundColors.length;
    final Color bgColor = backgroundColors[index];
     final Color textColor  = fontColorsColors[index];

    return Padding(
      padding: EdgeInsets.only(top: 12.0.h),
      child: Container(
        height: 42.0.h,
        width: 336.0.w,
        child: Row(
          children: [
            Container(
              height: 42.0.h,
              width: 42.0.w,
               decoration: BoxDecoration(   color: bgColor
              , shape: BoxShape.circle),
              child: Center(
                child: Text(
                  widget.provider.toString().substring(0, 1).toUpperCase(),
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w500,
                      fontSize: 16.0.sp,
                      color: textColor),
                ),
              ),
            ),
            SizedBox(
              width: 12.0.w,
            ),
            Container(
              width: 280.0.w,
              child: Text(
                widget.provider,
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
                style: GoogleFonts.poppins(
                    fontSize: 14.0.sp, fontWeight: FontWeight.w400),
              ),
            )
          ],
        ),
      ),
    );
  }
}
