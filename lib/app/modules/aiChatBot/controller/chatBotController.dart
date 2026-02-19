import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' as g;
import 'package:get/get_navigation/get_navigation.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:nb_utils/nb_utils.dart';

import '../../../../di/di.dart';
import '../../../core/network/api_service.dart';
import '../../../core/network/app_url.dart';
import '../../../data/models/chat_model/chatBot_message_model.dart';
import '../../../data/models/chat_model/chat_bot_model.dart';
import '../../../data/models/chat_model/chat_sessions_model.dart';
import '../../../data/models/users/user_model.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../accounting/controllers/accounting_controller.dart';
import '../../accounting/controllers/accounting_dash_board_controller.dart';
import '../../accounting/controllers/new_transaction_controller.dart';
import '../../new_acc_dashboard/controller/acc_bottom_bar_controller.dart';
import '../view/chatBotView.dart';

class ChatBotController extends GetxController {
  AccBottomBarController accBottomBarController =
      g.Get.find<AccBottomBarController>();
  ChatBotResponseModel? responseModel;
  RxList<ChatMessage> messages = <ChatMessage>[].obs;
  RxList<ChatSessions> chatSessions = <ChatSessions>[].obs;
  RxBool isLoading = false.obs;
  RxBool isMessageSpeaking = false.obs;
  RxBool isMessageLoading = false.obs;
  RxString latestReply = ''.obs;
  RxBool isTyping = false.obs;
  RxInt offset = 0.obs;
  RxBool isAnyMessageAnimating = false.obs;
  String? sessionId;
  RxList<ResponseMetadata> quickReplies = <ResponseMetadata>[].obs;
  RxBool showNumericKeyboard = false.obs;
  RxBool isKeyboardDisabled = false.obs;
  FocusNode focusNode = FocusNode();

  // Chat session pagination
  RxInt visibleSessionCount = 5.obs;
  final int sessionIncrement = 5;

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  Future<String>? createChatSession({bool isChatHistoryScreen = false}) async {
    isLoading.value = true;
    final Dio _dio = Dio();
    try {
      var tenantId = box.read(PrefsKey.tenantId);
      debugPrint("Fetching chats for tenant: $tenantId");

      final Response response = await _dio.post(
        "${AppUrl.aiBaseUrl}/tenant/$tenantId/chat-sessions",
        options: Options(headers: ApiService.buildHeader()),
      );

      debugPrint("Chat Data Response: ${response.data}");

      if (response.statusCode == 200) {
        messages.clear();
        quickReplies.clear();
        final ChatSessions messageModel = ChatSessions.fromJson(response.data);
        chatSessions.add(messageModel);
        chatSessions.refresh();
        isLoading.value = false;
        sessionId = messageModel.id;
        final metadata = response.data["responseMetadata"];
        List<dynamic> rawList = [];
        List<ResponseMetadata> responseMetadata = [];
        if (isChatHistoryScreen) {
          locator<UserTracing>().trace(ScreensTracing.backButton,
              ScreensTracing.backButton, ScreensTracing.backButton);
          g.Get.back();
        }
        if (metadata is List && metadata.isNotEmpty) {
          print("Metadata has ${metadata.length} items");
          // Optionally cast it if needed:
          rawList = metadata;
          print("rawList has ${rawList.length} items");
          // or List<ResponseMetadata> parsedList = rawList.map(...).toList();
        } else {
          print("Metadata is empty or not a list");
        }
        quickReplies.clear();

        if (rawList.isNotEmpty) {
          for (var e in rawList) {
            ResponseMetadata rm = ResponseMetadata.fromJson(e);
            responseMetadata.add(rm);
            print("datatata====>${rm.type}");
            if (rm.type == "quick_suggestions") {
              quickReplies.add(rm);
            }
          }
          quickReplies.refresh();
        }
        await getUserChatData(
            page: offset.value, chatSessionId: messageModel.id ?? "");
        return messageModel.id ?? "";
      } else {
        isLoading.value = false;
        return "";
      }
    } catch (e) {
      isLoading.value = false;

      if (e is DioException) {
        final responseData = e.response?.data;

        // Check type before accessing
        String apiMessage = "Something went wrong";

        if (responseData is Map && responseData.containsKey('data')) {
          apiMessage = responseData['data'].toString();
        } else if (responseData is String) {
          apiMessage = responseData;
        }

        log("API Error: $apiMessage");
        commonWidgets.showCustomToast(
          g.Get.context!,
          message: apiMessage,
          icon: Icon(Icons.check_circle, color: colors.errorOrangeColor),
          iconBackgroundColor: colors.orangeoffColor,
          backgroundColor: colors.orangeoffColor,
          duration: const Duration(seconds: 4),
        );
        // g.Get.snackbar(
        //   "Error",
        //   apiMessage,
        //   backgroundColor: Colors.orange,
        //   colorText: Colors.white,
        //   snackPosition: SnackPosition.BOTTOM,
        //   duration: Duration(seconds: 3),
        // );
      } else {
        log("Error: $e");
      }
      // customLoader.showError(error: e.toString());
      debugPrint("Error in getUserChatData: $e");
      rethrow;
    }
  }

  Future<bool> deleteChatSession({required String chatSessionId}) async {
    isLoading.value = true;
    final Dio _dio = Dio();
    try {
      var tenantId = box.read(PrefsKey.tenantId);
      debugPrint("Fetching chats for tenant: $tenantId");

      final Response response = await _dio.delete(
        "${AppUrl.aiBaseUrl}/tenant/$tenantId/chat-sessions/$chatSessionId",
        options: Options(headers: ApiService.buildHeader()),
      );

      debugPrint("Chat Data Response: ${response.data}");

      if (response.statusCode == 200) {
        chatSessions.removeWhere((e) => e.id == chatSessionId);
        chatSessions.refresh();
        isLoading.value = false;
        showNumericKeyboard.value = false;
        isKeyboardDisabled.value = false;
        showNumericKeyboard.refresh();
        isKeyboardDisabled.refresh();
        return true;
      } else {
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      isLoading.value = false;
      debugPrint("Error in getUserChatData: $e");
      rethrow;
    }
  }

  getUserChatData({required int page, required String chatSessionId}) async {
    isLoading.value = true;
    final Dio _dio = Dio();
    try {
      var tenantId = box.read(PrefsKey.tenantId);
      debugPrint("Fetching chats for tenant: $tenantId");

      final Response response = await _dio.get(
        "${AppUrl.aiBaseUrl}/tenant/$tenantId/chat-sessions/$chatSessionId",
        options: Options(headers: ApiService.buildHeader()),
      );

      debugPrint("Chat Data Response: ${response.data}");

      if (response.statusCode == 200) {
        List<MessageData> newRows = [];
        for (var msg in response.data) {
          newRows.add(MessageData.fromJson(msg));
        }

        if (newRows.isEmpty) {
          messages.refresh();
          update();
          isLoading.value = false;
          return;
        }

        // 1. Sort rows by createdAt ascending to preserve conversation flow
        newRows.sort((a, b) => a.createdAt!.compareTo(b.createdAt!));

        final List<ChatMessage> newMessages = [];

        // ✅ Maintain a set of existing messageIds to avoid duplicates
        final Set<String> existingIds =
            messages.map((msg) => msg.messageId ?? "").toSet();

        for (var msg in newRows) {
          final createdAt = msg.createdAt?.toLocal();
          final id = msg.id;

          final requestText = msg.data?.request?.command ?? '';
          final responseText = msg.data?.response ?? '';
          final isLiked = msg.feedback?.type == "like";
          final isDisliked = msg.feedback?.type == "dislike";
          if (requestText.isNotEmpty) {
            final userMessageId = "${id}_user";
            if (!existingIds.contains(userMessageId)) {
              newMessages.add(ChatMessage(
                  text: requestText,
                  isUser: true,
                  messageId: userMessageId,
                  hasAnimated: true,
                  createdAt: createdAt,
                  isCopied: false,
                  isLiked: isLiked,
                  isDisliked: isDisliked,
                  responseMetadata:
                      msg.data?.responseMetadata?.toList() ?? null));
              existingIds.add(userMessageId); // Add to existing set
            }
          }
          // Then the bot response
          final botMessageId = "$id";
          if (!existingIds.contains(botMessageId)) {
            newMessages.add(ChatMessage(
                text: responseText,
                isUser: false,
                messageId: botMessageId,
                hasAnimated: true,
                createdAt: createdAt,
                isCopied: false,
                isLiked: isLiked,
                isDisliked: isDisliked,
                responseMetadata:
                    msg.data?.responseMetadata?.toList() ?? null));
            existingIds.add(botMessageId); // Add to existing set
          } // Insert user message first
        }

        // ✅ Insert at beginning since these are older messages
        messages.addAll(newMessages);
        quickReplies.clear();
        showNumericKeyboard.value = false;
        isKeyboardDisabled.value = false;
        if (newMessages.isNotEmpty) {
          for (ResponseMetadata e in newMessages.last.responseMetadata ?? []) {
            print("datatata====>${e.type}");
            if (e.type == "quick_suggestions") {
              quickReplies.add(e);
            } else if (e.type == "keyboard") {
              focusNode.unfocus();
              showNumericKeyboard.value = e.text == "numeric";
              isKeyboardDisabled.value = e.text == "disabled";
              print(e.text == "disabled");
            }
          }
          // if (newMessages.first.responseMetadata?.length == 1 &&
          //     newMessages.first.responseMetadata?.first.type == "text") {
          // quickReplies.add(ResponseMetadata(type: "text", text: "Okay"));
          // }
          showNumericKeyboard.refresh();
          isKeyboardDisabled.refresh();
          quickReplies.refresh();
        }
        // // Remove duplicates
        // messages
        //     .removeWhere((msg) => existingIds.contains(msg.messageId ?? ""));

        // Sort by createdAt
        // messages.sort((a, b) => b.createdAt!.compareTo(a.createdAt!));

        messages.refresh();
        update();
        isLoading.value = false;
      }

      update();
    } catch (e) {
      isLoading.value = false;
      debugPrint("Error in getUserChatData: $e");
      rethrow;
    }
  }

  getUserChatSessionsData() async {
    isLoading.value = true;
    final Dio _dio = Dio();
    try {
      var tenantId = box.read(PrefsKey.tenantId);
      debugPrint("Fetching chats for tenant: $tenantId");

      final Response response = await _dio.get(
        "${AppUrl.aiBaseUrl}/tenant/$tenantId/chat-sessions",
        options: Options(headers: ApiService.buildHeader()),
      );

      debugPrint("Chat Data Response: ${response.data}");

      if (response.statusCode == 200) {
        final ChatSessionsListModel messageModel =
            ChatSessionsListModel.fromJson(response.data);

        chatSessions.value = messageModel.rows ?? [];
        chatSessions.refresh();
        isLoading.value = false;
      }
    } catch (e) {
      isLoading.value = false;
      debugPrint("Error in getUserChatData: $e");
      rethrow;
    }
  }

  void scrollToBottom(
      {required ScrollController controller,
      bool animated = true,
      int retryCount = 0}) {
    if (!controller.hasClients) {
      // Retry later if scroll controller isn't attached yet
      // But limit retries to prevent infinite loop
      if (retryCount < 5) {
        Future.delayed(const Duration(milliseconds: 100), () {
          scrollToBottom(
              animated: animated,
              controller: controller,
              retryCount: retryCount + 1);
        });
      } else {
        debugPrint(
            "ScrollController still not attached after 5 retries, skipping scroll");
      }
      return;
    }

    if (controller.positions.isEmpty) {
      debugPrint("No positions attached to controller yet");
      return;
    }

    final position = controller.position.maxScrollExtent;

    if (animated) {
      controller.animateTo(
        position,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    } else {
      controller.jumpTo(position);
    }
  }

  sendMessageToServer(
      {required String message,
      required ScrollController controller,
      String? chatSessionId,
      required AccountingController accountingController,
      required AccountingDashboardController dashBoardController,
      required NewTransactionController newTransactionController,
      String displayText = ""}) async {
    try {
      // isLoading.value = true;
      isMessageLoading.value = true;
      accBottomBarController.isChatBotMessaegsendLoading.value = true;
      messages.add(
        // 0,
        ChatMessage(
            text: "",
            isUser: false,
            hasAnimated: false,
            messageId: "",
            createdAt:
                DateTime.now().subtract(const Duration(milliseconds: 100)),
            isCopied: false,
            responseMetadata: null),
      );
      messages.refresh();
      var tenantId = box.read(PrefsKey.tenantId);
      String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
      dynamic currentUserJson = jsonDecode(currentUserStr);
      var currentUser = UserModel.fromJson(currentUserJson);
      final Dio _dio = Dio();
      quickReplies.clear();
      log("0-=0=-0-=0=-0=-0=-0=-0=-0=-0=-0=-0=-0=-0-=0=-0=-0=- ${jsonEncode({
            "data": {
              "model": "gpt-4",
              "type": "suggestions_proposal",
              "source": "wapas",
              "tone": "",
              "goal": "",
              "persona": currentUser.id, // <<-- User ID
              "language": "",
              "onBehalfOf": "user",
              "command": message,
              "chatSessionId": sessionId,
            }
          })}");
      final Response response = await _dio.post(
          "${AppUrl.aiBaseUrl}/v2/tenant/$tenantId/agent/generate",
          data: jsonEncode({
            "data": {
              "model": "gpt-4",
              "type": "suggestions_proposal",
              "source": "wapas",
              "tone": "",
              "goal": "",
              "persona": currentUser.id, // <<-- User ID
              "language": "",
              "onBehalfOf": "user",
              "command": message,
              "chatSessionId": sessionId,
              if (displayText.isNotEmpty) "toBeTranslated": false,
              if (message == "YES, add transactions" ||
                  message == "DELETE extra transactions" ||
                  message == "YES, add bank & transactions")
                "isFileConfirmation": true,
            }
          }),
          options: Options(headers: ApiService.buildHeader()));

      log("response kyaaa aayayayay===>");
      log(response.data["generation"]["data"]["responseMetadata"].toString());

      if (response.statusCode == 200) {
        final metadata =
            response.data["generation"]["data"]["responseMetadata"];
        List<dynamic> rawList = [];
        List<ResponseMetadata> responseMetadata = [];

        if (metadata is List && metadata.isNotEmpty) {
          print("Metadata has ${metadata.length} items");
          // Optionally cast it if needed:
          rawList = metadata;
          print("rawList has ${rawList.length} items");
          // or List<ResponseMetadata> parsedList = rawList.map(...).toList();
        } else {
          print("Metadata is empty or not a list");
        }

        quickReplies.clear();
        showNumericKeyboard.value = false;
        isKeyboardDisabled.value = false;
        if (rawList.isNotEmpty) {
          for (var e in rawList) {
            ResponseMetadata rm = ResponseMetadata.fromJson(e);
            responseMetadata.add(rm);
            print("datatata====>${rm.type}");
            if (rm.type == "quick_suggestions") {
              quickReplies.add(rm);
            } else if (rm.type == "keyboard") {
              focusNode.unfocus();
              showNumericKeyboard.value = rm.text == "numeric";
              isKeyboardDisabled.value = rm.text == "disabled";
            }
          }
          // if (responseMetadata.length == 1 &&
          //     responseMetadata.first.type == "text") {
          // quickReplies.add(ResponseMetadata(type: "text", text: "Okay"));
          // }
          quickReplies.refresh();
          showNumericKeyboard.refresh();
          isKeyboardDisabled.refresh();
          print("ResponseMetadata has ${responseMetadata.length} items");
          log(responseMetadata.toString());
        }

        // isLoading.value = false;
        isMessageLoading.value = false;
        isAnyMessageAnimating.value = true;
        isAnyMessageAnimating.refresh();
        latestReply.value = response.data["reply"];
        isTyping.value = true;
        if (messages.isNotEmpty) {
          messages.removeLast();
        }
        messages.add(
          ChatMessage(
              text: response.data["reply"],
              isUser: false,
              hasAnimated: false,
              messageId: response.data["generation"]["_id"],
              createdAt:
                  DateTime.parse(response.data["generation"]["createdAt"])
                      .toLocal(),
              isCopied: false,
              responseMetadata: responseMetadata),
        );
        messages.refresh();

        if (response.data["refresh"] != null) {
          if (response.data["refresh"] == "accounting_accounts") {
            List<DateTime> dates =
                await accountingController.getSelectedGroupWiseDate();
            await accountingController.getCategories();
            await dashBoardController.getWalletReport(
                dates, accountingController.selectedGroup.value,
                accountingController: accountingController, force: true);
            await dashBoardController.getExpenseAndIncomeCategoryWise(
                force: true, accountingController: accountingController);
            await dashBoardController.getParentWiseSubcategory(
              accountingController: accountingController,
              force: true,
            );
          } else if (response.data["refresh"] == "accounting_budgets") {
            List<DateTime> dates =
                await accountingController.getSelectedGroupWiseDate();
            await dashBoardController.getWalletReport(
                dates, accountingController.selectedGroup.value,
                accountingController: accountingController, force: true);
            await accountingController.getBudget(
                force: true,
                dates: dates,
                isIncludedPrevious: true,
                selectedGroup: accountingController.selectedGroup.value,
                controller: dashBoardController);
          } else {
            List<DateTime> dates =
                await accountingController.getSelectedGroupWiseDate();
            await newTransactionController.getTransactionReport(dates,
                accountingController: accountingController, force: true);
            await newTransactionController.getIncomeTransactionReport(dates,
                accountingController: accountingController, force: true);

            await newTransactionController.getExpenseTransactionReport(dates,
                accountingController: accountingController, force: true);
            await newTransactionController.getSuspenseTransactionReport(dates,
                accountingController: accountingController, force: true);
            await dashBoardController.getWalletReport(
                dates, accountingController.selectedGroup.value,
                accountingController: accountingController, force: true);
          }
        }
        scrollToBottom(controller: controller);
        accBottomBarController.isChatBotMessaegsendLoading.value = false;

        update();
      } else {
        // isLoading.value = false;
        isMessageLoading.value = false;
        isAnyMessageAnimating.value = false;
        isAnyMessageAnimating.refresh();
        accBottomBarController.isChatBotMessaegsendLoading.value = false;
        if (response.statusCode == 500) {
          Fluttertoast.showToast(
            msg:
                "Cannot Reach to our servers right now. Please try again later",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
          );
        }
      }
    } catch (e) {
      isMessageLoading.value = false;
      isAnyMessageAnimating.value = false;
      accBottomBarController.isChatBotMessaegsendLoading.value = false;
      isAnyMessageAnimating.refresh();
      Fluttertoast.showToast(
        msg: "Cannot Reach to our servers right now. Please try again later",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      log("Error in sending the message=====>$e");
    }
  }

  Future<void> uploadFile({
    required PlatformFile file,
    required ScrollController controller,
    required AccountingController accountingController,
    required AccountingDashboardController dashBoardController,
    required NewTransactionController newTransactionController,
  }) async {
    try {
      // ------------------ LOADING FLAGS ------------------
      isMessageLoading.value = true;
      accBottomBarController.isChatBotMessaegsendLoading.value = true;

      // ------------------ FILE VALIDATION ------------------
      if (file.path == null) {
        Fluttertoast.showToast(
          msg: "Invalid file selected",
          toastLength: Toast.LENGTH_SHORT,
        );
        return;
      }

      final String filePath = file.path!;
      final String fileName = file.name;

      final File fileObj = File(filePath);
      if (!fileObj.existsSync()) {
        Fluttertoast.showToast(
          msg: "File not found",
          toastLength: Toast.LENGTH_SHORT,
        );
        return;
      }

      // ------------------ ADD USER MESSAGE ------------------
      messages.add(
        ChatMessage(
          text: "Uploaded file: $fileName",
          isUser: true,
          hasAnimated: true,
          messageId: "temp_user_${DateTime.now().millisecondsSinceEpoch}",
          createdAt: DateTime.now(),
          isCopied: false,
          responseMetadata: null,
        ),
      );

      // ------------------ ADD BOT PLACEHOLDER ------------------
      messages.add(
        ChatMessage(
          text: "",
          isUser: false,
          hasAnimated: false,
          messageId: "",
          createdAt: DateTime.now(),
          isCopied: false,
          responseMetadata: null,
        ),
      );

      messages.refresh();
      scrollToBottom(controller: controller);

      // ------------------ TENANT VALIDATION ------------------
      final tenantId = box.read(PrefsKey.tenantId);
      if (tenantId == null || tenantId.toString().isEmpty) {
        throw Exception("TenantId missing");
      }

      // ------------------ FORM DATA ------------------
      final FormData formData = FormData.fromMap({
        'chatSessionId': sessionId ?? "",
        'file': await MultipartFile.fromFile(
          filePath,
          filename: fileName,
        ),
      });

      // ------------------ API CALL ------------------
      final Response response = await ApiService.post(
        "/v2/tenant/$tenantId/agent/generate",
        data: formData,
        isAiRequest: true,
        isFormData: true,
      );

      // ------------------ SUCCESS ------------------
      if (response.statusCode == 200) {
        final generation = response.data?["generation"];
        final data = generation?["data"];
        final metadataRaw = data?["responseMetadata"];

        List<ResponseMetadata> responseMetadata = [];
        quickReplies.clear();
        showNumericKeyboard.value = false;
        isKeyboardDisabled.value = false;

        if (metadataRaw is List) {
          for (final e in metadataRaw) {
            final rm = ResponseMetadata.fromJson(e);
            responseMetadata.add(rm);

            if (rm.type == "quick_suggestions") {
              quickReplies.add(rm);
            } else if (rm.type == "keyboard") {
              focusNode.unfocus();
              showNumericKeyboard.value = rm.text == "numeric";
              isKeyboardDisabled.value = rm.text == "disabled";
            }
          }
        }

        quickReplies.refresh();
        showNumericKeyboard.refresh();
        isKeyboardDisabled.refresh();

        // ------------------ REMOVE PLACEHOLDER ------------------
        if (messages.isNotEmpty &&
            messages.last.text.isEmpty &&
            !messages.last.isUser) {
          messages.removeLast();
        }

        // ------------------ BOT MESSAGE ------------------
        final createdAtRaw = generation?["createdAt"];
        final DateTime createdAt =
            DateTime.tryParse(createdAtRaw ?? "")?.toLocal() ?? DateTime.now();

        messages.add(
          ChatMessage(
            text: response.data["reply"] ?? "",
            isUser: false,
            hasAnimated: false,
            messageId: generation?["_id"] ?? "",
            createdAt: createdAt,
            isCopied: false,
            responseMetadata: responseMetadata,
          ),
        );

        messages.refresh();
        scrollToBottom(controller: controller);

        isTyping.value = true;
        isAnyMessageAnimating.value = true;
        isAnyMessageAnimating.refresh();
      }
      // ------------------ FAILURE ------------------
      else {
        Fluttertoast.showToast(
          msg: "Server error. Please try again later",
          toastLength: Toast.LENGTH_SHORT,
        );

        if (messages.isNotEmpty &&
            messages.last.text.isEmpty &&
            !messages.last.isUser) {
          messages.removeLast();
          messages.refresh();
        }
      }
    }
    // ------------------ CATCH ------------------
    catch (e, stack) {
      log("UPLOAD FILE ERROR $e, $stack");

      Fluttertoast.showToast(
        msg: "Cannot reach servers. Please try again later",
        toastLength: Toast.LENGTH_SHORT,
      );

      if (messages.isNotEmpty &&
          messages.last.text.isEmpty &&
          !messages.last.isUser) {
        messages.removeLast();
        messages.refresh();
      }
    }
    // ------------------ FINALLY ------------------
    finally {
      isMessageLoading.value = false;
      isAnyMessageAnimating.value = false;
      accBottomBarController.isChatBotMessaegsendLoading.value = false;
      isAnyMessageAnimating.refresh();
    }
  }

  likeMessage(
      {bool like = false,
      bool dislike = false,
      required String messageId}) async {
    try {
      var tenantId = box.read(PrefsKey.tenantId);
      final Dio _dio = Dio();
      final Response response = await _dio.put(
          "${AppUrl.aiBaseUrl}/tenant/$tenantId/agent/$messageId/feedback",
          data: jsonEncode({
            "data": {
              if (!like && !dislike)
                "feedback": null
              else
                "feedback": {
                  "type": like
                      ? "like"
                      : dislike
                          ? "dislike"
                          : null,
                }
            }
          }),
          options: Options(headers: ApiService.buildHeader()));

      if (response.statusCode == 200) {
        final index =
            messages.indexWhere((m) => m.messageId == response.data["_id"]);

        if (index != -1) {
          final likedMessage = ChatMessage(
              text: messages[index].text,
              isUser: messages[index].isUser,
              hasAnimated: messages[index].hasAnimated,
              messageId: messages[index].messageId,
              createdAt: messages[index].createdAt?.toLocal(),
              isCopied: false,
              isLiked: like,
              isDisliked: dislike,
              responseMetadata: messages[index].responseMetadata);

          messages[index] = likedMessage;
          messages.refresh();
          return;
        }
      }
    } catch (e) {
      log("Error in liking  the message=====>$e");
    }
  }

  Future<bool> renameChatSession(
      {required String chatSessionId, required String newTitle}) async {
    final Dio _dio = Dio();
    try {
      var tenantId = box.read(PrefsKey.tenantId);
      debugPrint("Fetching chats for tenant: $tenantId");

      final Response response = await _dio.patch(
        "${AppUrl.aiBaseUrl}/tenant/$tenantId/chat-sessions/$chatSessionId",
        data: {
          "data": {"title": newTitle}
        },
        options: Options(headers: ApiService.buildHeader()),
      );

      debugPrint("Chat Data Response: ${response.data}");

      if (response.statusCode == 200) {
        chatSessions.where((e) => e.id == chatSessionId).first.title = newTitle;
        chatSessions.refresh();
        return true;
      } else {
        return false;
      }
    } catch (e) {
      debugPrint("Error in getUserChatData: $e");
      rethrow;
    }
  }
}
