import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:skeletons/skeletons.dart';
import 'package:thefatmoney/app/modules/dashboard/controller/main_dashboard_controller.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:url_launcher/url_launcher.dart';

import '../../../theme/app_colors.dart';

class NewsWidget extends StatefulWidget {
  const NewsWidget({super.key});

  @override
  State<NewsWidget> createState() => _NewsWidgetState();
}

class _NewsWidgetState extends State<NewsWidget> {
  final MainDashBoardController overviewController =
      Get.find<MainDashBoardController>();
  final ScrollController scrollController = ScrollController();
  Timer? timer;
  List<GlobalKey> itemKeys = [];
  int currentIndex = 0;

  double get cardWidth {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < 360) {
      return screenWidth * 0.85;
    } else if (screenWidth < 600) {
      return screenWidth * 0.75;
    } else {
      return screenWidth * 0.65;
    }
  }

  double get cardSpacing {
    final screenWidth = MediaQuery.of(context).size.width;
    return screenWidth * 0.025;
  }

  double get partialVisibleWidth {
    final screenWidth = MediaQuery.of(context).size.width;
    return screenWidth * 0.15;
  }

  @override
  void initState() {
    super.initState();
    _initializeKeys();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startAutoScroll();
    });
  }

  void _initializeKeys() {
    final newsList = overviewController.newsList;
    final maxItems = newsList.length < 10 ? newsList.length : 10;
    itemKeys = List.generate(maxItems, (index) => GlobalKey());
  }

  void _startAutoScroll() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !scrollController.hasClients) {
        timer?.cancel();
        return;
      }

      final newsList = overviewController.newsList;
      final maxItems = newsList.length < 10 ? newsList.length : 10;
      if (maxItems <= 1) return;

      currentIndex = (currentIndex + 1) % maxItems;

      double targetOffset = currentIndex == 0
          ? 0.0
          : currentIndex * (cardWidth + cardSpacing) - partialVisibleWidth;

      double maxScrollExtent = scrollController.position.maxScrollExtent;
      targetOffset = targetOffset.clamp(0.0, maxScrollExtent);

      scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MainDashBoardController>(
      builder: (controller) {
        final newsList = controller.newsList;
        final maxItems = newsList.length < 10 ? newsList.length : 10;

        if (itemKeys.length != maxItems && maxItems > 0) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _initializeKeys();
          });
        }
        return newsList.isEmpty
            ? Container(
                height: 125.h,
                margin: EdgeInsets.only(top: 10.w),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 3,
                  itemBuilder: (_, index) => Container(
                    margin: EdgeInsets.only(right: 10.h),
                    child: SkeletonAvatar(
                      style: SkeletonAvatarStyle(
                          borderRadius: BorderRadius.circular(8.r),
                          width: 277.w,
                          height: 125.h),
                    ),
                  ),
                ),
              )
            : Column(
                children: [
                  SizedBox(
                    height: 125.h,
                    child: ListView.builder(
                      controller: scrollController,
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.only(right: partialVisibleWidth),
                      clipBehavior: Clip.hardEdge,
                      itemCount: maxItems,
                      itemBuilder: (context, index) {
                        final info = newsList[index];
                        return Padding(
                          padding: EdgeInsets.only(right: cardSpacing),
                          child: Container(
                            key: index < itemKeys.length
                                ? itemKeys[index]
                                : null,
                            width: cardWidth,
                            child: NewsItemCard(
                              source: (info.title ?? "").split(" - ").last,
                              link: info.link ?? "",
                              title: info.title ?? "",
                              desc: info.contentSnippet ?? "",
                              pubDate: DateTime.parse(info.isoDate.toString()),
                              cardWidth: 277.w,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 5.h),
                ],
              );
      },
    );
  }
}

class NewsItemCard extends StatefulWidget {
  final String source;
  final String link;
  final String title;
  final String desc;
  final DateTime pubDate;
  final BoxDecoration? customDecoration;
  final bool isFromViewAll;
  final String sourceScreen;
  final double? cardWidth; // Add card width parameter

  const NewsItemCard({
    Key? key,
    required this.source,
    required this.link,
    required this.title,
    required this.desc,
    required this.pubDate,
    this.customDecoration,
    this.isFromViewAll = false,
    this.sourceScreen = "default",
    this.cardWidth,
  }) : super(key: key);

  @override
  State<NewsItemCard> createState() => _NewsItemCardState();
}

List<Color> randomColor = [
  const Color(0xFF64D5FD),
  const Color(0xFFF6AC0B),
  const Color(0xFFCB3888),
  const Color(0xFF96BD3F),
  const Color(0xFFE05654),
  const Color(0xFF5895FF),
  const Color(0xFFB561FC),
  const Color(0xFF98A4FF),
  const Color(0xFF00D09C),
  const Color(0xFFEB5B3C),
  const Color(0xFF5367FF),
  const Color(0xFF64D5FD),
];

class _NewsItemCardState extends State<NewsItemCard> {
  Color? newsColor;

  @override
  void initState() {
    newsColor = randomColor[Random().nextInt(randomColor.length)];
    super.initState();
  }

  String formatIsoToTimeAgo(String isoDate) {
    final dateTime = DateTime.parse(isoDate).toLocal(); // Convert to local time
    return timeago.format(dateTime);
  }

  Future<void> _launchUrl(String url) async {
    if (url.isNotEmpty && Uri.tryParse(url)?.hasAbsolutePath == true) {
      if (!await launchUrl(Uri.parse(url),
          mode: LaunchMode.externalApplication)) {
        debugPrint("⚠️ Could not launch $url");
      }
    } else {
      debugPrint("⚠️ Invalid URL: $url");
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;

    // Calculate responsive dimensions
    final cardHeight = screenWidth < 360 ? 120.0 : 135.0;
    final imageSize = screenWidth < 360 ? 35.0 : 45.0;
    final titleFontSize = screenWidth < 360 ? 11.0 : 12.0;
    final descFontSize = screenWidth < 360 ? 11.0 : 12.0;
    final sourceFontSize = screenWidth < 360 ? 10.0 : 11.0;

    return GestureDetector(
      onTap: () => _launchUrl(widget.link),
      child: Container(
        height: 127.h,
        width: 277.w,
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 12.w),
        decoration: widget.customDecoration ??
            BoxDecoration(
              color: colors.newswidget,
              borderRadius: BorderRadius.circular(10.r),
            ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Container(
            //   margin: const EdgeInsets.only(right: 10),
            //   child: Image.asset(
            //     "assets/images/nifty.png",
            //     width: imageSize,
            //     height: imageSize,
            //   ),
            // ),
            Container(
              height: 38.h,
              width: 38.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: newsColor,
              ),
              child: Center(
                child: Text(
                  widget.source.substring(0, 1).toUpperCase(),
                  style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white),
                ),
              ),
            ),
            SizedBox(width: 8.5.w),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: widget.isFromViewAll
                          ? colors.white
                          : (isDark
                              ? colors.iconDarkColor
                              : const Color(0xFF343434)),
                    ),
                    maxLines: 1,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    widget.desc,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      color: widget.isFromViewAll
                          ? colors.white
                          : (isDark
                              ? colors.iconDarkColor
                              : const Color(0xFF343434)),
                    ),
                    maxLines: 3,
                  ),
                  Spacer(),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          widget.source,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w400,
                              color: widget.isFromViewAll
                                  ? colors.buttonGradient2
                                  : colors.lightGrayFont),
                          maxLines: 1,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Container(
                        height: 8.h,
                        width: 8.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF0098E8),
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        formatIsoToTimeAgo(widget.pubDate.toString()),
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w400,
                          color: widget.isFromViewAll
                              ? colors.white
                              : (isDark
                                  ? colors.lightGrayFont
                                  : const Color(0xFF343434)),
                        ),
                        maxLines: 1,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NonSelectedNewsClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(2, 0);
    path.lineTo(0, size.height);
    path.lineTo(size.width - 2, size.height);
    path.lineTo(size.width, 0);
    path.lineTo(2, 0);
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return false;
  }
}
