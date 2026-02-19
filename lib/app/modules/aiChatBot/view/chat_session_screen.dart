import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';
import 'package:thefatmoney/app/utils/common_widgets.dart';
import 'package:video_player/video_player.dart';

import '../../../../di/di.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controller/chatBotController.dart';

class ChatSessionScreen extends StatefulWidget {
  const ChatSessionScreen({super.key});

  @override
  State<ChatSessionScreen> createState() => _ChatSessionScreenState();
}

class _ChatSessionScreenState extends State<ChatSessionScreen> {
  ChatBotController controller = Get.find<ChatBotController>();
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;

  @override
  void initState() {
    super.initState();
    _initVideoPlayer();
  }

  void _initVideoPlayer() async {
    try {
      debugPrint('🎥 Trying to load animated_video.mp4...');
      _videoController = VideoPlayerController.asset(
        'assets/videos/animated_video.mp4',
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );

      await _videoController!.initialize();
      debugPrint('🎥 Video loaded successfully!');
      _videoController!.setLooping(true);
      _videoController!.setVolume(0);
      await _videoController!.play();

      if (mounted) {
        setState(() {
          _isVideoInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('❌ Video failed to load: $e');
      if (mounted) {
        setState(() {
          _isVideoInitialized = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        alignment: Alignment.center,
        children: [
          if (_isVideoInitialized && _videoController != null)
            Positioned.fill(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _videoController!.value.size.width,
                  height: _videoController!.value.size.height,
                  child: VideoPlayer(_videoController!),
                ),
              ),
            ),
          Column(
            children: [
              Container(
                width: Get.width,
                padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 15.h,
                    left: 20.w,
                    right: 20.w,
                    bottom: 10.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      colors.ScaffoldGradient1,
                      colors.appbargradientColor
                    ],
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.white.withOpacity(0.2),
                      width: 1.w,
                    ),
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(12.0.r),
                    bottomRight: Radius.circular(12.0.r),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () {
                        locator<UserTracing>().trace(
                            ScreensTracing.backButton,
                            ScreensTracing.backButton,
                            ScreensTracing.backButton);
                        Get.back();
                      },
                      child: Container(
                        padding: EdgeInsets.all(5.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Icon(
                          Icons.arrow_back,
                          size: 22.h,
                          color: colors.black,
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Text(
                      "Chat History",
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 16.sp,
                          color: colors.white),
                    ),
                    Spacer(),
                    InkWell(
                      onTap: () async {
                        locator<UserTracing>().trace(
                          "",
                          ScreensTracing.chatBotHistoryScreen.name,
                          ScreensTracing.chatBotHistoryScreen.action
                              .createchatBotHistoryButton,
                        );
                        await controller.createChatSession(
                            isChatHistoryScreen: true);
                        // .then((id) async =>
                        //     await controller.getUserChatData(
                        //         page: controller.offset.value,
                        //         chatSessionId: id));
                      },
                      child: SvgPicture.asset(
                        "assets/images/new_chat.svg",
                        height: 18.0.h,
                        width: 18.0.w,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
                  child: Obx(() {
                    final total = controller.chatSessions.length;
                    if (total == 0) {
                      return Center(
                        child: Text(
                          "No Chat History",
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500, fontSize: 14.0.sp),
                        ),
                      );
                    }

                    // ensure visibleCount is at least 1 and not greater than total
                    final showCount = math.min(
                        math.max(1, controller.visibleSessionCount.value),
                        total);

                    // Build a ListView where the last item (if any remaining) is the Show more/less button
                    final hasMore = total > showCount;
                    final showingAll = showCount >= total && total > 5;
                    final showButton = hasMore || showingAll;

                    return ListView.separated(
                      itemCount: showCount + (showButton ? 1 : 0),
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      separatorBuilder: (context, index) =>
                          SizedBox(height: 7.h),
                      itemBuilder: (context, index) {
                        if (index < showCount) {
                          return InkWell(
                            onTap: () async {
                              controller.sessionId =
                                  controller.chatSessions[index].id;
                              controller.messages.clear();
                              await controller.getUserChatData(
                                  page: controller.offset.value,
                                  chatSessionId:
                                      controller.chatSessions[index].id ?? "");
                              locator<UserTracing>().trace(
                                  ScreensTracing.backButton,
                                  ScreensTracing.backButton,
                                  ScreensTracing.chatBotHistoryScreen.action
                                      .chatBotHistoryTile,
                                  params: {
                                    "chat_session_id":
                                        "${controller.chatSessions[index].id ?? ""}"
                                  });
                              Get.back();
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    colors.ScaffoldGradient1,
                                    colors.appbargradientColor,
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: EdgeInsets.all(1),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 10.w, vertical: 10.h),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8.r),
                                  gradient: LinearGradient(colors: [
                                    colors.chatbotColorgradient,
                                    colors.appbargradientColor
                                  ]),
                                  // color: Colors.white,
                                  border: Border.all(
                                    color: colors.white.withOpacity(0.2),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      controller.chatSessions[index].title
                                          .toString(),
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 12.0.sp,
                                        color: Colors.white,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Spacer(),
                                    InkWell(
                                      onTap: () async {
                                        TextEditingController renameController =
                                            TextEditingController(
                                                text: controller
                                                    .chatSessions[index].title
                                                    .toString());
                                        showModalBottomSheet(
                                          context: context,
                                          backgroundColor: colors.transparent,
                                          isScrollControlled: true,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(16.r),
                                            ),
                                          ),
                                          builder: (context) {
                                            return Container(
                                              margin: EdgeInsets.only(
                                                  bottom: MediaQuery.of(context)
                                                      .viewInsets
                                                      .bottom),
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  colors: [
                                                    colors.ScaffoldGradient1,
                                                    colors.ScaffoldGradient2,
                                                  ],
                                                  begin: Alignment.topCenter,
                                                  end: Alignment.bottomCenter,
                                                ),
                                                borderRadius:
                                                    BorderRadius.vertical(
                                                  top: Radius.circular(16.r),
                                                ),
                                              ),
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 20.w,
                                                vertical: 25.h,
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    "Rename",
                                                    style: GoogleFonts.poppins(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontSize: 14.0.sp),
                                                  ),
                                                  SizedBox(height: 20.h),
                                                  commonWidgets.textField(
                                                    labelText: "Chat Name",
                                                    controller:
                                                        renameController,
                                                    keyboardType:
                                                        TextInputType.text,
                                                    inputFormat: [
                                                      FilteringTextInputFormatter
                                                          .allow(RegExp(
                                                              r'[a-zA-Z\s]')),
                                                    ],
                                                  ),
                                                  SizedBox(height: 20.h),
                                                  commonWidgets.primaryButton(
                                                    true,
                                                    eventName: "Save",
                                                    onTap: () async {
                                                      locator<UserTracing>()
                                                          .trace(
                                                        ScreensTracing
                                                            .backButton,
                                                        ScreensTracing
                                                            .backButton,
                                                        ScreensTracing
                                                            .chatBotHistoryScreen
                                                            .action
                                                            .renameChatSession,
                                                      );
                                                      Get.back();
                                                      await controller.renameChatSession(
                                                          chatSessionId: controller
                                                                  .chatSessions[
                                                                      index]
                                                                  .id ??
                                                              "",
                                                          newTitle:
                                                              renameController
                                                                  .text);
                                                    },
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        );
                                      },
                                      child: Image.asset(
                                        AssetUrl.notesIcon,
                                        height: 18.0.h,
                                        width: 18.0.w,
                                        color: colors.white,
                                      ),
                                    ),
                                    SizedBox(width: 10.w),
                                    InkWell(
                                      onTap: () async {
                                        await commonWidgets.showAlert(
                                          context,
                                          title: "Delete Chat",
                                          body:
                                              "Are you sure, you want to delete this chat?",
                                          okButtonText: "Delete",
                                          cancelButtonText: "Cancel",
                                          okButtonColor: colors.redFont,
                                          onOKPressed: () async {
                                            bool isDeleted = await controller
                                                .deleteChatSession(
                                                    chatSessionId: controller
                                                            .chatSessions[index]
                                                            .id ??
                                                        "");

                                            if (isDeleted) {
                                              if (controller
                                                  .chatSessions.isEmpty) {
                                                controller.quickReplies.clear();
                                                controller.quickReplies
                                                    .refresh();
                                                controller.messages.clear();
                                                controller.messages.refresh();
                                                controller.focusNode.unfocus();
                                                await controller
                                                    .createChatSession();
                                                locator<UserTracing>().trace(
                                                  ScreensTracing.backButton,
                                                  ScreensTracing.backButton,
                                                  ScreensTracing
                                                      .chatBotHistoryScreen
                                                      .action
                                                      .deleteChatSession,
                                                );
                                                Get.back();
                                              }
                                            }
                                            locator<UserTracing>().trace(
                                              ScreensTracing.backButton,
                                              ScreensTracing.backButton,
                                              ScreensTracing
                                                  .chatBotHistoryScreen
                                                  .action
                                                  .chatSessionNotdeleted,
                                            );
                                            Get.back();
                                          },
                                        );
                                      },
                                      child: Image.asset(
                                        AssetUrl.deleteIconPro,
                                        height: 18.0.h,
                                        width: 18.0.w,
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                          );
                        }

                        return Padding(
                          padding: EdgeInsets.only(left: 0.w, top: 8.h),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: InkWell(
                              onTap: () {
                                locator<UserTracing>().trace(
                                    "",
                                    ScreensTracing.profileScreen.name,
                                    ScreensTracing.profileScreen.action
                                        .profileScreenButton);
                                setState(() {
                                  if (showingAll) {
                                    // Collapse to 5 items
                                    controller.visibleSessionCount.value = 5;
                                  } else {
                                    locator<UserTracing>().trace(
                                      "",
                                      ScreensTracing.chatBotHistoryScreen.name,
                                      ScreensTracing.chatBotHistoryScreen.action
                                          .chatSessionViewAll,
                                    );
                                    // Expand by increment
                                    controller.visibleSessionCount.value =
                                        math.min(
                                            controller
                                                    .visibleSessionCount.value +
                                                controller.sessionIncrement,
                                            total);
                                  }
                                });
                              },
                              borderRadius: BorderRadius.circular(8.r),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 14.w, vertical: 8.h),
                                decoration: BoxDecoration(
                                  color: colors.blueColor,
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      showingAll ? 'Show less' : 'Show more',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w500,
                                        color: colors.white,
                                      ),
                                    ),
                                    SizedBox(width: 6.w),
                                    Icon(
                                      showingAll
                                          ? Icons.remove_circle_outline
                                          : Icons.add_circle_outline,
                                      color: Colors.white,
                                      size: 16.h,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
