import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';
import '../../controllers/feedback_controller.dart';
import '../../../../utils/common_widgets.dart';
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

  final colors = AppColors();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showFeedbackSheet(context).whenComplete(() => Navigator.pop(context));
    });
  }

  Future<void> _showFeedbackSheet(BuildContext context) {
    return showModalBottomSheet(
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      context: context,
      builder: (_) {
        int? modalSelectedEmojiIndex = selectedEmojiIndex;
        return StatefulBuilder(
          builder: (context, setModalState) {
            Widget buildEmojiRow() {
              return Row(
                children: List.generate(iconList.length, (index) {
                  return Padding(
                    padding: EdgeInsets.only(right: 6.w),
                    child: IconButton(
                      onPressed: () {
                        setModalState(() => modalSelectedEmojiIndex = index);
                        setState(() => selectedEmojiIndex = index);
                      },
                      icon: Icon(
                        iconList[index],
                        size: 28.sp,
                        color: modalSelectedEmojiIndex == index ? Colors.blueAccent : Colors.white70,
                      ),
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                    ),
                  );
                }),
              );
            }
            return Container(
              padding: EdgeInsets.only(
                left: 16.w,
                right: 16.w,
                top: 16.h,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16.h,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(16.r)),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colors.ScaffoldGradient1,
                    colors.ScaffoldGradient2,
                  ],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const Divider(color: Colors.white24),
                  SizedBox(height: 10.h),
                  const Text("How do you rate our app?", style: TextStyle(color: Colors.white)),
                  SizedBox(height: 10.h),
                  buildEmojiRow(),
                  SizedBox(height: 18.h),
                  _buildFeedbackInput(),
                  SizedBox(height: 4.h),
                  _buildUploadSection(),
                  SizedBox(height: 4.h),
                  const Divider(color: Colors.white24, thickness: 1),
                  SizedBox(height: 12.h),
                  _buildSubmitButton(),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Text(
          "Send Feedback",
          style: TextStyle(
            fontSize: 18.sp,
            fontFamily: 'Poppins',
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
          padding: EdgeInsets.only(right: 6.w),
          child: IconButton(
            onPressed: () => setState(() => selectedEmojiIndex = index),
            icon: Icon(
              iconList[index],
              size: 28.sp,
              color: selectedEmojiIndex == index ? Colors.blueAccent : Colors.white70,
            ),
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
          ),
        );
      }),
    );
  }

  Widget _buildFeedbackInput() {
    return TextField(
      controller: controller.feedbackTextController,
      maxLines: 5,
      maxLength: 2000,
      buildCounter: (
        BuildContext context, {
        required int currentLength,
        required bool isFocused,
        required int? maxLength,
      }) {
        return Text(
          '$currentLength/${maxLength ?? 2000}',
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 11.sp,
            fontWeight: FontWeight.w400,
          ),
        );
      },
      decoration: InputDecoration(
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelText: 'Description *',
        labelStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 14.sp,
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
        hintText: 'Describe your issue or any idea in detail...',
        hintStyle: TextStyle(color: Colors.white54),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white, width: 1.2),
          borderRadius: BorderRadius.circular(10.r),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: colors.white, width: 1.5),
          borderRadius: BorderRadius.circular(10.r),
        ),
        contentPadding: EdgeInsets.symmetric(
          vertical: 16.h,
          horizontal: 12.w,
        ),
      ),
      cursorColor: colors.buttonGradient2,
      keyboardType: TextInputType.multiline,
    );
  }

  Widget _buildUploadSection() {
    return Obx(() => InkWell(
          onTap: () => controller.showScreenshotOptions(context),
          child: Container(
            padding: EdgeInsets.only(left: 4.w, right: 12.w, top: 12.w, bottom: 12.w),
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
                if (controller.selectedImage.value == null) ...[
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
                ],
                Text(
                  controller.selectedImage.value != null
                      ? "Screenshot attached"
                      : "Upload screenshot",
                  style: TextStyle(
                    fontFamily: 'Poppins',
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
              onPressed: _submitFeedback,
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
                style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Poppins',
                    fontSize: 16.sp,
                    color: Colors.white),
              ),
            ),
          ));
  }

  void _submitFeedback() {
    if (controller.feedbackTextController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter your feedback."),
        ),
      );
      return;
    }

    controller.submitFeedback().then((_) {
      Navigator.pop(context);
      commonWidgets.showCustomToast(
        context,
        message: "Feedback submitted successfully!",
        icon: Icon(Icons.check_circle, color: colors.white),
        iconBackgroundColor: Colors.green,
        backgroundColor: const Color(0xFFECFFEA),
        duration: const Duration(seconds: 4),
      );
    });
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
