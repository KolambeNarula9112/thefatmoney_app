import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'package:thefatmoney/app/utils/common_widgets/loader.dart';
import 'package:uuid/uuid.dart';
import 'package:thefatmoney/app/data/models/attachment/attachment_credentials_model.dart';
import 'package:thefatmoney/app/data/services/googleCloudStorageApi.dart';
import 'package:thefatmoney/app/data/services/common_service.dart';
import 'package:thefatmoney/app/core/network/api_service.dart';
import 'dart:async';
import '../../../core/constants/tenant_id.dart';
import '../../../utils/common_widgets.dart';
import '../../../modules/helpAndSupport/models/help_and_support_model.dart';
import 'package:thefatmoney/generated/locales.g.dart';

class HelpAndSupportController extends GetxController {
  final TextEditingController queryController = TextEditingController();
  final RxString selectedProductType = ''.obs;
  final RxList<File> selectedImages = <File>[].obs;
  final RxBool isUploading = false.obs;
  final List<String> productTypes = [
    'Accounting',
    'Loan',
    'Trading',
    'Insurance',
    'Utilities',
  ];
  final RxBool isLoadingRequests = false.obs;
  final RxList<HelpAndSupportRow> requests = <HelpAndSupportRow>[].obs;
  Map<String, String?> getTenantAndUserId() {
    final box = GetStorage();
    String? tenantId = Get.parameters['tenantId'] ??
        box.read('tenantId') ??
        box.read('tenant_id') ??
        box.read('tenant');

    String? userId = Get.parameters['userId'] ?? box.read('userId');

    if (userId == null || userId.isEmpty) {
      var userRaw = box.read('user');
      if (userRaw != null && userRaw is String && userRaw.isNotEmpty) {
        try {
          final decoded = userRaw.trim();
          if (decoded.startsWith('{')) {
            final map = jsonDecode(decoded);
            if (map is Map) {
              userId = map['id'] ?? map['_id'] ?? userRaw;
            }
          } else {
            userId = userRaw;
          }
        } catch (_) {
          userId = userRaw;
        }
      }
      if (userId == null || userId.isEmpty) {
        if (box.hasData('currentUser')) {
          final currentUserStr = box.read('currentUser');
          if (currentUserStr is String && currentUserStr.isNotEmpty) {
            try {
              final userJson = jsonDecode(currentUserStr);
              if (userJson is Map) {
                userId = userJson['id'] ?? userJson['_id'] ?? userId;
              }
            } catch (_) {}
          }
        }
      }
    }
    return {'tenantId': tenantId, 'userId': userId};
  }

  final RxString queryText = ''.obs;
  void pickImages(BuildContext context) async {
    if (selectedImages.length >= 3) return;

    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['png', 'jpg', 'jpeg'],
    );

    if (result != null && result.files.isNotEmpty) {
      final newFiles = result.paths
          .whereType<String>()
          .map((path) => File(path))
          .toList();

      int availableSlots = 3 - selectedImages.length;

      if (availableSlots <= 0) return;

      selectedImages.addAll(newFiles.take(availableSlots));
    }
  }
  Future<AttachmentCredentialsModel> getSecureStorageToken({
    required String storageId,
    required String fileName,
  }) async {
    try {
      String url =
          'tenant/$appTenantId/file/credentials?filename=$fileName&storageId=$storageId';
      var response = await ApiService.get(url, quiet: true);

      if (response.statusCode == 200) {
        return AttachmentCredentialsModel.fromJson(response.data);
      } else {
        throw Exception(response.statusMessage);
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }
  Future<Map<String, dynamic>?> uploadScreenshot(File file) async {
    try {
      customLoader.showLoader();

      String fileId = const Uuid().v4();
      String fileExtension = file.path.split('.').last;
      String finalFileName = "$fileId.$fileExtension";
      AttachmentCredentialsModel attachCreds = await getSecureStorageToken(
        storageId: "userAvatarsProfiles",
        fileName: finalFileName,
      );

      if (attachCreds.uploadCredentials?.fields?.key == null) {
        customLoader.stopLoader();
        return null;
      }

      String json = await rootBundle.loadString('assets/credentials.json');
      GoogleCloudStorageApi storageApi = GoogleCloudStorageApi(json);

      var fileBytes = await file.readAsBytes();
      await storageApi.save(
        attachCreds.uploadCredentials!.fields!.key!,
        fileBytes,
      );

      customLoader.stopLoader();

      return {
        "publicUrl": attachCreds.uploadCredentials!.publicUrl,
        "privateUrl": attachCreds.privateUrl,
        "downloadUrl": attachCreds.downloadUrl,
        "name": "screenshot.$fileExtension",
        "sizeInBytes": await file.length(),
        "tenant": appTenantId
      };
    } catch (e, stack) {
      customLoader.stopLoader();
    }
    return null;
  }

  /// Submit Help & Support ticket
  Future<void> submitHelpAndSupport({BuildContext? context}) async {
    final ids = getTenantAndUserId();
    final tenantId = ids['tenantId'];
    final userId = ids['userId'];

    if (queryController.text.isEmpty) {
      commonWidgets.showCustomToast(
        context ?? Get.context!,
        message: LocaleKeys.pleaseEnterYourQuery.tr,
        icon: const Icon(Icons.error, color: Colors.white),
        iconBackgroundColor: Colors.red,
        backgroundColor: const Color(0xFFECFFEA),
        duration: const Duration(seconds: 4),
      );
      return;
    }

    isUploading.value = true;

    try {
      final uploadFutures =
          selectedImages.map((file) => uploadScreenshot(file)).toList();
      final screenshotResults = await Future.wait(uploadFutures);

      final screenshots =
          screenshotResults.whereType<Map<String, dynamic>>().toList();

      //  productType
      String productTypeToSend = "Accounting";
      if (selectedProductType.value.trim().toLowerCase() ==
          "request to delete account") {
        productTypeToSend = "DeleteAccount";
      } else if (selectedProductType.value.isNotEmpty) {
        productTypeToSend = selectedProductType.value;
      }

      //  deleteaccount
      String queryToSend = queryController.text;
      if (productTypeToSend == "DeleteAccount") {
        queryToSend = "Delete Account Request: " + queryController.text;
      }

      final response = await CommonService.postHelpAndSupport(
        tenantId: tenantId ?? '',
        userId: userId ?? '',
        //Revert when launch other modules
        productType: productTypeToSend,
        // productType: selectedProductType.value,
        query: queryToSend,
        screenShots: screenshots,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        commonWidgets.showCustomToast(
          context ?? Get.context!,
          message: LocaleKeys.querySubmittedSuccessfully.tr,
          icon: const Icon(Icons.check_circle, color: Colors.white),
          iconBackgroundColor: Colors.green,
          backgroundColor: const Color(0xFFECFFEA),
          duration: const Duration(seconds: 4),
        );
        queryController.clear();
        selectedImages.clear();
        selectedProductType.value = '';
        fetchHelpAndSupportRequests(); 
      } else {
        commonWidgets.showCustomToast(
          context ?? Get.context!,
          message: LocaleKeys.failedToSubmitQuery.tr,
          icon: const Icon(Icons.error, color: Colors.white),
          iconBackgroundColor: Colors.red,
          backgroundColor: const Color(0xFFECFFEA),
          duration: const Duration(seconds: 4),
        );
      }
    } catch (e) {
      commonWidgets.showCustomToast(
        context ?? Get.context!,
        message: "${LocaleKeys.failedToSubmitRequest.tr}: $e",
        icon: const Icon(Icons.error, color: Colors.white),
        iconBackgroundColor: Colors.red,
        backgroundColor: const Color(0xFFECFFEA),
        duration: const Duration(seconds: 4),
      );
    } finally {
      isUploading.value = false;
    }
  }

Future<void> fetchHelpAndSupportRequests() async {
  final ids = getTenantAndUserId();
  final tenantId = ids['tenantId'];
  final userId = ids['userId'];
  if (tenantId == null || tenantId.isEmpty || userId == null || userId.isEmpty) return;

  final url = "tenant/$tenantId/helpandsupport";

  isLoadingRequests.value = true;
  try {
    final response = await ApiService.get(
      url,
      queryParameters: {"filter[userId]": userId},
      quiet: true,
      isAuthRequest: true,
    );
    if (response.statusCode == 200) {
      final model = HelpAndSupportModel.fromJson(response.data);
      requests.assignAll(model.rows ?? []);
      debugPrint("Response Data: ${response.data}");
    } else {
      debugPrint("Failed to fetch requests: ${response.statusMessage}");
    }
  } catch (e) {
  } finally {
    isLoadingRequests.value = false;
  }
}


  @override
  void onInit() {
    fetchHelpAndSupportRequests();
    super.onInit();
  }

  @override
  void onClose() {
    queryController.dispose();
    super.onClose();
  }
}
