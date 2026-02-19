import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gradient_borders/gradient_borders.dart';
import 'package:grouped_list/grouped_list.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:skeletons/skeletons.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:thefatmoney/app/routes/app_pages.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import '../../../../di/di.dart';
import '../../../../main.dart';
import '../../../data/models/chat_model/chatBot_message_model.dart';
import '../../../data/models/users/user_model.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/constant/padding_side.dart';
import '../../../utils/deep_link/deep_link.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../Settings/views/userData.dart';
import '../../accounting/controllers/accounting_controller.dart';
import '../../accounting/controllers/accounting_dash_board_controller.dart';
import '../../accounting/controllers/new_transaction_controller.dart';
import '../../side_menu/views/side_menu_screen.dart';
import '../controller/chatBotController.dart';
import '../widgets/quick_chat_dropdown.dart';
import '../widgets/typing_text.dart';

class Debouncer {
  final int milliseconds;
  VoidCallback? _action;
  Timer? _timer;

  Debouncer({required this.milliseconds});

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: milliseconds), action);
  }

  void cancel() {
    _timer?.cancel();
  }
}

class ChatBotView extends StatefulWidget {
  const ChatBotView({super.key});

  @override
  State<ChatBotView> createState() => _ChatBotViewState();
}

class _ChatBotViewState extends State<ChatBotView> with RouteAware {
  final Debouncer _debouncer = Debouncer(milliseconds: 500); // half a second
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FlutterTts _flutterTts = FlutterTts();
  ChatBotController controller = Get.find<ChatBotController>();
  SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  String _lastWords = '';
  bool _isRequestingPermission =
      false; // Flag to prevent multiple permission requests
  ValueNotifier<bool> isSpeaking = ValueNotifier(false);
  ValueNotifier<String?> currentlySpeakingMessageId = ValueNotifier(null);
  final typewriterController = TypewriterTextController();
  late UserModel currentUser;
  ValueNotifier<bool> isControllerEmpty = ValueNotifier(false);
  ValueNotifier<bool> isLastMsgButton = ValueNotifier(false);
  final dashboardController = Get.find<AccountingDashboardController>();
  final accountingController = Get.find<AccountingController>();
  final tController = Get.find<NewTransactionController>();
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;

  @override
  void initState() {
    super.initState();
    getUser();
    _initSpeech();
    _initVideoPlayer();
    _controller.addListener(() {
      isControllerEmpty.value = _controller.text.trim().isEmpty;
    });
    _flutterTts.setStartHandler(() {});
    controller.isAnyMessageAnimating.value = false;
    _flutterTts.setCompletionHandler(() {
      currentlySpeakingMessageId.value = null; // reset when done
    });

    _flutterTts.setCancelHandler(() {
      currentlySpeakingMessageId.value = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadMessages();
      }
      controller.scrollToBottom(controller: _scrollController);
      Future.delayed(const Duration(milliseconds: 100), () {
        controller.scrollToBottom(controller: _scrollController);
      });
    });
  }

  void speakText(
      String text, String messageId, String? currentMessageId) async {
    // If the same message is speaking, stop it and reset
    if (currentMessageId == messageId) {
      await _flutterTts.stop();
      currentlySpeakingMessageId.value = null;
      return;
    }

    // If another message is currently speaking, stop it first
    if (currentMessageId != null) {
      await _flutterTts.stop();
    }

    // Start new message
    currentlySpeakingMessageId.value = messageId;

    // await _flutterTts
    //     .setVoice({"identifier": "com.apple.voice.compact.en-AU.Karen"});
    await _flutterTts.speak(text);

    // Optionally: reset ID when speaking is finished
    _flutterTts.setCompletionHandler(() {
      currentlySpeakingMessageId.value = null;
    });
  }

  void _loadMessages() async {
    await controller.getUserChatSessionsData();
    if (controller.chatSessions.isEmpty) {
      await controller.createChatSession();
      controller.sessionId = controller.chatSessions.last.id ?? "";
    } else {
      await controller.getUserChatData(
          page: controller.offset.value,
          chatSessionId: controller.chatSessions.last.id ?? "");
      controller.sessionId = controller.chatSessions.last.id ?? "";
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.scrollToBottom(controller: _scrollController, animated: false);
      Future.delayed(const Duration(milliseconds: 100), () {
        controller.scrollToBottom(
            controller: _scrollController, animated: false);
      });
    });
  }

  void _initSpeech() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
    _speechEnabled = await _speechToText.initialize();
    if (Platform.isIOS) {
      await _flutterTts.setSharedInstance(true);
      await _flutterTts.setIosAudioCategory(
        IosTextToSpeechAudioCategory.playback,
        [
          IosTextToSpeechAudioCategoryOptions.defaultToSpeaker,
          IosTextToSpeechAudioCategoryOptions.allowBluetooth,
        ],
        IosTextToSpeechAudioMode.defaultMode,
      );
    }
  }

  void _initVideoPlayer() async {
    try {
      debugPrint('🎥 Trying to load fat_money_logo.mp4...');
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

  _startListening() async {
    if (_isRequestingPermission) {
      return;
    }
    try {
      _isRequestingPermission = true;

      // Check microphone permission status
      PermissionStatus microphoneStatus = await Permission.microphone.status;

      if (microphoneStatus.isGranted) {
        // Permission granted, proceed with speech recognition
        if (!_speechEnabled) {
          _speechEnabled = await _speechToText.initialize();
          if (!_speechEnabled) {
            commonWidgets.showCustomToast(
              context,
              message: "Speech recognition is not available on this device.",
              icon: Icon(Icons.mic_off, color: colors.white),
              iconBackgroundColor: colors.blueColor,
              backgroundColor: colors.utilityToastColor,
              duration: const Duration(seconds: 2),
            );
            return;
          }
        }
        // Start listening
        Get.focusScope!.unfocus();
        await _speechToText.listen(onResult: _onSpeechResult);
        setState(() {});
      } else if (microphoneStatus.isPermanentlyDenied ||
          microphoneStatus.isDenied) {
        // Permission permanently denied, show settings dialog
        commonWidgets.showPermissionDialog(context, 'Microphone');
      } else {
        // Request permission
        microphoneStatus = await Permission.microphone.request();

        if (microphoneStatus.isGranted) {
          // Permission granted, initialize and start listening
          if (!_speechEnabled) {
            _speechEnabled = await _speechToText.initialize();
            if (!_speechEnabled) {
              commonWidgets.showCustomToast(
                context,
                message: "Speech recognition is not available on this device.",
                icon: Icon(Icons.mic_off, color: colors.white),
                iconBackgroundColor: colors.blueColor,
                backgroundColor: colors.utilityToastColor,
                duration: const Duration(seconds: 2),
              );
              return;
            }
          }
          Get.focusScope!.unfocus();
          await _speechToText.listen(onResult: _onSpeechResult);
          setState(() {});
        } else {
          commonWidgets.showPermissionDialog(context, 'Microphone');
        }
      }
    } catch (e) {
      debugPrint("Error in _startListening: $e");
    } finally {
      _isRequestingPermission = false;
    }
  }

  stopListening() async {
    await _speechToText.stop();
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    setState(() {
      _lastWords = result.recognizedWords;
      _controller.text = result.recognizedWords;
    });
  }

  Widget _buildMessage(ChatMessage msg, int index,
      {bool isLastMsg = false, bool isSpeaking = false}) {
    final isUser = msg.isUser;
    return Padding(
      padding: EdgeInsets.only(left: 19.w, right: 23.w),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser)
            Container(
              height: 39.0.h,
              width: 39.0.w,
              margin: EdgeInsets.only(right: 12.w),
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(
                    "assets/images/logo_bg.gif",
                  ),
                  filterQuality: FilterQuality.high,
                  fit: BoxFit.cover,
                ),
                shape: BoxShape.circle,
              ),
              child: UnconstrainedBox(
                child: Image.asset(
                  "assets/icons/elephant.png",
                  height: 23.h,
                  width: 23.w,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                controller.isLoading.value
                    ? SkeletonAvatar(
                        style: SkeletonAvatarStyle(
                            borderRadius: BorderRadius.circular(8.r),
                            width: double.maxFinite,
                            height: 100.h),
                      )
                    : Align(
                        alignment: isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          padding: EdgeInsets.only(
                            left: 12.0.w,
                            right: 12.0.w,
                            top: 5.0.h,
                            bottom: 5.0.h,
                          ),
                          constraints: BoxConstraints(maxWidth: 300),
                          decoration: BoxDecoration(
                            border: isUser
                                ? Border.all(
                                    width: 1.0.w,
                                    color: Colors.white.withOpacity(0.20),
                                  )
                                : GradientBoxBorder(
                                    gradient: LinearGradient(
                                      colors: [
                                        colors.chatbotColor,
                                        colors.chatbotGradientColor,
                                        colors.chatbotGradientColor2,
                                        colors.chatbotcolor3,
                                      ],
                                    ),
                                    width: 1.0.w,
                                  ),
                            gradient: isUser
                                ? LinearGradient(
                                    colors: [
                                      colors.ScaffoldGradient1,
                                      colors.appbargradientColor,
                                    ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  )
                                : null,
                            color: isUser ? null : colors.chatbotchatColor,
                            borderRadius: isUser
                                ? BorderRadius.only(
                                    topLeft: Radius.circular(16.7.r),
                                    //topRight:Radius.circular(6.68.r),
                                    bottomRight: Radius.circular(16.7.r),
                                    bottomLeft: Radius.circular(16.7.r),
                                  )
                                : BorderRadius.only(
                                    //topLeft: Radius.circular(6.68.r),
                                    topRight: Radius.circular(16.7.r),
                                    bottomRight: Radius.circular(16.7.r),
                                    bottomLeft: Radius.circular(16.7.r),
                                  ),
                          ),
                          child: (isUser)
                              ? RichText(
                                  // textAlign: TextAlign.end,
                                  text: TextSpan(
                                    children: commonWidgets.parseText(
                                      msg.text,
                                      GoogleFonts.poppins(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 12.0.sp,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                )
                              : !msg.hasAnimated
                                  ? ValueListenableBuilder(
                                      valueListenable:
                                          currentlySpeakingMessageId,
                                      builder: (context,
                                              currentlySpeakingMessageIdValue,
                                              child) =>
                                          TypewriterText(
                                        controller: typewriterController,
                                        rawText: msg.text,
                                        speed: const Duration(milliseconds: 10),
                                        defaultStyle: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w400,
                                          fontSize: 12.0.sp,
                                          color: Colors.white,
                                        ),
                                        onStart: () {},
                                        onCompleted: () {
                                          controller.isAnyMessageAnimating
                                              .value = false;
                                          controller.isAnyMessageAnimating
                                              .refresh();
                                          setState(() {
                                            msg.hasAnimated = true;
                                          });
                                        },
                                      ),
                                    )
                                  : Wrap(
                                      children: [
                                        ...((msg.responseMetadata != null &&
                                                msg.responseMetadata!
                                                    .isNotEmpty)
                                            ? msg.responseMetadata!.map((meta) {
                                                WidgetsBinding.instance
                                                    .addPostFrameCallback((_) {
                                                  if (meta.type == "button" &&
                                                      isLastMsg) {
                                                    isLastMsgButton.value =
                                                        true;
                                                  }
                                                });
                                                return ResponseMetadataWidget(
                                                  metadata: meta,
                                                  onTap: () {
                                                    if (meta.link != null) {
                                                      launchUrl(Uri.parse(
                                                          meta.link ?? ''));
                                                    } else if (meta.deeplink !=
                                                        null) {
                                                      WidgetsBinding.instance
                                                          .addPostFrameCallback(
                                                              (_) {
                                                        DeepLink
                                                            .handleDeepLinkRouting(
                                                                action: meta
                                                                    .deeplink,
                                                                fromScreen:
                                                                    "chat");
                                                      });
                                                    } else {
                                                      if (isLastMsg) {
                                                        if (controller
                                                            .isAnyMessageAnimating
                                                            .value) {
                                                          typewriterController
                                                              .cancel();
                                                          controller
                                                              .isAnyMessageAnimating
                                                              .value = false;
                                                          controller
                                                              .isAnyMessageAnimating
                                                              .refresh();
                                                          return;
                                                        }
                                                        controller.messages
                                                            .add(ChatMessage(
                                                          text: meta.text ?? "",
                                                          isUser: true,
                                                          hasAnimated: true,
                                                          createdAt:
                                                              DateTime.now()
                                                                  .toLocal(),
                                                        ));
                                                        controller.messages
                                                            .refresh();
                                                        controller.sendMessageToServer(
                                                            message:
                                                                meta.text ?? "",
                                                            controller:
                                                                _scrollController,
                                                            accountingController:
                                                                accountingController,
                                                            dashBoardController:
                                                                dashboardController,
                                                            newTransactionController:
                                                                tController);

                                                        controller.scrollToBottom(
                                                            controller:
                                                                _scrollController,
                                                            animated: true);
                                                        isLastMsgButton.value =
                                                            false;
                                                      }
                                                    }
                                                  },
                                                );
                                              }).toList()
                                            : [
                                                SelectableText.rich(
                                                  TextSpan(
                                                    children: [
                                                      TextSpan(
                                                        children: commonWidgets
                                                            .parseText(
                                                          msg.text,
                                                          GoogleFonts.poppins(
                                                            fontWeight:
                                                                FontWeight.w400,
                                                            fontSize: 12.0.sp,
                                                            color: Colors.white,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ), // <-- else part
                                              ]),

                                        // if (msg.responseMetadata != null ||
                                        //     msg.responseMetadata?.length != 0)
                                        //   ...msg.responseMetadata!
                                        //       .map((meta) =>
                                        //           ResponseMetadataWidget(
                                        //               metadata: meta))
                                        //       .toList(),
                                        // if (msg.responseMetadata == null ||
                                        //     msg.responseMetadata?.length == 0)
                                        //   SelectableText.rich(
                                        //     TextSpan(
                                        //       children: [
                                        //         TextSpan(
                                        //           children:
                                        //               commonWidgets.parseText(
                                        //             msg.text,
                                        //             GoogleFonts.poppins(
                                        //               fontWeight:
                                        //                   FontWeight.w400,
                                        //               fontSize: 12.0.sp,
                                        //               color: Colors.white,
                                        //             ),
                                        //           ),
                                        //         ),
                                        //       ],
                                        //     ),
                                        //   ),
                                      ],
                                    ),
                        ),
                      ),
                if (!isUser)
                  Padding(
                    padding: EdgeInsets.only(
                      left: 20.0.w,
                      top: 10.0.h,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                            onTap: () {
                              if (msg.isLiked ?? false) {
                                locator<UserTracing>().trace(
                                    "",
                                    ScreensTracing.chatBotScreen.name,
                                    ScreensTracing.chatBotScreen.action
                                        .chatBotScreenMessageDisLiked,
                                    params: {
                                      "messageId":
                                          controller.messages[index].messageId
                                    });
                                controller.likeMessage(
                                    messageId:
                                        controller.messages[index].messageId ??
                                            "",
                                    like: false,
                                    dislike: false);
                              } else {
                                locator<UserTracing>().trace(
                                    "",
                                    ScreensTracing.chatBotScreen.name,
                                    ScreensTracing.chatBotScreen.action
                                        .chatBotScreenMessageLiked,
                                    params: {
                                      "messageId":
                                          controller.messages[index].messageId
                                    });
                                controller.likeMessage(
                                    messageId:
                                        controller.messages[index].messageId ??
                                            "",
                                    like: true,
                                    dislike: false);
                              }
                            },
                            child: msg.isLiked ?? false
                                ? Icon(
                                    Icons.thumb_up_sharp,
                                    size: 18.h,
                                  )
                                : SvgPicture.asset(
                                    "assets/icons/like-outline.svg",
                                    height: 18.0.h,
                                    width: 18.0.w,
                                  )),
                        SizedBox(width: 8.0.w),
                        GestureDetector(
                            onTap: () {
                              if (msg.isDisliked ?? false) {
                                controller.likeMessage(
                                    messageId:
                                        controller.messages[index].messageId ??
                                            "",
                                    like: false,
                                    dislike: false);
                              } else {
                                controller.likeMessage(
                                    messageId:
                                        controller.messages[index].messageId ??
                                            "",
                                    like: false,
                                    dislike: true);
                              }
                            },
                            child: msg.isDisliked ?? false
                                ? Icon(
                                    Icons.thumb_down_sharp,
                                    size: 18.h,
                                  )
                                : SvgPicture.asset(
                                    "assets/icons/dislike-outline.svg",
                                    height: 18.0.h,
                                    width: 18.0.w,
                                  )),
                        SizedBox(
                          width: 8.0.w,
                        ),
                        GestureDetector(
                            onTap: () {
                              final index = controller.messages.indexWhere(
                                  (m) => m.messageId == msg.messageId);

                              // If message is already copied, un-copy it
                              if ((msg.isCopied ?? false) && index != -1) {
                                locator<UserTracing>().trace(
                                    "",
                                    ScreensTracing.chatBotScreen.name,
                                    ScreensTracing.chatBotScreen.action
                                        .chatBotScreenMessageUnCopied,
                                    params: {
                                      "messageId":
                                          controller.messages[index].messageId
                                    });

                                final unCopiedMessage = ChatMessage(
                                  text: controller.messages[index].text,
                                  isUser: controller.messages[index].isUser,
                                  hasAnimated:
                                      controller.messages[index].hasAnimated,
                                  messageId:
                                      controller.messages[index].messageId,
                                  createdAt:
                                      controller.messages[index].createdAt,
                                  isCopied: false,
                                  responseMetadata: controller
                                      .messages[index].responseMetadata,
                                );

                                controller.messages[index] = unCopiedMessage;
                                controller.messages.refresh();
                                return; // Exit early
                              }

                              locator<UserTracing>().trace(
                                  "",
                                  ScreensTracing.chatBotScreen.name,
                                  ScreensTracing.chatBotScreen.action
                                      .chatBotScreenMessageCopied,
                                  params: {
                                    "messageId":
                                        controller.messages[index].messageId
                                  });

                              // Otherwise, copy the message and un-copy the previous one
                              Clipboard.setData(ClipboardData(text: msg.text));

                              final previousCopiedIndex = controller.messages
                                  .indexWhere((m) => m.isCopied == true);

                              if (previousCopiedIndex != -1 &&
                                  previousCopiedIndex != index) {
                                final prevMsg =
                                    controller.messages[previousCopiedIndex];
                                controller.messages[previousCopiedIndex] =
                                    ChatMessage(
                                  text: prevMsg.text,
                                  isUser: prevMsg.isUser,
                                  hasAnimated: prevMsg.hasAnimated,
                                  messageId: prevMsg.messageId,
                                  createdAt: prevMsg.createdAt,
                                  isCopied: false,
                                  responseMetadata: prevMsg.responseMetadata,
                                );
                              }

                              if (index != -1) {
                                final updatedMessage = ChatMessage(
                                  text: controller.messages[index].text,
                                  isUser: controller.messages[index].isUser,
                                  hasAnimated:
                                      controller.messages[index].hasAnimated,
                                  messageId:
                                      controller.messages[index].messageId,
                                  createdAt:
                                      controller.messages[index].createdAt,
                                  isCopied: true,
                                  responseMetadata: controller
                                      .messages[index].responseMetadata,
                                );

                                controller.messages[index] = updatedMessage;
                                controller.messages.refresh();
                              }
                            },
                            child: (msg.isCopied ?? false)
                                ? SvgPicture.asset(
                                    "assets/icons/copy-fill.svg",
                                    height: 18.0.h,
                                    width: 18.0.w,
                                  )
                                : SvgPicture.asset(
                                    "assets/icons/copy-outline.svg",
                                    height: 18.0.h,
                                    width: 18.0.w,
                                  )),
                        SizedBox(
                          width: 8.0.w,
                        ),
                        ValueListenableBuilder(
                          valueListenable: currentlySpeakingMessageId,
                          builder: (context, currentlySpeakingMessageIdValue,
                                  child) =>
                              GestureDetector(
                            onTap: () async {
                              if (currentlySpeakingMessageIdValue != null) {
                                locator<UserTracing>().trace(
                                    "",
                                    ScreensTracing.chatBotScreen.name,
                                    ScreensTracing.chatBotScreen.action
                                        .chatBotScreenMessageSpeakerStop,
                                    params: {
                                      "messageId":
                                          controller.messages[index].messageId
                                    });

                                await _flutterTts.stop();
                                if (currentlySpeakingMessageIdValue ==
                                    msg.messageId) {
                                  currentlySpeakingMessageId.value = null;
                                  return;
                                }
                                currentlySpeakingMessageId.value = null;
                              }

                              locator<UserTracing>().trace(
                                  "",
                                  ScreensTracing.chatBotScreen.name,
                                  ScreensTracing.chatBotScreen.action
                                      .chatBotScreenMessageSpeakerStart,
                                  params: {
                                    "messageId":
                                        controller.messages[index].messageId
                                  });
                              _debouncer.run(() {
                                speakText(
                                  msg.text,
                                  msg.messageId ?? "",
                                  currentlySpeakingMessageIdValue,
                                );
                              });
                            },
                            child:
                                currentlySpeakingMessageIdValue == msg.messageId
                                    ? SvgPicture.asset(
                                        "assets/icons/speaker.svg",
                                        height: 18.0.h,
                                        width: 18.0.w,
                                      )
                                    : SvgPicture.asset(
                                        "assets/icons/speaker-mute.svg",
                                        height: 18.0.h,
                                        width: 18.0.w,
                                      ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _flutterTts.stop();
    _videoController?.dispose();
    if (Get.isRegistered<ChatBotController>()) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (Get.isRegistered<ChatBotController>()) {
          final c = Get.find<ChatBotController>();
          c.messages.clear();
          c.quickReplies.clear();
          c.showNumericKeyboard.value = false;
          c.isKeyboardDisabled.value = false;
        }
      });
    }
    controller.sessionId = "";
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.scrollToBottom(controller: _scrollController, animated: false);
      Future.delayed(const Duration(milliseconds: 100), () {
        controller.scrollToBottom(
            controller: _scrollController, animated: false);
      });
    });
  }

  @override
  void didPushNext() {
    print("User left this screen");
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  getUser() {
    String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
    dynamic currentUserJson = jsonDecode(currentUserStr);
    currentUser = UserModel.fromJson(currentUserJson);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () {
          locator<UserTracing>().trace(
            "",
            ScreensTracing.chatBotScreen.name,
            ScreensTracing.chatBotScreen.action.chatBotScreenMessageTapOutside,
          );
          FocusScope.of(context).unfocus();
        },
        child: Stack(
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
                      SizedBox(
                        width: 20.0.w,
                      ),
                      GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            locator<UserTracing>().trace(
                                "",
                                ScreensTracing.sideMenuScreen.name,
                                ScreensTracing.sideMenuScreen.action
                                    .sideMenuScreenHamburger);
                            Get.to(() => SideMenuScreen(),
                                transition: Transition.leftToRight);
                          },
                          child: Icon(Icons.menu,
                              color: Colors.white, size: 24.h)),
                      Padding(
                        padding: EdgeInsets.only(left: 12.0.w, right: 12.0.w, bottom: 14.0.h),
                        child: Text(
                          "ElyfinAi",
                          style: TextStyle(
                              fontFamily: 'Qaranta',
                              fontWeight: FontWeight.w400,
                              fontSize: 18.sp,
                              letterSpacing: 0.5,
                              color: colors.white),
                        ),
                      ),
                      Spacer(),
                      currentUser.userType == "TESTER"
                          ? ValueListenableBuilder(
                              valueListenable: isSpeaking,
                              builder: (context, value, child) =>
                                  GestureDetector(
                                      onTap: () async {
                                        locator<UserTracing>().trace(
                                          "",
                                          ScreensTracing.chatBotScreen.name,
                                          ScreensTracing.chatBotScreen.action
                                              .chatBotScreenMessageHeaderSpeakerStart,
                                        );
                                        isSpeaking.value = !value;
                                        if (value) {
                                          locator<UserTracing>().trace(
                                            "",
                                            ScreensTracing.chatBotScreen.name,
                                            ScreensTracing.chatBotScreen.action
                                                .chatBotScreenMessageHeaderSpeakerStop,
                                          );
                                          await _flutterTts.stop();
                                          currentlySpeakingMessageId.value =
                                              null;
                                        }
                                      },
                                      child: !value
                                          ? SvgPicture.asset(
                                              "assets/icons/speaker-mute.svg",
                                              height: 18.0.h,
                                              width: 18.0.w,
                                            )
                                          : SvgPicture.asset(
                                              "assets/icons/speaker.svg",
                                              height: 18.0.h,
                                              width: 18.0.w,
                                            )),
                            )
                          : SizedBox.shrink(),
                      SizedBox(
                        width: 8.0.w,
                      ),
                      Row(
                        children: [
                          InkWell(
                            onTap: () {
                              locator<UserTracing>().trace(
                                  "",
                                  ScreensTracing.chatBotHistoryScreen.name,
                                  ScreensTracing.chatBotHistoryScreen.action
                                      .chatBotHistoryButton);
                              Get.toNamed(Routes.CHAT_HISTORY);
                            },
                            child: SvgPicture.asset(
                              "assets/icons/chat_session.svg",
                              height: 18.0.h,
                              width: 18.0.w,
                            ),
                          ),
                          Obx(
                            () => controller.messages.isEmpty
                                ? Container()
                                : SizedBox(
                                    width: 8.0.w,
                                  ),
                          ),
                          Obx(
                            () => controller.messages.isEmpty
                                ? Container()
                                : InkWell(
                                    onTap: () async {
                                      locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.chatBotScreen.name,
                                        ScreensTracing.chatBotScreen.action
                                            .chatBotScreenNewChatButton,
                                      );
                                      await controller.createChatSession();
                                      // ?.then((id) async =>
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
                          ),
                          // SizedBox(
                          //   width: 8.0.w,
                          // ),

                          // CustomPopupMenu(
                          //   onSelected: (value) async {
                          //     if (value == 'delete') {
                          //       await commonWidgets.showAlert(
                          //         context,
                          //         title: "Delete Chat",
                          //         body:
                          //             "Are you sure, you want to delete this chat?",
                          //         okButtonText: "Delete",
                          //         cancelButtonText: "Cancel",
                          //         okButtonColor: colors.redFont,
                          //         onOKPressed: () async {
                          //           Get.back();
                          //           bool isDeleted =
                          //               await controller.deleteChatSession(
                          //                   chatSessionId:
                          //                       controller.sessionId ?? "");
                          //           if (isDeleted) {
                          //             controller.quickReplies.clear();
                          //             controller.quickReplies.refresh();
                          //             controller.messages.clear();
                          //             controller.messages.refresh();
                          //             controller.focusNode.unfocus();
                          //             await controller.createChatSession();
                          //           }
                          //         },
                          //       );
                          //     } else if (value == 'rename') {
                          //       TextEditingController renameController =
                          //           TextEditingController();
                          //       showModalBottomSheet(
                          //         context: context,
                          //         backgroundColor: colors.transparent,
                          //         isScrollControlled: true,
                          //         shape: RoundedRectangleBorder(
                          //           borderRadius: BorderRadius.vertical(
                          //             top: Radius.circular(16.r),
                          //           ),
                          //         ),
                          //         builder: (context) {
                          //           return Container(
                          //             margin: EdgeInsets.only(
                          //                 bottom: MediaQuery.of(context)
                          //                     .viewInsets
                          //                     .bottom),
                          //             decoration: BoxDecoration(
                          //               gradient: LinearGradient(
                          //                 colors: [
                          //                   colors.ScaffoldGradient1,
                          //                   colors.ScaffoldGradient2,
                          //                 ],
                          //                 begin: Alignment.topCenter,
                          //                 end: Alignment.bottomCenter,
                          //               ),
                          //               borderRadius: BorderRadius.vertical(
                          //                 top: Radius.circular(16.r),
                          //               ),
                          //             ),
                          //             padding: EdgeInsets.symmetric(
                          //               horizontal: 20.w,
                          //               vertical: 25.h,
                          //             ),
                          //             child: Column(
                          //               mainAxisSize: MainAxisSize.min,
                          //               crossAxisAlignment:
                          //                   CrossAxisAlignment.start,
                          //               children: [
                          //                 commonWidgets.textField(
                          //                   labelText: "Enter title",
                          //                   controller: renameController,
                          //                   keyboardType: TextInputType.text,
                          //                   inputFormat: [
                          //                     FilteringTextInputFormatter.allow(
                          //                         RegExp(r'[a-zA-Z\s]')),
                          //                   ],
                          //                 ),
                          //                 SizedBox(height: 20.h),
                          //                 commonWidgets.primaryButton(
                          //                   true,
                          //                   eventName: "Save",
                          //                   onTap: () async {
                          //                     Get.back();
                          //                     await controller
                          //                         .renameChatSession(
                          //                             chatSessionId: controller
                          //                                     .sessionId ??
                          //                                 "",
                          //                             newTitle: renameController
                          //                                 .text);
                          //                   },
                          //                 ),
                          //               ],
                          //             ),
                          //           );
                          //         },
                          //       );
                          //     }
                          //   },
                          //   menuItems: [
                          //     PopupMenuItem(
                          //       value: 'rename',
                          //       child: Text(
                          //         "Rename",
                          //         style: TextStyle(
                          //           fontSize: 14.sp,
                          //           fontWeight: FontWeight.w500,
                          //         ),
                          //       ),
                          //     ),
                          //     PopupMenuItem(
                          //       value: 'delete',
                          //       child: Text(
                          //         "Delete",
                          //         style: TextStyle(
                          //           fontSize: 14.sp,
                          //           fontWeight: FontWeight.w500,
                          //         ),
                          //       ),
                          //     ),
                          //   ],
                          //   child: SvgPicture.asset(
                          //     "assets/images/more_vert.svg",
                          //     height: 18.0.h,
                          //     width: 18.0.w,
                          //   ),
                          // ),
                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                            left: 10.w,
                            right: Get.width * commonSize.paddingWidth * 0.7),
                        child: InkWell(
                          onTap: () {
                            locator<UserTracing>().trace(
                                "",
                                ScreensTracing.profileScreen.name,
                                ScreensTracing.chatBotScreen.action
                                    .chatBotScreenProfileButton);

                            Get.to(
                              () => const UserProfileView(),
                              transition: Transition
                                  .cupertino, // smoother, native iOS-style
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeInOut,
                            );
                            //   ?.then((value) {
                            //   print("VALUE IS $value");
                            //   if (value == true) {
                            // setState(() {
                            // AuthService.getUserDetails();
                            // dashboardController.getSettingsConfig();
                            // });
                            //   }
                            // });
                          },
                          child: commonWidgets.userAvatar(
                            radius: 20.r,
                            currentUser.avatars.isNotEmpty
                                ? currentUser.avatars[0].downloadUrl
                                : null,
                            currentUser.firstName.toString(),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
                Expanded(
                  child: Obx(
                    () => controller.isLoading.value
                        ? Center(
                            child: CircularProgressIndicator(
                                color: colors.mediumBlue),
                          )
                        : controller.messages.isEmpty
                            ? SingleChildScrollView(
                                padding: EdgeInsets.zero,
                                physics: NeverScrollableScrollPhysics(),
                                child: Container(
                                  child: Column(
                                    children: [
                                      // Container(
                                      //   height: 73.h,
                                      //   width: 73.w,
                                      //   margin: EdgeInsets.only(
                                      //       right: 12.w,
                                      //       top: 26.h,
                                      //       bottom: 10.h),
                                      //   decoration: BoxDecoration(
                                      //     image: DecorationImage(
                                      //       image: AssetImage(
                                      //         "assets/images/logo_bg.gif",
                                      //       ),
                                      //       filterQuality: FilterQuality.high,
                                      //       fit: BoxFit.cover,
                                      //     ),
                                      //     shape: BoxShape.circle,
                                      //   ),
                                      //   child: UnconstrainedBox(
                                      //     child: Image.asset(
                                      //       "assets/icons/elephant.png",
                                      //       height: 52.h,
                                      //       width: 52.w,
                                      //       filterQuality: FilterQuality.high,
                                      //     ),
                                      //   ),
                                      // ),
                                      // GradientText(
                                      //   "Hello ${(currentUser.nickName == null || currentUser.nickName!.trim().isEmpty) ? (currentUser.firstName ?? "User") : currentUser.nickName},",
                                      //   colors: [
                                      //     Color(0xff12D4F4),
                                      //     Colors.white
                                      //   ],
                                      //   style: GoogleFonts.poppins(
                                      //       fontSize: 40.0.sp,
                                      //       fontWeight: FontWeight.w400),
                                      // ),
                                      // SizedBox(height: 10.h),
                                      // Text(
                                      //   "What can I help with?",
                                      //   textAlign: TextAlign.center,
                                      //   style: GoogleFonts.poppins(
                                      //       fontWeight: FontWeight.w400,
                                      //       fontSize: 24.sp),
                                      // ),
                                      // SizedBox(height: 10.h),
                                      // Row(
                                      //   mainAxisAlignment:
                                      //       MainAxisAlignment.center,
                                      //   children: [
                                      //     buildOption(
                                      //         text: "Accounting",
                                      //         onTap: () {
                                      //           if (controller
                                      //               .isAnyMessageAnimating
                                      //               .value) {
                                      //             typewriterController.cancel();
                                      //             controller
                                      //                 .isAnyMessageAnimating
                                      //                 .value = false;
                                      //             controller
                                      //                 .isAnyMessageAnimating
                                      //                 .refresh();
                                      //             return;
                                      //           }

                                      //           controller.messages.insert(
                                      //               0,
                                      //               ChatMessage(
                                      //                 text: "Accounting",
                                      //                 isUser: true,
                                      //                 hasAnimated: true,
                                      //                 createdAt: DateTime.now()
                                      //                     .toLocal(),
                                      //               ));
                                      //           controller.messages.refresh();
                                      //           controller.sendMessageToServer(
                                      //               message: "Accounting",
                                      //               controller:
                                      //                   _scrollController,
                                      //               accountingController:
                                      //                   accountingController,
                                      //               dashBoardController:
                                      //                   dashboardController,
                                      //               newTransactionController:
                                      //                   tController);

                                      //           controller.scrollToBottom(
                                      //               controller:
                                      //                   _scrollController,
                                      //               animated: true);
                                      //         }),
                                      //     SizedBox(width: 6.w),
                                      //     currentUser.userType == "TESTER"
                                      //         ? buildOption(
                                      //             text: "Loan",
                                      //             onTap: () {
                                      //               if (controller
                                      //                   .isAnyMessageAnimating
                                      //                   .value) {
                                      //                 typewriterController
                                      //                     .cancel();
                                      //                 controller
                                      //                     .isAnyMessageAnimating
                                      //                     .value = false;
                                      //                 controller
                                      //                     .isAnyMessageAnimating
                                      //                     .refresh();
                                      //                 return;
                                      //               }

                                      //               controller.messages.insert(
                                      //                   0,
                                      //                   ChatMessage(
                                      //                     text: "Loan",
                                      //                     isUser: true,
                                      //                     hasAnimated: true,
                                      //                     createdAt:
                                      //                         DateTime.now()
                                      //                             .toLocal(),
                                      //                   ));
                                      //               controller.messages
                                      //                   .refresh();
                                      //               controller.sendMessageToServer(
                                      //                   message: "Loan",
                                      //                   controller:
                                      //                       _scrollController,
                                      //                   accountingController:
                                      //                       accountingController,
                                      //                   dashBoardController:
                                      //                       dashboardController,
                                      //                   newTransactionController:
                                      //                       tController);

                                      //               controller.scrollToBottom(
                                      //                   controller:
                                      //                       _scrollController,
                                      //                   animated: true);
                                      //             })
                                      //         : Container(),
                                      //     SizedBox(width: 6.w),
                                      //     currentUser.userType == "TESTER"
                                      //         ? buildOption(
                                      //             text: "Trading",
                                      //             onTap: () {
                                      //               if (controller
                                      //                   .isAnyMessageAnimating
                                      //                   .value) {
                                      //                 typewriterController
                                      //                     .cancel();
                                      //                 controller
                                      //                     .isAnyMessageAnimating
                                      //                     .value = false;
                                      //                 controller
                                      //                     .isAnyMessageAnimating
                                      //                     .refresh();
                                      //                 return;
                                      //               }

                                      //               controller.messages.insert(
                                      //                   0,
                                      //                   ChatMessage(
                                      //                     text: "Trading",
                                      //                     isUser: true,
                                      //                     hasAnimated: true,
                                      //                     createdAt:
                                      //                         DateTime.now()
                                      //                             .toLocal(),
                                      //                   ));
                                      //               controller.messages
                                      //                   .refresh();
                                      //               controller.sendMessageToServer(
                                      //                   message: "Trading",
                                      //                   controller:
                                      //                       _scrollController,
                                      //                   accountingController:
                                      //                       accountingController,
                                      //                   dashBoardController:
                                      //                       dashboardController,
                                      //                   newTransactionController:
                                      //                       tController);

                                      //               controller.scrollToBottom(
                                      //                   controller:
                                      //                       _scrollController,
                                      //                   animated: true);
                                      //             })
                                      //         : Container(),
                                      //   ],
                                      // ),
                                      // SizedBox(height: 12.h),
                                      // currentUser.userType == "TESTER"
                                      //     ? Row(
                                      //         mainAxisAlignment:
                                      //             MainAxisAlignment.center,
                                      //         children: [
                                      //           buildOption(
                                      //               text: "Insurance",
                                      //               onTap: () {
                                      //                 if (controller
                                      //                     .isAnyMessageAnimating
                                      //                     .value) {
                                      //                   typewriterController
                                      //                       .cancel();
                                      //                   controller
                                      //                       .isAnyMessageAnimating
                                      //                       .value = false;
                                      //                   controller
                                      //                       .isAnyMessageAnimating
                                      //                       .refresh();
                                      //                   return;
                                      //                 }

                                      //                 controller.messages
                                      //                     .insert(
                                      //                         0,
                                      //                         ChatMessage(
                                      //                           text:
                                      //                               "Insurance",
                                      //                           isUser: true,
                                      //                           hasAnimated:
                                      //                               true,
                                      //                           createdAt: DateTime
                                      //                                   .now()
                                      //                               .toLocal(),
                                      //                         ));
                                      //                 controller.messages
                                      //                     .refresh();
                                      //                 controller.sendMessageToServer(
                                      //                     message: "Insurance",
                                      //                     controller:
                                      //                         _scrollController,
                                      //                     accountingController:
                                      //                         accountingController,
                                      //                     dashBoardController:
                                      //                         dashboardController,
                                      //                     newTransactionController:
                                      //                         tController);

                                      //                 controller.scrollToBottom(
                                      //                     controller:
                                      //                         _scrollController,
                                      //                     animated: true);
                                      //               }),
                                      //         ],
                                      //       )
                                      //     : Container()
                                    ],
                                  ),
                                ),
                              )
                            : Column(
                                children: [
                                  SizedBox(height: 5.h),
                                  Expanded(
                                    child: GroupedListView(
                                      padding: EdgeInsets.zero,
                                      controller: _scrollController,
                                      physics: ClampingScrollPhysics(),
                                      elements: controller.messages,
                                      // reverse: false,
                                      // floatingHeader: true,
                                      // useStickyGroupSeparators: true,
                                      groupComparator: (value1, value2) =>
                                          (DateFormat('yyyy-MM-dd')
                                                  .parse(value1)
                                                  .toLocal())
                                              .compareTo(
                                        DateFormat('yyyy-MM-dd')
                                            .parse(value2)
                                            .toLocal(),
                                      ),

                                      groupHeaderBuilder:
                                          (ChatMessage message) {
                                        DateTime date =
                                            message.createdAt!.toLocal();
                                        String formattedDate;

                                        final now = DateTime.now();
                                        final today = DateTime(
                                            now.year, now.month, now.day);
                                        final messageDate = DateTime(
                                            date.year, date.month, date.day);
                                        final diff = today
                                            .difference(messageDate)
                                            .inDays;

                                        if (diff == 0) {
                                          formattedDate = "Today";
                                        } else if (diff == 1) {
                                          formattedDate = "Yesterday";
                                        } else {
                                          formattedDate =
                                              DateFormat('MMMM d, yyyy')
                                                  .format(date);
                                        }

                                        return Center(
                                          child: Container(
                                            margin: EdgeInsets.symmetric(
                                                vertical: 15.0),
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 12.w,
                                                vertical: 4.h),
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade300,
                                              borderRadius:
                                                  BorderRadius.circular(20.0),
                                            ),
                                            child: Text(
                                              formattedDate,
                                              style: GoogleFonts.poppins(
                                                fontSize: 12.0,
                                                fontWeight: FontWeight.w500,
                                                color: Colors.black,
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                      groupBy: (ChatMessage message) =>
                                          DateFormat('yyyy-MM-dd').format(
                                              message.createdAt!.toLocal()),
                                      indexedItemBuilder:
                                          (context, element, index) {
                                        // if (index == controller.messages.length - 1 &&
                                        //     controller.messages.length <
                                        //         controller.totalCount.value) {
                                        //   controller.offset.value =
                                        //       controller.offset.value + 10;
                                        //   controller.getUserChatData(
                                        //       page: controller.offset
                                        //           .value); // fetch older messages
                                        // }
                                        if (controller.isMessageLoading.value &&
                                            index ==
                                                controller.messages.length -
                                                    1) {
                                          return Container(
                                            margin:
                                                EdgeInsets.only(bottom: 10.w),
                                            child: TypingDots(
                                              style: TextStyle(
                                                  fontSize: 12.sp,
                                                  fontWeight: FontWeight.w400),
                                            ),
                                          );
                                        }
                                        return Padding(
                                          padding:
                                              EdgeInsets.only(bottom: 20.0.h),
                                          child: ValueListenableBuilder(
                                            valueListenable:
                                                currentlySpeakingMessageId,
                                            builder: (context,
                                                    currentlySpeakingMessageIdValue,
                                                    child) =>
                                                ValueListenableBuilder(
                                              valueListenable: isSpeaking,
                                              builder: (context, value, child) {
                                                if (value &&
                                                    index == 0 &&
                                                    controller
                                                        .isAnyMessageAnimating
                                                        .value &&
                                                    currentlySpeakingMessageIdValue !=
                                                        controller
                                                            .messages[index]
                                                            .messageId) {
                                                  speakText(
                                                      controller
                                                          .messages[index].text,
                                                      controller.messages[index]
                                                              .messageId ??
                                                          "",
                                                      currentlySpeakingMessageIdValue);
                                                }
                                                return _buildMessage(
                                                  isLastMsg: index == 0,
                                                  controller.messages[index],
                                                  index,
                                                  isSpeaking: value,
                                                );
                                              },
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                Align(
                    alignment: Alignment.centerRight,
                    child: Obx(() => controller.quickReplies.isEmpty
                        ? Container()
                        : controller.isAnyMessageAnimating.value
                            ? SizedBox.shrink()
                            : QuickChatDropdown(
                                scrollController: _scrollController,
                                controller: typewriterController,
                                onExpandChanged: (isExpanded) {
                                  if (isExpanded) {
                                    WidgetsBinding.instance.addPostFrameCallback((_) {
                                      controller.scrollToBottom(
                                        controller: _scrollController,
                                        animated: true,
                                      );
                                    });
                                    // Also scroll after the AnimatedSize transition completes (300ms)
                                    Future.delayed(const Duration(milliseconds: 350), () {
                                      if (_scrollController.hasClients) {
                                        controller.scrollToBottom(
                                          controller: _scrollController,
                                          animated: true,
                                        );
                                      }
                                    });
                                  }
                                },
                              ))),
                SizedBox(
                  height: 5.h,
                ),
                Container(
                  margin: EdgeInsets.only(
                      left: 10.w,
                      right: 10.w,
                      bottom: MediaQuery.of(context).padding.bottom + 10.h),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13.4.r),
                    color: const Color(0xff0A0A17),
                    border: GradientBoxBorder(
                      gradient: LinearGradient(
                        colors: [
                          colors.chatbotColor,
                          colors.chatbotGradientColor,
                          colors.chatbotGradientColor2,
                          colors.chatbotcolor3,
                        ],
                      ),
                      width: 1.5.w,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min, // Important!
                    // crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: (controller.isKeyboardDisabled.value ||
                                controller.isMessageLoading.value ||
                                controller.isAnyMessageAnimating.value)
                            ? null
                            : () async {
                                FilePickerResult? result =
                                    await FilePicker.platform.pickFiles();

                                if (result != null) {
                                  controller.uploadFile(
                                      file: result.files.single,
                                      controller: _scrollController,
                                      accountingController:
                                          accountingController,
                                      dashBoardController: dashboardController,
                                      newTransactionController: tController);
                                }
                              },
                        icon: Icon(
                          Icons.attachment_outlined,
                          size: 20,
                          color: (controller.isKeyboardDisabled.value ||
                                  controller.isMessageLoading.value ||
                                  controller.isAnyMessageAnimating.value)
                              ? Colors.white.withOpacity(0.4)
                              : Colors.white,
                        ),
                      ),
                      Expanded(
                        child: _speechToText.isListening
                            ? Align(
                                alignment: Alignment.centerLeft,
                                child: Center(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                        left: 14.w,
                                        right: 14.w,
                                        top: 15.h,
                                        bottom: 15.0.h),
                                    child: Image.asset(
                                      "assets/icons/play.gif",
                                      height: 24.h,
                                      width: 200.w,
                                    ),
                                  ),
                                ),
                              )
                            : Padding(
                                padding: EdgeInsets.only(
                                  left: 5.w,
                                  right: 14.w,
                                  top: 5.h,
                                  bottom: 5.h,
                                ),
                                child: ValueListenableBuilder(
                                  valueListenable: isLastMsgButton,
                                  builder: (context, bool isLastMsgButtonValue,
                                          child) =>
                                      Obx(
                                    () => TextFormField(
                                      enabled: !(controller
                                          .isKeyboardDisabled.value),
                                      controller: _controller,
                                      minLines: 1,
                                      maxLines: 5,
                                      cursorColor: Colors.white,
                                      focusNode: controller.focusNode,
                                      keyboardType:
                                          controller.showNumericKeyboard.value
                                              ? TextInputType.number
                                              : TextInputType.multiline,
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14.0.sp,
                                        color: Colors.white,
                                      ),
                                      decoration: InputDecoration(
                                        border: InputBorder.none,
                                        suffixIconConstraints:
                                            BoxConstraints(maxWidth: 50.0.w),
                                        hintText: 'askMeAnythingHint'.tr,
                                        hintStyle: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14.0.sp,
                                          color: Colors.white.withOpacity(0.5),
                                        ),
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(right: 14.w),
                        child: _speechToText.isListening
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () async {
                                      locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.chatBotScreen.name,
                                        ScreensTracing.chatBotScreen.action
                                            .chatBotScreenMicButtonStop,
                                      );
                                      await stopListening();
                                      Future.delayed(
                                          Duration(milliseconds: 500), () {
                                        _controller.clear();
                                      });

                                      setState(() {});
                                    },
                                    child: Container(
                                      height: 30.h,
                                      width: 30.w,
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(child: Icon(Icons.close)),
                                    ),
                                  ),
                                  SizedBox(width: 5.w),
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () async {
                                      locator<UserTracing>().trace(
                                        "",
                                        ScreensTracing.chatBotScreen.name,
                                        ScreensTracing.chatBotScreen.action
                                            .chatBotScreenCheckButton,
                                      );
                                      await stopListening();
                                      setState(() {});
                                    },
                                    child: Container(
                                      height: 30.h,
                                      width: 30.w,
                                      decoration: BoxDecoration(
                                        color: Colors.green,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(child: Icon(Icons.check)),
                                    ),
                                  ),
                                ],
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Obx(
                                    () => Visibility(
                                      visible: !(controller
                                          .isKeyboardDisabled.value),
                                      child: GestureDetector(
                                        onTap: controller.isMessageLoading.value
                                            ? () {}
                                            : () async {
                                                locator<UserTracing>().trace(
                                                  "",
                                                  ScreensTracing
                                                      .chatBotScreen.name,
                                                  ScreensTracing
                                                      .chatBotScreen
                                                      .action
                                                      .chatBotScreenMicButtonStart,
                                                );
                                                await _startListening();
                                              },
                                        // onLongPressEnd: (_) => _stopListening(),
                                        child: SvgPicture.asset(
                                          "assets/images/chat_mic.svg",
                                          height: 30.h,
                                          width: 30.w,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 5.w),
                                  ValueListenableBuilder(
                                    valueListenable: isControllerEmpty,
                                    builder: (context,
                                            bool isControllerEmptyValue,
                                            child) =>
                                        Obx(
                                      () => GestureDetector(
                                        onTap: controller.isMessageLoading.value
                                            ? () {}
                                            : () async {
                                                locator<UserTracing>().trace(
                                                  "",
                                                  ScreensTracing
                                                      .chatBotScreen.name,
                                                  ScreensTracing
                                                      .chatBotScreen
                                                      .action
                                                      .chatBotScreenSendButton,
                                                );
                                                String messageText =
                                                    _controller.text.trim();
                                                if (messageText.isEmpty) return;

                                                if (controller
                                                    .showNumericKeyboard
                                                    .value) {
                                                  final hasAlphabets = RegExp(
                                                          r'[a-zA-Z]')
                                                      .hasMatch(messageText);
                                                  if (hasAlphabets) return;
                                                }
                                                if (controller
                                                    .isAnyMessageAnimating
                                                    .value) {
                                                  typewriterController.cancel();
                                                  controller
                                                      .isAnyMessageAnimating
                                                      .value = false;
                                                  controller
                                                      .isAnyMessageAnimating
                                                      .refresh();
                                                  return;
                                                }
                                                if (isControllerEmptyValue)
                                                  return;
                                                FocusScope.of(context)
                                                    .unfocus();
                                                controller.messages.add(
                                                  ChatMessage(
                                                    text: messageText,
                                                    isUser: true,
                                                    hasAnimated: true,
                                                    createdAt: DateTime.now()
                                                        .toLocal(),
                                                  ),
                                                );
                                                Future.delayed(
                                                    Duration(milliseconds: 100),
                                                    () {
                                                  controller.scrollToBottom(
                                                    controller:
                                                        _scrollController,
                                                    animated: true,
                                                  );
                                                });
                                                controller.messages.refresh();
                                                _controller.text = "";

                                                await controller
                                                    .sendMessageToServer(
                                                  message: messageText,
                                                  controller: _scrollController,
                                                  accountingController:
                                                      accountingController,
                                                  dashBoardController:
                                                      dashboardController,
                                                  newTransactionController:
                                                      tController,
                                                );

                                                Future.delayed(
                                                    Duration(milliseconds: 100),
                                                    () {
                                                  controller.scrollToBottom(
                                                    controller:
                                                        _scrollController,
                                                    animated: true,
                                                  );
                                                });
                                              },
                                        child: Opacity(
                                          opacity: (controller
                                                      .isKeyboardDisabled
                                                      .value ||
                                                  controller
                                                      .isMessageLoading.value)
                                              ? 0.4
                                              : controller.isAnyMessageAnimating
                                                      .value
                                                  ? 1
                                                  : !isControllerEmptyValue
                                                      ? 1
                                                      : 0.4,
                                          child: controller
                                                  .isAnyMessageAnimating.value
                                              ? Icon(
                                                  Icons.stop_circle_rounded,
                                                  color: Color(0xFF2551C2),
                                                  size: 30.h,
                                                )
                                              : SvgPicture.asset(
                                                  "assets/images/chat_send.svg",
                                                  height: 30.h,
                                                  width: 30.w,
                                                ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildOption({required String text, required VoidCallback onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 15.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30.r),
          gradient: LinearGradient(
            colors: [
              Color(0xFF817EE2),
              Color(0xFF2885FF),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style:
              GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 12.sp),
        ),
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  bool hasAnimated;
  final String? messageId;
  final DateTime? createdAt;
  final bool? isCopied;
  final bool? isLiked;
  final bool? isDisliked;
  List<ResponseMetadata>? responseMetadata;

  ChatMessage(
      {required this.text,
      required this.isUser,
      this.hasAnimated = false,
      this.messageId,
      this.createdAt,
      this.isCopied,
      this.isLiked,
      this.isDisliked,
      this.responseMetadata});

  // Convert Message to JSON
  ChatMessage copyWith({
    String? text,
    bool? isUser,
    bool? hasAnimated,
    String? messageId,
    DateTime? createdAt,
    bool? isCopied,
    bool? isLiked,
    bool? isDisliked,
    List<ResponseMetadata>? responseMetadata,
  }) =>
      ChatMessage(
        text: text ?? this.text,
        isUser: isUser ?? this.isUser,
        hasAnimated: hasAnimated ?? this.hasAnimated,
        messageId: messageId ?? this.messageId,
        createdAt: createdAt ?? this.createdAt,
        isCopied: isCopied ?? this.isCopied,
        isLiked: isLiked ?? this.isLiked,
        isDisliked: isDisliked ?? this.isDisliked,
        responseMetadata: responseMetadata ?? this.responseMetadata,
      );
}

class TypingDots extends StatefulWidget {
  final TextStyle? style;

  const TypingDots({super.key, this.style});

  @override
  State<TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<TypingDots> {
  int _dotCount = 0;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      setState(() {
        _dotCount = (_dotCount + 1) % 4; // cycles 0 to 3
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dots = '.' * _dotCount;
    return Padding(
      padding: EdgeInsets.only(left: 19.w, right: 23.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            height: 39.0.h,
            width: 39.0.w,
            margin: EdgeInsets.only(right: 12.w),
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(
                  "assets/images/logo_bg.gif",
                ),
                filterQuality: FilterQuality.high,
                fit: BoxFit.cover,
              ),
              shape: BoxShape.circle,
            ),
            child: UnconstrainedBox(
              child: Image.asset(
                "assets/icons/elephant.png",
                height: 25.h,
                width: 25.w,
                filterQuality: FilterQuality.high,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: EdgeInsets.all(12),
                    constraints: BoxConstraints(maxWidth: 300),
                    decoration: BoxDecoration(
                      border: Border.all(
                        width: 1.0.w,
                        color: Colors.white.withOpacity(0.20),
                      ),
                      color: Color(0xff112135),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(6.68.r),
                        topRight: Radius.circular(16.7.r),
                        bottomRight: Radius.circular(16.7.r),
                        bottomLeft: Radius.circular(16.7.r),
                      ),
                    ),
                    child: Text('$dots', style: widget.style),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ResponseMetadataWidget extends StatelessWidget {
  final ResponseMetadata metadata;
  final void Function()? onTap;

  const ResponseMetadataWidget({Key? key, required this.metadata, this.onTap})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    switch (metadata.type) {
      case 'text':
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: SelectableText.rich(
            TextSpan(
              children: [
                TextSpan(
                  children: commonWidgets.parseText(
                    metadata.text ?? "",
                    GoogleFonts.poppins(
                      fontWeight: FontWeight.w400,
                      fontSize: 12.0.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      case 'webview':
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: Hero(
              tag: metadata.url ?? '', // must be unique for each image
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  locator<UserTracing>().trace(
                    "",
                    "full_webview_screen",
                    "web_view_content_tapped",
                  );
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      transitionDuration: const Duration(milliseconds: 400),
                      reverseTransitionDuration:
                          const Duration(milliseconds: 300),
                      pageBuilder: (context, animation, secondaryAnimation) =>
                          FadeTransition(
                        opacity: animation,
                        child: FullScreenWebView(
                          url: metadata.url ?? '',
                        ),
                      ),
                    ),
                  );
                },
                child: WebFitHeightBox(
                  url: metadata.url ?? '',
                  height: 200.h,
                  width: 250.w,
                ),
              ),
            ),
          ),
        );

      case 'image':
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: CachedNetworkImage(imageUrl: metadata.url ?? ''),
        );
      // case 'button':
      // return GestureDetector(
      //   behavior: HitTestBehavior.opaque,
      //   onTap: onTap,
      //   child: Container(
      //     margin: EdgeInsets.only(right: 8.w, bottom: 8.h),
      //     padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 10.w),
      //     decoration: BoxDecoration(
      //       borderRadius: BorderRadius.circular(30.r),
      //       color: Color(0xFF20273D),
      //       border: Border.all(
      //         color: Color(0xFF2885FF).withOpacity(0.35),
      //       ),
      //     ),
      //     child: Text(
      //       (metadata.text ?? "").capitalize ?? "",
      //     ),
      //   ),
      // );
      default:
        return const SizedBox.shrink(); // Fallback widget
    }
  }
}

class WebFitHeightBox extends StatefulWidget {
  final String url;
  final double height;
  final double width;

  const WebFitHeightBox(
      {required this.url,
      required this.height,
      super.key,
      required this.width});

  @override
  State<WebFitHeightBox> createState() => _WebFitHeightBoxState();
}

class _WebFitHeightBoxState extends State<WebFitHeightBox> {
  InAppWebViewController? webViewController;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      width: widget.width,
      child: IgnorePointer(
        child: InAppWebView(
          initialUrlRequest: URLRequest(url: WebUri(widget.url)),
          initialSettings: InAppWebViewSettings(
            verticalScrollBarEnabled: false,
            horizontalScrollBarEnabled: false,
            supportZoom: false,
            javaScriptEnabled: true,
          ),
          onWebViewCreated: (controller) {
            webViewController = controller;
          },
          onLoadStop: (controller, url) async {
            await Future.delayed(const Duration(milliseconds: 300));

            await controller.evaluateJavascript(source: """
        (function() {
          var body = document.body,
              html = document.documentElement;
          var pageWidth = Math.max(body.scrollWidth, html.scrollWidth);
          var pageHeight = Math.max(body.scrollHeight, html.scrollHeight);
          var containerWidth = ${widget.width};
          var containerHeight = ${widget.height};
          
          var scaleX = containerWidth / pageWidth;
          var scaleY = containerHeight / pageHeight;
          var scale = Math.min(scaleX, scaleY);
      
          document.body.style.transform = "scale(" + scale + ")";
          document.body.style.transformOrigin = "top left";
          document.body.style.margin = "0";
          document.body.style.padding = "0";
        })();
      """);
          },
        ),
      ),
    );
  }
}

class FullScreenWebView extends StatelessWidget {
  final String url;

  const FullScreenWebView({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          alignment: Alignment.center,
          children: [
            Center(
              child: Hero(
                tag: url,
                child: InteractiveViewer(
                  clipBehavior: Clip.none,
                  child: WebFitHeightBox(
                    url: url,
                    height: 250.h,
                    width: context.width,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 40.h,
              right: 16.w,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
