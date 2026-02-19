import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/tenant_id.dart';
import '../../../core/network/api_service.dart';
import '../../../data/models/attachment/attachment_credentials_model.dart';
import '../../../data/models/attachment/attachment_model.dart';
import '../../../data/models/users/user_model.dart';
import '../../../utils/common_widgets/loader.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../data/network/api_repo/auth_api/auth_api.dart';
import '../../../data/services/googleCloudStorageApi.dart';

class ProfileController extends GetxController {
  TextEditingController firstName = TextEditingController();
  TextEditingController lastName = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController phone = TextEditingController();
  TextEditingController panNumber = TextEditingController();
  TextEditingController dob = TextEditingController();
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController nickNameController = TextEditingController();
  TextEditingController fullNameController = TextEditingController();

  final count = 0.obs;

  @override
  void onInit() {
    getUserData();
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

  String currentUserStr = "";
  Rx<UserModel> currentUser = new UserModel(
          emailVerified: false,
          id: "",
          email: "",
          avatars: [],
          tenants: [],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          v: 0,
          userModelId: "")
      .obs;
  RxString documentUrl = "".obs;

  getUserData() {
    currentUserStr = box.read(PrefsKey.currentUser);
    dynamic currentUserJson = jsonDecode(currentUserStr);
    currentUser.value = UserModel.fromJson(currentUserJson);
    firstName.text =
        currentUser.value.firstName.toString().replaceAll("null", "");
    lastName.text =
        currentUser.value.lastName.toString().replaceAll("null", "");
    fullNameController.text = '${firstName.text} ${lastName.text}'.trim();
    email.text = currentUser.value.email.toString().replaceAll("null", "");
    phone.text =
        currentUser.value.phoneNumber.toString().replaceAll("null", "");
  }


  Future getImage(
      ImageSource source, BuildContext context, UserModel currentUser) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      File _image = File(pickedFile.path.toString());
      uploadAvatar(_image, context, currentUser);
    } else {
      print("user cancelled");
    }
  }

  Future showOptions(BuildContext context, UserModel currentUser) async {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        actions: [
          CupertinoActionSheetAction(
            child: Text('Gallery'),
            onPressed: () {
              Navigator.of(context).pop();
              getImage(ImageSource.gallery, context, currentUser);
            },
          ),
          CupertinoActionSheetAction(
            child: Text('Camera'),
            onPressed: () {
              // close the options modal
              Navigator.of(context).pop();
              // get image from camera
              getImage(ImageSource.camera, context, currentUser);
            },
          ),
        ],
      ),
    );
  }

  Future<AttachmentCredentialsModel> getSecureStorageToken(
      {required String storageId, required String fileName}) async {
    try {
      String url =
          'tenant/$appTenantId/file/credentials?filename=$fileName&storageId=$storageId';
      var response = await ApiService.get(url, quiet: true);
      if (response.statusCode == 200) {
        // final jsonResponse = jsonDecode(response.data);
        AttachmentCredentialsModel creds =
            AttachmentCredentialsModel.fromJson(response.data);
        return creds;
      } else {
        throw Exception(response.statusMessage);
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  uploadAvatar(File _image, BuildContext context, UserModel cu) async {
    customLoader.showLoader();
    var uuid = Uuid();
    String fileId = uuid.v4();
    List<String> parts = _image.path.split(".");
    String fileExtension = parts[parts.length - 1];
    String fileName = "$fileId.$fileExtension";

    AttachmentCredentialsModel? attachCreds = await getSecureStorageToken(
      storageId: "userAvatarsProfiles",
      fileName: fileName,
    );

    try {
      if (attachCreds.uploadCredentials!.fields!.key != null) {
        String json = await rootBundle.loadString('assets/credentials.json');
        GoogleCloudStorageApi storageApi = GoogleCloudStorageApi(json);
        var fileBytes = _image.readAsBytesSync();
        var storageResponse = await storageApi.save(
            attachCreds.uploadCredentials!.fields!.key ?? "", fileBytes);
        // debugPrint(storageResponse.downloadLink.toString());
        debugPrint(storageResponse.name);
        documentUrl.value = attachCreds.downloadUrl.toString();

        AttachmentModel attachmentModel = AttachmentModel(
          downloadUrl: attachCreds.downloadUrl,
          id: fileId,
          name: fileName,
          privateUrl: attachCreds.privateUrl,
          publicUrl: attachCreds.uploadCredentials!.publicUrl,
          sizeInBytes: _image.lengthSync(),
        );

        //save in user profile
        await authServiceCall.updateUser(data: {
          "data": {
            "avatars": [attachmentModel.toJson()],
            "phoneNumber": cu.phoneNumber,
            "lastName": cu.lastName,
            "firstName": cu.firstName,
          }
        });
        UserModel? userModel = await authServiceCall.getUserDetails();
        if (userModel != null) {
          currentUser.value = userModel;
          currentUser.refresh();
        }
        customLoader.stopLoader();
        // Get.back();
        // // widget.onAvatarUploaded(attachmentModel);
        // // authController.update()
        // Map<String, dynamic> data = {
        //   'avatars': [attachmentModel?.toJson()],
        // };
        // await profileController.updateProfile(data);
        // await authController.authMe(true);
        // setState(() {
        //   avatarUrl = attachmentModel.downloadUrl!;
        // });
      }
    } catch (e) {
      customLoader.stopLoader();
      print('ERROR');
      print(e);
    }
  }

  updateProfile() async {
    customLoader.showLoader();
    bool isSuccess = await authServiceCall.updateUser(data: {
      "data": {
        "avatars": currentUser.value.avatars != null
            ? currentUser.value.avatars ?? []
            : [],
        "phoneNumber": phone.text,
        "lastName": lastName.text,
        "firstName": firstName.text,
      }
    });
    if (isSuccess) {
      await authServiceCall.getUserDetails();
      Get.back();
    }
    customLoader.stopLoader();
  }
}

void showSnack(String message, {bool isError = true}) {
  Get.snackbar(
    "",
    message,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: Colors.white.withOpacity(0.9),
    colorText: Colors.black,
    borderRadius: 16,
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    duration: const Duration(seconds: 2),
    maxWidth: 600,
    messageText: Text(
      message,
      style: const TextStyle(
        fontSize: 13,
        color: Colors.black,
      ),
    ),
    icon: Icon(
      isError ? Icons.error_outline : Icons.check_circle_outline,
      color: Colors.black,
      size: 18,
    ),
    boxShadows: [
      BoxShadow(
        color: Colors.black12,
        blurRadius: 3,
        offset: Offset(0, 1),
      )
    ],
  );
}
