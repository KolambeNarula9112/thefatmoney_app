import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/network/api_config.dart';
import '../../core/network/api_service.dart';
import '../../core/network/app_url.dart';
import '../../modules/Settings/controllers/settings_controller.dart';
import '../../modules/loan/model/state_model.dart';
import '../../utils/common_widgets/loader.dart';
import '../../utils/storage/prefs_key.dart';
import '../models/users/user_model.dart';

GoogleSignIn _googleSignIn = GoogleSignIn(
  scopes: [
    'email',
    'https://www.googleapis.com/auth/userinfo.profile',
  ],
);

class AuthService {
  static Future<dynamic> sendOtp({required String mobile}) async {
    try {
      var result = await ApiService.post(
        AppUrl.sendOtp,
        header: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'x-auth-key':
              '6dcb7b9d2c3f45e9833e1c7e517b2e2adf22e01a3dc759f4c10f2baf2cb3e1b4',
        },
        isAuthRequest: true,
        data: {"mobile": mobile},
      );

      dynamic data = result.data;

      // If response is a raw string, attempt JSON decoding
      if (data is String) {
        try {
          data = jsonDecode(data);
        } catch (_) {
          // If not JSON, treat the raw string as an error message
          throw data;
        }
      }

      // successful response
      if (data is Map && data["status"] == 200) {
        return data;
      }

      // Handle error response
      throw data is Map
          ? (data["message"] ?? data.toString())
          : data.toString();
    } catch (e) {
      // Return the actual error as a string to avoid type issues
      throw e.toString();
    }
  }

  static Future<dynamic> verifyOtp({
    required String mobile,
    required String otp,
  }) async {
    try {
      var result = await ApiService.post(
        isLoading: false,
        AppUrl.verifyOtp,
        isAuthRequest: true,
        header: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'x-auth-key':
              '6dcb7b9d2c3f45e9833e1c7e517b2e2adf22e01a3dc759f4c10f2baf2cb3e1b4',
        },
        data: {
          "mobile": mobile,
          "otp": otp,
          if (box.read("referredBy") != null && box.read("referredBy") != "")
            "referredBy": box.read("referredBy"),
        },
      );

      dynamic data = result.data;

      // If response is a raw string, attempt JSON decoding
      if (data is String) {
        try {
          data = jsonDecode(data);
        } catch (_) {
          // If not JSON, treat the raw string as an error message
          throw data;
        }
      }

      // Handle successful response
      if (data is Map && data["status"] == 200) {
        await box.write(PrefsKey.userToken, data["token"]);
        return data;
      }

      // Handle error response from API
      throw data is Map
          ? (data["message"] ?? "Something went wrong")
          : "Something went wrong";
    } catch (e) {
      // Return the actual error as a string to avoid type issues
      throw e.toString();
    }
  }

  static Future<bool> login({required dynamic data}) async {
    try {
      var result = await ApiService.post(AppUrl.login,
          data: data, isAuthRequest: true, withoutHeader: true);
      print("wfshbhsbd ${result.data}");
      if (result.statusCode == 200) {
        await box.write(PrefsKey.userToken, result.data);
        return true;
      } else {
        customLoader.stopLoader();
        return false;
      }
    } catch (e) {
      customLoader.stopLoader();
      rethrow;
    }
  }

  static Future<bool> signup({required dynamic data}) async {
    var result = await ApiService.post(AppUrl.signUp,
        data: data, isAuthRequest: true, withoutHeader: true);
    if (result.statusCode == 200) {
      await box.write(PrefsKey.userToken, result.data);
      return true;
    } else {
      return false;
    }
  }

  static Future<bool> signupWithGoogle() async {
    await _googleSignIn.signOut();
    GoogleSignInAccount? googleSignInAccount = await _googleSignIn.signIn();
    if (googleSignInAccount != null) {
      GoogleSignInAuthentication googleSignInAuthentication =
          await googleSignInAccount.authentication;
      AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleSignInAuthentication.accessToken,
          idToken: googleSignInAuthentication.idToken);

      final fbcredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      String? token = await fbcredential.user!.getIdToken();
      String? accessToken = googleSignInAuthentication.accessToken;

      String email = googleSignInAccount.email;
      if (token.toString() != "null" || token != "") {
        var response = await ApiService.post(AppUrl.googleSignUp,
            isAuthRequest: true,
            data: {
              "email": email,
              "isGoogleAuthPresent": false, //backend -told
              "googleOAuthToken": {
                "id_token": token,
                "access_token": accessToken
              },
              "invitationToken": null,
              "tenantId": box.read(PrefsKey.tenantId)
            });
        if (response.statusCode == 200) {
          return true;
        } else {
          throw response.data.toString();
        }
      } else {
        return false;
        throw Exception("Google token null exception");
      }
    } else {
      customLoader.stopLoader();
      print("user cancelled google sign in");
      return false;
    }
  }

  static Future<bool> deleteAccount() async {
    String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
    dynamic currentUserJson = jsonDecode(currentUserStr);
    UserModel currentUser = UserModel.fromJson(currentUserJson);
    var result = await ApiService.post(AppUrl.deleteAccount, data: {
      "description": "Please remove my account. ",
      "userId": currentUser.id,
      "phone": currentUser.phoneNumber,
      "email": currentUser.email
    });
    if (!checkSuccessCase(result)) {
      return false;
    }
    return true;
  }

  static Future<bool> deleteAllData() async {
    final tenantId = box.read(PrefsKey.tenantId);
    var result = await ApiService.delete(
      "tenant/$tenantId${AppUrl.deleteAllData}",
      isAuthRequest: true,
    );
    if (!checkSuccessCase(result)) {
      return false;
    }
    return true;
  }

  static Future<UserModel?> getUserDetails() async {
    try {
      var result = await ApiService.get(
        AppUrl.getUser,
        quiet: true,
        isAuthRequest: true,
      );
      if (!checkSuccessCase(result)) {
        return null;
      }

      UserModel? userModel;

      try {
        userModel = UserModel.fromJson(result.data);
      } catch (e, stackTrace) {
        return null;
      }

      await box.write(PrefsKey.tenantId, userModel.tenants[0].tenant.tenantId);
      await box.write(PrefsKey.user, userModel.userModelId);
      await box.write(PrefsKey.settings, result.data['settings']);
      String userStr = jsonEncode(userModel.toJson());
      await box.write(PrefsKey.currentUser, userStr);

      return userModel;
    } catch (e, stackTrace) {
      return null;
    }
  }

  static Future<bool> updateUser({required Map<String, dynamic> data}) async {
    print("difudvegwhdsg $data");
    var result = await ApiService.put(AppUrl.updateUser,
        data: data, quiet: true, isAuthRequest: true);
    print("fjdsfsdfhbdjsjhs ${result.data}");
    print("ADFSDFDSFDFDAS ${result.statusCode}");
    if (!checkSuccessCase(result)) {
      return false;
    } else {
      final data = await getUserDetails();
      if (data != null) {
        return true;
      } else {
        return false;
      }
    }
  }

  static Future<bool> changePasscode({
    required String oldPasscode,
    required String newPasscode,
  }) async {
    try {
      final payload = {
        "oldPasscode": oldPasscode,
        "newPasscode": newPasscode,
      };

      final result = await ApiService.put(
        'auth/change-passcode',
        data: payload,
        isAuthRequest: true,
        quiet: true,
      );

      if (result.statusCode == 200) {
        return true;
      }
      return false;
    } catch (e) {
      throw e.toString();
    }
  }

  static Future<bool> setPasscode({required Map<String, dynamic> data}) async {
    customLoader.stopLoader();
    var result = await ApiService.post("auth/set-passcode",
        data: data, isAuthRequest: true);
    if (!checkSuccessCase(result)) {
      return false;
    } else {
      return true;
      //// already called in updatePasscodeSettings , no need to call here
      // final data = await getUserDetails();
      // if (data != null) {
      //   return true;
      // } else {
      //   return false;
      // }
    }
  }

  static Future<bool> getEmailConsent(
      {required Map<String, dynamic> data}) async {
    customLoader.stopLoader();
    var result = await ApiService.post("auth/oauth2callback",
        data: data, isAuthRequest: true, isLoading: false);
    if (!checkSuccessCase(result)) {
      customLoader.stopLoader();
      return false;
    } else {
      SettingsController settingsController = Get.find<SettingsController>();
      settingsController.userModel.value = await AuthService.getUserDetails();
      settingsController.userModel.refresh();
      settingsController.updateSyncTimes();
      customLoader.stopLoader();
      return true;
    }
  }

  static Future<bool> verifyPasscode(
      {required Map<String, dynamic> data}) async {
    customLoader.stopLoader();
    var result = await ApiService.post("auth/verify-passcode",
        data: data, isAuthRequest: true);
    if (!checkSuccessCase(result)) {
      return false;
    } else {
      return true;
      // getUserDetails this fun already called in updatePasscodeSettings fun
      // final data = await getUserDetails();
      // if (data != null) {
      //   return true;
      // } else {
      //   return false;
      // }
    }
  }

  //added the state list
  static Future<List<StatesCitiesModel>> getStatesAndCities() async {
    try {
      final tenantId = box.read(PrefsKey.tenantId);
      final apiUrl = AppUrl.getStatesAndCities(tenantId.toString());

      final result = await ApiService.get(apiUrl, isLoanRequest: true);
      if (result.statusCode == 200) {
        List<dynamic> responseList = result.data;
        return responseList
            .map((item) => StatesCitiesModel.fromJson(item))
            .toList();
      } else {
        throw Exception('Failed to load states and cities');
      }
    } catch (e) {
      print("Error fetching states and cities: $e");
      throw e;
    }
  }
}

class TenantService {
  static Future<UserModel?> getTenantDetails() async {
    customLoader.stopLoader();
    var result = await ApiService.get(AppUrl.getTenant, quiet: true);
    if (!checkSuccessCase(result)) {
      return null;
    }
    UserModel? userModel = UserModel.fromJson(result.data);

    return userModel;
  }
}
