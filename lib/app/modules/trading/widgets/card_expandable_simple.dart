import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CardExpandableSimple extends StatefulWidget {
  final Widget child;
  final String title;
  final String? subtitle;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final bool? initiallyExpanded;

  const CardExpandableSimple({
    Key? key,
    required this.child,
    required this.title,
    this.subtitle,
    this.padding,
    this.margin,
    this.borderRadius = 10,
    this.initiallyExpanded = false,
  }) : super(key: key);

  @override
  State<CardExpandableSimple> createState() => _CardExpandableSimpleState();
}

class _CardExpandableSimpleState extends State<CardExpandableSimple> {
  bool _customTileExpanded = false;

  @override
  void initState() {
    _customTileExpanded = widget.initiallyExpanded ?? false;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: widget.margin ?? EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: isDark
                    ? const Color(0xFFECF5FF).withOpacity(0.15)
                    : Colors.grey,
                width: 1.w,
              ),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF15265C),
                  Color(0xFF1E3683),
                  Color(0xFF15265C),
                ],
              ),
              borderRadius: BorderRadius.circular(widget.borderRadius.r),
            ),
            child: Column(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(widget.borderRadius.r),
                  onTap: () {
                    setState(() {
                      _customTileExpanded = !_customTileExpanded;
                    });
                  },
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.title,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w500,
                                  color: isDark ? Colors.white : Colors.black,
                                ),
                              ),
                              if (widget.subtitle != null)
                                Padding(
                                  padding: EdgeInsets.only(top: 4.h),
                                  child: Text(
                                    widget.subtitle!,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: isDark
                                          ? Colors.white70
                                          : Colors.grey[800],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Icon(
                          _customTileExpanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 200),
                  firstChild: SizedBox.shrink(),
                  secondChild: Container(
                    width: double.infinity,
                    padding: widget.padding ??
                        EdgeInsets.only(
                          right: 10.w,
                          left: 15.w,
                          top: 12.h,
                          bottom: 0,
                        ),
                    child: widget.child,
                  ),
                  crossFadeState: _customTileExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                ),
              ],
            ),
          ),
          // if (!_customTileExpanded)
          //   Divider(
          //     height: 1.h,
          //     color: isDark ? Colors.white.withOpacity(0.4) : Colors.grey,
          //   )
        ],
      ),
    );
  }
}
