import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thefatmoney/app/core/constants/asset_url.dart';

import '../../../../theme/app_colors.dart';
import '../../../../utils/common_widgets.dart';
import '../../controllers/add_entries_controller.dart';
import '../../controllers/new_transaction_controller.dart';
import 'add_expense.dart';
import 'add_income.dart';

class AddEntriesView extends StatefulWidget {
  const AddEntriesView({Key? key}) : super(key: key);

  @override
  _AddEntriesViewState createState() => _AddEntriesViewState();
}

class _AddEntriesViewState extends State<AddEntriesView> {
  final AddEntriesController controller = Get.put(AddEntriesController());
  final NewTransactionController transactionsController =
      Get.find<NewTransactionController>();

  dynamic transactionRecord = Get.arguments != null
      ? Get.arguments['record'] != null
          ? Get.arguments['record']
          : {
              "transactionDate": "", //date n time
              "transactionTypeDetail": {"name": ""}, //category
              "amount": "", //amount
              "description": "", //description
              "remark": "", //note
              "metadata": {"image": ""}, //doc
              "productId": "", // account identifier (use productId for lookups)
              "productName": "", // account name for display
            }
      : {
          "transactionDate": "", //date n time
          "transactionTypeDetail": {"name": ""}, //category
          "amount": "", //amount
          "description": "", //description
          "remark": "", //note
          "metadata": {"image": ""}, //doc
          "productId": "", // account identifier (use productId for lookups)
          "productName": "", // account name for display
        };

  String? action =
      Get.arguments['action'] != null ? Get.arguments['action'] : null;
  String? title =
      Get.arguments['title'] != null ? Get.arguments['title'] : null;

  String? view = Get.arguments['view'] != null ? Get.arguments['view'] : null;

  String? transactionType =
      Get.arguments['type'] != null ? Get.arguments['type'] : null;
  int initialTabIndex = Get.arguments?['initialTabIndex'] != null
      ? Get.arguments['initialTabIndex']
      : 0;

  bool _isShowingDiscardDialog = false;

  // to check if we're in edit mode
  bool get isEditMode => action != null && action != "null" && action == "edit";

  @override
  void initState() {
    super.initState();
    controller.tabController.addListener(_handleTabChange);
    // Set initial tab index from arguments
    controller.selectedIndex.value = initialTabIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.tabController.animateTo(initialTabIndex);
    });
    // Handle the record when provided
    if (transactionRecord['transactionDate'] != "") {
      if (transactionRecord['isCredit'] == true) {
        controller.selectedIndex.value = 1;
        // Delay tab change until after build
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.tabController.animateTo(1);
        });
      }
    }
  }

  void _handleTabChange() {
    if (controller.tabController.indexIsChanging) {
      int newIndex = controller.tabController.index;
      int currentIndex = controller.selectedIndex.value;
      if (!isEditMode &&
          action != "duplicate" &&
          !_isShowingDiscardDialog &&
          currentIndex != newIndex &&
          hasUnsavedData(currentIndex)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.tabController.animateTo(currentIndex);
          _showDiscardDialog(newIndex, currentIndex);
        });
      } else {
        controller.showCalculator.value = false;
        controller.updateSelectedIndex(newIndex);
      }
    }
  }

  @override
  void dispose() {
    controller.tabController.removeListener(_handleTabChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(60.h),
        child: Obx(() => commonWidgets.addEntriesAppBar(
              title: action.toString() == 'null' || title.toString() == 'Add'
                  ? controller.selectedIndex.value == 0 
                      ? 'addOutflow'.tr 
                      : 'addInflow'.tr
                  : "${"edit".tr} ${controller.getTitle(controller.selectedIndex.value).tr}",
              onBackPressed: () async {
                int currentIndex = controller.selectedIndex.value;
                if (isEditMode) {
                  Get.back(result: {"isRefresh": false});
                  return;
                }
                if (hasUnsavedData(currentIndex)) {
                  if (_isShowingDiscardDialog) return;
                  _isShowingDiscardDialog = true;
                  bool shouldDiscard = await commonWidgets.showAlert(
                    context,
                    title: "discardData".tr,
                    body:
                        "${"discardDetails".tr} ${controller.getTitle(currentIndex).tr} ${'dataDiscardSuffix'.tr}",
                  );
                  _isShowingDiscardDialog = false;
                  if (shouldDiscard) {
                    controller.clearValues();
                    Get.back(result: {"isRefresh": false});
                  }
                  // else: stay on page
                } else {
                  Get.back(result: {"isRefresh": false});
                }
              },
            )),
      ),
      body: PopScope(
        canPop: isEditMode ? true : false,
        onPopInvoked: (didPop) async {
          int currentIndex = controller.selectedIndex.value;

          if (isEditMode) {
            return; // stay on page
          }

          if (hasUnsavedData(currentIndex)) {
            if (_isShowingDiscardDialog) return;
            _isShowingDiscardDialog = true;

            // Wait for navigation stack to unlock
            await Future.delayed(const Duration(milliseconds: 150));

            bool shouldDiscard = await commonWidgets.showAlert(
              context,
              title: "discardData".tr,
              body: "${"discardDetails".tr} ${controller.getTitle(currentIndex).tr} ${'dataDiscardSuffix'.tr}",
            );

            _isShowingDiscardDialog = false;

            if (shouldDiscard) {
              controller.clearValues();
              Get.back(result: {"isRefresh": false});
            }
          } else {
            Get.back(result: {"isRefresh": false});
          }
        },
        child: SafeArea(
          child: Column(
            children: [
              Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: colors.appbar,
                  borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(12.0.r),
                      bottomRight: Radius.circular(12.0.r)),
                ),
                child: action.toString() == "null"
                    ? TabBar(
                        dividerColor: colors.appbar,
                        labelColor: colors.white,
                        labelStyle: GoogleFonts.poppins(
                            fontSize: 16.sp, fontWeight: FontWeight.w600),
                        unselectedLabelColor: Colors.white,
                        indicator: GradientUnderlineTabIndicator(),
                        controller: controller.tabController,
                        onTap: _handleTabTap,
                        tabs: [
                          Tab(text: 'expense'.tr),
                          Tab(text: 'income'.tr),
                          // Tab(text: 'Transfer'),
                        ],
                      )
                    : SizedBox(),
              ),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(AssetUrl.compressedDashboard),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: GestureDetector(
                    // Disable swipe gesture when in edit mode
                    onHorizontalDragEnd: isEditMode ? null : _handleSwipeEnd,
                    child: TabBarView(
                      controller: controller.tabController,
                      physics: NeverScrollableScrollPhysics(),
                      children: [
                        _buildBody(0, transactionRecord, action, view,
                            context: context),
                        _buildBody(1, transactionRecord, action, view,
                            context: context),
                        // _buildBody(2, transactionRecord, action,
                        //     context: context),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleTabTap(int tappedIndex) async {
    if (isEditMode) return;
    int currentIndex = controller.selectedIndex.value;
    if (tappedIndex == currentIndex) return;
    if (hasUnsavedData(currentIndex)) {
      if (_isShowingDiscardDialog) return;
      // Immediately revert tab to current
      controller.tabController.animateTo(currentIndex);
      _isShowingDiscardDialog = true;
      bool shouldDiscard = await commonWidgets.showAlert(
        context,
        title: "discardData".tr,
        body:
            "${"discardDetails".tr} ${_getTabName(currentIndex).tr} ${'dataDiscardSuffix'.tr}",
      );
      _isShowingDiscardDialog = false;
      if (shouldDiscard) {
        controller.clearValues();
        controller.tabController.animateTo(tappedIndex);
        controller.updateSelectedIndex(tappedIndex);
        controller.showCalculator.value = false;
      }
      // else: do nothing, stay on current tab
    } else {
      controller.tabController.animateTo(tappedIndex);
      controller.updateSelectedIndex(tappedIndex);
      controller.showCalculator.value = false;
    }
  }

  void _handleSwipeEnd(DragEndDetails details) {
    // This method won't be called in edit mode
    if (_isShowingDiscardDialog || isEditMode) return;

    final velocity = details.primaryVelocity ?? 0;
    final currentIndex = controller.selectedIndex.value;
    const maxTabIndex = 1; // Only Outflow and Inflow

    if (velocity > 300) {
      // Swipe right (go to previous tab)
      if (currentIndex > 0) {
        _checkAndHandleTabChange(currentIndex - 1);
      }
    } else if (velocity < -300) {
      // Swipe left (go to next tab)
      if (currentIndex < maxTabIndex) {
        _checkAndHandleTabChange(currentIndex + 1);
      }
    }
  }

  void _checkAndHandleTabChange(int targetIndex) {
    if (_isShowingDiscardDialog || isEditMode) return;

    final currentIndex = controller.selectedIndex.value;
    if (currentIndex != targetIndex && hasUnsavedData(currentIndex)) {
      _showDiscardDialog(targetIndex, currentIndex);
    } else {
      controller.tabController.animateTo(targetIndex);
      controller.updateSelectedIndex(targetIndex);
      controller.showCalculator.value = false;
    }
  }

  Widget _buildBody(
      int selectedIndex, dynamic record, String? action, String? view,
      {required BuildContext context}) {
    switch (selectedIndex) {
      case 0:
        return AddExpense(
          record: record,
          action: action,
          type: transactionType,
          view: view,
        );
      case 1:
        return AddIncome(
            record: record, action: action, type: transactionType, view: view);
      // case 2:
      //   return Container();
      default:
        return Container();
    }
  }

  void _showDiscardDialog(int targetIndex, int currentIndex) async {
    if (_isShowingDiscardDialog || isEditMode) return;

    _isShowingDiscardDialog = true;

    String currentTabName = _getTabName(currentIndex);

    bool shouldDiscard = await commonWidgets.showAlert(
      context,
      title: "discardData".tr,
      body: "${"discardDetails".tr} ${currentTabName.tr} ${'dataDiscardSuffix'.tr}",
    );

    _isShowingDiscardDialog = false;

    if (shouldDiscard) {
      controller.clearValues();
      controller.tabController.animateTo(targetIndex);
      controller.updateSelectedIndex(targetIndex);
      controller.showCalculator.value = false;
    }
  }

  String _getTabName(int index) {
    switch (index) {
      case 0:
        return "expense";
      case 1:
        return "income";
      case 2:
        return "Transfer";
      default:
        return "Tab";
    }
  }

  bool hasUnsavedData(int tabIndex) {
    if (isEditMode) return false;

    switch (tabIndex) {
      case 0: // Outflow
        return hasUnsavedOutflowData();
      case 1: // Inflow
        return hasUnsavedInflowData();
      case 2: // Transfer
        return hasUnsavedTransferData();
      default:
        return false;
    }
  }

  bool hasUnsavedOutflowData() {
    return controller.expenseAccounts.text.isNotEmpty ||
        controller.expenseCategory.text.isNotEmpty ||
        controller.expenseAmount.text.isNotEmpty ||
        controller.expenseNote.text.isNotEmpty ||
        controller.expenseDesc.text.isNotEmpty ||
        controller.secondExpenseAccounts.text.isNotEmpty ||
        controller.secondExpenseAmount.text.isNotEmpty ||
        controller.expenseDocumentUrl.value.isNotEmpty ||
        controller.expenseAttachmentModel.value != null;
  }

  bool hasUnsavedInflowData() {
    return controller.incomeAccounts.text.isNotEmpty ||
        controller.incomeCategory.text.isNotEmpty ||
        controller.incomeAmount.text.isNotEmpty ||
        controller.incomeNote.text.isNotEmpty ||
        controller.incomeDesc.text.isNotEmpty ||
        controller.multiIncomeAccounts.text.isNotEmpty ||
        controller.multiIncomeAmount.text.isNotEmpty ||
        controller.incomeDocumentUrl.value.isNotEmpty ||
        controller.incomeAttachmentModel.value != null;
  }

  bool hasUnsavedTransferData() {
    return controller.fromAccount.text.isNotEmpty ||
        controller.toAccount.text.isNotEmpty ||
        controller.transferAmount.text.isNotEmpty ||
        controller.feesAmount.text.isNotEmpty;
  }
}
