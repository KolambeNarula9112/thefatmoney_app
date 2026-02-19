
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:thefatmoney/app/modules/aiChatBot/controller/chatBotController.dart';

class TextToSpeechService {
  final FlutterTts _flutterTts = FlutterTts();
  ChatBotController controller = Get.find<ChatBotController>();

  Future<void> initTTS() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setSpeechRate(0.5);
  }

  Future<void> speak(String text) async {
    controller.isMessageSpeaking.value = true;
    await _flutterTts.speak(text);
  }

  Future<void> stop() async {
    controller.isMessageSpeaking.value = false;
    await _flutterTts.stop();
  }
}