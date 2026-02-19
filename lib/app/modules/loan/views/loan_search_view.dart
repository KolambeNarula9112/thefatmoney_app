import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'dart:async';
import '../../../../di/di.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/loan_controller.dart';

class LoanSearchView extends StatefulWidget {
  @override
  State<LoanSearchView> createState() => _LoanSearchViewState();
}

class _LoanSearchViewState extends State<LoanSearchView>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  late LoanController loanController;
  final RxString searchText = ''.obs; // Reactive variable to track search text
  List<String> searchCategories = [
    "Personal Loans",
    "Business Loans",
    "Home Loans",
    "Car Loans",
    "Education Loans"
  ];

  String currentHintCategory = "Personal Loans";
  String nextHintCategory = "Business Loans";
  Timer? _hintTimer;
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;

  final List<Map<String, dynamic>> popularSearches = [
    {
      'title': 'Personal Loans',
      'icon': AssetUrl.insuranceicon,
      'tabIndex': "5",
    },
    {
      'title': 'Business Loans',
      'icon': AssetUrl.insuranceicon,
      'tabIndex': "1",
    },
    {
      'title': 'Auto Loans',
      'icon': AssetUrl.insuranceicon,
      'tabIndex': "3",
    },
    {
      'title': 'Education Loans',
      'icon': AssetUrl.insuranceicon,
      'tabIndex': "4",
    },
    {
      'title': 'Mortgage Loans',
      'icon': AssetUrl.insuranceicon,
      'tabIndex': "5",
    },
    {
      'title': 'Gold Loans',
      'icon': AssetUrl.insuranceicon,
      'tabIndex': "6",
    },
    {
      'title': 'Two Wheeler Loans',
      'icon': AssetUrl.insuranceicon,
      'tabIndex': "7",
    },
    {
      'title': 'Travel Loans',
      'icon': AssetUrl.insuranceicon,
      'tabIndex': "8",
    },
  ];

  void _navigateToTab(Map<String, dynamic> item) {
    if (item['title'] == 'Loan') {
    } else if (item['tabIndex'] != null) {}
  }

  @override
  void initState() {
    super.initState();

    try {
      loanController = Get.find<LoanController>();
    } catch (e) {
      loanController = Get.put(LoanController());
    }

    // Initialize animation controller
    _animationController = AnimationController(
      duration: Duration(milliseconds: 500),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: Offset(0, -1),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _searchController.addListener(() {
      setState(() {});
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });

    // Set up the next hint category
    nextHintCategory = searchCategories[1];

    _hintTimer = Timer.periodic(Duration(seconds: 3), (timer) {
      _startHintAnimation();
    });
  }

  void _startHintAnimation() async {
    // Start the slide up animation
    await _animationController.forward();

    // Update the hint categories
    setState(() {
      searchCategories.add(searchCategories.removeAt(0));
      currentHintCategory = searchCategories.first;
      nextHintCategory = searchCategories.length > 1
          ? searchCategories[1]
          : searchCategories.first;
    });
    _animationController.reset();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _hintTimer?.cancel();
    _animationController.dispose();
    searchText.close(); // Dispose reactive variable
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(62.0.h),
        child: AppBar(
          backgroundColor: colors.appbar,
          elevation: 0,
          leading: Padding(
            padding: EdgeInsets.only(left: 12.0.w, top: 12.0.h),
            child: Container(
              height: 36.0.h,
              width: 36.0.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.white,
              ),
              child: IconButton(
                onPressed: () {
                  locator<UserTracing>().trace(ScreensTracing.backButton,
                      ScreensTracing.backButton, ScreensTracing.backButton);
                  Get.back();
                },
                icon: Icon(
                  Icons.arrow_back,
                  color: colors.black,
                  size: 20.sp,
                ),
              ),
            ),
          ),
          title: Padding(
            padding: EdgeInsets.only(top: 11.5.h),
            child: SizedBox(
              height: 39.0.h,
              child: Stack(
                alignment: Alignment.centerRight,
                children: [
                  Container(
                    height: 40.0.h,
                    width: 291.w,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100.0.r),
                      border: Border.all(
                        color: const Color(0xffD1E8FD).withOpacity(0.2),
                        width: 1.0.w,
                      ),
                    ),
                    child: Stack(
                      children: [
                        TextFormField(
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                          onChanged: (value) {
                            searchText.value = value;
                            if (value.trim().length >= 1) {
                              // print(
                              //     '🔤 User typed: "$value" - triggering search');
                              loanController.searchLoanPlans(value.trim());
                            } else if (value.trim().isEmpty) {
                              // print('🔤 Search cleared - clearing results');
                              loanController.autoCompleteList.clear();
                            }
                          },
                          style: TextStyle(
                            fontSize: 12.0.sp,
                            fontWeight: FontWeight.w400,
                            color: Colors.white,
                          ),
                          decoration: InputDecoration(
                            prefixIcon: Icon(
                              Icons.search,
                              color: colors.blueColor,
                              size: 22.sp,
                            ),
                            prefixIconConstraints: BoxConstraints(
                              minWidth: 32.w,
                              minHeight: 32.h,
                            ),
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              vertical: 9.0.h,
                              horizontal: 7.0.h,
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                        Obx(() => _searchController.text.isEmpty &&
                                searchText.value.isEmpty
                            ? Positioned(
                                left: 32.w,
                                top: 0,
                                bottom: 0,
                                child: IgnorePointer(
                                  child: Container(
                                    alignment: Alignment.centerLeft,
                                    child: _buildStaticAndAnimatedHint(),
                                  ),
                                ),
                              )
                            : SizedBox.shrink()),
                      ],
                    ),
                  ),
                  _buildClearIcon(_searchController),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Container(
        width: Get.width,
        height: Get.height,
        decoration: AppTheme.maindashboardTheme,
        child: SingleChildScrollView(
          child: Obx(() {
            if (searchText.value.trim().length >= 1 &&
                loanController.autoCompleteList.isNotEmpty) {
              return Padding(
                padding: EdgeInsets.all(16.0.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Search Results",
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 9.h),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: loanController.autoCompleteList.length,
                      itemBuilder: (context, index) {
                        final item = loanController.autoCompleteList[index];
                        return Container(
                          margin: EdgeInsets.only(bottom: 8.h),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                // print(
                                //     "Selected loan plan: ${item.label} with ID: ${item.id}");

                                _searchFocusNode.unfocus();
                                locator<UserTracing>().trace(
                                    ScreensTracing.backButton,
                                    ScreensTracing.backButton,
                                    ScreensTracing.backButton);
                                Get.back();
                                loanController.clickHandler(index: 0);
                              },
                              splashColor: Colors.white.withOpacity(0.1),
                              highlightColor: Colors.transparent,
                              borderRadius: BorderRadius.circular(8.r),
                              child: Ink(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 12.w, vertical: 12.h),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.2),
                                    width: 1,
                                  ),
                                  borderRadius: BorderRadius.circular(8.r),
                                  color: Colors.white.withOpacity(0.05),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.search,
                                      color: Colors.white.withOpacity(0.7),
                                      size: 18.sp,
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Text(
                                        item.label ?? '',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w400,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      color: Colors.white.withOpacity(0.5),
                                      size: 14.sp,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            } else if (searchText.value.trim().length >= 1 &&
                loanController.autoCompleteList.isEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 100.h),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        AssetUrl.nobankaccount,
                        height: 79.h,
                        width: 87.w,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        "No results found!",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.0.sp,
                          fontWeight: FontWeight.w500,
                          fontFamily: "Roboto",
                        ),
                      ),
                    ],
                  ),
                ),
              );
            } else {
              return Padding(
                padding: EdgeInsets.all(16.0.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Popular Searches",
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 9.h),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: popularSearches.length,
                      itemBuilder: (context, index) {
                        final item = popularSearches[index];
                        return Container(
                          margin: EdgeInsets.only(bottom: 8.h),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => _navigateToTab(item),
                              splashColor: Colors.white.withOpacity(0.1),
                              highlightColor: Colors.transparent,
                              borderRadius: BorderRadius.circular(8.r),
                              child: Ink(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 12.w, vertical: 8.h),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.1),
                                    width: 1,
                                  ),
                                  borderRadius: BorderRadius.circular(8.r),
                                  color: Colors.transparent,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 30.w,
                                      height: 30.w,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: colors.buttonGradient2,
                                      ),
                                      padding: EdgeInsets.all(6.r),
                                      child: Image.asset(
                                        item['icon'],
                                        width: 24.w,
                                        height: 24.h,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                    SizedBox(width: 10.w),
                                    Expanded(
                                      child: Text(
                                        item['title'],
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 13.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      size: 12.h,
                                      color: Colors.white,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    )
                  ],
                ),
              );
            }
          }),
        ),
      ),
    );
  }

  Widget _buildStaticAndAnimatedHint() {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: "Search for ",
            style: TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: 12.0.sp,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
          // Animated category text
          WidgetSpan(
            child: _buildAnimatedCategoryHint(),
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedCategoryHint() {
    return SizedBox(
      height: 20.h,
      child: ClipRect(
        child: Stack(
          children: [
            // Current hint text
            SlideTransition(
              position: _slideAnimation,
              child: Container(
                alignment: Alignment.centerLeft,
                child: Text(
                  currentHintCategory,
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 12.0.sp,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ),
            ),

            SlideTransition(
              position: Tween<Offset>(
                begin: Offset(0, 1),
                end: Offset.zero,
              ).animate(_animationController),
              child: Container(
                alignment: Alignment.centerLeft,
                child: Text(
                  nextHintCategory,
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 12.0.sp,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClearIcon(TextEditingController controller) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, child) {
        return Visibility(
          visible: value.text.isNotEmpty,
          child: GestureDetector(
            onTap: () {
              controller.clear();
              searchText.value = ''; // Update reactive variable
              loanController.autoCompleteList
                  .clear(); // Clear autocomplete results
            },
            child: Padding(
              padding: EdgeInsets.only(right: 8.0.w),
              child: Image.asset(
                AssetUrl.utilitycross,
                width: 16.w,
                height: 16.h,
                color: Colors.white,
              ),
            ),
          ),
        );
      },
    );
  }
}
