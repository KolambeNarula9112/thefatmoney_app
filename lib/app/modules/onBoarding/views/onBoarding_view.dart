import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../../di/di.dart';
import '../../../core/constants/asset_url.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../auth/view/auth_view.dart';

class OnBoardingView extends StatefulWidget {
  const OnBoardingView({super.key});
  @override
  State<OnBoardingView> createState() => _OnBoardingViewState();
}

class _OnBoardingViewState extends State<OnBoardingView> {
  // Controller for PageView
  final PageController _pageController = PageController();

  // Number of onboarding pages
  final int _numPages = 5;
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: AppTheme.getBackgroundDecoration(),
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 40.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                40.verticalSpace,
                Expanded(
                  child: Column(
                    children: [
                      Image.asset(
                        !AppTheme.isLightTheme.value
                            ? AssetUrl.logoWhite
                            : AssetUrl.logo,
                        scale: 3,
                      ),
                      Flexible(
                        child: PageView(
                          controller: _pageController,
                          onPageChanged: (index) {
                            setState(() {
                              _currentPage = index;
                            });
                          },
                          children: [
                            OnboardingPage(
                              image: AssetUrl.onboarding3,
                              tag: "Accounting",
                              title: "Know your Money more",
                              description:
                                  "Automated transaction tracking, real-time financial insights and accurate expense categorization.",
                            ),
                            OnboardingPage(
                              image: AssetUrl.onboarding2,
                              tag: "Loans",
                              title: "Get what You seek",
                              description:
                                  "Fast, personalized loan services tailored to your financial needs.",
                            ),
                            OnboardingPage(
                              image: AssetUrl.onboarding4,
                              tag: "Trading",
                              title: "Our analysis your forecast",
                              description:
                                  "Leverage AI for smarter trading. Track market trends, automate trades, & get personalized investment strategies for better returns.",
                            ),
                            OnboardingPage(
                              image: AssetUrl.onboarding5,
                              tag: "Insurance",
                              title: "Cover all under one Roof",
                              description:
                                  "Customised Plans, instant policy management and fast and hassle free claims processing,ensuring a seamless experience.",
                            ),
                            OnboardingPage(
                              image: AssetUrl.onboarding1,
                              tag: "Utilities",
                              title: "Pay Bills with Ease",
                              description:
                                  "Make hassle-free payments for utilities, mobile recharge, loans, and insurance premiums.",
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SmoothPageIndicator(
                        controller: _pageController,
                        count: _numPages,
                        effect: JumpingDotEffect(
                          activeDotColor: Colors.cyan,
                          dotColor: Colors.white,
                          dotHeight: 10,
                          dotWidth: 10,
                          spacing: 6,
                        )),
                    commonWidgets.primaryButton(
                      true, // isLoading
                      eventName: _currentPage == _numPages - 1
                          ? 'Get Started'
                          : 'Next',
                      onTap: () {
                        if (_currentPage < _numPages - 1) {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        } else {
                          // TODO: Navigate to next screen
                          locator<UserTracing>().trace("",
                              ScreensTracing.loginScreen, "Next Button Tapped");
                          Get.to(() => AuthView(
                                isLogin: true,
                              ));
                        }
                      },

                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        gradient: LinearGradient(
                          colors: [
                            colors.buttonGradient1,
                            colors.buttonGradient2,
                          ],
                        ),
                      ),
                      width: 140.w,
                      height: 50.h,
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Skip button in the top right corner
          Positioned(
            top: 40.h,
            right: 20.w,
            child: TextButton(
              onPressed: () {
                locator<UserTracing>().trace(
                    "", ScreensTracing.loginScreen, "Skip Button Tapped");
                Get.to(() => AuthView(
                      isLogin: true,
                    ));
              },
              child: Text('Skip',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: colors.white,
                      )),
            ),
          ),
        ],
      ),
    );
  }
}

// Reusable widget for each onboarding page
class OnboardingPage extends StatelessWidget {
  final String image;
  final String title;
  final String description;
  final String? tag;

  const OnboardingPage({
    required this.image,
    required this.title,
    required this.description,
    this.tag,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Center(
          child: Padding(
            padding: EdgeInsets.only(left: tag != "Loans" ? 0.w : 35.w),
            child: Image.asset(
              image,
              height: 181.h,
            ),
          ),
        ),
        SizedBox(height: 13.h),
        if (tag != null)
          Text(
            tag ?? "",
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
                fontSize: 24.sp,
                fontWeight: FontWeight.w700,
                color: Color(0xff20FFFD)),
          ),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 14.h),
        Text(
          description,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 14.sp,
          ),
        ),
      ],
    );
  }
}
