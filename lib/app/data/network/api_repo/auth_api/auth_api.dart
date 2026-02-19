import 'dart:convert';

import 'package:dio/src/response.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/network/api_config.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/app_url.dart';
import '../../../../utils/common_widgets/loader.dart';
import '../../../../utils/storage/prefs_key.dart';
import '../../../models/subscription/subscription_plan_model.dart';
import '../../../models/subscription/user_subscription_model.dart';
import '../../../models/users/user_model.dart';

AuthServiceCall authServiceCall = AuthServiceCall();

GoogleSignIn _googleSignIn = GoogleSignIn(
  scopes: [
    'email',
    'https://www.googleapis.com/auth/userinfo.profile',
  ],
);

class AuthServiceCall {
  Future<dynamic> sendOtp({required String mobile}) async {
    try {
      var result = await ApiService.post(AppUrl.sendOtp,
          header: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'x-auth-key':
                '6dcb7b9d2c3f45e9833e1c7e517b2e2adf22e01a3dc759f4c10f2baf2cb3e1b4',
          },
          isAuthRequest: true,
          data: {"mobile": mobile});
      if (result.data["status"] == 200) {
        return result.data;
      } else {
        throw Exception(result.data["message"]);
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> verifyOtp(
      {required String mobile, required String otp}) async {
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
            "otp": otp
          });
      if (result.data["status"] == 200) {
        await box.write(PrefsKey.userToken, result.data["token"]);
        return result.data;
      } else {
        throw result.data["message"];
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> login({required dynamic data}) async {
    try {
      var result = await ApiService.post(AppUrl.login,
          data: data, isAuthRequest: true, withoutHeader: true);
      print("wfshbhsbd ${result.data}");
      if (result.statusCode == 200) {
        await box.write(PrefsKey.userToken, result.data);
        return true;
      } else {
        return false;
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> signup({required dynamic data}) async {
    var result = await ApiService.post(AppUrl.signUp,
        data: data, isAuthRequest: true, withoutHeader: true);
    if (result.statusCode == 200) {
      await box.write(PrefsKey.userToken, result.data);
      return true;
    } else {
      return false;
    }
  }

  Future<bool> signupWithGoogle() async {
    GoogleSignInAccount? googleSignInAccount = await _googleSignIn.signIn();

    GoogleSignInAuthentication googleSignInAuthentication =
        await googleSignInAccount!.authentication;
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
            "isGoogleAuthPresent": false, // backend -told
            "googleOAuthToken": {
              "id_token": token,
              "access_token": accessToken
            },
            "invitationToken": null,
            "tenantId": null
          });
      if (response.statusCode == 200) {
        final url = response.data["redirectUrl"].toString();
        //TODO: skipping consent for email read for now
        // if (await canLaunchUrl(Uri.parse(url))) {
        // await launchUrl(
        //   Uri.parse(url),
        //   mode: LaunchMode.inAppBrowserView,
        // );
        // }
        await box.write(PrefsKey.userToken, response.data["token"]);
        return true;
      } else {
        return false;
        throw Exception(response.data.toString());
      }
    } else {
      return false;
      throw Exception("Google token null exception");
    }
  }

  Future<bool> deleteAccount() async {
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

  Future<UserModel?> getUserDetails() async {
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

  Future<bool> updateUser({required Map<String, dynamic> data}) async {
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

  Future<bool> setPasscode({required Map<String, dynamic> data}) async {
    customLoader.stopLoader();
    var result = await ApiService.post("auth/set-passcode", data: data);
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

  Future<bool> verifyPasscode({required Map<String, dynamic> data}) async {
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

  Future<Map<String, dynamic>?> sendForgotPasscodeOtp() async {
    final userId = box.read(PrefsKey.tenantId);
    try {
      Response result = await ApiService.post(
        "tenant/$userId/send-forgot-passcode-otp",
        data: {},
        isAuthRequest: true,
      );

      if (result.data is Map<String, dynamic>) {
        return result.data;
      } else {
        return null;
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> verifyOtpAndSetPasscode({
    required String otp,
    required String newPasscode,
  }) async {
    final userId = box.read(PrefsKey.tenantId);
    try {
      Response result = await ApiService.post(
        "tenant/$userId/verify-otp-and-set-passcode",
        data: {
          "data": {
            "otp": otp,
            "newPasscode": newPasscode,
          }
        },
        isAuthRequest: true,
      );

      if (result.data is Map<String, dynamic>) {
        return result.data;
      } else {
        return null;
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<SubscriptionPlanModel?> getSubscriptionPlans() async {
    customLoader.stopLoader();
    final tenant = box.read(PrefsKey.tenantId);
    var result = await ApiService.get(
        "tenant/$tenant/${AppUrl.subscriptionPlans}",
        quiet: true,
        isAuthRequest: true);
    if (!checkSuccessCase(result)) {
      return null;
    }
    SubscriptionPlanModel? subscriptionPlanModel =
        SubscriptionPlanModel.fromJson(result.data);

    return subscriptionPlanModel;
  }

  Future<UserSubscriptionPlanModel?> getUserSubscriptionPlan() async {
    customLoader.stopLoader();
    final tenant = box.read(PrefsKey.tenantId);
    var result = await ApiService.get(
        "tenant/$tenant/${AppUrl.usersubscriptionPlan}",
        quiet: true,
        isAuthRequest: true);
    if (!checkSuccessCase(result)) {
      return null;
    }
    if (result.data == null || result.data.isEmpty) {
      return null;
    }
    UserSubscriptionPlanModel? userSubscriptionPlanModel =
        UserSubscriptionPlanModel.fromJson(result.data);

    return userSubscriptionPlanModel;
  }
}

class TenantServices {
  Future<UserModel?> getTenantDetails() async {
    customLoader.stopLoader();
    var result = await ApiService.get(AppUrl.getTenant, quiet: true);
    if (!checkSuccessCase(result)) {
      return null;
    }
    UserModel? userModel = UserModel.fromJson(result.data);

    return userModel;
  }
}
