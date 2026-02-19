import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:thefatmoney/app/modules/auth/controllers/login_controller.dart';
import '../../../utils/storage/prefs_key.dart';
import '../../../utils/utils.dart';
import '../../Settings/controllers/settings_controller.dart';
import '../../new_acc_dashboard/views/acc_bottom_bar_view.dart';
import '../controllers/onboarding_controller.dart';
import 'complete_view.dart';
import 'email_view.dart';
import 'objective_selection_screen.dart';
import 'profile_setup_view.dart';

class OnboardingFlow extends StatefulWidget {
  final int? pageIndex;
  final bool? back;
  const OnboardingFlow({super.key, this.pageIndex = 0, this.back = true});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final OnboardingController _onboardingController =
      Get.find<OnboardingController>();
  final LoginController loginController = Get.find<LoginController>();
  final SettingsController controller = Get.find<SettingsController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.pageIndex != 0) {
        _onboardingController.currentPage.value = widget.pageIndex ?? 0;
        _onboardingController.gotoPage(widget.pageIndex ?? 0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _onboardingController.pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (index) {
          _onboardingController.currentPage.value = index;
        },
        children: [
          ProfileSetupScreen(
              back: widget.back,
              onNext: () async {
                loginController.showAccSyncDialog(context, controller);
              },
              onBack: _onboardingController.previousPage),
          // EmailVerificationScreen(
          //     back: true,
          //     onNext: _onboardingController.nextPage,
          //     onBack: _onboardingController.previousPage),
          // ObjectiveSelectionScreen(
          //     back: true,
          //     onNext: _onboardingController.nextPage,
          //     onBack: _onboardingController.previousPage),
          // CompletionScreen(
          //     back: true, onBack: _onboardingController.previousPage),
        ],
      ),
    );
  }
}
