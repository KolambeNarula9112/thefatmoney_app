import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';

class CustomPopupMenu extends StatelessWidget {
  final Widget child;
  final List<PopupMenuEntry> menuItems;
  final Function(dynamic)? onSelected;

  const CustomPopupMenu({
    super.key,
    required this.child,
    required this.menuItems,
    this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton(
      onSelected: onSelected,
      itemBuilder: (context) => menuItems,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.r),
      ),
      offset: const Offset(0, 40),
      elevation: 0,
      color: colors.blueColor,
      child: child,
    );
  }
}
