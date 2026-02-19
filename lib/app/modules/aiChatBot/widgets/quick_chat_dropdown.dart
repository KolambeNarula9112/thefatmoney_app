import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/accounting_controller.dart';
import 'package:thefatmoney/app/modules/accounting/controllers/accounting_dash_board_controller.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';

import '../../accounting/controllers/new_transaction_controller.dart';
import '../controller/chatBotController.dart';
import '../view/chatBotView.dart';
import 'typing_text.dart';

class QuickChatDropdown extends StatefulWidget {
  final ScrollController scrollController;
  final TypewriterTextController controller;
  final ValueChanged<bool>? onExpandChanged;
  const QuickChatDropdown(
      {super.key, required this.scrollController, required this.controller, this.onExpandChanged});

  @override
  State<QuickChatDropdown> createState() => _QuickChatDropdownState();
}

class _QuickChatDropdownState extends State<QuickChatDropdown> {
  bool _isExpanded = true;
  final controller = Get.find<ChatBotController>();
  final accountingController = Get.find<AccountingController>();
  final dashboardController = Get.find<AccountingDashboardController>();
  final transactionController = Get.find<NewTransactionController>();
  int _visibleCount = 4;

  final List<Map<String, dynamic>> quickOptions = [
    {
      "icon": Icons.account_balance,
      "title": "Show me all banks",
    },
    {
      "icon": Icons.credit_card,
      "title": "Switch my primary bank",
    },
    {
      "icon": Icons.card_giftcard,
      "title": "Show banks with rewards or cashback",
    },
  ];

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_handleScroll);
    // Notify parent that quick chat is expanded on first build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isExpanded) {
        widget.onExpandChanged?.call(true);
      }
    });
  }

  // void _handleScroll() {
  //   // Collapse only when user scrolls down (not at top)
  //   if (widget.scrollController.position.isScrollingNotifier.value &&
  //       _isExpanded) {
  //     setState(() => _isExpanded = false);
  //   }
  // }

  void _handleScroll() {
    if (!widget.scrollController.hasClients) return;

    final position = widget.scrollController.position;

    // Collapse when scrolling upward (user scrolls downwards)
    if (position.userScrollDirection == ScrollDirection.forward &&
        _isExpanded &&
        position.pixels > 300) {
      setState(() => _isExpanded = false);
      widget.onExpandChanged?.call(false);
    }

    // Expand when user reaches the bottom (maxScrollExtent)
    else if (position.atEdge && position.pixels == position.maxScrollExtent) {
      if (!_isExpanded) {
        setState(() => _isExpanded = true);
        widget.onExpandChanged?.call(true);
      }
    }
  }

  void _handleQuickReplyTap(String text, String displayText) {
    if (controller.isAnyMessageAnimating.value) {
      widget.controller.cancel();
      controller.isAnyMessageAnimating.value = false;
      controller.isAnyMessageAnimating.refresh();
      return;
    }

    controller.messages.add(
      ChatMessage(
        text: text,
        isUser: true,
        hasAnimated: true,
        createdAt: DateTime.now().toLocal(),
      ),
    );
    controller.messages.refresh();

    controller.sendMessageToServer(
      message: text,
      controller: widget.scrollController,
      accountingController: accountingController,
      dashBoardController: dashboardController,
      newTransactionController: transactionController,
      displayText: displayText,
    );

    controller.quickReplies.clear();
    controller.quickReplies.refresh();
    controller.scrollToBottom(
      controller: widget.scrollController,
      animated: true,
    );
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_handleScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h, right: 12.w),
      constraints: BoxConstraints(
        maxHeight: 180.0.h,
        minHeight: 0,
      ),
      width: 297.0.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          colors: [
            colors.chatbotColor,
            colors.chatbotGradientColor,
            colors.chatbotGradientColor2,
            colors.chatbotcolor3,
          ],
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(11.r),
          color: colors.chatbotchatColor,
        ),
        margin: EdgeInsets.all(1.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            ListTile(
              dense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
              horizontalTitleGap: 8,
              minTileHeight: 40,
              leading: Image.asset(
                AssetUrl.quick_chat_Icon,
                scale: 2.5,
              ),
              title: Text(
                "Quick Chat",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 14.0.sp,
                  foreground: Paint()
                    ..shader = LinearGradient(
                      colors: [
                        Color(0xffFFD700),
                        Color(0xff3187F4),
                      ],
                    ).createShader(Rect.fromLTWH(0, 0, 200, 70)),
                ),
              ),
              trailing: IconButton(
                icon: Icon(
                  _isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: Colors.white,
                  size: 22,
                ),
                onPressed: () {
                  setState(() => _isExpanded = !_isExpanded);
                  widget.onExpandChanged?.call(_isExpanded);
                },
              ),
            ),

            // Options
            Flexible(
              child: AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                alignment: Alignment.topCenter,
                child: _isExpanded
                    ? Obx(() {
                        final replies = controller.quickReplies;
                        log("-0=-0=-0=-0=-0=-0=-0=-0=-0=-0=-0=-0 ${jsonEncode(replies)}");
                        if (replies.isEmpty) return const SizedBox.shrink();

                        final hasMore = replies.any(
                          (r) =>
                              (r.text ?? "").trim().toLowerCase() ==
                              "more ➡️".toLowerCase(),
                        );

                        if (!hasMore) {
                          return _buildQuickReplyList(replies);
                        }

                        final totalReplies = replies.length;

                        if (totalReplies <= 6) {
                          final filteredReplies = replies
                              .where((e) =>
                                  e.text?.trim().toLowerCase() != "more ➡️")
                              .toList();
                          return _buildQuickReplyList(filteredReplies);
                        }

                        final mainReplies =
                            replies.take(totalReplies - 2).toList();
                        final lastTwo = replies
                            .skip(totalReplies - 2)
                            .toList(); // ["More ➡️", "Cancel"]

                        final visibleReplies = mainReplies
                            .take(_visibleCount.clamp(0, mainReplies.length))
                            .toList();

                        final allLoaded = _visibleCount >= mainReplies.length;

                        final displayedReplies = [
                          ...visibleReplies,
                          if (!allLoaded)
                            ...lastTwo
                          else
                            ...lastTwo
                                .where((e) => e.text?.trim() != "More ➡️")
                                .toList(),
                        ];

                        return _buildQuickReplyList(displayedReplies,
                            hasMore: hasMore, mainReplies: mainReplies);
                      })
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickReplyList(List replies,
      {bool hasMore = false, List? mainReplies}) {
    // log("90-9-09-09-09-090-90-9- ${jsonEncode(replies)}");
    return ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.only(bottom: 8.0.h),
      itemCount: replies.length,
      itemBuilder: (context, index) {
        final reply = replies[index];

        final text = reply.displayText ?? reply.text ?? "";

        return Padding(
          padding: EdgeInsets.only(left: 10.w, right: 15.w),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
            decoration: BoxDecoration(
              // borderRadius: BorderRadius.circular(4.0.r),
              border: Border(
                bottom: BorderSide(
                  width: 1.0.w,
                  color: Colors.white.withValues(alpha: 0.1),
                ),
              ),
            ),
            child: GestureDetector(
              onTap: () {
                if (hasMore &&
                    text.trim().toLowerCase() == "more ➡️".toLowerCase()) {
                  setState(() {
                    _visibleCount += 4;
                    if (_visibleCount >= (mainReplies?.length ?? 0)) {
                      _visibleCount = mainReplies?.length ?? 0;
                    }
                  });
                  return;
                }

                _handleQuickReplyTap(reply.text, reply.displayText ?? "");
              },
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        text,
                        maxLines: 2,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 12.0.sp,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    const Icon(Icons.send, color: Color(0xFF2885FF), size: 14),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
