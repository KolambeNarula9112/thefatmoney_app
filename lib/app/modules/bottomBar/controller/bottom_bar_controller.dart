import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/network/api_repo/auth_api/auth_api.dart';
import '../../../core/constants/asset_url.dart';
import '../../accounting/widgets/accounting_tab_bar.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../data/models/users/user_model.dart';
import '../../dashboard/views/dashboard_view.dart';
import '../../insurance/views/insurance_screen.dart';
import '../../loan/views/all_loan_view.dart';
import '../../loan/views/loan_application_screen.dart';
import '../../loan/views/loan_screen.dart';
import '../../trading/views/trading_screen.dart';

class BottomBarController extends GetxController {
  RxInt selectedIndex = 0.obs;

  // var groupedLoan = Rx<GroupedLoanModel?>(null); // Rx variable to hold the grouped loan data

  RxList<String> bottomIcons = <String>[
    AssetUrl.accounting,
    // AssetUrl.investment,
    AssetUrl.loan,
    AssetUrl.bottomBarLogo,
    AssetUrl.trading,
    AssetUrl.insurance,
  ].obs;
  RxList<String> BottomNames =
      <String>["accounting", "loan", "logo", "trading", "insurance"].obs;

  RxList screens = [
    // DashboardView(),
    // LoanView(),
    // DashboardView(),
    // // ChatBotView(),
    // TradingScreen(),
    // InsuranceView(),

    // //mapped screen for app
    // AccountingTabBar(),
    DashboardView(),
    LoanView(),
    DashboardView(),

    TradingScreen(),
    InsuranceView(),
    //mapped screen for app
    AccountingTabBar(),
  ].obs;

  // RxList<Rows> loanPlans = RxList<Rows>();

  // RxList<LoanApplicationRow> loanApplicationsList = RxList<LoanApplicationRow>();

  // RxList<String> loanPurposeList = RxList<String>();

  // RxList<LoanPurposeRows> loanPurposeList = RxList<LoanPurposeRows>();

  // Future<void> getLoanPlan() async {
  //   try {
  //     List<Rows> result = await commonApis.getLoanPlans(limit: 100);
  //     // Assign the result to the loanPlans variable
  //     loanPlans.assignAll(result);
  //     update();
  //     print('The loan response is: ${loanPlans}');
  //   } catch (e) {
  //     print('Error fetching loan plans: $e');
  //   }
  // }

  // loan application list
  // Future<void> getLoanApplicationsData() async {
  //   try {
  //     List<LoanApplicationRow> result = await commonApis.getLoanApplications();
  //     // Assign the result to the loanPlans variable
  //     loanApplicationsList.assignAll(result);
  //     print('loanApplicationsList ${loanApplicationsList}');
  //   } catch (e) {
  //     print('Error fetching loan plans: $e');
  //   }
  // }

  //
  // Future<void> getLoanPurpose() async {
  //   try {
  //     List<LoanPurposeRows> result = await commonApis.getLoanPurposeApi(limit: 100);
  //     // Assign the result to the loanPlans variable
  //     // loanPurposeList.assignAll(result);
  //     // result.forEach((element) {
  //     //   loanPurposeList.add(element.name!);
  //     // });
  //     result.forEach((element) {
  //       loanPurposeList.add(element);
  //     });
  //     await box.write(PrefsKey.loanPurposeList, loanPurposeList);
  //
  //     print('The loanpurpose list response is: ${loanPurposeList}');
  //   } catch (e) {
  //     print('Error fetching loan plans: $e');
  //   }
  // }

  void changeSelectedIndex(int index) {
    selectedIndex.value = index;

    if (index == 5) {
      bottomIcons[0] = AssetUrl.accountingSelected;
    } else {
      bottomIcons[0] = AssetUrl.accounting;
    }
  }

  //used for loans
  void changeLoansSelectedIndex(int index) {
    SelectedIndex.value = index;
  }

  RxInt SelectedIndex = 0.obs;

  //used for loans
  RxList<String> BottomIcons = <String>[
    AssetUrl.dashBoard,
    AssetUrl.transaction,
  ].obs;
  RxList<String> bottomNames = <String>[
    "dashBoard".tr,
    "ALL LOANS".tr,
  ].obs;

  RxList<Widget> Screens = <Widget>[
    LoanPlanScreen(),
    AllLoans(),
  ].obs;

  // Future<void> fetchGroupedLoan() async {
  //   try {
  //     final userId = box.read(PrefsKey.userId); // Assuming 'box' is your storage utility
  //     final result = await ApiService.getForLoan("tenant/$userId/grouped-loan-application");
  //
  //     if (result.statusCode == 200) {
  //
  //       groupedLoan.value = GroupedLoanModel.fromJson(result.data);// Update Rx variable with parsed data
  //       update();
  //       print('the grouped value is=>${groupedLoan}');
  //
  //     } else {
  //       throw Exception('Failed to fetch grouped loan data');
  //     }
  //   } catch (e) {
  //     print('Error fetching grouped loan data: $e');
  //     throw Exception('Failed to fetch grouped loan data');
  //   }
  // }
}
