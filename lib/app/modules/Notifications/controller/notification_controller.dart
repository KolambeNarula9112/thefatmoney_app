import 'package:get/get.dart';
import '../../../data/services/common_service.dart';
import '../../loan/model/notification_model.dart';

class NotificationController extends GetxController {
  RxList<NotificationRows> NotificationArray = RxList<NotificationRows>();
  RxBool isLoading = true.obs;
  RxString error = ''.obs;
  RxBool shouldFetchData = true.obs;
  bool get hasUnreadNotifications {
    return NotificationArray.any((notification) =>
        notification.isRead == false || notification.isRead == null);
  }

  int get unreadNotificationCount {
    return NotificationArray.where((notification) =>
        notification.isRead == false || notification.isRead == null).length;
  }

  Future<void> getNotificationAPi(int limit) async {
    try {
      isLoading.value = true;
      error.value = '';
      List<NotificationRows> result =
          await CommonService.getNotificationsApi(limit: limit);
      // Assign the result to the loanPlans variable
      // loanPurposeList.assignAll(result);
      NotificationArray.assignAll(result);
      NotificationArray.refresh();
      update();
      print('The NotificationArray response is: ${NotificationArray.toList()}');
    } catch (e) {
      print('Error fetching loan plans: $e');
      error.value = 'Failed to load notifications. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  // Add only the refresh method needed by the UI
  Future<void> refreshNotifications() async {
    return await getNotificationAPi(10);
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId, int index) async {
    try {
      bool success = await CommonService.markNotificationAsRead(
        notificationId: notificationId,
      );

      if (success) {
        // Update the local notification to mark it as read
        NotificationArray[index].isRead = true;
        NotificationArray.refresh();
        update();
        print('Notification marked as read successfully');
      }
    } catch (e) {
      print('Error marking notification as read: $e');
    }
  }

  String getTimeAgo(String? dateTimeString) {
    if (dateTimeString == null) return 'unknown'.tr;

    try {
      final DateTime createdDate = DateTime.parse(dateTimeString).toLocal();
      final Duration diff = DateTime.now().difference(createdDate);

      if (diff.inSeconds < 60) {
        return 'justNow'.tr;
      } else if (diff.inMinutes < 60) {
        return '${diff.inMinutes} ${'minAgo'.tr}';
      } else if (diff.inHours < 24) {
        return '${diff.inHours} ${diff.inHours > 1 ? 'hoursAgo'.tr : 'hourAgo'.tr}';
      } else if (diff.inDays < 7) {
        return '${diff.inDays} ${diff.inDays > 1 ? 'daysAgo'.tr : 'dayAgo'.tr}';
      } else if (diff.inDays < 30) {
        int weeks = (diff.inDays / 7).floor();
        return '$weeks ${weeks > 1 ? 'weeksAgo'.tr : 'weekAgo'.tr}';
      } else if (diff.inDays < 365) {
        int months = (diff.inDays / 30).floor();
        return '$months ${months > 1 ? 'monthsAgo'.tr : 'monthAgo'.tr}';
      } else {
        int years = (diff.inDays / 365).floor();
        return '$years ${years > 1 ? 'yearsAgo'.tr : 'yearAgo'.tr}';
      }
    } catch (e) {
      return 'invalidDate'.tr;
    }
  }

  @override
  void onInit() {
    // if (shouldFetchData.value) {
    //   getNotificationAPi(10);
    // } else {

    //   isLoading.value = false;
    // }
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
}
