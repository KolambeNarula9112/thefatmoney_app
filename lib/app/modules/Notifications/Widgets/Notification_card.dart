import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../theme/app_colors.dart';


class NotificationCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String date;
  final bool isRead;
  final VoidCallback? onPressed;

  const NotificationCard({
    Key? key,
    required this.title,
    required this.subtitle,
    this.onPressed,
    required this.date,
    this.isRead = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(5.r),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(9.r),
        child: Container(
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colors.notificationCard1, colors.notificationCard2],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(8.r),
              border: Border(
                  left: BorderSide(color: colors.blueColor, width: 3.w))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.sp),
                    ),
                  ),
                  if (!isRead)
                    Icon(
                      Icons.circle,
                      size: 10.r,
                      color: colors.redColor,
                    ),
                ],
              ),
              SizedBox(height: 6.h),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w400),
              ),
              SizedBox(height: 10.h),
              Row(
                children: [
                  Icon(Icons.access_time,
                      size: 16.r, color: colors.white.withOpacity(0.5)),
                  SizedBox(
                    width: 5.w,
                  ),
                  Text(
                    date,
                    style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: colors.white.withOpacity(0.5)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
