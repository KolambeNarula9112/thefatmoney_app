import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../theme/app_colors.dart';

class PrivacyPolicyBottomSheet extends StatelessWidget {
  const PrivacyPolicyBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Get.height * 0.75,
      decoration: BoxDecoration(
        color: colors.darkBlue,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 6,
            margin: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          // Header with title and close icon
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    "Privacy Policy",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                )
              ],
            ),
          ),

          Divider(color: colors.greyFont2),

          // Body content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
              child: const Text(
                "Credit Default Risk: TFM Peer to Peer Lending platform puts its best efforts into sourcing the right borrowers, and do thorough underwriting, information verification, and KYC checks. However, there is still a possibility of fraud or credit default risk for the borrower. It’s part and parcel of any lending activity. Here, your investment is into loans. In a way, it’s a lending activity. Though TFM’s platform’s performance is good, and it delivered good results in the past, it is vital for you to understand the risk involved in the investment. To mitigate this risk, your investment should be divided into small amounts. On the TFM platform, the capital matching algorithm helps you achieve the same. Collection Risk: If a borrower does not repay, the platform uses various channels (which follow all RBI-specified guidelines) to recover the funds and ensure you receive your funds back. This includes digital follow-ups, physical meetings with the borrower, and initiating a legal recovery process against the borrower. Based on the loan amount, outstanding amounts, and physical connectivity of the place, the platform decides on the type of collection efforts in the best possible way. Again, because your investments are divided into hundreds and thousands of loans, the effect of non-repayment by a particular borrower will be very minimal. PERSONAL INFORMATION COLLECTED BY LENDENCLUB AND ITS PURPOSES 1.1 TFM respects each Users’ privacy and recognizes the need to protect the personal data or information shared with TFM. 1.2 The words “you” or “your” or “User” as used herein, refer to all individuals and/or entities accessing or using the Platform for any reason. 1.3 By accessing, browsing, registering, logging in the Platform, the User acknowledges to have read, understood, and agreed to be bound by this Privacy Policy and affirm assent to the collection, use, storage, processing and disclosure as set out in this Privacy Policy. 1.4 To avail the Services on our Platform, Users voluntarily provide us information, i.e. name, occupation and other related professional details, contact information including phone number and email address, demographic information including postcode, preferences and interests, gender, age, other information related to creating the profile of",
                style: TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w400),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
