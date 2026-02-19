
import '../common_widgets/loader.dart';
import 'toasts.dart';

CustomValidation customValidation = CustomValidation();

class CustomValidation {
  Future<bool> emailValidate({required String email}) async {
    bool isValidated = false;
    if (email.isEmpty) {
      Toasty.showGeneralToast(message: 'Please Enter Email');
    } else if (!RegExp(
            r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
        .hasMatch(email)) {
      Toasty.showGeneralToast(message: 'Please Enter Valid Email');
    } else {
      isValidated = true;
    }
    return isValidated;
  }

  Future<bool> passwordValidate({required String password}) async {
    bool isValidated = false;
    if (password.isEmpty) {
      customLoader.showToast();
    } /*else if (!RegExp(
            r"^(?=^.{8,}$)((?=.*\d)|(?=.*\W+))(?![.\n])(?=.*[A-Z])(?=.*[a-z]).*$")
        .hasMatch(password)) {
      print("Please Enter Valid Password");
    }*/
    else {
      isValidated = true;
    }
    return isValidated;
  }

  Future<bool> otpValidate({required String otp}) async {
    bool isValidated = false;
    if (otp.isEmpty) {
      Toasty.showGeneralToast(message: 'Please Enter OTP');
    } else if (otp.length < 4) {
      Toasty.showGeneralToast(message: 'Please Enter Valid OTP');
    } else {
      isValidated = true;
    }
    return isValidated;
  }

  Future<bool> phoneValidate({required String phone}) async {
    bool isValidated = false;
    if (phone.isEmpty) {
      Toasty.showGeneralToast(message: 'Please Enter Phone Number');
    } else if (phone.length < 10) {
      Toasty.showGeneralToast(
          message: 'Please Enter A Valid Phone Number of 10 Digits');
    } else {
      isValidated = true;
    }
    return isValidated;
  }

// Future<bool> otpValidate({required String otp}) async {
//   bool isValidated = false;
//   if (otp.isEmpty) {
//     print("Please Enter OTP");
//   } else if (otp.length < 4) {
//     print("Please Enter Valid OTP");
//   } else {
//     isValidated = true;
//   }
//   return isValidated;
// }
}
