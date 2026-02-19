import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:skeletons/skeletons.dart';
import 'package:thefatmoney/app/modules/dashboard/controller/main_dashboard_controller.dart';
import 'package:thefatmoney/app/utils/constant/padding_side.dart';

import '../../../data/models/news/news_model.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import 'news_widget.dart';

class NewsViewAll extends StatefulWidget {
  final List<Item>? newsList;
  final String sourceScreen;
  final String? searchKeyword;
  final bool showAppBar;

  const NewsViewAll(
      {super.key,
      this.newsList,
      this.sourceScreen = "default",
      this.searchKeyword,
      this.showAppBar = true});

  @override
  State<NewsViewAll> createState() => _NewsViewAllState();
}

class _NewsViewAllState extends State<NewsViewAll> {
  final MainDashBoardController controller =
      Get.find<MainDashBoardController>();
  bool _isInitialLoad = true;

  @override
  void initState() {
    super.initState();
    () async {
      if (controller.newsList.isEmpty) {
        await controller.getNews(
            searchKey: widget.searchKeyword ?? "", limit: 10, reset: true);
      }
      _isInitialLoad = false;
    }();
  }

  Widget buildNewsListSkeleton(int count) {
    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: count,
      separatorBuilder: (_, __) => SizedBox(height: 12.h),
      itemBuilder: (context, index) {
        return Container(
          height: 127.h,
          padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 12.w),
          decoration: AppTheme.maindashboardTheme.copyWith(
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: colors.white.withOpacity(0.2), width: 1.5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SkeletonAvatar(
                style: SkeletonAvatarStyle(
                  shape: BoxShape.circle,
                  width: 38.w,
                  height: 38.h,
                ),
              ),
              SizedBox(width: 8.5.w),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLine(
                      style: SkeletonLineStyle(
                        height: 12.h,
                        width: double.infinity,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    SkeletonLine(
                      style: SkeletonLineStyle(
                        height: 12.h,
                        width: double.infinity,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    SkeletonLine(
                      style: SkeletonLineStyle(
                        height: 12.h,
                        width: double.infinity,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    SkeletonLine(
                      style: SkeletonLineStyle(
                        height: 12.h,
                        width: 180.w,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                    Spacer(),
                    Row(
                      children: [
                        SkeletonLine(
                          style: SkeletonLineStyle(
                            height: 11.h,
                            width: 80.w,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                        ),
                        SizedBox(width: 4.w),
                        SkeletonAvatar(
                          style: SkeletonAvatarStyle(
                            shape: BoxShape.circle,
                            width: 8.w,
                            height: 8.h,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        SkeletonLine(
                          style: SkeletonLineStyle(
                            height: 11.h,
                            width: 60.w,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Custom decoration based on source screen
    BoxDecoration getCustomDecoration() {
      return BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colors.linearGradient1,
            colors.linearGradient2,
            colors.linearGradient1
          ],
          stops: [0.0, 0.5, 1.0],
        ),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.white.withOpacity(0.2), width: 1.5),
      );
    }

    return Scaffold(
      appBar: widget.showAppBar ? AppBar(
        centerTitle: false,
        backgroundColor: colors.appbar,
        elevation: 0,
        title: Text(
          'All News',
          style: TextStyle(
            color: colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: Padding(
          padding:  EdgeInsets.only(   left: Get.width * commonSize.paddingWidth * 0.5),
          child: CircleAvatar(
            radius: 5,
            backgroundColor: AppTheme.isLightTheme.value
                ? colors.lightBlueShade
                : colors.white,
            child: IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: AppTheme.isLightTheme.value ? colors.white : colors.black,
                size: 24.w,
              ),
              onPressed: () {
                Get.back();
              },
            ),
          ),
        ),
      ) : null,
      body: Container(
        decoration: AppTheme.maindashboardTheme,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 20.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!widget.showAppBar) ...[
              Text(
                'All News',
                style: TextStyle(
                  color: colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 10.h),
            ],
            Expanded(
              child: Obx(() {
                return NotificationListener<ScrollNotification>(
                  onNotification: (ScrollNotification scrollInfo) {
                    if (scrollInfo.metrics.pixels ==
                            scrollInfo.metrics.maxScrollExtent &&
                        !controller.isLoading.value &&
                        controller.hasMore.value) {
                      controller.getNews(searchKey: widget.searchKeyword ?? "");
                    }
                    return false;
                  },
                  child: controller.newsList.isEmpty &&
                          controller.isLoading.value &&
                          _isInitialLoad
                      ? SkeletonTheme(
                          shimmerGradient: LinearGradient(
                            colors: [
                              colors.white.withOpacity(0.05),
                              colors.white.withOpacity(0.15),
                              colors.white.withOpacity(0.05),
                            ],
                            stops: const [0.1, 0.5, 0.9],
                          ),
                          child: buildNewsListSkeleton(5),
                        )
                      : controller.newsList.isEmpty
                          ? const Center(child: Text("No news available"))
                          : MediaQuery.removePadding(
                              context: context,
                              removeTop: true,
                              child: ListView.separated(
                                padding: EdgeInsets.zero,
                                itemCount: controller.newsList.length +
                                    (controller.isLoading.value ? 1 : 0),
                                separatorBuilder: (_, __) =>
                                    SizedBox(height: 12.h),
                                itemBuilder: (context, index) {
                                  if (index >= controller.newsList.length) {
                                    return Container(
                                      height: 127.h,
                                      padding: EdgeInsets.symmetric(
                                          vertical: 14.h, horizontal: 12.w),
                                      decoration:
                                          AppTheme.maindashboardTheme.copyWith(
                                        borderRadius:
                                            BorderRadius.circular(10.r),
                                        border: Border.all(
                                            color:
                                                colors.white.withOpacity(0.2),
                                            width: 1.5),
                                      ),
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          color: colors.white,
                                          strokeWidth: 2,
                                        ),
                                      ),
                                    );
                                  }

                                  final news = controller.newsList[index];
                                  return NewsItemCard(
                                    source:
                                        (news.title ?? "").split(" - ").last,
                                    link: news.link ?? '',
                                    title: news.title ?? '',
                                    desc: news.contentSnippet ?? '',
                                    pubDate:
                                        DateTime.parse(news.isoDate.toString()),
                                    isFromViewAll: true,
                                    customDecoration: getCustomDecoration(),
                                    sourceScreen: widget.sourceScreen,
                                  );
                                },
                              ),
                            ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
