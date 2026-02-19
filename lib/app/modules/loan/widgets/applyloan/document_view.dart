import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:thefatmoney/app/modules/loan/controllers/loan_controller.dart';
import 'package:uuid/uuid.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/common_widgets/loader.dart';
import '../../../../data/models/attachment/attachment_credentials_model.dart';
import '../../../../data/models/attachment/attachment_model.dart';
import '../../../../data/services/googleCloudStorageApi.dart';
import '../progress_bar.dart';

class NewDocumentController extends GetxController {
  RxString selectedPOI = ''.obs;
  RxString selectedPOA = ''.obs;
  Rx<FilePickerResult?> poiFile = Rx<FilePickerResult?>(null);
  Rx<FilePickerResult?> poaFile = Rx<FilePickerResult?>(null);
  Rx<FilePickerResult?> bankStatementFile = Rx<FilePickerResult?>(null);

  RxString bankStatementUrl = ''.obs;
}

class DocumentView extends StatelessWidget {
  TextEditingController fileUploadController = TextEditingController();
  TextEditingController poaUploadController =
      TextEditingController(text: "Upload or Browse files");
  TextEditingController pobUploadController =
      TextEditingController(text: "Upload or Browse files");
  TextEditingController bsUploadController =
      TextEditingController(text: "Upload or Browse files");

  final NewDocumentController controller = Get.put(NewDocumentController());
  final loanController = Get.find<LoanController>();

  final List<String> identityProofTypes = [
    'Aadhar Card',
    'Passport',
    'Voter ID',
    'Driving License'
  ];

  final List<String> addressProofTypes = [
    'Electricity Bill',
    'Water Bill',
    'Telephone Bill',
    'Gas Cylinder Bill'
  ];
  final int currentStep = 5;
  final int totalSteps = 5;

  Future<void> _pickAndUploadFile(
    Rx<FilePickerResult?> fileVariable,
    String storageId, {
    String? urlObservable,
  }) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'xlsx', 'xls'],
    );

    if (result != null) {
      String fileName = result.files.first.name.toLowerCase();
      List<String> allowedExtensions = ['pdf', 'xlsx', 'xls'];
      String fileExtension = fileName.split('.').last;

      if (!allowedExtensions.contains(fileExtension)) {
        Get.snackbar(
          "Invalid File Type",
          "Please select only PDF or Excel files (.pdf, .xlsx, .xls)",
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: Duration(seconds: 3),
        );
        return;
      }

      fileVariable.value = result;
      fileUploadController.text = result.files.first.name;
      await _uploadFileToStorage(result, storageId, urlObservable);
    }
  }

  Future<void> _uploadFileToStorage(
    FilePickerResult fileResult,
    String storageId,
    String? urlObservable,
  ) async {
    if (fileResult.files.first.path == null) {
      //   print("[UPLOAD] File path is null. Aborting upload.");
      return;
    }

    customLoader.showLoader();
    try {
      //  print("[UPLOAD] Upload started...");
      var uuid = Uuid();
      String fileId = uuid.v4();
      // print("[UPLOAD] Generated UUID: $fileId");

      String fileName = fileResult.files.first.name;
      // print("[UPLOAD] Original file name: $fileName");

      List<String> parts = fileName.split(".");
      String fileExtension = parts.length > 1 ? parts.last : '';
      String finalFileName =
          fileExtension.isNotEmpty ? "$fileId.$fileExtension" : fileId;
      // print("[UPLOAD] Final file name: $finalFileName");

      // print("[UPLOAD] Fetching secure credentials...");
      AttachmentCredentialsModel attachCreds =
          await loanController.getSecureStorageToken(
        storageId: storageId,
        fileName: finalFileName,
      );

      if (attachCreds.uploadCredentials?.fields?.key != null) {
        //print("[UPLOAD] Credentials received. Proceeding to GCS upload...");
        String json = await rootBundle.loadString('assets/credentials.json');
        GoogleCloudStorageApi storageApi = GoogleCloudStorageApi(json);

        File file = File(fileResult.files.first.path!);
        var fileBytes = file.readAsBytesSync();
        //  print("[UPLOAD] File read: ${fileBytes.length} bytes");

        var storageResponse = await storageApi.save(
            attachCreds.uploadCredentials!.fields!.key ?? "", fileBytes);

        // print(
        //     "[UPLOAD] Google Cloud uploaded file name: ${storageResponse.name}");

        if (urlObservable == 'bankStatement') {
          controller.bankStatementUrl.value =
              attachCreds.downloadUrl.toString();
          //  print("[UPLOAD] Bank statement URL updated.");
        }

        AttachmentModel attachmentModel = AttachmentModel(
          downloadUrl: attachCreds.downloadUrl,
          id: fileId,
          name: finalFileName,
          privateUrl: attachCreds.privateUrl,
          publicUrl: attachCreds.uploadCredentials!.publicUrl,
          sizeInBytes: file.lengthSync(),
        );

        // print("[UPLOAD] Upload success. File info:");
        // print(" - Download URL: ${attachmentModel.downloadUrl}");
        // print(" - File ID: ${attachmentModel.id}");
        // print(" - Size: ${attachmentModel.sizeInBytes} bytes");
      } else {
        // print("[UPLOAD] Upload credentials missing.");
      }

      customLoader.stopLoader();
    } catch (e) {
      customLoader.stopLoader();
      //  print("[UPLOAD] Exception during upload: $e");
      // Get.snackbar(
      //   "Error",
      //   "Failed to upload file: ${e.toString()}",
      //   backgroundColor: Colors.red,
      //   colorText: Colors.white,
      // );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: commonWidgets.settingAppbar(title: 'Documents'),
      body: Stack(
        children: [
          Container(
            height: Get.height,
            width: Get.width,
            decoration: AppTheme.maindashboardTheme
                .copyWith(color: Colors.grey.shade100),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StepProgressIndicator(
                      currentStep: currentStep, totalSteps: totalSteps),
                  SizedBox(height: 25),
                  // Obx(() => DropdownButtonFormField<String>(
                  //       value: controller.selectedPOI.value.isNotEmpty
                  //           ? controller.selectedPOI.value
                  //           : null,
                  //       decoration: InputDecoration(
                  //         labelText: "Proof of Identity (POI)",
                  //         hintText: "Select Valid Document Type",
                  //         labelStyle: GoogleFonts.poppins(
                  //             fontWeight: FontWeight.w500,
                  //             fontSize: 14.0.sp,
                  //             color: Colors.white),
                  //         border: OutlineInputBorder(
                  //           borderRadius: BorderRadius.circular(8),
                  //           borderSide:
                  //               BorderSide(color: Colors.white, width: 2),
                  //         ),
                  //         enabledBorder: OutlineInputBorder(
                  //           borderRadius: BorderRadius.circular(8),
                  //           borderSide:
                  //               BorderSide(color: Colors.white, width: 2),
                  //         ),
                  //         focusedBorder: OutlineInputBorder(
                  //           borderRadius: BorderRadius.circular(8),
                  //           borderSide:
                  //               BorderSide(color: Colors.white, width: 2),
                  //         ),
                  //       ),
                  //       items: identityProofTypes.map((String type) {
                  //         return DropdownMenuItem<String>(
                  //           value: type,
                  //           child: Text(type),
                  //         );
                  //       }).toList(),
                  //       onChanged: (String? newValue) {
                  //         controller.selectedPOI.value = newValue ?? '';
                  //       },
                  //     )),
                  // const SizedBox(height: 16),
                  // Obx(
                  //   () => Container(
                  //     width: double.infinity,
                  //     height: 55.0.h,
                  //     decoration: BoxDecoration(
                  //       color: Colors.grey.withOpacity(0.1),
                  //       borderRadius: BorderRadius.circular(8),
                  //     ),
                  //     child: commonWidgets.textField(
                  //       controller: fileUploadController,
                  //       hintText:
                  //           (controller.poiFile.value?.names ?? []).isEmpty
                  //               ? "Upload or Browse files"
                  //               : controller.poiFile.value?.names.toString(),
                  //       prefixIcon: Padding(
                  //         padding: EdgeInsets.only(
                  //             left: 8.0.w,
                  //             right: 8.0.w,
                  //             top: 4.0.h,
                  //             bottom: 4.0.h),
                  //         child: GestureDetector(
                  //           onTap: () => _pickFile(controller.poiFile),
                  //           child: Container(
                  //             height: 5.0.h,
                  //             width: 5.0.w,
                  //             margin: EdgeInsets.zero,
                  //             decoration: BoxDecoration(
                  //               color: colors.iconContainer,
                  //               borderRadius: BorderRadius.circular(8),
                  //             ),
                  //             child: Icon(
                  //               Icons.upload_file,
                  //               color: Colors.white,
                  //               size: 18,
                  //             ),
                  //           ),
                  //         ),
                  //       ),
                  //       readOnly: true,
                  //       onTap: () => _pickFile(controller.poiFile),
                  //       keyboardType: TextInputType.none,
                  //     ),
                  //   ),
                  // ),
                  // const SizedBox(height: 16),
                  // Obx(() => DropdownButtonFormField<String>(
                  //       value: controller.selectedPOA.value.isNotEmpty
                  //           ? controller.selectedPOA.value
                  //           : null,
                  //       decoration: InputDecoration(
                  //         labelText: "Proof of Address (POA)",
                  //         hintText: "Select Valid Document Type",
                  //         labelStyle: GoogleFonts.poppins(
                  //             fontWeight: FontWeight.w500,
                  //             fontSize: 14.0.sp,
                  //             color: Colors.white),
                  //         border: OutlineInputBorder(
                  //           borderRadius: BorderRadius.circular(8),
                  //           borderSide:
                  //               BorderSide(color: Colors.white, width: 2),
                  //         ),
                  //         enabledBorder: OutlineInputBorder(
                  //           borderRadius: BorderRadius.circular(8),
                  //           borderSide:
                  //               BorderSide(color: Colors.white, width: 2),
                  //         ),
                  //         focusedBorder: OutlineInputBorder(
                  //           borderRadius: BorderRadius.circular(8),
                  //           borderSide:
                  //               BorderSide(color: Colors.white, width: 2),
                  //         ),
                  //       ),
                  //       items: addressProofTypes.map((String type) {
                  //         return DropdownMenuItem<String>(
                  //           value: type,
                  //           child: Text(type),
                  //         );
                  //       }).toList(),
                  //       onChanged: (String? newValue) {
                  //         controller.selectedPOA.value = newValue ?? '';
                  //       },
                  //     )),
                  // const SizedBox(height: 16),
                  // Container(
                  //   width: double.infinity,
                  //   height: 55.0.h,
                  //   decoration: BoxDecoration(
                  //     color: Colors.grey.withOpacity(0.1),
                  //     borderRadius: BorderRadius.circular(8),
                  //   ),
                  //   child: commonWidgets.textField(
                  //     controller: poaUploadController,
                  //     hintText: (controller.poaFile.value?.names ?? []).isEmpty
                  //         ? "Upload or Browse files"
                  //         : controller.poaFile.value?.names.first.toString(),
                  //     prefixIcon: Padding(
                  //       padding: EdgeInsets.only(
                  //           left: 8.0.w,
                  //           right: 8.0.w,
                  //           top: 4.0.h,
                  //           bottom: 4.0.h),
                  //       child: GestureDetector(
                  //         onTap: () => _pickFile(controller.poiFile),
                  //         child: Container(
                  //           height: 5.0.h,
                  //           width: 5.0.w,
                  //           margin: EdgeInsets.zero,
                  //           decoration: BoxDecoration(
                  //             color: colors.iconContainer,
                  //             borderRadius: BorderRadius.circular(8),
                  //           ),
                  //           child: Icon(
                  //             Icons.upload_file,
                  //             color: Colors.white,
                  //             size: 18,
                  //           ),
                  //         ),
                  //       ),
                  //     ),
                  //     readOnly: true,
                  //     onTap: () => _pickFile(controller.bankStatementFile),
                  //     keyboardType: TextInputType.none,
                  //   ),
                  // ),
                  const SizedBox(height: 16),
                  Obx(() {
                    return Container(
                      // height: 60.0.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: TextField(
                        controller: fileUploadController,
                        readOnly: true,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                          color: Colors.white,
                        ),
                        onTap: () {
                          _pickAndUploadFile(
                            controller.bankStatementFile,
                            "userAvatarsProfiles",
                            urlObservable: 'bankStatement',
                          );
                        },
                        keyboardType: TextInputType.none,
                        decoration: InputDecoration(
                          labelText: 'Bank Statement',
                          labelStyle: TextStyle(
                            // fontSize: 18.sp,
                            color: Colors.white,
                            fontFamily: 'Poppins',
                          ),
                          hintText: controller.bankStatementFile.value?.names
                                      .isNotEmpty ==
                                  true
                              ? controller.bankStatementFile.value!.names.first
                              : "Upload or Browse files",
                          hintStyle: TextStyle(
                            fontSize: 13.sp,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w400,
                            color: Colors.white,
                          ),
                          // contentPadding: EdgeInsets.symmetric(vertical: 20.0.h, horizontal: 10.w),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                                color: Colors.white.withOpacity(0.5), width: 1),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                                color: Colors.white.withOpacity(0.5), width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                                color: Colors.white.withOpacity(0.5), width: 1),
                          ),
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                          prefixIcon: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 8.0.w, vertical: 8.0.h),
                            child: GestureDetector(
                              onTap: () {
                                _pickAndUploadFile(
                                  controller.bankStatementFile,
                                  "userAvatarsProfiles",
                                  urlObservable: 'bankStatement',
                                );
                              },
                              child: Container(
                                height: 20.h,
                                width: 20.w,
                                constraints: BoxConstraints(
                                  minHeight: 30.h,
                                  minWidth: 30.w,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.iconContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.file_upload_outlined,
                                  color: Colors.white,
                                  size: 26.0,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.0.w),
                    child: Text(
                      "* Only PDF and Excel files (.pdf, .xlsx, .xls) are allowed",
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: Colors.white.withOpacity(0.5),
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                  const Spacer(),
                  _buildContinueButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContinueButton() {
    return Obx(() {
      bool isFileUploaded = controller.bankStatementUrl.isNotEmpty;

      return Align(
        alignment: Alignment.bottomCenter,
        child: Opacity(
          opacity: isFileUploaded ? 1.0 : 0.3,
          child: commonWidgets.primaryButton(
            isFileUploaded,
            eventName: "Continue",
            onTap: isFileUploaded
                ? () async {
                    //       if (controller.bankStatementFile.value != null &&
                    // controller.bankStatementUrl.isNotEmpty) {
                    FilePickerResult result =
                        controller.bankStatementFile.value!;
                    File file = File(result.files.first.path!);

                    AttachmentModel attachment = AttachmentModel(
                      id: Uuid().v4(),
                      name: file.path.split('/').last,
                      sizeInBytes: file.lengthSync(),
                      publicUrl: controller.bankStatementUrl.value,
                      privateUrl: "some/private/path",
                      downloadUrl: controller.bankStatementUrl.value,
                      isNew: true,
                    );
                    await loanController.uploadDocuments(
                        bankStatement: attachment);
                    //else {
                    // toast("Please upload a bank statement first.");
                  }
                : null, // Disable tap if not uploaded
          ),
        ),
      );
    });
  }
}
