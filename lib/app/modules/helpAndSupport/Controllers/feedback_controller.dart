import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';

class FeedbackController extends GetxController {
  final TextEditingController feedbackTextController = TextEditingController();
  final Rx<File?> selectedImage = Rx<File?>(null);
  final RxBool isUploading = false.obs;
  final ImagePicker _picker = ImagePicker();

  void showScreenshotOptions(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        actions: [
          CupertinoActionSheetAction(
            child: const Text('Choose from existing'),
            onPressed: () {
              Navigator.pop(context);
              _pickImage(ImageSource.gallery, context);
            },
          ),
          CupertinoActionSheetAction(
            child: const Text('Open camera'),
            onPressed: () {
              Navigator.pop(context);
              _pickImage(ImageSource.camera, context);
            },
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          child: const Text('Cancel'),
          onPressed: () => Navigator.pop(context),
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source, BuildContext context) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 70,
      );
      if (pickedFile != null) {
        selectedImage.value = File(pickedFile.path);
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to select image',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> submitFeedback() async {
    if (feedbackTextController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter your feedback',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isUploading.value = true;
    // Your submission logic here
    await Future.delayed(const Duration(seconds: 1)); // Simulate network call
    isUploading.value = false;
  }

  @override
  void onClose() {
    feedbackTextController.dispose();
    super.onClose();
  }
}

class FeedbackView extends StatefulWidget {
  const FeedbackView({super.key});

  @override
  State<FeedbackView> createState() => _FeedbackViewState();
}

class _FeedbackViewState extends State<FeedbackView> {
  final FeedbackController controller = Get.put(FeedbackController());
  int? selectedEmojiIndex;

  final List<IconData> iconList = [
    Icons.sentiment_satisfied_alt,
    Icons.sentiment_neutral,
    Icons.sentiment_dissatisfied,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showFeedbackSheet(context);
    });
  }

  Future<void> _showFeedbackSheet(BuildContext context) {
    return showModalBottomSheet(
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      context: context,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        expand: false,
        builder: (_, scrollController) => Container(
          decoration: AppTheme.getBackgroundDecoration(),
          padding: EdgeInsets.only(
            left: 16.w,
            right: 16.w,
            top: 16.h,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16.h,
          ),
          child: ListView(
            controller: scrollController,
            children: [
              _buildHeader(),
              const Divider(color: Colors.white24),
              SizedBox(height: 12.h),
              const Text("How do you rate our app?", style: TextStyle(color: Colors.white)),
              SizedBox(height: 12.h),
              _buildEmojiRow(),
              SizedBox(height: 20.h),
              _buildFeedbackInput(),
              SizedBox(height: 24.h),
              _buildUploadSection(),
              SizedBox(height: 24.h),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Text(
          "Send Feedback",
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const Spacer(),
        IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  Widget _buildEmojiRow() {
    return Row(
      children: List.generate(iconList.length, (index) {
        return Padding(
          padding: EdgeInsets.only(right: 8.w),
          child: IconButton(
            onPressed: () => setState(() => selectedEmojiIndex = index),
            icon: Icon(
              iconList[index],
              size: 35.sp,
              color: selectedEmojiIndex == index ? Colors.blueAccent : Colors.white,
            ),
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
          ),
        );
      }),
    );
  }

  Widget _buildFeedbackInput() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white, width: 1.5),
            borderRadius: BorderRadius.circular(10.r),
            color: Colors.transparent,
          ),
          child: TextField(
            controller: controller.feedbackTextController,
            maxLines: 5,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w400,
              color: Colors.white,
            ),
            decoration: InputDecoration(
              hintText: 'Describe your issue or any idea in details...',
              hintStyle: TextStyle(color: Colors.white70),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                vertical: 20.h,
                horizontal: 10.w,
              ),
            ),
            cursorColor: colors.buttonGradient2,
            keyboardType: TextInputType.multiline,
          ),
        ),
        Positioned(
          left: 12.w,
          top: -10.h,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              'Description',
              style: TextStyle(fontSize: 12.sp, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUploadSection() {
    return Obx(() => InkWell(
      onTap: () => controller.showScreenshotOptions(context),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF222), Color(0xFF333)],
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Container(
              height: 36.h,
              width: 36.w,
              decoration: const BoxDecoration(
                color: Color(0xff0069CA),
                shape: BoxShape.circle,
              ),
              child: Transform.flip(
                flipY: true,
                child: Transform.rotate(
                  angle: 120,
                  child: const Icon(Icons.attachment_outlined, color: Colors.white),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              controller.selectedImage.value != null 
                ? "Screenshot attached" 
                : "Upload screenshot",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
              ),
            ),
          ],
        ),
      ),
    ));
  }

  Widget _buildSubmitButton() {
    return Obx(() => controller.isUploading.value
      ? Center(child: CircularProgressIndicator(color: colors.buttonGradient1))
      : Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [colors.buttonGradient1, colors.buttonGradient2],
            ),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: ElevatedButton(
            onPressed: () => controller.submitFeedback(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              padding: EdgeInsets.symmetric(vertical: 16.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: Text(
              "Send Feedback",
              style: TextStyle(fontSize: 16.sp, color: Colors.white),
            ),
          ),
        ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.transparent,
    );
  }

  @override
  void dispose() {
    Get.delete<FeedbackController>();
    super.dispose();
  }
}