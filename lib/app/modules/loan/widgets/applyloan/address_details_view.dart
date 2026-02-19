import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';

import '../../../../../di/di.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/common_widgets.dart';
import '../../../../utils/tracing/user_tracing.dart';
import '../../../../utils/tracing/user_tracing_screens_name.dart';
import '../../controllers/loan_controller.dart';
import '../../model/state_model.dart';
import '../../model/user_details_model.dart';
import '../employment_view.dart';
import '../progress_bar.dart';

class AddressDetailsView extends StatefulWidget {
  @override
  _AddressDetailsViewState createState() => _AddressDetailsViewState();
}

class _AddressDetailsViewState extends State<AddressDetailsView> {
  // Add at the top
  final LoanController loanController = Get.find<LoanController>();

  final RxBool isSameAddress = false.obs;
  final TextEditingController cityController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController pinCodeController = TextEditingController();

  // Permanent Address fields
  final TextEditingController permanentCityController = TextEditingController();
  final RxBool isContinueEnabled = false.obs;
  String? selectedPermanentState;
  final TextEditingController permanentAddressController =
      TextEditingController();
  final TextEditingController permanentPinCodeController =
      TextEditingController();
  final int currentStep = 3;
  final int totalSteps = 5;
  var selectedState = ''.obs;
  var statesList = <StatesCitiesModel>[].obs;

  // Add focus nodes for address fields
  final FocusNode addressFocusNode = FocusNode();
  final FocusNode permanentAddressFocusNode = FocusNode();

  @override
  void initState() {
    loanController.fetchStatesAndCities();

    super.initState();
    if (loanController.userDetailsModel.value != null) {
      isSameAddress.value = loanController.userDetailsModel.value
              ?.addressDetails?.isCurrentAndPermanentAddressSame ??
          false;

      print("Is Same Address: ${isSameAddress.value}");

      UserDetailsModel? userDetailsModel =
          loanController.userDetailsModel.value;
      if (userDetailsModel?.addressDetails != null) {
        AddressDetails? addressDetails = userDetailsModel?.addressDetails;

        if (addressDetails?.currentAddress != null) {
          addressController.text =
              addressDetails?.currentAddress?.address ?? "";
          cityController.text = addressDetails?.currentAddress?.city ?? "";
          loanController.selectedState.value =
              addressDetails?.currentAddress?.state ?? '';
          pinCodeController.text =
              addressDetails?.currentAddress?.pincode ?? '';

          print("Current Address:");
          print("  Address: ${addressController.text}");
          print("  City: ${cityController.text}");
          print("  State: ${loanController.selectedState.value}");
          print("  Pincode: ${pinCodeController.text}");
          WidgetsBinding.instance.addPostFrameCallback((_) {
            validateFields();
          });
        }

        if (addressDetails?.permanentAddress != null) {
          permanentAddressController.text =
              addressDetails?.permanentAddress?.address ?? "";
          permanentCityController.text =
              addressDetails?.permanentAddress?.city ?? "";
          selectedPermanentState =
              addressDetails?.permanentAddress?.state ?? '';
          permanentPinCodeController.text =
              addressDetails?.permanentAddress?.pincode ?? '';

          print("Permanent Address:");
          print("  Address: ${permanentAddressController.text}");
          print("  City: ${permanentCityController.text}");
          print("  State: $selectedPermanentState");
          print("  Pincode: ${permanentPinCodeController.text}");
        }
      }
    }
    selectedState = selectedState;
  }

  @override
  void dispose() {
    // Dispose focus nodes
    addressFocusNode.dispose();
    permanentAddressFocusNode.dispose();
    super.dispose();
  }

  void validateFields() {
    bool currentFilled = addressController.text.trim().isNotEmpty &&
        cityController.text.trim().isNotEmpty &&
        loanController.selectedState.value.trim().isNotEmpty &&
        pinCodeController.text.trim().isNotEmpty;

    bool permanentFilled = isSameAddress.value ||
        (permanentAddressController.text.trim().isNotEmpty &&
            permanentCityController.text.trim().isNotEmpty &&
            (selectedPermanentState != null &&
                selectedPermanentState!.trim().isNotEmpty) &&
            permanentPinCodeController.text.trim().isNotEmpty);

    isContinueEnabled.value = currentFilled && permanentFilled;
  }

  Widget _buildContinueButton() {
    return Obx(() {
      return Align(
        alignment: Alignment.bottomCenter,
        child: Opacity(
          opacity: isContinueEnabled.value ? 1.0 : 0.3,
          child: AbsorbPointer(
            absorbing: !isContinueEnabled.value,
            child: commonWidgets.primaryButton(
              true,
              eventName: "Continue",
              onTap: () async {
                //     if (addressController.text.isEmpty ||
                //     cityController.text.isEmpty ||
                //     loanController.selectedState.value.isEmpty ||
                //     pinCodeController.text.isEmpty) {
                //   toast("Please fill all current address fields.");
                //   return;
                // }

                // // Check permanent address fields only if not same as current
                // if (!isSameAddress.value &&
                //     (permanentAddressController.text.isEmpty ||
                //         permanentCityController.text.isEmpty ||
                //         selectedPermanentState == null ||
                //         permanentPinCodeController.text.isEmpty)) {
                //   toast("Please fill all permanent address fields.");
                //   return;
                // }
                final currentAddress = {
                  "address": addressController.text,
                  "city": cityController.text,
                  "state": loanController.selectedState.value,
                  "pincode": pinCodeController.text,
                };

                final permanentAddress = isSameAddress.value
                    ? currentAddress
                    : {
                        "address": permanentAddressController.text,
                        "city": permanentCityController.text,
                        "state": selectedPermanentState,
                        "pincode": permanentPinCodeController.text,
                      };

                await loanController.updateUserDetails(data: {
                  "data": {
                    "addressDetails": {
                      "currentAddress": currentAddress,
                      "isCurrentAndPermanentAddressSame": isSameAddress.value,
                      "permanentAddress": permanentAddress,
                    }
                  }
                }, quiet: true).then((value) async {
                  if (value == true) {
                    locator<UserTracing>()
                        .trace("", ScreensTracing.employmentScreen, "Next Button Tapped");
                    Get.to(() => EmploymentView());
                  }
                });
              },
            ),
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: commonWidgets.settingAppbar(title: 'Address Details'),
      body: Stack(
        children: [
          Container(
              height: Get.height,
              width: Get.width,
              decoration: AppTheme.maindashboardTheme),
          SafeArea(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StepProgressIndicator(
                              currentStep: currentStep, totalSteps: totalSteps),
                          const SizedBox(height: 30),
                          _buildAddressSection('Current Address'),
                          const SizedBox(height: 8),
                          _buildAddressFields(
                              addressController,
                              cityController,
                              loanController.selectedState.value,
                              pinCodeController),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Checkbox(
                                visualDensity: VisualDensity.compact,
                                value: isSameAddress.value,
                                onChanged: (bool? value) {
                                  isSameAddress.value = value ?? false;
                                  if (isSameAddress.value) {
                                    permanentAddressController.text =
                                        addressController.text;
                                    permanentCityController.text =
                                        cityController.text;
                                    permanentPinCodeController.text =
                                        pinCodeController.text;
                                    setState(() {
                                      selectedPermanentState =
                                          loanController.selectedState.value;
                                    });
                                  } else {
                                    permanentAddressController.clear();
                                    permanentCityController.clear();
                                    permanentPinCodeController.clear();
                                    setState(() {
                                      selectedPermanentState = '';
                                    });
                                  }
                                  validateFields();
                                  setState(() {});
                                },
                                fillColor:
                                    WidgetStateProperty.resolveWith<Color>(
                                        (states) {
                                  if (states.contains(WidgetState.selected)) {
                                    return Colors.white;
                                  }
                                  return Colors.white;
                                }),
                              ),
                              Expanded(
                                child: Text(
                                  "Current address and permenant address are same",
                                  style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w400),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 2,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Obx(() => isSameAddress.value
                              ? SizedBox.shrink()
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildAddressSection('Permanent Address'),
                                    const SizedBox(height: 8),
                                    _buildAddressFields(
                                        permanentAddressController,
                                        permanentCityController,
                                        selectedPermanentState,
                                        permanentPinCodeController),
                                  ],
                                )),
                        ],
                      ),
                    ),
                  ),
                  _buildContinueButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressSection(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Text(
        title,
        style: const TextStyle(
            fontSize: 16, fontWeight: FontWeight.w600, fontFamily: 'Poppins'),
      ),
    );
  }

  Widget _buildAddressFields(
      TextEditingController addressController,
      TextEditingController cityController,
      String? selectedState,
      TextEditingController pinCodeController) {
    // Determine which focus node to use
    final isPermanent = addressController == permanentAddressController;
    final FocusNode addressFieldFocusNode =
        isPermanent ? permanentAddressFocusNode : addressFocusNode;

    // Add focus nodes for city and pin code fields
    final FocusNode cityFieldFocusNode = FocusNode();
    final FocusNode pinCodeFieldFocusNode = FocusNode();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StatefulBuilder(
          builder: (context, setStateField) {
            // Listen to focus and text changes to update border
            addressFieldFocusNode.addListener(() {
              setStateField(() {});
            });
            addressController.addListener(() {
              setStateField(() {});
            });

            bool isActive = addressFieldFocusNode.hasFocus ||
                addressController.text.isNotEmpty;
            double borderOpacity = isActive ? 1.0 : 0.5;

            return TextFormField(
              focusNode: addressFieldFocusNode,
              cursorColor: Colors.white,
              controller: addressController,
              onChanged: (_) {
                validateFields();
                setStateField(() {});
              },
              decoration: InputDecoration(
                labelText: "Address",
                hintText: "Enter address",
                hintStyle:
                    TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w400),
                floatingLabelBehavior: FloatingLabelBehavior.always,
                labelStyle: TextStyle(
                    // fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: colors.white),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8.r)),
                  borderSide: BorderSide(
                      color: Colors.white.withOpacity(borderOpacity),
                      width: 1.0),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8.r)),
                  borderSide: BorderSide(
                      color: Colors.white.withOpacity(borderOpacity),
                      width: 1.0),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8.r)),
                  borderSide: BorderSide(
                      color: Colors.white.withOpacity(1.0), width: 1.0),
                ),
                // contentPadding:
                //     const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              ),
              keyboardType: TextInputType.text,
            );
          },
        ),
        const SizedBox(height: 15),
        StatefulBuilder(
          builder: (context, setStateField) {
            cityFieldFocusNode.addListener(() {
              setStateField(() {});
            });
            cityController.addListener(() {
              setStateField(() {});
            });

            bool isActive =
                cityFieldFocusNode.hasFocus || cityController.text.isNotEmpty;
            double borderOpacity = isActive ? 1.0 : 0.5;

            return TextFormField(
              focusNode: cityFieldFocusNode,
              cursorColor: Colors.white,
              controller: cityController,
              onChanged: (_) {
                validateFields();
                setStateField(() {});
              },
              decoration: InputDecoration(
                labelText: "City",
                floatingLabelBehavior: FloatingLabelBehavior.always,
                hintText: "Enter city",
                hintStyle:
                    TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w400),
                labelStyle: TextStyle(
                    // fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: colors.white),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                  borderSide: BorderSide(
                      color: Colors.white.withOpacity(borderOpacity),
                      width: 1.0),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                  borderSide: BorderSide(
                      color: Colors.white.withOpacity(borderOpacity),
                      width: 1.0),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                  borderSide: BorderSide(
                      color: Colors.white.withOpacity(1.0), width: 1.0),
                ),
                // contentPadding:
                //     const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              ),
              keyboardType: TextInputType.text,
            );
          },
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: Obx(() {
                final ScrollController scrollController = ScrollController();
                if (selectedState == null || selectedState == '') {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    scrollController.jumpTo(0);
                  });
                }
                return commonWidgets.commonDropdown<String>(
                  value: selectedState == '' ? null : selectedState,
                  dropdownBackgroundColor: colors.iconContainer,
                  items: loanController.statesList
                      .map<DropdownMenuItem<String>>(
                          (state) => DropdownMenuItem<String>(
                                value: state.stateName,
                                child: Text(state.stateName),
                              ))
                      .toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      selectedPermanentState = newValue ?? '';
                    });
                    validateFields();
                  },
                  focusNode: FocusNode(),
                  borderColor:
                      Colors.white.withOpacity(selectedState == '' ? 0.5 : 1.0),
                  labelText: "State",
                  hintText: "Select State",
                  isLoading: loanController.statesList.isEmpty,
                );
              }),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              flex: 1,
              child: StatefulBuilder(
                builder: (context, setStateField) {
                  pinCodeFieldFocusNode.addListener(() {
                    setStateField(() {});
                  });
                  pinCodeController.addListener(() {
                    setStateField(() {});
                  });

                  bool isActive = pinCodeFieldFocusNode.hasFocus ||
                      pinCodeController.text.isNotEmpty;
                  double borderOpacity = isActive ? 1.0 : 0.5;

                  return TextFormField(
                    focusNode: pinCodeFieldFocusNode,
                    cursorColor: colors.buttonGradient2,
                    onChanged: (_) {
                      validateFields();
                      setStateField(() {});
                    },
                    controller: pinCodeController,
                    decoration: InputDecoration(
                      labelText: "Pin Code",
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      hintText: "Enter pin code",
                      hintStyle: TextStyle(
                          // fontSize: 12.sp,
                          fontWeight: FontWeight.w400,
                          color: colors.white.withOpacity(0.5)),
                      labelStyle: TextStyle(
                          // fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: colors.white),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                        borderSide: BorderSide(
                            color: Colors.white.withOpacity(borderOpacity),
                            width: 1.0),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                        borderSide: BorderSide(
                            color: Colors.white.withOpacity(borderOpacity),
                            width: 1.0),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                        borderSide: BorderSide(
                            color: Colors.white.withOpacity(1.0), width: 1.0),
                      ),
                      // contentPadding: const EdgeInsets.symmetric(
                      //     horizontal: 12, vertical: 14),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(6),
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
      ],
    );
  }
}
