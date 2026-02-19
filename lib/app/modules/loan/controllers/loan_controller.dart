import 'dart:convert';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:thefatmoney/app/core/constants/tenant_id.dart';
import 'package:thefatmoney/app/data/models/attachment/attachment_credentials_model.dart';
import 'package:thefatmoney/app/data/models/attachment/attachment_model.dart';
import 'package:thefatmoney/app/modules/loan/widgets/confirm_loan_details_view.dart';

import '../../../../di/di.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/services/common_service.dart';
import '../../../data/models/loan/autocomplete_model.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../model/state_model.dart';
import '../model/user_details_model.dart';
import '../model/grouped_loan_model.dart';
import '../model/loan_plan_model.dart';
import '../model/tfm_score_model.dart';
import '../model/loan_purpose_model.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../core/network/api_service.dart';
import '../../../data/models/loan/loan_application_model.dart';
import '../../../data/models/loan/loan_installment_model.dart';
import '../../../data/models/users/user_model.dart';
import '../views/all_loan_view.dart';
import '../views/loan_application_screen.dart';
import '../views/loan_screen.dart';
import '../views/upcoming_installment_view.dart';
import '../widgets/kyc_view.dart';
import '../widgets/loan_banner_card.dart';
import '../widgets/loan_requirement_view.dart';
import '../widgets/applyloan/personal_details_view.dart';

class LoanController extends GetxController {
  // Variable to hold the list of Rows from getLoanPlan()

  var groupedLoan =
      Rx<GroupedLoanModel?>(null); // Rx variable to hold the grouped loan data

  // RxList<Rows> loanPlans = RxList<Rows>();
  Rx<LoanApplicationRow?> loanApplicationDetails =
      Rx<LoanApplicationRow?>(null);
  RxList<LoanPlanRows> loanPlans = RxList<LoanPlanRows>();
  RxList<LoanPurposeRows> loanPurposeList = RxList<LoanPurposeRows>();

  RxList<LoanApplicationRow> loanApplicationsList =
      RxList<LoanApplicationRow>();
  RxList<LoanInstallmentRow> upcomingInstallmentList =
      RxList<LoanInstallmentRow>();
  RxList<AutoCompleteItem> autoCompleteList = RxList<AutoCompleteItem>();
  Timer? _debounceTimer;
  Rx<Map<String, dynamic>> digioEsignData = Rx<Map<String, dynamic>>({});
  RxInt selectedTabIndex = 0.obs;
  RxBool isStackCardAutoPlayActive = true.obs;
  RxList<Widget> stackedCards =
      <Widget>[LoanBannerCard(), LoanBannerCard(), LoanBannerCard()].obs;
  var userDetailsModel = Rx<UserDetailsModel?>(null);
  RxList<StatesCitiesModel> statesList = <StatesCitiesModel>[].obs;
  RxString selectedState = ''.obs;
  RxBool isLoanPlanLoading = false.obs;
  RxBool isGroupedLoanLoading = false.obs;
  RxBool isLoanApplicationLoading = false.obs;
  RxBool isUpcomingInstallmentLoading = false.obs;
  Rx<TfmScoreModel?> tfmScoreModel = Rx<TfmScoreModel?>(null);
  RxBool isTfmScoreLoading = false.obs;
  RxString tfmScoreError = ''.obs;

  RxBool retriedOnce = false.obs;

  List<Widget> screens = <Widget>[
    LoanView(),
    LoanPlanScreen(),
    AllLoans(),
    UpcomingInstallmentView()
  ];

  changeTabIndex(int i, BuildContext context) {
    selectedTabIndex.value = i;
    // Get.off(() => screens[i]);
    // // Navigate to Second Screen
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(builder: (context) => screens[i]),
    // );
  }

  void clickHandler({UserModel? currentUser, required int index}) async {
    // Get the current user if not provided
    if (currentUser == null) {
      String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
      if (currentUserStr.isNotEmpty) {
        dynamic currentUserJson = jsonDecode(currentUserStr);
        currentUser = UserModel.fromJson(currentUserJson);
      } else {
        print("No current user found");
        return;
      }
    }

    // Check if KYC is verified
    if (currentUser.isKYCVerified ?? false) {
      // If KYC is verified, navigate to LoanRequirementsView
      print("KYC already verified, proceeding to loan requirements");
      final plan = loanPlans[index];
      locator<UserTracing>().trace("", ScreensTracing.loanRequirementScreen,
          "Loan Floating Button Tapped");
      Get.to(() => LoanRequirementsView(identifier: plan.identifier))
          ?.then((value) async {});
    } else {
      print("KYC not verified, navigating to KYC screen");
      locator<UserTracing>()
          .trace("", ScreensTracing.kycScreen, "Loan Floating Button Tapped");
      Get.to(() => KycScreen());
    }
  }

  Future<void> fetchStatesAndCities() async {
    try {
      var result = await AuthService.getStatesAndCities();
      statesList.assignAll(result);
      update();
    } catch (e) {
      print("Failed to fetch states and cities: $e");
    }
  }

  Future<void> getLoanApplicationsData({bool force = false}) async {
    try {
      if (force || loanApplicationsList.isEmpty) {
        String? loanIdLog = loanApplicationDetails.value?.id;
        String? tenantIdLog = box.read(PrefsKey.tenantId);
        String? currentUserStr = box.read(PrefsKey.currentUser) ?? "";
        String? userIdLog = "";
        if (currentUserStr.isNotEmpty) {
          dynamic currentUserJson = jsonDecode(currentUserStr);
          userIdLog = UserModel.fromJson(currentUserJson).id;
        }
        // print(
        //     "[DEBUG] tenantId: $tenantIdLog, loanId: $loanIdLog, userId: $userIdLog");

        isLoanApplicationLoading.value = true;
        List<LoanApplicationRow> result =
            await CommonService.getLoanApplications();
        isLoanApplicationLoading.value = false;
        loanApplicationsList.assignAll(result);
        update();
      }
    } catch (e) {
      print('Error fetching loan plans: $e');
    }
  }

  Future<bool> deleteLoanApplication({required String applicationId}) async {
    try {
      // print(
      //     "🗑️ Controller: Deleting loan application with ID: $applicationId");

      bool isDeleted = await CommonService.deleteLoanApplicationApi(
        applicationId: applicationId,
      );

      if (isDeleted) {
        // print("✅ Controller: Loan application deleted successfully");

        loanApplicationsList.removeWhere((app) => app.id == applicationId);
        await getLoanApplicationsData();

        return true;
      } else {
        // print("❌ Controller: Failed to delete loan application");
        return false;
      }
    } catch (e) {
      // print("❌ Controller: Error deleting loan application: $e");
      return false;
    }
  }

  Future<bool> updateLoanApplicationStatus(
      {required String applicationId, required String status}) async {
    try {
      // print("🔄 Controller: Updating loan application status to: $status");
      // print("📋 Controller: Application ID: $applicationId");
      bool isUpdated = await CommonService.updateLoanApplicationStatusApi(
        applicationId: applicationId,
        status: status,
      );

      if (isUpdated) {
        // print("✅ Controller: Loan application status updated successfully");
        int index =
            loanApplicationsList.indexWhere((app) => app.id == applicationId);
        if (index != -1) {
          loanApplicationsList[index].status = status;
        }
        await getLoanApplicationsData();

        return true;
      } else {
        // print("❌ Controller: Failed to update loan application status");
        return false;
      }
    } catch (e) {
      // print("❌ Controller: Error updating loan application status: $e");
      return false;
    }
  }

  Future<AttachmentCredentialsModel> getSecureStorageToken({
    required String storageId,
    required String fileName,
  }) async {
    try {
      // print(
      //     "[TOKEN] Getting token for file: $fileName and storageId: $storageId");
      String url =
          'tenant/$appTenantId/file/credentials?filename=$fileName&storageId=$storageId';
      var response = await ApiService.get(url, quiet: true);
      // print("[TOKEN] API call status: ${response.statusCode}");

      if (response.statusCode == 200) {
        AttachmentCredentialsModel creds =
            AttachmentCredentialsModel.fromJson(response.data);
        // print("[TOKEN] Received credentials successfully.");
        return creds;
      } else {
        // print("[TOKEN] Failed with message: ${response.statusMessage}");
        throw Exception(response.statusMessage);
      }
    } catch (e) {
      //print("[TOKEN] Exception occurred: $e");
      throw Exception(e.toString());
    }
  }

  confirmLoanApplicationData() async {
    try {
      final result = await CommonService.patchLoanApplicationConfirmDetails(
          loanApplicationDetails.value?.id ?? "");
      // Assign the result to the loanPlans variable
      update();
      // print('loanApplicationsList in loan plan ${loanApplicationsList}');
      return result;
    } catch (e) {
      print('Error fetching loan plans: $e');
    }
  }

  acceptLoanApplicationData({String? loanId}) async {
    try {
      String? applicationId = loanId ?? loanApplicationDetails.value?.id;

      if (applicationId == null || applicationId.isEmpty) {
        // print("No loan ID available for acceptance");
        return false;
      }

      //print(" Accepting loan application with ID: $applicationId");

      final result =
          await CommonService.patchLoanApplicationAccept(applicationId);

      update();

      return result;
    } catch (e) {
      // print(' Error accepting loan application: $e');
      return false;
    }
  }

  Future<void> uploadDocuments({required AttachmentModel bankStatement}) async {
    try {
      String? tenantId = box.read(PrefsKey.tenantId);
      String? loanAppId = loanApplicationDetails.value?.id;

      String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
      dynamic currentUserJson = jsonDecode(currentUserStr);
      UserModel currentUser = UserModel.fromJson(currentUserJson);

      // print("[DEBUG] tenantId: $tenantId");
      // print("[DEBUG] loanAppId: $loanAppId");
      // print("[DEBUG] userId: ${currentUser.id}");

      final url =
          'tenant/$tenantId/loan-application/$loanAppId/document-upload';

      Map<String, dynamic> bankStatementJson =
          Map<String, dynamic>.from(bankStatement.toJson());
      bankStatementJson['type'] = "bank-statement";

      final data = {
        "data": {
          "userId": currentUser.id,
          "documents": {
            "bankStatements": bankStatementJson,
          }
        }
      };

      // print("[API] Sending PATCH request to $url with data: $data");

      var response =
          await ApiService.patch(url, data: data, isLoanRequest: true);

      if (response.statusCode == 200) {
        //    print("[API] Document upload successful.");
        // Get.snackbar("Success", "Documents uploaded successfully.",
        //     backgroundColor: Colors.green, colorText: Colors.white);
        locator<UserTracing>().trace(
            "", ScreensTracing.confirmLoanDeatilScreen, "Submit Button Tapped");
        Get.to(() => ConfirmLoanDetailsView());
      } else {
        toast("Failed to upload documents");
      }

      // else {
      //   print("[API] Failed with status: ${response.statusMessage}");
      //   Get.snackbar("Error", "Failed to upload documents.",
      //       backgroundColor: Colors.red, colorText: Colors.white);
      // }
    } catch (e) {
      // print("[ERROR] Exception during document upload: $e");
      // Get.snackbar("Error", "An error occurred: $e",
      //     backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<Map<String, dynamic>?> fetchAndSetLoanApplicationDetails(
      {String? loanId}) async {
    try {
      String? applicationId;
      if (loanId != null && loanId.isNotEmpty) {
        applicationId = loanId;
      } else {
        applicationId = loanApplicationDetails.value?.id;
      }

      if (applicationId == null) {
        return {'error': 'No application ID found'};
      }

      final result =
          await CommonService.getLoanApplicationDetails(applicationId);
      if (result is Map<String, dynamic>) {
        final amount = result['amount'];
        if (amount != null) {
          print('Loan Amount: $amount');
        } else {
          print('Amount not found in loan details');
        }
        return result;
      } else if (result == true) {
        return {
          'error':
              'Details loaded but not displayed. Please check API response.'
        };
      } else {
        return {'error': 'Failed to load loan application details'};
      }
    } catch (e) {
      return {'error': 'Error loading loan application details: $e'};
    }
  }

  getLoanApplicationDetails({String? id}) async {
    try {
      final result = await CommonService.getLoanApplicationDetails(
          id ?? loanApplicationDetails.value?.id ?? "");
      //   print('the result is ${result}');
      loanApplicationDetails.value = LoanApplicationRow.fromJson(result);
      update();
      // print('loanApplicationsList in loan plan ${loanApplicationsList}');
      return result;
    } catch (e) {
      print('Error fetching loan plans: $e');
    }
  }

  updateUserDetails({required Map<String, dynamic> data, bool? quiet}) async {
    try {
      final userId = box.read(PrefsKey.tenantId);
      final result = await ApiService.patch("tenant/$userId/user/details",
          isAuthRequest: true, data: data, quiet: quiet ?? false);
      if (result.statusCode == 200) {
        return true;
      } else {
        return [];
      }
    } catch (e) {
      print(e.toString());
      return [];
    }
  }

  Future<UserDetailsModel?> getUserDetails() async {
    try {
      final userId = box.read(PrefsKey.tenantId);
      final result = await ApiService.get("tenant/$userId/user/details",
          quiet: true, isAuthRequest: true);
      if (result.statusCode == 200) {
        userDetailsModel.value = UserDetailsModel.fromJson(result.data);
        userDetailsModel.refresh();
        return userDetailsModel.value;
      } else {
        throw Exception("Something went wrong");
      }
    } catch (e) {
      throw Exception("Something went wrong");
    }
  }

  Future<Map<String, dynamic>> digioEsign(
      {String? amount, String? loanId}) async {
    try {
      final tenantId = box.read(PrefsKey.tenantId) ?? "";
      String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
      dynamic currentUserJson = jsonDecode(currentUserStr);
      UserModel currentUser = UserModel.fromJson(currentUserJson);

      // Use passed amount or fallback to stored amount
      final loanAmount = amount ?? loanApplicationDetails.value?.amount;
      final currentLoanId = loanId ?? loanApplicationDetails.value?.id;

      final Map<String, dynamic> requestData = {
        "identifier": currentUser.phoneNumber,
        "name": currentUser.fullName,
        "userId": currentUser.id,
        "phone": currentUser.phoneNumber,
        "amount": loanAmount,
        "loanId": currentLoanId,
      };
      final String endpoint = "tenant/$tenantId/loanAgreement/signDocument";
      print("@@@POST URL: $endpoint");
      print("@@POST Data: $requestData");
      final result = await ApiService.post(
        endpoint,
        isDigioRequest: true,
        data: requestData,
      );
      print("Response Status Code@@!: ${result.statusCode}");
      print("Response Body@@!: ${result.data}");
      if (result.statusCode == 200) {
        digioEsignData.value = result.data;
        digioEsignData.refresh();
        update();
        print('Loan Application Details: ${loanApplicationDetails}');
        return digioEsignData.value;
      } else {
        throw Exception(
            'Failed to fetch grouped loan data:${result.statusCode}');
      }
    } catch (e) {
      // print('Error fetching grouped loan data: $e');
      throw Exception('Failed to fetch grouped loan data@:$Error ');
    }
  }

  Future<Map<String, dynamic>> digioKyc() async {
    try {
      final userId = box.read(PrefsKey.tenantId);
      String currentUserStr = box.read(PrefsKey.currentUser) ?? "";
      dynamic currentUserJson = jsonDecode(currentUserStr);
      print("kyaa data aayayayay==>${currentUserStr}");
      UserModel currentUser = UserModel.fromJson(currentUserJson);
      final result = await ApiService.post("tenant/$userId/createKyc",
          isDigioRequest: true,
          data: {
            "identifier": currentUser.phoneNumber,
            "userId": currentUser.id,
            "templateName": "video",
          });
      print(currentUser.phoneNumber);

      print(currentUser.id);

      if (result.statusCode == 200) {
        digioEsignData.value = result.data;
        digioEsignData.refresh();
        update();
        return digioEsignData.value;
      } else {
        throw Exception('failed to fetch digio kyc data');
      }
    } catch (e) {
      print('Error fetching digio data: $e');
      throw Exception('Failed to fetch digio kyc data');
    }
  }

  Future<void> fetchGroupedLoan({bool force = false}) async {
    try {
      if (force || (groupedLoan.value == null)) {
        isGroupedLoanLoading.value = true;
        final userId = box
            .read(PrefsKey.tenantId); // Assuming 'box' is your storage utility
        final result = await ApiService.get(
            "tenant/$userId/grouped-loan-application",
            isLoanRequest: true);

        if (result.statusCode == 200) {
          groupedLoan.value = GroupedLoanModel.fromJson(result.data);
          // Update Rx variable with parsed data
          isGroupedLoanLoading.value = false;
          update();
          print('the grouped value is=>${groupedLoan}');
        } else {
          isGroupedLoanLoading.value = false;
          throw Exception('Failed to fetch grouped loan data');
        }
      }
    } catch (e) {
      isGroupedLoanLoading.value = false;
      print('Error fetching grouped loan data: $e');
      throw Exception('Failed to fetch grouped loan data');
    }
  }

  Future<void> getLoanPlan({bool force = false}) async {
    try {
      if (force || loanPlans.isEmpty) {
        isLoanPlanLoading.value = true;
        List<LoanPlanRows> result =
            await CommonService.getLoanPlans(limit: 100);
        result = result.where((plan) => plan.isActive == true).toList();
        result.sort((a, b) => (a.sequence ?? 0).compareTo(b.sequence ?? 0));
        loanPlans.assignAll(result);
        print('The loan plan response is: $loanPlans');
      }
    } catch (e) {
      print('Error fetching loan plans: $e');
    } finally {
      isLoanPlanLoading.value = false;
      update();
    }
  }

  Future<void> getLoanPurpose() async {
    try {
      List<LoanPurposeRows> result =
          await CommonService.getLoanPurposeApi(limit: 100);
      // Assign the result to the loanPlans variable
      // loanPurposeList.assignAll(result);
      // result.forEach((element) {
      //   loanPurposeList.add(element.name!);
      // });
      result.forEach((element) {
        loanPurposeList.add(element);
      });
      await box.write(PrefsKey.loanPurposeList, loanPurposeList);

      print('The loanpurpose list response is: ${loanPurposeList}');
    } catch (e) {
      print('Error fetching loan plans: $e');
    }
  }

  Future<void> fetchUpcomingLoan({bool force = false}) async {
    try {
      if (force || upcomingInstallmentList.isEmpty) {
        isUpcomingInstallmentLoading.value = true;
        List<LoanInstallmentRow> result =
            await CommonService.fetchUpcomingLoan();
        // Assign the result to the loanPlans variable
        isUpcomingInstallmentLoading.value = false;
        upcomingInstallmentList.assignAll(result);
        update();
        print('loanApplicationsList ${loanApplicationsList.toList()}');
      }
    } catch (e) {
      print('Error fetching loan plans: $e');
    }
  }

  Future<void> searchLoanPlans(String searchTerm) async {
    _debounceTimer?.cancel();

    if (searchTerm.isEmpty || searchTerm.trim().isEmpty) {
      autoCompleteList.clear();
      return;
    }

    _debounceTimer = Timer(Duration(milliseconds: 200), () async {
      await _performSearch(searchTerm.trim());
    });
  }

  //TO fetch TFM Score
  Future<void> fetchTfmScore({bool force = false}) async {
    try {
      if (force || tfmScoreModel.value == null) {
        isTfmScoreLoading.value = true;
        tfmScoreError.value = '';

        final tenantId = box.read(PrefsKey.tenantId) ?? "";
        final userStr = box.read(PrefsKey.currentUser) ?? "";
        if (userStr.isEmpty) {
          tfmScoreError.value = 'User not found';
          return;
        }

        final user = UserModel.fromJson(jsonDecode(userStr));
        if (user.id!.isEmpty) {
          tfmScoreError.value = 'User ID not available';
          return;
        }
        // print("Fetching TFM Score for tenantId: $tenantId, userId: ${user.id}");

        final result = await CommonService.getTfmScore(
          tenantId: tenantId,
          userId: user.id ?? "",
        );

        if (result != null) {
          tfmScoreModel.value = result;
          print("TFM Score fetched successfully: ${result.score}");
        } else {
          tfmScoreError.value = 'Score not available.';
        }
      }
    } catch (e) {
      tfmScoreError.value = 'Error fetching score';
      print('fetchTfmScore Exception: $e');
    } finally {
      isTfmScoreLoading.value = false;
    }
  }

  Future<void> _performSearch(String searchTerm) async {
    try {
      // print('🔍 Searching for: "$searchTerm"');

      List<AutoCompleteItem> result =
          await CommonService.getLoanPlanAutoCompleteApi(
        searchTerm: searchTerm,
      );

      autoCompleteList.assignAll(result);
      // print(
      //     '✅ AutoComplete results: ${autoCompleteList.length} items found for "$searchTerm"');

      // for (var item in result) {
      //   print('   - Plan ID: ${item.id}, Plan Name: ${item.label}');
      // }

      // if (result.isEmpty) {
      //   print('❌ No plans found matching "$searchTerm"');
      // }
    } catch (e) {
      // print('❌ Error fetching autocomplete results for "$searchTerm": $e');
      autoCompleteList.clear();
    }
  }

  getUserLoanDetails({bool force = false}) async {
    getLoanApplicationsData(force: force);
    getLoanPlan(force: force);
    fetchGroupedLoan(force: force);
    fetchUpcomingLoan(force: force);
    fetchTfmScore(force: force);
  }

  @override
  void onInit() {
    // getLoanApplicationsData();
    // getLoanPlan();
    // fetchGroupedLoan();
    // fetchUpcomingLoan();
    // fetchTfmScore();
    super.onInit();
  }

  // Future<void> getLoanPlan() async {
  //   try {
  //     List<Rows> result = await commonApis.getLoanPlans(limit: 100);
  //     // Assign the result to the loanPlans variable
  //     loanPlans.assignAll(result);
  //     print('The loan response is: ${loanPlans}');
  //   } catch (e) {
  //     print('Error fetching loan plans: $e');
  //   }
  // }

  // void changeSelectedIndex(int index) {
  //   SelectedIndex.value = index;
  // }

  // RxInt SelectedIndex = 0.obs;
  // RxList<String> BottomIcons = <String>[
  //   AssetUrl.dashBoard,
  //   AssetUrl.transaction,
  // ].obs;
  // RxList<String> bottomNames = <String>[
  //   "dashBoard".tr,
  //   "ALL LOANS".tr,
  // ].obs;

  // RxList<Widget> Screens = <Widget>[
  //   LoanPlanScreen(),
  //   AllLoans(),
  // ].obs;

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    super.onClose();
  }

  Future<bool> postTfmScore(Map<String, dynamic> requestData) async {
    try {
      isTfmScoreLoading.value = true;
      tfmScoreError.value = '';
      final tenantId = box.read(PrefsKey.tenantId) ?? "";
      final endpoint = "tenant/$tenantId/TFMScore-report";
      final response = await ApiService.post(endpoint,
          data: requestData, isLoanRequest: true);
      // print('TFM Score API response: ${response.data}');
      // print('TFM Score API request: ${requestData}');
      if (response.statusCode == 200) {
        tfmScoreModel.value = TfmScoreModel.fromJson(response.data);
        return true;
      } else {
        tfmScoreError.value = 'Failed to generate score.';
        return false;
      }
    } catch (e) {
      // tfmScoreError.value = 'Error generating score';
      // print('postTfmScore Exception: $e');
      return false;
    } finally {
      isTfmScoreLoading.value = false;
    }
  }
}
