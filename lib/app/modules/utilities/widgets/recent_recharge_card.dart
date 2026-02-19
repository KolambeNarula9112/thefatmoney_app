import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_colors.dart';


class RecentRechargeCard extends StatefulWidget {
  const RecentRechargeCard({
    super.key,
  });

  @override
  State<RecentRechargeCard> createState() => _RecentRechargeCardState();
}

class _RecentRechargeCardState extends State<RecentRechargeCard> {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Image.asset("assets/images/vodafone.png"),
            SizedBox(
              width: 12.0.w,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Arjun Rampal",
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w400, fontSize: 14.0.sp),
                ),
                Text(
                  "9876543210",
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w500, fontSize: 16.0.sp),
                ),
              ],
            )
          ],
        ),
        Icon(
          Icons.more_vert,
          color: colors.white,
        ),
      ],
    );
  }
}
