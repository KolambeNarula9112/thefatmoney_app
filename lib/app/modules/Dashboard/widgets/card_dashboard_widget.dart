import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:card_swiper/card_swiper.dart';

import '../../../core/constants/asset_url.dart';
import '../../../routes/app_pages.dart';
import '../../../theme/app_colors.dart';

class CardsDashboard extends StatefulWidget {
  final bool isDark;

  const CardsDashboard({
    Key? key,
    required this.isDark,
  }) : super(key: key);

  @override
  State<CardsDashboard> createState() => _CardsDashboardState();
}

class _CardsDashboardState extends State<CardsDashboard> {
  int currentIndex = 0;

  final Color defaultTextColor = const Color(0xFF6A5AE0);
  final Color defaultBackgroundColor = const Color(0xFFECE9FF);

  final List<Map<String, dynamic>> cardContents = [
    {
      'image': AssetUrl.accountimage,
      'title': "Accounting Tools",
      'description':
          "Automated transaction tracking, real-time financial insights and accurate expense categorization. The intelligent system offers personalized budgeting recommendations, tax calculations and financial forecasting. ",
      'buttonText': "Get Started",
      'backgroundColor': Color(0xFFECE9FF),
      'textColor': Color(0xFF6A5AE0),
      'tabIndex': "5",
    },
    {
      'image': AssetUrl.loanimage,
      'title': "Loan Services",
      'description':
          "Fast, personalized loan services tailored to your financial needs. With smart AI-Driven Algorithms analyzing your credit profile and providing flexible loan options with competitive rates and seamless approval processes.",
      'buttonText': "Get Started",
      'backgroundColor': Color(0xFFF9E5E4),
      'textColor': Color(0xFFC45F5A),
      'tabIndex': "1",
    },
    {
      'image': AssetUrl.insuranceimage,
      'title': "Insurance Plans",
      'description':
          "Customised Plans, instant policy management and fast and hassle free claims processing,ensuring a seamless experience. Updates, smart recommendations and secure features provide users with easy transparent and accessible insurance solutions.",
      'buttonText': "Get Started",
      'backgroundColor': Color(0xFFDEF7F1),
      'textColor': Color(0xFF1E836B),
      'tabIndex': "4",
    },
    {
      'image': AssetUrl.tradingimage,
      'title': "Trading Platform",
      'description':
          "Leverage AI for smarter trading. Analyze market trends, automate trades and get personalized contemporary investment strategies to maximize returns and minimize risks. With live insights and dynamic trading tool, take every step confidently and efficiently.",
      'buttonText': "Get Started",
      'backgroundColor': Color(0xFFFFEDD5),
      'textColor': Color(0xFFBF893F),
      'tabIndex': "3",
    },
  ];

  void _navigateToTab(String tabIndex) {
    Get.offAllNamed(Routes.BOTTOM_BAR, parameters: {"tabIndex": tabIndex});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Card Swiper
        SizedBox(
          height: 310.h,
          child: Swiper(
            itemBuilder: (BuildContext context, int index) {
              final content = cardContents[index];
              final Color textColor = content['textColor'] ?? defaultTextColor;
              final Color bgColor =
                  content['backgroundColor'] ?? defaultBackgroundColor;

              return GestureDetector(
                onTap: () => _navigateToTab(content['tabIndex']),
                child: Container(
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10.r,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(
                        left: 18.w, right: 16.w, bottom: 20.h, top: 20.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          content['title'],
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 12.h),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Image.asset(
                              content['image'],
                              height: 80.h,
                              width: 80.w,
                              // color: Colors.amber,
                              //fit: BoxFit.cover,
                              // errorBuilder: (context, error, stackTrace) {
                              //   return Container(
                              //     // height: 60.h,
                              //     // width: 60.w,
                              //     color: Colors.grey.withOpacity(0.2),
                              //     child: const Icon(Icons.image),
                              //   );
                              // },
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Text(
                                content['description'],
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w400,
                                  color: textColor,
                                ),
                                maxLines: 8,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 85.w),
                          child: GestureDetector(
                            onTap: () => _navigateToTab(content['tabIndex']),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              //mainAxisSize: MainAxisSize.max,
                              children: [
                                Text(
                                  content['buttonText'],
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                    color: textColor,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: textColor,
                                      width: 2,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.arrow_forward,
                                    size: 16,
                                    color: textColor,
                                    weight: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
            itemCount: cardContents.length,
            itemWidth: MediaQuery.of(context).size.width * 1,
            itemHeight: 400,
            layout: SwiperLayout.TINDER,
            onIndexChanged: (index) {
              setState(() {
                currentIndex = index;
              });
            },
            loop: true,
            autoplay: true,
            autoplayDelay: 5000,
            control: const SwiperControl(
              color: Colors.transparent,
              size: 0,
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Pagination Dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            cardContents.length,
            (index) => Container(
              margin: EdgeInsets.symmetric(horizontal: 4.w),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 8,
                width: 8,
                decoration: BoxDecoration(
                  gradient: currentIndex == index
                      ? LinearGradient(
                          colors: [
                            colors.buttonGradient1,
                            colors.buttonGradient2
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        )
                      : null,
                  color: currentIndex == index ? null : Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
