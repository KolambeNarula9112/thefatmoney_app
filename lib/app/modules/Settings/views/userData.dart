import 'dart:convert';
import 'dart:io';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:thefatmoney/generated/locales.g.dart';
import 'package:uuid/uuid.dart';

import '../../../../di/di.dart';
import '../../../core/constants/asset_url.dart';
import '../../../data/models/attachment/attachment_credentials_model.dart';
import '../../../data/models/attachment/attachment_model.dart';
import '../../../data/models/users/user_model.dart';
import '../../../data/network/api_repo/auth_api/auth_api.dart';
import '../../../data/services/googleCloudStorageApi.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/common_widgets/loader.dart';
import '../../../utils/constant/padding_side.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../../accounting/controllers/accounting_dash_board_controller.dart';
import '../../helpAndSupport/views/support_views/help_view.dart';
import '../../myreferal/invite_view.dart';
import '../controllers/settings_controller.dart';
import 'settings_view.dart';
import 'widgets/personal_information.dart';
import 'widgets/tour_guide_widget.dart';

class UserProfileView extends StatefulWidget {
  const UserProfileView({super.key});

  @override
  State<UserProfileView> createState() => _UserProfileViewState();
}

class _UserProfileViewState extends State<UserProfileView>
    with WidgetsBindingObserver {
  final settingsController = Get.find<SettingsController>();
  String? appHash;

  @override
  void initState() {
    super.initState();
    fetchIsLanguageEnabled();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      settingsController.getInitialSettings();
      settingsController.getUserProfileInfo();
      settingsController.fetchSmsPermissionStatus();
      settingsController.fetchNotificationPermissionStatus();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      // Refresh permission status when app resumes from settings
      settingsController.fetchSmsPermissionStatus();
      settingsController.fetchNotificationPermissionStatus();
    }
  }

  fetchIsLanguageEnabled() async {
    // packageInfo = await PackageInfo.fromPlatform();
    // UserTracing.packageInfo = packageInfo;
    try {
      final FirebaseRemoteConfig remoteConfig = FirebaseRemoteConfig.instance;
      // Using zero duration to force fetching from remote server.
      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: Duration.zero,
        ),
      );
      await remoteConfig.fetchAndActivate();
      bool isLanguageEnabled = remoteConfig.getBool('isLanguageEnabled');
      await box.write("isLanguageEnabled", isLanguageEnabled);
    } catch (e) {
      print(e);
    }
  }

  Future<void> getImage(
    ImageSource source,
    BuildContext context,
    UserModel currentUser, {
    required SettingsController settingsController,
  }) async {
    try {
      if (source == ImageSource.camera) {
        final cameraStatus = await Permission.camera.request();

        if (!cameraStatus.isGranted) {
          if (cameraStatus.isPermanentlyDenied) {
            commonWidgets.showPermissionDialog(context, 'Camera');
          }
          return;
        }
      }
    } catch (e) {
      log("Exception in getting image===>$e");
    }

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile == null) {
      debugPrint("User cancelled image selection");
      return;
    }

    final image = File(pickedFile.path);
    await uploadAvatar(
      image,
      context,
      currentUser,
      settingsController: settingsController,
    );
  }

  Future showOptions(BuildContext context, UserModel currentUser,
      {required SettingsController settingsController}) async {
    final hasProfilePicture = settingsController.documentUrl.value.isNotEmpty ||
        settingsController.userAvatar.value.isNotEmpty;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [colors.ScaffoldGradient1, colors.ScaffoldGradient2],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag indicator
            Container(
              width: 35.w,
              height: 3.h,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 12.h),
            // Gallery option
            _buildBottomSheetOption(
              context: context,
              icon: Icons.photo_library_outlined,
              title: 'gallery'.tr,
              onTap: () {
                Navigator.of(context).pop();
                getImage(ImageSource.gallery, context, currentUser,
                    settingsController: settingsController);
              },
            ),
            Divider(color: Colors.white.withOpacity(0.15), height: 1),
            // Camera option
            _buildBottomSheetOption(
              context: context,
              icon: Icons.camera_alt_outlined,
              title: 'camera'.tr,
              onTap: () {
                Navigator.of(context).pop();
                getImage(ImageSource.camera, context, currentUser,
                    settingsController: settingsController);
              },
            ),
            Divider(color: Colors.white.withOpacity(0.15), height: 1),
            // Remove profile pictures option
            _buildBottomSheetOption(
              context: context,
              icon: Icons.delete_outline,
              title: 'removeProfilePicture'.tr,
              isImageIcon: true,
              imagePath: AssetUrl.bin,
              isDisabled: !hasProfilePicture,
              onTap: hasProfilePicture
                  ? () async {
                      Navigator.of(context).pop();
                      // Add logic to remove profile picture
                      customLoader.showLoader();

                      try {
                        // Clear the URLs first for immediate UI update
                        settingsController.documentUrl.value = '';
                        settingsController.userAvatar.value = '';

                        await authServiceCall.updateUser(data: {
                          "data": {
                            "avatars": [],
                          }
                        });
                        await authServiceCall.getUserDetails();

                        settingsController.update();
                        settingsController.getUserProfileInfo();
                        customLoader.stopLoader();
                      } catch (e) {
                        customLoader.stopLoader();
                        print("Error removing profile picture: $e");
                      }
                    }
                  : () {},
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSheetOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isImageIcon = false,
    String? imagePath,
    bool isDisabled = false,
  }) {
    return InkWell(
      onTap: isDisabled ? null : onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
        child: Row(
          children: [
            isImageIcon && imagePath != null
                ? Image.asset(
                    imagePath,
                    height: 22.r,
                    width: 22.r,
                    color: isDisabled
                        ? colors.white.withOpacity(0.5)
                        : Colors.white,
                  )
                : Icon(
                    icon,
                    color: isDisabled
                        ? colors.white.withOpacity(0.5)
                        : Colors.white,
                    size: 22.r,
                  ),
            SizedBox(width: 14.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color:
                      isDisabled ? colors.white.withOpacity(0.5) : Colors.white,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  uploadAvatar(File _image, BuildContext context, UserModel currentUser,
      {required SettingsController settingsController}) async {
    customLoader.showLoader();
    var uuid = Uuid();
    String fileId = uuid.v4();
    List<String> parts = _image.path.split(".");
    String fileExtension = parts[parts.length - 1];
    String fileName = "$fileId.$fileExtension";

    AttachmentCredentialsModel? attachCreds =
        await settingsController.getSecureStorageToken(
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

        // Update the controller's document URL immediately
        settingsController.documentUrl.value =
            attachCreds.downloadUrl.toString();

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
            //  "phoneNumber": currentUser.phoneNumber,
            // "lastName": currentUser.lastName,
            // "firstName": currentUser.firstName,
          }
        });

        // Get fresh user details from server
        await authServiceCall.getUserDetails();

        // Update local storage with new user data
        String updatedUserStr = box.read(PrefsKey.currentUser);
        if (updatedUserStr.isNotEmpty) {
          dynamic updatedUserJson = jsonDecode(updatedUserStr);
          UserModel updatedUser = UserModel.fromJson(updatedUserJson);

          // Ensure the controller's documentUrl is updated with the latest avatar
          if (updatedUser.avatars.isNotEmpty) {
            settingsController.documentUrl.value =
                updatedUser.avatars[0].downloadUrl.toString();
          }
        }

        // Force UI rebuild by calling update on the controller
        settingsController.update();
        settingsController.getUserProfileInfo();
      }

      customLoader.stopLoader();
    } catch (e) {
      customLoader.stopLoader();
      print(e);
    }
  }

  String formatName(String? name) {
    if (!isValidText(name)) {
      return "";
    }
    name = name!.trim();
    return "${name[0].toUpperCase()}${name.substring(1).toLowerCase()}";
  }

  bool isValidText(String? text) {
    return text != null &&
        text.trim().isNotEmpty &&
        text.trim().toLowerCase() != 'null';
  }

  Widget _buildNameWidget() {
    final firstName = settingsController.firstName.value;
    final lastName = settingsController.lastName.value;

    if (!isValidText(firstName) && !isValidText(lastName)) {
      return const SizedBox.shrink();
    }

    final formattedName = [
      if (isValidText(firstName)) formatName(firstName),
      if (isValidText(lastName)) formatName(lastName)
    ].join(' ');

    return commonWidgets.mediumText(
      text: formattedName,
      fontSize: 18.sp,
      fontWeight: FontWeight.w600,
      Color: null,
    );
  }

  Widget _buildEmailWidget() {
    final email = settingsController.email.value;
    if (!isValidText(email)) {
      return const SizedBox.shrink();
    }
    return commonWidgets.mediumText(
      text: email,
      fontSize: 16.sp,
      fontWeight: FontWeight.w400,
      Color: null,
    );
  }

  @override
  Widget build(BuildContext context) {
    String? currentUserStr = box.read(PrefsKey.currentUser);

    if (currentUserStr == null || currentUserStr.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    dynamic currentUserJson = jsonDecode(currentUserStr);
    UserModel currentUser = UserModel.fromJson(currentUserJson);

    if (currentUser.avatars.isNotEmpty) {
      settingsController.documentUrl.value =
          currentUser.avatars[0].downloadUrl.toString();
    }

    return GetBuilder<SettingsController>(
      init: SettingsController(),
      assignId: true,
      initState: (state) async {
        await authServiceCall.getUserDetails();
        settingsController.updateSyncTimes();

        // Ensure the avatar URL is set after getting user details
        String currentUserStr = box.read(PrefsKey.currentUser);
        if (currentUserStr.isNotEmpty) {
          dynamic currentUserJson = jsonDecode(currentUserStr);
          UserModel currentUser = UserModel.fromJson(currentUserJson);

          if (currentUser.avatars.isNotEmpty) {
            settingsController.documentUrl.value =
                currentUser.avatars[0].downloadUrl.toString();
          }
        }
      },
      builder: (logic) {
        return WillPopScope(
          onWillPop: () async {
            final dashboardController =
                Get.find<AccountingDashboardController>();
            dashboardController.changeTabIndex(0, context);
            locator<UserTracing>()
                .trace("back_button", "back_button", "back_button");
            return true;
          },
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: Scaffold(
              // appBar: PreferredSize(
              //   preferredSize: Size(Get.width, Get.height * 0.32),
              //   child:
              // ),
              body: Obx(() => SingleChildScrollView(
                    child: Container(
                      decoration: !AppTheme.isLightTheme.value
                          ? BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  colors.settingGradient1,
                                  colors.settingGradient2
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: [0.0, 1.0],
                                tileMode: TileMode.clamp,
                              ),
                            )
                          : BoxDecoration(),
                      child: Column(
                        children: [
                          Obx(
                            () => Container(
                              margin: EdgeInsets.only(top: 0),
                              padding: EdgeInsets.only(
                                top: 35,
                                left: commonSize.paddingWidth,
                                right: commonSize.paddingWidth,
                              ),
                              decoration: !AppTheme.isLightTheme.value
                                  ? BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          colors.ScaffoldGradient1,
                                          colors.ScaffoldGradient2
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        stops: [0.0, 1.0],
                                        tileMode: TileMode.clamp,
                                      ),
                                    )
                                  : BoxDecoration(
                                      color: colors.lightBlueShade,
                                      borderRadius: const BorderRadius.only(
                                        bottomLeft: Radius.circular(24),
                                        bottomRight: Radius.circular(24),
                                      )),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(
                                            left: 16.w, top: 10.h),
                                        child: Container(
                                          height: 36.h,
                                          width: 36.w,
                                          decoration: BoxDecoration(
                                            color: colors.white,
                                            shape: BoxShape.circle,
                                          ),
                                          child: IconButton(
                                            padding: EdgeInsets.zero,
                                            iconSize: 20.r,
                                            icon: Icon(
                                              Icons.arrow_back,
                                              color: colors.black,
                                            ),
                                            onPressed: () {
                                              locator<UserTracing>().trace(
                                                  ScreensTracing.backButton,
                                                  ScreensTracing.backButton,
                                                  ScreensTracing.backButton);
                                              Get.back();
                                            },
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Stack(
                                    children: [
                                      GetBuilder<SettingsController>(
                                        builder: (controller) {
                                          return controller
                                                  .documentUrl.value.isNotEmpty
                                              ? Obx(() => Container(
                                                    height: 102.h,
                                                    width: 102.w,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      gradient: LinearGradient(
                                                        colors: [
                                                          colors
                                                              .settingsGradientColor2,
                                                          colors
                                                              .settingsGradientColor1,
                                                          colors
                                                              .settingsGradientColor3,
                                                          colors
                                                              .settingsGradientColor7,
                                                          colors
                                                              .settingsGradientColor6,
                                                        ],
                                                        begin:
                                                            Alignment.topCenter,
                                                        end: Alignment
                                                            .bottomCenter,
                                                      ),
                                                    ),
                                                    child: Padding(
                                                      padding:
                                                          EdgeInsets.all(5.w),
                                                      child: Container(
                                                        height: 92.h,
                                                        width: 92.w,
                                                        decoration:
                                                            BoxDecoration(
                                                          shape:
                                                              BoxShape.circle,
                                                          gradient:
                                                              LinearGradient(
                                                            colors: [
                                                              colors
                                                                  .ScaffoldGradient1,
                                                              colors
                                                                  .ScaffoldGradient2,
                                                            ],
                                                            begin: Alignment
                                                                .topLeft,
                                                            end: Alignment
                                                                .bottomRight,
                                                          ),
                                                        ),
                                                        child: (controller
                                                                    .documentUrl
                                                                    .value
                                                                    .isNotEmpty ||
                                                                controller
                                                                    .userAvatar
                                                                    .value
                                                                    .isNotEmpty)
                                                            ? Padding(
                                                                padding: EdgeInsets
                                                                    .symmetric(
                                                                  horizontal:
                                                                      5.w,
                                                                ),
                                                                child:
                                                                    ClipRRect(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              45.r),
                                                                  child: Image
                                                                      .network(
                                                                    controller
                                                                            .documentUrl
                                                                            .value
                                                                            .isNotEmpty
                                                                        ? controller
                                                                            .documentUrl
                                                                            .value
                                                                        : controller
                                                                            .userAvatar
                                                                            .value,
                                                                    fit: BoxFit
                                                                        .cover,
                                                                    errorBuilder: (context,
                                                                            error,
                                                                            stackTrace) =>
                                                                        SizedBox(),
                                                                  ),
                                                                ),
                                                              )
                                                            : SizedBox(),
                                                      ),
                                                    ),
                                                  ))
                                              : Container(
                                                  height: 102.h,
                                                  width: 102.w,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    gradient: LinearGradient(
                                                      colors: [
                                                        colors
                                                            .settingsGradientColor2,
                                                        colors
                                                            .settingsGradientColor1,
                                                        colors
                                                            .settingsGradientColor3,
                                                        colors
                                                            .settingsGradientColor7,
                                                        colors
                                                            .settingsGradientColor6,
                                                      ],
                                                      begin:
                                                          Alignment.topCenter,
                                                      end: Alignment
                                                          .bottomCenter,
                                                    ),
                                                  ),
                                                  child: Container(
                                                    height: 92.h,
                                                    width: 92.w,
                                                    margin: EdgeInsets.all(5.w),
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      gradient: LinearGradient(
                                                        colors: [
                                                          colors
                                                              .ScaffoldGradient1,
                                                          colors
                                                              .ScaffoldGradient2,
                                                        ],
                                                        begin:
                                                            Alignment.topLeft,
                                                        end: Alignment
                                                            .bottomRight,
                                                      ),
                                                    ),
                                                    child: Center(
                                                      child: ShaderMask(
                                                        shaderCallback: (bounds) =>
                                                            LinearGradient(
                                                          colors: [
                                                            colors
                                                                .textGradientColor1,
                                                            colors
                                                                .textGradientColor2,
                                                            colors
                                                                .textGradientColor3
                                                          ],
                                                          begin: Alignment
                                                              .topCenter,
                                                          end: Alignment
                                                              .bottomCenter,
                                                        ).createShader(
                                                                Rect.fromLTWH(
                                                                    0,
                                                                    0,
                                                                    bounds
                                                                        .width,
                                                                    bounds
                                                                        .height)),
                                                        blendMode:
                                                            BlendMode.srcIn,
                                                        child: Text(
                                                          controller.firstName
                                                                  .isNotEmpty
                                                              ? controller
                                                                  .firstName
                                                                  .value[0]
                                                                  .toUpperCase()
                                                              : '',
                                                          style: TextStyle(
                                                              fontSize: 40.sp,
                                                              color:
                                                                  Colors.white,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                        },
                                      ),
                                      Positioned(
                                        right: 0,
                                        bottom: 0,
                                        child: InkWell(
                                          onTap: () {
                                            showOptions(context, currentUser,
                                                settingsController:
                                                    settingsController);
                                          },
                                          child: Image.asset(
                                              AssetUrl.editProfileImage,
                                              scale: 3),
                                        ),
                                      )
                                    ],
                                  ),
                                  10.height,
                                  Obx(() => _buildNameWidget()),
                                  SizedBox(
                                    height: 5.h,
                                  ),
                                  GetBuilder<SettingsController>(
                                    builder: (settingsController) =>
                                        _buildEmailWidget(),
                                  ),
                                  if (settingsController.phoneNumber.isNotEmpty)
                                    commonWidgets.mediumText(
                                      text:
                                          settingsController.phoneNumber.value,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w400,
                                      Color: null,
                                    ),
                                  SizedBox(height: 8.h),

                                  // commonWidgets.mediumText(
                                  //   text: currentUser.email != null
                                  //       ? currentUser.email
                                  //       : currentUser.phoneNumber,
                                  //   fontSize: 18.sp,
                                  //   fontWeight: FontWeight.w600,
                                  //   Color: null,
                                  // ),
                                ],
                              ),
                            ),
                          ),
                          20.height,
                          ListView.builder(
                            itemCount: settingsController
                                    .profileModuleIcons.length +
                                2, // +2 for PersonalInformation and TourGuide
                            shrinkWrap: true,
                            padding: EdgeInsets.symmetric(horizontal: 12.r),
                            physics: const BouncingScrollPhysics(),
                            itemBuilder: (BuildContext context, int index) {
                              if (index == 0) {
                                // First item: PersonalInformation widget
                                return PersonalInformation();
                              }

                              if (index == 6) {
                                return TourGuideWidget();
                              }
                              final adjustedIndex =
                                  index > 6 ? index - 2 : index - 1;
                              if (adjustedIndex < 0 ||
                                  adjustedIndex >=
                                      settingsController
                                          .profileModuleIcons.length) {
                                return const SizedBox.shrink();
                              }
                              final item = settingsController
                                  .profileModuleIcons[adjustedIndex];

                              bool isSMSPermission =
                                  item["moduleOptions"] == "smsPermission";
                              bool isNotificationPermission =
                                  item["moduleOptions"] ==
                                      "notificationPermission";
                              bool isEmailConsent =
                                  item["moduleOptions"] == "giveEmailConsent";
                              bool isDeleteAllData =
                                  item["moduleOptions"] == "deleteAllData";
                              bool isTourGuide =
                                  item["moduleOptions"] == "tourGuide";
                              bool isTester = currentUser.userType == "TESTER";

                              // Apply your condition to skip items
                              if (!isTester &&
                                  ((Platform.isAndroid && isEmailConsent) ||
                                      (Platform.isIOS && isSMSPermission) ||
                                      isDeleteAllData)) {
                                return const SizedBox.shrink();
                              }
                              if (isTourGuide) {
                                return const SizedBox.shrink();
                              }

                              return InkWell(
                                highlightColor: Colors.transparent,
                                splashColor: Colors.transparent,
                                radius: 0,
                                onTap: isNotificationPermission
                                    ? null
                                    : () {
                                        switch (item["moduleOptions"]) {
                                          case "settings":
                                            {
                                              Get.to(
                                                  () => const SettingsView());
                                              locator<UserTracing>().trace(
                                                  "",
                                                  ScreensTracing
                                                      .settingsScreen.name,
                                                  ScreensTracing
                                                      .settingsScreen
                                                      .action
                                                      .settingsScreenButton);
                                            }
                                            break;
                                          // case "Subscription Plans":
                                          //   Get.toNamed(Routes.SUBSCRIPTION_VIEW);
                                          //   break;
                                          case "privacyPolicy":
                                            settingsController
                                                .getPrivacyPolicies();
                                            break;
                                          case "termsAndConditions":
                                            settingsController.getTerms();
                                            break;
                                          // case "FAQs":
                                          //   settingsController.getFAQss();
                                          //   break;
                                          case "aboutUs":
                                            settingsController.getAboutTFMs();
                                            break;
                                          case "helpAndSupport":
                                            {
                                              locator<UserTracing>().trace(
                                                  "",
                                                  ScreensTracing.helpScreen,
                                                  ScreensTracing
                                                      .profileScreen
                                                      .action
                                                      .helpAndSupportButton);
                                              Get.to(() => const HelpView());
                                            }
                                            break;
                                          case "myReferral":
                                            {
                                              locator<UserTracing>().trace(
                                                  "",
                                                  ScreensTracing.inviteScreen,
                                                  ScreensTracing.profileScreen
                                                      .action.inviteButton);
                                              Get.to(() => const InviteView());
                                            }
                                            break;
                                          case "giveEmailConsent":
                                            settingsController
                                                .giveEmailConsent(context);
                                            break;
                                          case "smsPermission":
                                            settingsController
                                                .giveSMSPermission(context);
                                            break;
                                          case "requestToDeleteAccount":
                                            settingsController
                                                .showDeleteAccountDialog(
                                                    context);
                                            break;
                                          case "deleteAllData":
                                            settingsController
                                                .showDeleteAllDialog(context);
                                            break;
                                          case "signOut":
                                            settingsController
                                                .signOutUser(context);
                                            break;
                                          default:
                                            print("Unknown option selected");
                                        }
                                      },
                                child: Container(
                                  margin: EdgeInsets.only(bottom: 10.h),
                                  decoration: BoxDecoration(
                                    color: colors.blueColor.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                    // border: GradientBoxBorder(
                                    //   gradient: LinearGradient(
                                    //     colors: [
                                    //       colors.settingsGradientColor1,
                                    //       colors.settingsGradientColor2,
                                    //       colors.settingsGradientColor3,
                                    //       colors.settingsGradientColor4,
                                    //       colors.settingsGradientColor5,
                                    //       colors.settingsGradientColor6,
                                    //     ],
                                    //   ),
                                    //   width: 1.2.w,
                                    // ),
                                  ),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 10.w,
                                        vertical: isNotificationPermission
                                            ? 5.h
                                            : 15.h),
                                    decoration: BoxDecoration(
                                      border: Border(
                                        left: BorderSide(
                                          color: colors.settingsGradientColor1,
                                          width: 2.w,
                                        ),
                                      ),
                                      borderRadius: BorderRadius.circular(6.r),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          isNotificationPermission
                                              ? CrossAxisAlignment.center
                                              : CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Row(
                                            crossAxisAlignment:
                                                isNotificationPermission
                                                    ? CrossAxisAlignment.center
                                                    : CrossAxisAlignment.start,
                                            children: [
                                              Image.asset(
                                                item["imageUrl"],
                                                scale: 3.5,
                                                color: index != 5
                                                    ? AppTheme
                                                            .isLightTheme.value
                                                        ? colors.lightGreyColor
                                                        : colors.white
                                                    : null,
                                              ),
                                              20.width,
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    commonWidgets.mediumText(
                                                      text:
                                                          item["moduleOptions"]
                                                              .toString()
                                                              .tr,
                                                      Color: AppTheme
                                                              .isLightTheme
                                                              .value
                                                          ? colors.liteText
                                                          : colors.white,
                                                      fontSize: 14.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                    if (isEmailConsent) ...[
                                                      5.height,
                                                      Obx(
                                                        () => settingsController
                                                                .isSyncTimeLoading
                                                                .value
                                                            ? SizedBox(
                                                                width: 12,
                                                                height: 12,
                                                                child:
                                                                    CircularProgressIndicator(
                                                                  strokeWidth:
                                                                      1.5,
                                                                  color: colors
                                                                      .buttonGradient2
                                                                      .withOpacity(
                                                                          0.7),
                                                                ),
                                                              )
                                                            : commonWidgets
                                                                .mediumText(
                                                                text: settingsController
                                                                    .mailLastSyncTime
                                                                    .value,
                                                                Color: AppTheme
                                                                        .isLightTheme
                                                                        .value
                                                                    ? colors
                                                                        .liteText
                                                                        .withOpacity(
                                                                            0.7)
                                                                    : colors
                                                                        .white
                                                                        .withOpacity(
                                                                            0.7),
                                                                fontSize: 11.sp,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                      ),
                                                    ],
                                                    if (isSMSPermission) ...[
                                                      5.height,
                                                      // Commented out last sync time display
                                                      // Obx(
                                                      //   () => settingsController
                                                      //           .isSyncTimeLoading
                                                      //           .value
                                                      //       ? SizedBox(
                                                      //           width: 12,
                                                      //           height: 12,
                                                      //           child:
                                                      //               CircularProgressIndicator(
                                                      //             strokeWidth:
                                                      //                 1.5,
                                                      //             color: colors
                                                      //                 .buttonGradient2
                                                      //                 .withOpacity(
                                                      //                     0.7),
                                                      //           ),
                                                      //         )
                                                      //       : commonWidgets
                                                      //           .mediumText(
                                                      //           text: settingsController
                                                      //               .smsLastSyncTime
                                                      //               .value,
                                                      //           Color: AppTheme
                                                      //                   .isLightTheme
                                                      //                   .value
                                                      //               ? colors
                                                      //                   .liteText
                                                      //                   .withOpacity(
                                                      //                       0.7)
                                                      //               : colors.white
                                                      //                   .withOpacity(
                                                      //                       0.7),
                                                      //           fontSize: 11.sp,
                                                      //           fontWeight:
                                                      //               FontWeight
                                                      //                   .w400,
                                                      //         ),
                                                      // ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            if (isNotificationPermission)
                                              Obx(() => Transform.scale(
                                                    scale: 0.8,
                                                    child: Switch(
                                                      value: settingsController
                                                              .notificationPermissionStatus
                                                              .value ==
                                                          'GRANTED',
                                                      onChanged: (value) async {
                                                        await settingsController
                                                            .toggleNotificationPermission();
                                                      },
                                                      activeColor: colors.white,
                                                      inactiveThumbColor:
                                                          colors.white,
                                                      inactiveTrackColor: colors
                                                          .white
                                                          .withOpacity(0.15),
                                                      activeTrackColor: colors
                                                          .buttonGradient2,
                                                      trackOutlineColor:
                                                          WidgetStateProperty
                                                              .all(Colors
                                                                  .transparent),
                                                    ),
                                                  ))
                                            else if (isSMSPermission)
                                              Obx(() {
                                                final status =
                                                    settingsController
                                                        .smsPermissionStatus
                                                        .value;
                                                if (status.isEmpty) {
                                                  return SizedBox(
                                                    width: 16,
                                                    height: 16,
                                                    child:
                                                        CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: colors
                                                          .buttonGradient2,
                                                    ),
                                                  );
                                                } else if (status == 'ERROR') {
                                                  return commonWidgets
                                                      .mediumText(
                                                    text: LocaleKeys
                                                        .permissionError.tr,
                                                    Color: Colors.red,
                                                    fontSize: 12.sp,
                                                  );
                                                } else {
                                                  return commonWidgets
                                                      .mediumText(
                                                    text: status.toUpperCase() ==
                                                            'GRANTED'
                                                        ? LocaleKeys
                                                            .permissionGranted
                                                            .tr
                                                        : LocaleKeys
                                                            .permissionDenied
                                                            .tr,
                                                    Color:
                                                        status.toUpperCase() ==
                                                                'GRANTED'
                                                            ? colors
                                                                .buttonGradient2
                                                            : Colors.red,
                                                    fontSize: 12.sp,
                                                    fontWeight: FontWeight.w600,
                                                  );
                                                }
                                              })
                                            else
                                              Icon(
                                                Icons.arrow_forward_ios,
                                                size: 16,
                                                color:
                                                    AppTheme.isLightTheme.value
                                                        ? colors.lightGreyColor
                                                        : colors.white
                                                            .withOpacity(0.7),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          10.height,
                          Center(
                            child: FutureBuilder<PackageInfo>(
                              future: PackageInfo.fromPlatform(),
                              builder: (context, snapshot) {
                                if (snapshot.hasData) {
                                  final packageInfo = snapshot.data!;
                                  return commonWidgets.mediumText(
                                    text: "version".tr +
                                        " ${packageInfo.version}-${packageInfo.buildNumber}",
                                    Color: AppTheme.isLightTheme.value
                                        ? colors.liteText
                                        : colors.white,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  );
                                } else {
                                  return const SizedBox.shrink();
                                }
                              },
                            ),
                          ),
                          10.height,
                        ],
                      ),
                    ),
                  )),
            ),
          ),
        );
      },
    );
  }
}
