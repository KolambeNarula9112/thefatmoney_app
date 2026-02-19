import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/get_navigation.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:thefatmoney/app/data/models/users/user_model.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';
import 'package:thefatmoney/app/utils/common_widgets.dart';

import '../../../di/di.dart';
import '../../core/network/api_service.dart';
import '../../modules/flightMode/view/no_internet_view.dart';
import '../../modules/loan/model/all_loan_detail_model.dart';
import '../../modules/loan/model/grouped_loan_model.dart';
import '../../modules/loan/model/loan_plan_model.dart';
import '../../modules/loan/model/loan_purpose_model.dart';
import '../../modules/loan/model/notification_model.dart';
import '../../utils/storage/prefs_key.dart';
import '../../utils/tracing/user_tracing.dart';
import '../../utils/tracing/user_tracing_screens_name.dart';
import '../models/loan/installment_list_model.dart';
import '../models/loan/loan_application_model.dart';
import '../models/loan/loan_installment_model.dart';
import '../models/loan/autocomplete_model.dart';
import '../models/wallet/budget_model.dart';
import '../models/wallet/categories_model.dart';
import '../../modules/loan/model/tfm_score_model.dart';

class CommonService {
  static Future<List<CategoryRow>> categories({
    required dynamic limit,
    offset,
    orderBy,
    bool? quiet,
  }) async {
    try {
      final userId = box.read(PrefsKey.tenantId);

      if (userId == null) {
        print("❌ Error: userId is null");
        return [];
      }

      Response result = await ApiService.get(
        "tenant/$userId/category",
        queryParameters: {
          "orderBy": orderBy,
          "limit": limit,
          "offset": offset,
        },
        quiet: quiet ?? false,
      );

      print("✅ Status Code: ${result.statusCode}");
      print(
          "✅ Response Body: ${const JsonEncoder.withIndent('  ').convert(result.data ?? result.data)}");

      print("result data is ${result.statusCode}${result.statusMessage}");

      if (result.statusCode == 200) {
        CategoriesModel categoriesModel = CategoriesModel.fromJson(result.data);
        return categoriesModel.rows;
      } else {
        return [];
      }
    } catch (e) {
      print("❌ Exception caught: ${e.toString()}");
      return [];
    }
  }

/*************  ✨ Windsurf Command ⭐  *************/
  /// Submits a Help & Support ticket for the given tenant and user with the given query, product type, and screenshot attachments.
  ///
  /// Returns a full [Response] object, so the caller can decide how to handle the response.
  ///
  /// If the request fails due to a network error (e.g. no internet), it will show a retry screen.
  /// If the request fails due to an API error, it will return a 500 error response with a JSON body containing the error message.
  /// If an unexpected error occurs, it will return a 500 error response with a JSON body containing a generic error message.
/*******  414d1ab5-b86f-47f1-a86a-064660e05b2c  *******/ static Future<Response>
      postHelpAndSupport({
    required String tenantId,
    required String userId,
    required String productType,
    required String query,
    required List<Map<String, dynamic>> screenShots,
  }) async {
    final data = {
      "data": {
        "userId": userId,
        "productType": productType,
        "query": query,
        "screenShots": screenShots,
        "status": "open",
      }
    };

    debugPrint("📤 Sending Help & Support Request: ${data.toString()}");

    try {
      final Response response = await ApiService.post(
        "tenant/$tenantId/helpandsupport",
        data: data,
        isAuthRequest: true,
        isLoading: true,
      );

      debugPrint("✅ Help & Support Response: ${response.statusCode}");
      debugPrint("Response Data: ${response.data}");

      // Don't show toast here — let controller decide UI feedback
      return response; // Return full response
    } on DioException catch (e) {
      debugPrint("DioException in Help & Support: ${e.message}");

      if (e.error is SocketException) {
        // Show retry screen only if disconnected
        Get.to(
          () => NoInternetView(
            onRetry: () async {
              locator<UserTracing>().trace(ScreensTracing.backButton,
                  ScreensTracing.backButton, ScreensTracing.backButton);
              Get.back(); // Close NoInternetView
              await postHelpAndSupport(
                tenantId: tenantId,
                userId: userId,
                productType: productType,
                query: query,
                screenShots: screenShots,
              );
            },
          ),
        );
      }

      // Re-throw or return error response
      return Response(
        requestOptions: RequestOptions(path: ''),
        statusCode: 500,
        //  statusCode: "Network error",
        data: {"error": "No internet or API error"},
      );
    } catch (e, stackTrace) {
      debugPrint("Unexpected error: $e");
      debugPrintStack(stackTrace: stackTrace);
      return Response(
        requestOptions: RequestOptions(path: ''),
        statusCode: 500,
        data: {"error": "Internal error"},
      );
    }
  }

  static Future<bool> addCategories({
    required Map<String, dynamic> data,
    bool? quiet,
  }) async {
    final userId = box.read(PrefsKey.tenantId);

    // print("!!!!!!!!!!!!!User ID: $userId");
    // print(
    //  "!!!!!!!!!!!!!!Sending data to API:\n${const JsonEncoder.withIndent('  ').convert(data)}");

    Response? result;

    if (quiet == null || quiet == false) {
      result = await ApiService.post("tenant/$userId/category",
          data: data, isLoading: false);
    } else {
      result = await ApiService.post("tenant/$userId/category",
          data: data, isLoading: false);
    }

    if (result != null) {
      // print("!!!!!!!!!!!!!!Response status: ${result.statusCode}");
      // print("!!!!!!!!!!!!!!Response body: ${result.data}");

      if (result.statusCode == 400) {
        if (result.data is Map && result.data['message'] != null) {
          errorMessage = result.data['message'].toString();
        } else if (result.data is String) {
          errorMessage = result.data;
        }
        toast(errorMessage);
      }
    } else {
      // print("!!!!!!!!!!!!!!No response received from API.");
    }

    return result?.statusCode == 200;
  }

  static Future<LoanApplicationRow?> postLoanApplications(
      {required Map<String, dynamic> data}) async {
    final userId = box.read(PrefsKey
        .tenantId); // Assuming you have a box variable for storing user preferences
    Response response = await ApiService.post("tenant/$userId/loan-application",
        isLoanRequest: true, data: data);

    if (response.statusCode == 200) {
      // If response is successful (status code 200), parse the JSON response into your model
      try {
        return LoanApplicationRow.fromJson(response.data);
      } catch (e) {
        print("Error parsing response: $e");
        return null; // Return null or handle the error as per your requirement
      }
    } else {
      // Handle other status codes if needed
      print("Error - Status Code: ${response.statusCode}");
      return null; // Return null or handle the error as per your requirement
    }
  }

  static Future<List<Map<String, dynamic>>> getBankList({bool? quiet}) async {
    try {
      final userId = box.read(PrefsKey.tenantId);
      if (userId == null) {
        return [];
      }

      Response result = await ApiService.get(
        "tenant/$userId/lookups",
        quiet: quiet ?? false,
      );

      if (result.statusCode == 200) {
        List<Map<String, dynamic>> bankList = [];

        // if (result.data != null) {
        //   if (result.data['BANK_LIST'] != null) {
        //     bankList = List<String>.from(result.data['BANK_LIST']);
        //   } else if (result.data is List) {
        //     bankList = List<String>.from(result.data);
        //   }
        // }

        if (result.data != null) {
          if (result.data['banksV2'] != null) {
            bankList = List<Map<String, dynamic>>.from(result.data['banksV2']);
          } else if (result.data is List) {
            bankList = List<Map<String, dynamic>>.from(result.data);
          }
        }

        return bankList;
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  // Future<PostLoanApplicationModel> postLoanApplications({required Map<String, dynamic> data}) async {
  //   final userId = box.read(PrefsKey.userId);
  //   Response result =
  //   await ApiService.postBorrower("tenant/$userId/loan-application", data: data);
  //   if (result.statusCode == 200) {
  //     return true;
  //   } else {
  //     return false;
  //   }
  //   // if (!checkSuccessCase(result.statusCode)) {
  //   //   return false;
  //   // }
  //   // print(result?.data);
  //   // //
  // }

  static Future<bool> updateCategories(
      {required Map<String, dynamic> data, id}) async {
    final userId = box.read(PrefsKey.tenantId);
    Response result = await ApiService.put(
      "tenant/$userId/category/$id",
      data: data,
    );
    if (result.statusCode == 200) {
      return true;
    } else {
      return false;
    }
    // if (!checkSuccessCase(result.statusCode)) {
    //   return false;
    // }
    // print(result?.data);
    // //
  }

  // update loan application from approved to granted in loan section
  static Future<bool> grantLoanApplication(
      {required Map<String, dynamic> data, required id}) async {
    final userId = box.read(PrefsKey.tenantId);
    Response result = await ApiService.put(
      "tenant/$userId/loan-application/$id",
      isLoanRequest: true,
      data: data,
    );
    print('the result is+=> ${result.statusCode}');
    if (result.statusCode == 200) {
      return true;
    } else {
      return false;
    }
    // if (!checkSuccessCase(result.statusCode)) {
    //   return false;
    // }
    // print(result?.data);
    // //
  }

  static Future<bool> deleteCategories({required String id}) async {
    final userId = box.read(PrefsKey.tenantId);
    Response result =
        await ApiService.delete("tenant/$userId/category?ids%5B%5D=$id");
    if (result.statusCode == 200) {
      return true;
    } else {
      return false;
    }
    // if (!checkSuccessCase(result.statusCode)) {
    //   return false;
    // }
    // print(result?.data);
    // //
  }

  static Future<List<BudgetRow>> getBudgets(
      {required dynamic limit,
      offset,
      orderBy,
      String? group,
      var startDate,
      var endDate,
      bool isIncludedPrevious = false}) async {
    final userId = box.read(PrefsKey.tenantId);
    Response result =
        await ApiService.get("tenant/$userId/reports/user-budget/distribution",
            queryParameters: {
              "orderBy": orderBy,
              "limit": limit,
              "offset": offset,
              "filter[startDate]": startDate,
              "filter[endDate]": endDate,
              "group": group
            },
            quiet: true);
    print("getBudgets ${result.data}");
    if (result.statusCode == 200) {
      BudgetModel budgetModel = BudgetModel.fromJson(result.data);
      return budgetModel.rows ?? [];
    } else {
      return [];
    }

    // if (!checkSuccessCase(result.statusCode)) {
    //   return false;
    // }
    // print(result?.data);
    // //
  }

  static Future<bool> addBudget({required Map<String, dynamic> payLoad}) async {
    final userId = box.read(PrefsKey.tenantId);
    Response result = await ApiService.post("tenant/$userId/user-budget",
        isLoading: false, data: payLoad);
    print("sdfssfsd ${result.data}");
    if (result.statusCode == 200) {
      return true;
    } else {
      commonWidgets.showCustomToast(
        Get.context!,
        message: result.data,
        icon: Icon(Icons.info, color: colors.white),
        iconBackgroundColor: colors.blueColor,
        backgroundColor: colors.utilityToastColor,
      );
      // toast("Budget is already exists with same time-frame and category.");
      return false;
    }
  }

  static Future<bool> addMultipleBudget(
      {required Map<String, dynamic> payLoad}) async {
    final userId = box.read(PrefsKey.tenantId);
    Response result = await ApiService.post(
        "tenant/$userId/user-budget-multiple",
        data: payLoad);
    print("sdfssfsd ${result.data}");
    if (result.statusCode == 200) {
      return true;
    } else {
      return false;
    }
    // if (!checkSuccessCase(result.statusCode)) {
    //   return false;
    // }
    // print(result?.data);
    // //
  }

  static Future<bool> updateExpenseBudget(
      {required Map<String, dynamic> payLoad, required String budgetId}) async {
    final userId = box.read(PrefsKey.tenantId);
    Response result = await ApiService.put(
      "tenant/$userId/user-budget/$budgetId",
      data: payLoad,
    );
    print("sdfssfsd ${result.data}");
    if (result.statusCode == 200) {
      return true;
    } else {
      return false;
    }
    // if (!checkSuccessCase(result.statusCode)) {
    //   return false;
    // }
    // print(result?.data);
    // //
  }

//Delete budgte
  static Future<bool> deleteExpenseBudget({required String budgetId}) async {
    final userId = box.read(PrefsKey.tenantId);

    Response result = await ApiService.delete(
      "tenant/$userId/user-budget?ids%5B%5D=$budgetId",
    );

    if (result.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  static Future<List<dynamic>> getBudget() async {
    final userId = box.read(PrefsKey.tenantId);
    try {
      Response result = await ApiService.get(
        "tenant/$userId/user-budget",
      );

      if (result.statusCode == 200) {
        return result.data['data'] ?? [];
      } else {
        return [];
      }
    } catch (e) {
      // print("Error fetching budget: $e");
      return [];
    }
  }

  static Future<Map<String, dynamic>?> getBudgetDetails(
      {required String budgetId}) async {
    final userId = box.read(PrefsKey.tenantId);
    try {
      Response result = await ApiService.get(
        "tenant/$userId/user-budget/$budgetId",
      );

      if (result.statusCode == 200) {
        return result.data;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  // GET LOAN PLANS
  static Future<List<LoanPlanRows>> getLoanPlans({
    required dynamic limit,
    dynamic offset,
    dynamic orderBy,
  }) async {
    final userId = box.read(PrefsKey
        .tenantId); // Assuming box is some storage or preferences utility
    try {
      Response result = await ApiService.get(
        "tenant/$userId/loan-plan?",
        isLoanRequest: true,
        queryParameters: {
          "orderBy": orderBy,
          "limit": limit,
          "offset": offset,
        },
      );
      print("loanPlanResponse ${result.data}");
      if (result.statusCode == 200) {
        LoanPlanModel model = LoanPlanModel.fromJson(result.data);
        // Check if model.rows is not null before returning
        return model.rows ?? []; // Return an empty list if model.rows is null
      } else {
        return []; // Return an empty list if the request was not successful
      }
    } catch (e) {
      print("Error fetching loan plans: $e");
      return []; // Return an empty list in case of any exception
    }
  }

  // Get loan purpose list
  static Future<List<LoanPurposeRows>> getLoanPurposeApi({
    required dynamic limit,
    dynamic offset,
    dynamic orderBy,
  }) async {
    final userId = box.read(PrefsKey
        .tenantId); // Assuming box is some storage or preferences utility
    try {
      Response result = await ApiService.get(
        "tenant/$userId/loan-purpose?",
        isLoanRequest: true,
        queryParameters: {
          "orderBy": orderBy,
          "limit": limit,
          "offset": offset,
        },
      );
      print("loanPlanResponse ${result.data}");
      if (result.statusCode == 200) {
        LoanPurposeModel model = LoanPurposeModel.fromJson(result.data);
        // Check if model.rows is not null before returning
        return model.rows ?? []; // Return an empty list if model.rows is null
      } else {
        return []; // Return an empty list if the request was not successful
      }
    } catch (e) {
      print("Error fetching loan plans: $e");
      return []; // Return an empty list in case of any exception
    }
  }

  static Future<bool> extractMail(String userId) async {
    final userId = box.read(PrefsKey.tenantId);

    try {
      String baseUrl = "tenant/$userId/resyncmails";

      Response result = await ApiService.get(
        baseUrl,
        isSyncEmailRequest: true,
      );
      if (result.statusCode == 200) {
        return true;
      } else {
        //  toast("Failed to extract mail data.");
        return false;
      }
    } catch (e) {
      //debugPrint("❌ Exception in extractMail: $e");
      //toast("Something went wrong while extracting mail data.");
      return false;
    }
  }

  static Future<List<InstallmentListRow>> getInstallmentListApi({
    required String applicationId,
  }) async {
    final userId = box.read(PrefsKey.tenantId);
    try {
      Response result = await ApiService.get(
        "tenant/$userId/installments",
        isLoanRequest: true,
        queryParameters: {
          "filter[loanApplication]": applicationId,
        },
      );
      // print(
      //     "Installment List API Response: ${const JsonEncoder.withIndent('  ').convert(result.data)}");
      if (result.statusCode == 200) {
        InstallmentListModel model = InstallmentListModel.fromJson(result.data);
        // print(
        //     "Parsed ${model.rows?.length ?? 0} installments for application ID: $applicationId");

        model.rows?.forEach((installment) {
          // print("Installment ID: ${installment.id}");
          // print("EMI Amount: ₹${installment.emiAmount}");
          // print("Due Date: ${installment.dueDate}");
          // print("Payment Status: ${installment.paymentStatus}");
          // print(
          //     "Application Number: ${installment.loanApplication?.applicationNumber}");
          // print("────────────────────────────────────");
        });
        return model.rows ?? [];
      } else {
        // print("Failed to fetch installment list. Status: ${result.statusCode}");
        return [];
      }
    } catch (e) {
      // print("Error fetching installment list: $e");
      return [];
    }
  }

  static Future<List<AutoCompleteItem>> getLoanPlanAutoCompleteApi({
    required String searchTerm,
  }) async {
    final userId = box.read(PrefsKey.tenantId);
    try {
      // print('🌐 API Call: Searching for "$searchTerm" with tenant ID: $userId');
      // print(
      //     '🔗 Full URL: tenant/$userId/loan-plan/autocomplete?query=$searchTerm');

      Response result = await ApiService.get(
        "tenant/$userId/loan-plan/autocomplete",
        isLoanRequest: true,
        queryParameters: {
          "query": searchTerm,
        },
      );

      // print('📡 API Response Status: ${result.statusCode}');
      // print('📄 API Response Data: ${result.data}');

      if (result.statusCode == 200) {
        AutoCompleteModel model = AutoCompleteModel.fromJson(result.data);
        // print(
        //     '✅ Parsed ${model.items?.length ?? 0} autocomplete items for search: "$searchTerm"');

        // Log each item for debugging
        // model.items?.forEach((item) {
        //   print('   📋 Found: ID=${item.id}, Label="${item.label}"');
        // });

        return model.items ?? [];
      } else {
        // print(
        //     '❌ Failed to fetch autocomplete list. Status: ${result.statusCode}');
        return [];
      }
    } catch (e) {
      // print('❌ Error fetching autocomplete list for "$searchTerm": $e');
      return [];
    }
  }

  static Future<bool> deleteLoanApplicationApi({
    required String applicationId,
  }) async {
    final userId = box.read(PrefsKey.tenantId);

    // print("🗑️ DELETING LOAN APPLICATION");
    // print("=================================");
    // print("📋 Application ID: $applicationId");
    // print("👤 Tenant ID: $userId");

    try {
      Response result = await ApiService.delete(
        "tenant/$userId/loan-application",
        isLoanRequest: true,
        queryParameters: {
          "ids[]": applicationId,
        },
      );

      // print("✅ Delete API Status Code: ${result.statusCode}");
      // print("📄 Delete API Response: ${result.data}");

      if (result.statusCode == 200) {
        // print("🎉 Loan application deleted successfully!");
        // print("=================================");
        return true;
      } else {
        // print(
        //     "❌ Failed to delete loan application. Status: ${result.statusCode}");
        // print("=================================");
        return false;
      }
    } catch (e) {
      // print("❌ Error deleting loan application: $e");
      // print("=================================");
      return false;
    }
  }

  static Future<bool> updateLoanApplicationStatusApi({
    required String applicationId,
    required String status,
  }) async {
    final userId = box.read(PrefsKey.tenantId);

    // print("🔄 UPDATING LOAN APPLICATION STATUS");
    // print("=================================");
    // print("📋 Application ID: $applicationId");
    // print("👤 Tenant ID: $userId");
    // print("📝 New Status: $status");

    try {
      Response result = await ApiService.put(
        "tenant/$userId/loan-application/$applicationId",
        isLoanRequest: true,
        data: {
          "data": {
            "status": status,
          }
        },
      );

      // print("✅ Update Status API Status Code: ${result.statusCode}");
      // print("📄 Update Status API Response: ${result.data}");

      if (result.statusCode == 200) {
        // print("🎉 Loan application status updated successfully to: $status");
        // print("=================================");
        return true;
      } else {
        // print(
        //     "❌ Failed to update loan application status. Status: ${result.statusCode}");
        // print("=================================");
        return false;
      }
    } catch (e) {
      // print("❌ Error updating loan application status: $e");
      // print("=================================");
      return false;
    }
  }

  // grouped loan api
  static Future<GroupedLoanModel> getGroupedLoanApi() async {
    final userId = box.read(PrefsKey
        .tenantId); // Assuming box is some storage or preferences utility
    try {
      Response result = await ApiService.get(
        "tenant/$userId/grouped-loan-application", isLoanRequest: true,
        // queryParameters: {
        //   "orderBy": orderBy,
        //   "limit": limit,
        //   "offset": offset,
        // },
      );
      // print("getGroupedLoanApi ${result.data}");
      if (result.statusCode == 200) {
        GroupedLoanModel model = GroupedLoanModel.fromJson(result.data);
        // Check if model.rows is not null before returning
        return model; // Return an empty list if model.rows is null
      } else {
        throw Exception('Failed to load data');
      }
    } catch (e) {
      // print("Error fetching loan plans: $e");
      throw Exception('Failed to load data');
    }
  }

  // loan application api

  static Future<List<LoanApplicationRow>> getLoanApplications() async {
    final userId = box.read(PrefsKey
        .tenantId); // Assuming box is some storage or preferences utility
    try {
      Response result = await ApiService.get(
        "tenant/$userId/loan-application", isLoanRequest: true,
        // queryParameters: {
        //   "orderBy": orderBy,
        //   "limit": limit,
        //   "offset": offset,
        // },
      );
      // print("LoanApplicationModel ${result.data}");
      if (result.statusCode == 200) {
        LoanApplicationModel model = LoanApplicationModel.fromJson(result.data);
        // Check if model.rows is not null before returning
        return model.rows ?? []; // Return an empty list if model.rows is null
      } else {
        return []; // Return an empty list if the request was not successful
      }
    } catch (e) {
      // print("Error fetching loan planssssss: $e");
      return []; // Return an empty list if the request was not successful
    }
  }

  static Future<dynamic> getLoanApplicationDetails(String? id) async {
    final userId = box.read(PrefsKey.tenantId);
    final url = "tenant/$userId/loan-application/$id";
    print("API URL: $url");

    try {
      print("Sending GET request to: $url");

      Response result = await ApiService.get(
        url,
        isLoanRequest: true,
      );

      print("Response Status Code: ${result.statusCode}");

      if (result.statusCode == 200) {
        final data = result.data;
        print("LoanApplicationModel Response: $data");

        final applicantId = data['applicantId'] ?? 'Not Found';
        print("🧾 Applicant ID: $applicantId");

        return data;
      } else {
        print("Request failed with status: ${result.statusCode}");
        return null;
      }
    } catch (e) {
      print("Error fetching loan details: $e");
      return null;
    }
  }

  static patchLoanApplicationConfirmDetails(String? id) async {
    final userId = box.read(PrefsKey
        .tenantId); // Assuming box is some storage or preferences utility
    try {
      Response result = await ApiService.patch(
        "tenant/$userId/loan-application/$id/confirmDetails",
        isLoanRequest: true,
        data: {
          "data": {"isLoanConfirmed": true}
        },
        // queryParameters: {
        //   "orderBy": orderBy,
        //   "limit": limit,
        //   "offset": offset,
        // },
      );
      print("LoanApplicationModel ${result.data}");
      if (result.statusCode == 200) {
        return true;
      } else {
        return false; // Return an empty list if the request was not successful
      }
    } catch (e) {
      print("Error fetching loan planssssss: $e");
      return false; // Return an empty list if the request was not successful
    }
  }

// Notification Api in Borrower section

  static Future<List<NotificationRows>> getNotificationsApi(
      {required int limit}) async {
    final userId = box.read(PrefsKey
        .tenantId); // Assuming box is some storage or preferences utility
    if (userId == null) {
      return [];
    }
    try {
      Response result = await ApiService.get(
        "tenant/$userId/notifications",
        isAuthRequest: true,
        queryParameters: {
          "orderBy": '',
          "limit": limit,
          "offset": '',
        },
      );
      print("NotificationModel ${result.data}");
      if (result.statusCode == 200) {
        NotificationModel model = NotificationModel.fromJson(result.data);
        // Check if model.rows is not null before returning
        return model.rows ?? []; // Return an empty list if model.rows is null
      } else {
        return []; // Return an empty list if the request was not successful
      }
    } catch (e) {
      print("Error fetching loan planssssss: $e");
      return []; // Return an empty list if the request was not successful
    }
  }

  // Mark notification as read
  static Future<bool> markNotificationAsRead(
      {required String notificationId}) async {
    final userId = box.read(PrefsKey.tenantId);
    if (userId == null) {
      return false;
    }
    try {
      Response result = await ApiService.patch(
        "tenant/$userId/notifications/$notificationId",
        isAuthRequest: true,
        data: {},
      );
      print("Mark as read response: ${result.data}");
      return result.statusCode == 200;
    } catch (e) {
      print("Error marking notification as read: $e");
      return false;
    }
  }

  static Future<List<LoanDetaiArray>> getAllLoanDetails(
      {required String applicationID}) async {
    final userId = box.read(PrefsKey
        .tenantId); // Assuming box is some storage or preferences utility
    try {
      Response result = await ApiService.get(
        "tenant/$userId/installments?filter%5BloanApplication%5D=$applicationID&",
        isLoanRequest: true,
        queryParameters: {
          "orderBy": '',
          "limit": 50,
          "offset": '',
        },
      );
      print("AllLoanDetailModel ${result.data}");
      if (result.statusCode == 200) {
        AllLoanDetailModel model = AllLoanDetailModel.fromJson(result.data);
        // Check if model.rows is not null before returning
        return model.rows ?? []; // Return an empty list if model.rows is null
      } else {
        return []; // Return an empty list if the request was not successful
      }
    } catch (e) {
      print("Error fetching AllLoanDetailModel: ${e.toString()}");
      return []; // Return an empty list if the request was not successful
    }
  }

  static Future<List<LoanInstallmentRow>> fetchUpcomingLoan() async {
    final userId = box.read(PrefsKey
        .tenantId); // Assuming box is some storage or preferences utility
    try {
      Response result = await ApiService.get(
        "tenant/$userId/installments/upcoming",
        isLoanRequest: true,
      );
      print("AllLoanDetailModel ${result.data}");
      if (result.statusCode == 200) {
        LoanInstallmentModel model = LoanInstallmentModel.fromJson(result.data);
        // Check if model.rows is not null before returning
        return model.rows ?? []; // Return an empty list if model.rows is null
      } else {
        return []; // Return an empty list if the request was not successful
      }
    } catch (e) {
      print("Error fetching AllLoanDetailModel: ${e.toString()}");
      return []; // Return an empty list if the request was not successful
    }
  }

  static patchLoanApplicationAccept(String? id) async {
    final userId = box.read(PrefsKey.tenantId);
    final acceptanceDate =
        DateTime.now().toUtc().toIso8601String(); // UTC ISO format

    final payload = {
      "data": {
        // "isLoanConfirmed": true,
        "acceptanceDate": acceptanceDate,
        "status": "accepted",
      }
    };

    try {
      print("=== CONFIRMING LOAN APPLICATION ===");
      print("→ Application ID: $id");
      print("→ User ID: $userId");
      print("→ Payload: $payload");

      Response result = await ApiService.put(
        "tenant/$userId/loan-application/$id",
        isLoanRequest: true,
        data: payload,
      );

      print("→ Response Status Code: ${result.statusCode}");
      print("→ Response Body: ${result.data}");
      print("=== END OF CONFIRMATION ===");

      return result.statusCode == 200;
    } catch (e) {
      print("❌ Error confirming loan application: $e");
      return false;
    }
  }

// TO FETCH TFM SCORE
  static Future<TfmScoreModel?> getTfmScore({
    required String tenantId,
    required String userId,
  }) async {
    try {
      final endpoint = "tenant/$tenantId/TFMScore-report/$userId";
      final response = await ApiService.get(endpoint, isLoanRequest: true);

      if (response.statusCode == 200) {
        // print("TFM Score API Response: ${response.data}");
        return TfmScoreModel.fromJson(response.data);
      } else {
        // print("Failed to fetch TFM Score: ${response.statusMessage}");
        return null;
      }
    } catch (e) {
      // print("Error fetching TFM Score: $e");
      return null;
    }
  }

  static Future<List<Map<String, dynamic>>> getMyReferrals() async {
    final String? tenantId = box.read(PrefsKey.tenantId);
    if (tenantId == null || tenantId.isEmpty) return [];

    try {
      final Response res = await ApiService.get(
        "tenant/$tenantId/myReferrals",
        isAuthRequest: true,
      );
      if (res.statusCode == 200 &&
          res.data is Map &&
          res.data['rows'] is List) {
        return List<Map<String, dynamic>>.from(res.data['rows']);
      }
      return [];
    } catch (e) {
      debugPrint(" getMyReferrals error: $e");
      return [];
    }
  }
}
